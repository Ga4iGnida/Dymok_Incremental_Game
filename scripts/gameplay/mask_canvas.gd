class_name MaskCanvas
extends Control

signal mask_opened(tier: int, seal_broken: bool, match3: bool, is_golden: bool, safe_cashout_mult: float)
signal debris_emitted(global_pos: Vector2, col: Color, count: int)
signal seal_popped(global_pos: Vector2)
signal progress_changed(pct: float)
signal scratcher_choice_ready
signal latch_released(side: String)
signal material_action_changed(label_key: String)

const GRID_W := 80
const GRID_H := 52
const CELL_PX := 6 # 80*6 = 480, 52*6 = 312
const TEX_W := GRID_W * CELL_PX
const TEX_H := GRID_H * CELL_PX

var tier: int = 0
var hp: PackedByteArray = PackedByteArray()
var max_hp: PackedByteArray = PackedByteArray()
var total_cells: int = GRID_W * GRID_H
var _solid_cells: int = GRID_W * GRID_H
var cleared_cells: int = 0
var _active_cd_indices: Array[int] = []
var _last_mat_key: String = ""
var seal_center: Vector2i = Vector2i(GRID_W / 2, GRID_H / 2)
var seal_radius: int = 7
var seal_hp: int = 2
var seal_max_hp: int = 2
var seal_broken: bool = false
var is_golden: bool = false
var match3_row: Array = []
var is_match3_win: bool = false
var scratcher_choice_emitted: bool = false
var scratcher_risk_chosen: bool = false
var awaiting_scratcher_choice: bool = false
var latch_left_open: bool = false
var latch_right_open: bool = false
var is_open: bool = false
var open_anim: float = 0.0
var preview_obj: Dictionary = {}
var preview_tex: Texture2D = null
var _hover_pos: Vector2 = Vector2(-100, -100)
var _is_scratching: bool = false
var _last_grid: Vector2 = Vector2(-1, -1)
var _key_peel_angle: float = 0.0
var _key_peel_cd: float = 0.0
var _wrap_base_img: Image = null
var _wrap_img: Image = null
var _wrap_tex: ImageTexture = null
var _inner_tex: Texture2D = null
var _shadow_tex: Texture2D = null
var _dirty: bool = false
var _rng := RandomNumberGenerator.new()
var _hit_cooldown: PackedFloat32Array = PackedFloat32Array()

static var _wrap_img_cache: Dictionary = {}
static var _inner_tex_cache: Dictionary = {}
static var _shadow_tex_cache: Dictionary = {}
static var _sym_tex_cache: Dictionary = {}

func _ready() -> void:
	_rng.randomize()
	custom_minimum_size = Vector2(TEX_W, TEX_H)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hit_cooldown.resize(total_cells)
	hp.resize(total_cells)
	max_hp.resize(total_cells)
	GameState.parcel_sync_hook = Callable(self, "sync_progress_to_state")

static func _get_wrap_image(t: int) -> Image:
	if _wrap_img_cache.has(t):
		return _wrap_img_cache[t]
	var p: String = "res://assets/art/parcels/p%d_wrap.png" % t
	if ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
		if tex != null:
			var img: Image = tex.get_image()
			if img != null and not img.is_empty():
				img.convert(Image.FORMAT_RGBA8)
				_wrap_img_cache[t] = img
				return img
	var fallback := Image.create_empty(TEX_W, TEX_H, false, Image.FORMAT_RGBA8)
	fallback.fill(Color("#C9BC9E"))
	_wrap_img_cache[t] = fallback
	return fallback

static func _get_inner_tex(t: int) -> Texture2D:
	if _inner_tex_cache.has(t):
		return _inner_tex_cache[t]
	var p: String = "res://assets/art/parcels/p%d_inner.png" % t
	if ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
		if tex != null:
			_inner_tex_cache[t] = tex
			return tex
	return null

static func _get_shadow_tex(t: int) -> Texture2D:
	if _shadow_tex_cache.has(t):
		return _shadow_tex_cache[t]
	var p: String = "res://assets/art/parcels/p%d_shadow.png" % t
	if ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
		if tex != null:
			_shadow_tex_cache[t] = tex
			return tex
	return null

static func _get_sym_tex(idx: int) -> Texture2D:
	if _sym_tex_cache.has(idx):
		return _sym_tex_cache[idx]
	var p: String = "res://assets/art/slot_syms/sym_%d.png" % idx
	if ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
		if tex != null:
			_sym_tex_cache[idx] = tex
			return tex
	return null

func get_open_threshold() -> float:
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	var threshold: float = float(pdef["open_pct"]) - float(GameState.stats.get("open_cut", 0.0))
	return maxf(0.45, threshold)

func get_effective_progress() -> float:
	var raw_pct: float = float(cleared_cells) / float(maxi(1, _solid_cells))
	return clampf(raw_pct / get_open_threshold(), 0.0, 1.0)

func has_progress() -> bool:
	return not is_open and (cleared_cells > 0 or seal_broken or latch_left_open or latch_right_open or awaiting_scratcher_choice)

func encode_hp_rle() -> String:
	if hp.size() != total_cells:
		return ""
	var parts: PackedStringArray = PackedStringArray()
	var cur_v: int = int(hp[0])
	var run: int = 1
	for i in range(1, total_cells):
		var v: int = int(hp[i])
		if v == cur_v:
			run += 1
		else:
			parts.append("%d:%d" % [cur_v, run])
			cur_v = v
			run = 1
	parts.append("%d:%d" % [cur_v, run])
	return ",".join(parts)

func _decode_hp_rle(rle: String, base_h: int) -> bool:
	if rle == "" or _wrap_base_img == null:
		return false
	var parts: PackedStringArray = rle.split(",")
	var idx: int = 0
	for part in parts:
		var kv: PackedStringArray = part.split(":")
		if kv.size() != 2 or not kv[0].is_valid_int() or not kv[1].is_valid_int():
			return false
		var hv: int = clampi(kv[0].to_int(), 0, base_h)
		var cnt: int = kv[1].to_int()
		if cnt <= 0 or idx + cnt > total_cells:
			return false
		for _c in range(cnt):
			hp[idx] = hv
			idx += 1
	if idx != total_cells:
		return false
	cleared_cells = 0
	_wrap_img = _wrap_base_img.duplicate() as Image
	for y in range(GRID_H):
		for x in range(GRID_W):
			var i2: int = y * GRID_W + x
			if max_hp[i2] == 0:
				hp[i2] = 0
				continue
			if hp[i2] == 0:
				cleared_cells += 1
				_carve_cell(x, y, true)
			elif int(hp[i2]) < int(max_hp[i2]):
				_carve_cell(x, y, false)
	return true

func sync_progress_to_state() -> void:
	if is_open or GameState.current_parcel.is_empty():
		return
	if int(GameState.current_parcel.get("tier", -1)) != tier:
		return
	GameState.current_parcel["seal_hp"] = seal_hp
	GameState.current_parcel["seal_max_hp"] = seal_max_hp
	GameState.current_parcel["seal_broken"] = seal_broken
	GameState.current_parcel["latch_left_open"] = latch_left_open
	GameState.current_parcel["latch_right_open"] = latch_right_open
	GameState.current_parcel["scratcher_choice_emitted"] = scratcher_choice_emitted
	GameState.current_parcel["scratcher_risk_chosen"] = scratcher_risk_chosen
	GameState.current_parcel["hp_rle"] = encode_hp_rle() if has_progress() else ""
	GameState.data["current_parcel"] = GameState.current_parcel.duplicate(true)

func confirm_scratcher_risk() -> void:
	scratcher_risk_chosen = true
	awaiting_scratcher_choice = false
	sync_progress_to_state()

func restore_or_spawn(fallback_tier: int) -> void:
	var pre: Dictionary = GameState.current_parcel
	if pre.is_empty() or DataRegistry.get_object_def(String(pre.get("obj_id", ""))).is_empty():
		spawn_parcel(fallback_tier)
		return
	_setup_parcel_visuals(pre, true)

func spawn_parcel(new_tier: int) -> void:
	var clamped_t: int = clampi(new_tier, 0, DataRegistry.PARCELS.size() - 1)
	var pre: Dictionary = GameState.ensure_current_parcel(clamped_t, false)
	_setup_parcel_visuals(pre, false)

func _setup_parcel_visuals(pre: Dictionary, restore_progress: bool) -> void:
	tier = clampi(int(pre.get("tier", 0)), 0, DataRegistry.PARCELS.size() - 1)
	_is_scratching = false
	_last_grid = Vector2(-1, -1)
	_key_peel_angle = 0.0
	_key_peel_cd = 0.0
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	preview_obj = DataRegistry.get_object_def(String(pre.get("obj_id", "")))
	preview_tex = PixelArt.get_object_art(preview_obj)
	is_golden = bool(pre.get("is_golden", false))
	match3_row = (pre.get("match3_row", []) as Array).duplicate()
	is_match3_win = bool(pre.get("is_match3_win", false))
	scratcher_choice_emitted = false
	scratcher_risk_chosen = false
	awaiting_scratcher_choice = false
	latch_left_open = false
	latch_right_open = false

	hp.resize(total_cells)
	max_hp.resize(total_cells)
	_hit_cooldown.fill(0.0)
	_active_cd_indices.clear()
	_last_mat_key = ""
	cleared_cells = 0
	is_open = false
	open_anim = 0.0
	seal_broken = false
	seal_radius = int(pdef.get("seal_radius", 7))
	seal_max_hp = maxi(1, int(pdef["hp"]) * 2 if tier == 2 else int(pdef["hp"]))
	seal_hp = seal_max_hp
	match tier:
		0: seal_center = Vector2i(40, 26)
		2: seal_center = Vector2i(40, 26)
		3: seal_center = Vector2i(62, 27)
		4: seal_center = Vector2i(26, 12)
		5: seal_center = Vector2i(40, 25)
		_: seal_center = Vector2i(40, 26)
	var base_h: int = int(pdef["hp"])
	_wrap_base_img = _get_wrap_image(tier)
	_solid_cells = 0
	for y in range(GRID_H):
		for x in range(GRID_W):
			var idx: int = y * GRID_W + x
			var a: float = _wrap_base_img.get_pixel(mini(TEX_W - 1, x * CELL_PX + CELL_PX / 2), mini(TEX_H - 1, y * CELL_PX + CELL_PX / 2)).a
			if a < 0.1:
				hp[idx] = 0
				max_hp[idx] = 0
			else:
				hp[idx] = base_h
				max_hp[idx] = base_h
				_solid_cells += 1
	if _solid_cells < 100:
		hp.fill(base_h)
		max_hp.fill(base_h)
		_solid_cells = total_cells
	_wrap_img = _wrap_base_img.duplicate() as Image
	if restore_progress:
		seal_broken = bool(pre.get("seal_broken", false))
		seal_hp = 0 if seal_broken else clampi(int(pre.get("seal_hp", seal_max_hp)), 0, seal_max_hp)
		latch_left_open = bool(pre.get("latch_left_open", false))
		latch_right_open = bool(pre.get("latch_right_open", false))
		scratcher_choice_emitted = bool(pre.get("scratcher_choice_emitted", false))
		scratcher_risk_chosen = bool(pre.get("scratcher_risk_chosen", false))
		awaiting_scratcher_choice = (tier == 1 and scratcher_choice_emitted and not scratcher_risk_chosen)
		var rle_s: String = String(pre.get("hp_rle", ""))
		if rle_s != "":
			_decode_hp_rle(rle_s, base_h)
	if _wrap_tex == null:
		_wrap_tex = ImageTexture.create_from_image(_wrap_img)
	else:
		_wrap_tex.update(_wrap_img)
	_inner_tex = _get_inner_tex(tier)
	_shadow_tex = _get_shadow_tex(tier)
	sync_progress_to_state()
	var mk: String = get_material_action_key()
	_last_mat_key = mk
	material_action_changed.emit(mk)
	progress_changed.emit(get_effective_progress())
	if awaiting_scratcher_choice:
		scratcher_choice_ready.emit()
	queue_redraw()

func get_material_action_key() -> String:
	if is_open:
		return ""
	var pct: float = get_effective_progress()
	match tier:
		0:
			return "mat_act_p1" if seal_broken else ""
		1:
			return "mat_act_p2" if (pct >= 0.45 and pct < 0.96) else ""
		2:
			return "mat_act_p3" if seal_broken else ""
		3:
			return "mat_act_p4" if pct >= 0.35 else ""
		4:
			return "mat_act_p5" if pct >= 0.40 else ""
		5:
			return "mat_act_p6" if (latch_left_open and latch_right_open) else ""
	return ""

func trigger_material_action() -> bool:
	var key: String = get_material_action_key()
	if key == "" or is_open:
		return false
	match tier:
		0: # P1 Quick Tear
			force_open()
		1: # P2 Safe Cashout x1.35
			cashout_scratcher_safe()
		2: # P3 Wax Mold (+35% bonus Ash)
			var bonus_ash: float = round(float(DataRegistry.get_parcel(2)["base_ash"]) * 0.35 * float(GameState.stats.get("ash_mult", 1.0)))
			GameState.add_ash(bonus_ash)
			AudioSynth.play("stamp", 1.1, -4.0)
			force_open()
		3: # P4 Quiet Pop-Tab (calms active CCTV camera if open)
			if not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "curator_eye" and bool(GameState.active_audit.get("curator_open", false)):
				GameState.active_audit["curator_open"] = false
				GameState.active_audit["ok_actions"] = int(GameState.active_audit.get("ok_actions", 0)) + 1
				GameState.add_ash(35.0 * float(GameState.stats.get("ash_mult", 1.0)))
			AudioSynth.play("latch", 1.2, -5.0)
			force_open()
		4: # P5 Stamp & Reconcile 33,087 (+20% bonus Cash)
			var bonus_c: float = round(float(DataRegistry.get_parcel(4)["base_cash"]) * 0.20 * float(GameState.stats.get("cash_mult", 1.0)))
			GameState.add_tugriki(bonus_c)
			AudioSynth.play("stamp", 1.0, -4.0)
			force_open()
		5: # P6 Dispatch Part to KRSK (+6 Mist directly)
			if GameState.is_krsk_unlocked():
				GameState.add_mist(6.0 * float(GameState.stats.get("mist_mult", 1.0)))
			AudioSynth.play("vent", 1.05, -4.0)
			force_open()
	return true

func cashout_scratcher_safe() -> void:
	if tier != 1 or is_open:
		return
	is_open = true
	cleared_cells = total_cells
	hp.fill(0)
	_wrap_img.fill(Color(0, 0, 0, 0))
	_wrap_tex.update(_wrap_img)
	progress_changed.emit(1.0)
	mask_opened.emit(tier, seal_broken, false, is_golden, 1.35)
	queue_redraw()

func _process(delta: float) -> void:
	if GameState.is_paused():
		return
	# T5: tick only active hit-cooldown cells instead of scanning all 4,160 every frame
	if not _active_cd_indices.is_empty():
		var keep_cd: Array[int] = []
		for ci in _active_cd_indices:
			var nv: float = _hit_cooldown[ci] - delta
			if nv > 0.0:
				_hit_cooldown[ci] = nv
				keep_cd.append(ci)
			else:
				_hit_cooldown[ci] = 0.0
		_active_cd_indices = keep_cd
	if _key_peel_cd > 0.0:
		_key_peel_cd = maxf(0.0, _key_peel_cd - delta)
	if is_open:
		if open_anim < 1.0:
			open_anim = minf(1.0, open_anim + delta * 3.2)
			queue_redraw()
	elif _dirty:
		_wrap_tex.update(_wrap_img)
		_dirty = false
		queue_redraw()

func keyboard_scratch_step(_dt: float) -> void:
	if is_open or awaiting_scratcher_choice or not GameState.in_game or GameState.is_paused():
		return
	if _key_peel_cd > 0.0:
		return
	_key_peel_cd = 0.055
	var r_cells: float = GameState.get_scratch_radius() / CELL_PX * 1.45
	if not seal_broken:
		scratch_circle(float(seal_center.x), float(seal_center.y), r_cells, GameState.get_scratch_power(), false)
		return
	var target: Vector2 = find_uncleared_cell()
	_key_peel_angle += 0.9
	var cx: float = clampf(target.x + cos(_key_peel_angle) * 2.5, 2.0, float(GRID_W - 3))
	var cy: float = clampf(target.y + sin(_key_peel_angle) * 2.5, 2.0, float(GRID_H - 3))
	scratch_circle(cx, cy, r_cells, GameState.get_scratch_power(), false)

func _gui_input(event: InputEvent) -> void:
	if is_open or not GameState.in_game or GameState.is_paused():
		_is_scratching = false
		_last_grid = Vector2(-1, -1)
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_scratching = true
				var gp: Vector2 = _to_grid(mb.position)
				_last_grid = gp
				_hover_pos = mb.position
				scratch_circle(gp.x, gp.y, GameState.get_scratch_radius() / CELL_PX * 1.45, GameState.get_scratch_power())
				queue_redraw()
			else:
				_is_scratching = false
				_last_grid = Vector2(-1, -1)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		_hover_pos = mm.position
		var lmb_held: bool = (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0
		if lmb_held:
			_is_scratching = true
			var gp: Vector2 = _to_grid(mm.position)
			if _last_grid.x < 0.0:
				_last_grid = gp
			_scratch_line(_last_grid, gp, GameState.get_scratch_radius() / CELL_PX * 1.45, GameState.get_scratch_power())
			_last_grid = gp
		else:
			_is_scratching = false
			_last_grid = Vector2(-1, -1)
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_hover_pos = Vector2(-100, -100)
		_last_grid = Vector2(-1, -1)
		_is_scratching = false
		queue_redraw()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_is_scratching = false
		_last_grid = Vector2(-1, -1)

func _to_grid(local_pos: Vector2) -> Vector2:
	return Vector2(local_pos.x / CELL_PX, local_pos.y / CELL_PX)

func _scratch_line(a: Vector2, b: Vector2, r_cells: float, power: int) -> void:
	var dist: float = a.distance_to(b)
	var steps: int = maxi(1, int(ceil(dist * 1.25)))
	for i in range(steps + 1):
		var p: Vector2 = a.lerp(b, float(i) / float(steps))
		scratch_circle(p.x, p.y, r_cells, power)

func _carve_cell(gx: int, gy: int, cleared: bool) -> void:
	var px0: int = gx * CELL_PX
	var py0: int = gy * CELL_PX
	for dy in range(CELL_PX):
		for dx in range(CELL_PX):
			var px: int = px0 + dx
			var py: int = py0 + dy
			if px < 0 or py < 0 or px >= TEX_W or py >= TEX_H:
				continue
			if cleared:
				# Clean transparent reveal so adjacent cleared cells never leave grid artifacts
				_wrap_img.set_pixel(px, py, Color(0, 0, 0, 0))
			else:
				# Damaged fiber streak
				var c: Color = _wrap_base_img.get_pixel(px, py)
				if (dx + dy) % 2 == 0:
					_wrap_img.set_pixel(px, py, c.darkened(0.28))
				else:
					_wrap_img.set_pixel(px, py, c.lightened(0.14))

func scratch_circle(gx: float, gy: float, r_cells: float, power: int, from_helper: bool = false) -> int:
	if is_open or awaiting_scratcher_choice:
		return 0
	var min_x: int = maxi(0, int(floor(gx - r_cells)))
	var max_x: int = mini(GRID_W - 1, int(ceil(gx + r_cells)))
	var min_y: int = maxi(0, int(floor(gy - r_cells)))
	var max_y: int = mini(GRID_H - 1, int(ceil(gy + r_cells)))
	var dmg: int = 0
	var hit_seal: bool = false
	var r2: float = r_cells * r_cells
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = float(x) - gx
			var dy: float = float(y) - gy
			if dx * dx + dy * dy > r2:
				continue
			var idx: int = y * GRID_W + x
			if hp[idx] == 0:
				continue
			if _hit_cooldown[idx] > 0.0 and not from_helper:
				continue
			if _hit_cooldown[idx] <= 0.0:
				_active_cd_indices.append(idx)
			_hit_cooldown[idx] = 0.075
			var new_hp: int = maxi(0, int(hp[idx]) - power)
			hp[idx] = new_hp
			dmg += 1
			if not seal_broken and Vector2(x - seal_center.x, y - seal_center.y).length() <= seal_radius:
				hit_seal = true
			if new_hp == 0:
				cleared_cells += 1
				_carve_cell(x, y, true)
			else:
				_carve_cell(x, y, false)
	if dmg > 0:
		_dirty = true
		var pdef: Dictionary = DataRegistry.get_parcel(tier)
		var gpos: Vector2 = global_position + Vector2(gx * CELL_PX, gy * CELL_PX)
		debris_emitted.emit(gpos, Color(String(pdef["col_lt"])), clampi(dmg / 4 + 1, 1, 5))
		if not from_helper:
			# G2: Normalize combo bump so fast mouse polling doesn't explode combo
			GameState.bump_combo(0.015 * minf(float(dmg) / 6.0, 1.5))
			AudioSynth.play_scratch(int(pdef["material"]), GameState.combo)
		if hit_seal and not seal_broken:
			# G1: Seal damage scales with actual scratch power!
			seal_hp -= maxi(1, power)
			if seal_hp <= 0:
				_break_seal()
		# P6 exact physical brass latch hitboxes (left x=17, right x=62 in 80x52 grid!)
		if tier == 5:
			if not latch_left_open and gx >= 11 and gx <= 24 and gy >= 18 and gy <= 32:
				latch_left_open = true
				_trigger_latch("left")
			if not latch_right_open and gx >= 55 and gx <= 69 and gy >= 17 and gy <= 31:
				latch_right_open = true
				_trigger_latch("right")
		# P2 scratcher: once ~45% peeled, PAUSE scratching and offer Safe Cashout vs Risk 3rd Window
		var eff_pct: float = get_effective_progress()
		if tier == 1 and not scratcher_choice_emitted and eff_pct >= 0.45 and eff_pct < 0.96:
			scratcher_choice_emitted = true
			awaiting_scratcher_choice = true
			sync_progress_to_state()
			scratcher_choice_ready.emit()
		var mk: String = get_material_action_key()
		if mk != _last_mat_key:
			_last_mat_key = mk
			material_action_changed.emit(mk)
		sync_progress_to_state()
		progress_changed.emit(eff_pct)
		if eff_pct >= 1.0 and not awaiting_scratcher_choice:
			force_open()
	return dmg

func _trigger_latch(side: String) -> void:
	if GameState.is_krsk_unlocked():
		GameState.data["krsk_pressure"] = maxf(0.0, float(GameState.data["krsk_pressure"]) - 12.0)
	AudioSynth.play("stamp", 1.25, -4.0)
	latch_released.emit(side)

func break_seal_by_helper() -> void:
	if not is_open and not seal_broken:
		_break_seal()

func _break_seal() -> void:
	seal_broken = true
	AudioSynth.play("seal", 1.0, -2.0)
	var blast_r: float = (seal_radius + 6.0) * (1.0 + float(GameState.stats.get("seal_bonus", 0.0)))
	var r2: float = blast_r * blast_r
	var min_x: int = maxi(0, int(floor(seal_center.x - blast_r)))
	var max_x: int = mini(GRID_W - 1, int(ceil(seal_center.x + blast_r)))
	var min_y: int = maxi(0, int(floor(seal_center.y - blast_r)))
	var max_y: int = mini(GRID_H - 1, int(ceil(seal_center.y + blast_r)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = float(x - seal_center.x)
			var dy: float = float(y - seal_center.y)
			if dx * dx + dy * dy <= r2:
				var idx: int = y * GRID_W + x
				if hp[idx] > 0:
					hp[idx] = 0
					cleared_cells += 1
					_carve_cell(x, y, true)
	_dirty = true
	var gpos: Vector2 = global_position + Vector2(seal_center.x * CELL_PX, seal_center.y * CELL_PX)
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	debris_emitted.emit(gpos, Color(String(pdef["seal_col"])), 16)
	seal_popped.emit(gpos)
	GameState.bump_combo(0.28)
	GameState.screen_fx.emit(4.5, Color(String(pdef["seal_col"])))
	var eff_pct: float = get_effective_progress()
	progress_changed.emit(eff_pct)
	if eff_pct >= 1.0:
		force_open()

func find_uncleared_cell() -> Vector2:
	for _attempt in range(18):
		var x: int = _rng.randi_range(2, GRID_W - 3)
		var y: int = _rng.randi_range(2, GRID_H - 3)
		if hp[y * GRID_W + x] > 0:
			return Vector2(x, y)
	for y in range(GRID_H):
		for x in range(GRID_W):
			if hp[y * GRID_W + x] > 0:
				return Vector2(x, y)
	return Vector2(GRID_W * 0.5, GRID_H * 0.5)

func find_uncleared_cell_outside_seal() -> Vector2:
	var excl_r: float = float(seal_radius) + 7.0
	for _attempt in range(28):
		var x: int = _rng.randi_range(3, GRID_W - 4)
		var y: int = _rng.randi_range(3, GRID_H - 4)
		if hp[y * GRID_W + x] > 0:
			if seal_broken or Vector2(x - seal_center.x, y - seal_center.y).length() > excl_r:
				return Vector2(x, y)
	return find_uncleared_cell()

func force_open() -> void:
	if is_open:
		return
	is_open = true
	cleared_cells = total_cells
	hp.fill(0)
	_wrap_img.fill(Color(0, 0, 0, 0))
	_wrap_tex.update(_wrap_img)
	progress_changed.emit(1.0)
	mask_opened.emit(tier, seal_broken, is_match3_win, is_golden, 0.0)
	queue_redraw()

func _draw() -> void:
	var w: float = float(TEX_W)
	var h: float = float(TEX_H)

	# 1. Soft silhouette contact shadow lying naturally on cutting mat (NO flat box!)
	if _shadow_tex != null:
		draw_texture_rect(_shadow_tex, Rect2(6, 10, w, h), false)

	# 2. Silhouette-masked dark recessed interior liner + REAL pre-rolled object art (A3)
	var r_str: String = String(preview_obj.get("rarity", "safe"))
	var r_col: Color = Palette.RARITY_COLOR.get(r_str, Palette.TOXIC)
	if _inner_tex != null:
		draw_texture_rect(_inner_tex, Rect2(0, 0, w, h), false)

	if not match3_row.is_empty():
		for i in range(3):
			var bx: float = 82.0 + i * 114.0
			var by: float = 102.0
			var s_idx: int = int(match3_row[i])
			draw_rect(Rect2(bx, by, 88, 108), Color(0.05, 0.07, 0.11, 0.90))
			draw_rect(Rect2(bx, by, 88, 108), Color(1.0, 0.82, 0.30, 0.55), false, 1.5)
			var st: Texture2D = _get_sym_tex(s_idx)
			if st != null:
				draw_texture_rect(st, Rect2(bx + 8, by + 18, 72, 72), false)
	else:
		# Clean frameless discovery reveal: soft rarity halo + centered item art ONLY (zero sliced text/frames under wrap!)
		draw_circle(Vector2(w * 0.5, h * 0.5), 76.0, Color(r_col.r, r_col.g, r_col.b, 0.14))
		draw_circle(Vector2(w * 0.5, h * 0.5), 52.0, Color(r_col.r, r_col.g, r_col.b, 0.12))
		if preview_tex != null:
			var box_sz: float = 188.0
			var bx: float = (w - box_sz) * 0.5
			var by: float = (h - box_sz) * 0.5
			draw_texture_rect(preview_tex, Rect2(bx, by, box_sz, box_sz), false)

	# 3. High-craft illustrated RGBA wrap layer with clean alpha holes (A1/A3)
	if _wrap_tex != null:
		draw_texture_rect(_wrap_tex, Rect2(0, 0, w, h), false)

	# 4. Subtle thin hover/focus ring ONLY over unbroken physical seal/pull-tab/latches (zero flat buttons!)
	var sp: Vector2 = Vector2(seal_center.x * CELL_PX, seal_center.y * CELL_PX)
	if not seal_broken and not is_open and tier != 1:
		var sr: float = float(seal_radius) * CELL_PX * 0.62
		var near_seal: bool = _hover_pos.distance_to(sp) <= sr + 28.0
		if near_seal or (int(GameState.data.get("opened_count", 0)) == 0 and not GameState.is_reduced_motion()):
			var pulse: float = 0.25 + (0.20 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)) if not GameState.is_reduced_motion() else 0.15)
			draw_arc(sp, sr + 4.0, 0.0, TAU, 24, Color(1.0, 0.84, 0.42, pulse), 1.8)
		if seal_hp < seal_max_hp:
			draw_line(sp + Vector2(-sr * 0.45, -sr * 0.35), sp + Vector2(sr * 0.35, sr * 0.45), Color(0.08, 0.04, 0.03, 0.85), 2.0)

	if tier == 5 and not is_open:
		if latch_left_open:
			draw_arc(Vector2(104, 148), 24.0, 0.0, TAU, 18, Color(0.64, 1.0, 0.33, 0.55), 2.0)
		elif _hover_pos.distance_to(Vector2(104, 148)) < 38.0:
			draw_arc(Vector2(104, 148), 26.0, 0.0, TAU, 18, Color(1.0, 0.82, 0.35, 0.38), 1.6)
		if latch_right_open:
			draw_arc(Vector2(372, 143), 24.0, 0.0, TAU, 18, Color(0.64, 1.0, 0.33, 0.55), 2.0)
		elif _hover_pos.distance_to(Vector2(372, 143)) < 38.0:
			draw_arc(Vector2(372, 143), 26.0, 0.0, TAU, 18, Color(1.0, 0.82, 0.35, 0.38), 1.6)

	# Subtle golden glint sparkles (NO thick rectangular golden frame!)
	if is_golden and not is_open:
		for gpt in [Vector2(88, 72), Vector2(w - 88, 72), Vector2(96, h - 72), Vector2(w - 96, h - 72)]:
			draw_circle(gpt, 3.0, Color(1.0, 0.86, 0.38, 0.85))
			draw_arc(gpt, 6.0, 0.0, TAU, 8, Color(1.0, 0.86, 0.38, 0.45), 1.2)

	if is_open and open_anim < 0.35 and not GameState.is_reduced_motion():
		var a: float = (0.35 - open_anim) / 0.35
		draw_rect(Rect2(40, 40, w - 80, h - 80), Color(1, 1, 1, a * 0.32))

	if not is_open and _hover_pos.x >= 0.0 and _hover_pos.y >= 0.0:
		var r_px: float = GameState.get_scratch_radius() * 1.45
		var pow_lv: int = int(GameState.stats.get("power", 1.0))
		var cur_col: Color = Palette.GOLD if pow_lv < 2 else (Palette.BURN if pow_lv < 3 else Palette.TOXIC)
		draw_arc(_hover_pos, r_px, 0.0, TAU, 16, Palette.INK, 4.0)
		draw_arc(_hover_pos, r_px, 0.0, TAU, 16, cur_col, 2.0)
		draw_rect(Rect2(_hover_pos - Vector2(2, 2), Vector2(4, 4)), cur_col)

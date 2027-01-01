class_name MaskCanvas
extends Control

signal mask_opened(tier: int, seal_broken: bool, match3: bool, is_golden: bool)
signal debris_emitted(global_pos: Vector2, col: Color, count: int)
signal seal_popped(global_pos: Vector2)
signal progress_changed(pct: float)

const GRID_W := 80
const GRID_H := 52
const CELL_PX := 6 # 80*6 = 480, 52*6 = 312

const HERO_ITEM_ART := {
	"coal": "res://assets/art/items/coal.png",
	"receipt": "res://assets/art/items/receipt.png",
	"pod": "res://assets/art/items/pod.png",
	"crate001": "res://assets/art/items/crate001.png",
}

var tier: int = 0
var hp: PackedByteArray = PackedByteArray()
var max_hp: PackedByteArray = PackedByteArray()
var base_cols: PackedColorArray = PackedColorArray()
var total_cells: int = GRID_W * GRID_H
var cleared_cells: int = 0
var seal_center: Vector2i = Vector2i(GRID_W / 2, GRID_H / 2)
var seal_radius: int = 7
var seal_hp: int = 2
var seal_broken: bool = false
var is_golden: bool = false
var match3_row: Array = []
var is_match3_win: bool = false
var is_open: bool = false
var open_anim: float = 0.0
var preview_obj: Dictionary = {}
var preview_tex: Texture2D = null
var _hover_pos: Vector2 = Vector2(-100, -100)
var _is_scratching: bool = false
var _last_grid: Vector2 = Vector2(-1, -1)
var _key_peel_angle: float = 0.0
var _key_peel_cd: float = 0.0
var _mask_img: Image
var _mask_tex: ImageTexture
var _dirty: bool = false
var _rng := RandomNumberGenerator.new()
var _hit_cooldown: PackedFloat32Array = PackedFloat32Array()
static var _hero_tex_cache: Dictionary = {}

func _ready() -> void:
	_rng.randomize()
	custom_minimum_size = Vector2(GRID_W * CELL_PX, GRID_H * CELL_PX)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mask_img = Image.create_empty(GRID_W, GRID_H, false, Image.FORMAT_RGBA8)
	_mask_tex = ImageTexture.create_from_image(_mask_img)
	_hit_cooldown.resize(total_cells)
	spawn_parcel(0)

static func _load_preview_texture(obj: Dictionary) -> Texture2D:
	if obj.is_empty():
		return null
	var icon_id: String = String(obj.get("icon", "coal"))
	var oid: String = String(obj.get("id", ""))
	var hero_key: String = "crate001" if oid == "dym_001" else icon_id
	if HERO_ITEM_ART.has(hero_key):
		if not _hero_tex_cache.has(hero_key):
			var p: String = String(HERO_ITEM_ART[hero_key])
			if ResourceLoader.exists(p):
				_hero_tex_cache[hero_key] = load(p) as Texture2D
		if _hero_tex_cache.has(hero_key) and _hero_tex_cache[hero_key] != null:
			return _hero_tex_cache[hero_key]
	return PixelArt.get_object_icon(icon_id, String(obj.get("rarity", "safe")))

func get_open_threshold() -> float:
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	var threshold: float = float(pdef["open_pct"]) - float(GameState.stats.get("open_cut", 0.0))
	return maxf(0.45, threshold)

func get_effective_progress() -> float:
	var raw_pct: float = float(cleared_cells) / float(total_cells)
	return clampf(raw_pct / get_open_threshold(), 0.0, 1.0)

func spawn_parcel(new_tier: int) -> void:
	tier = clampi(new_tier, 0, DataRegistry.PARCELS.size() - 1)
	_is_scratching = false
	_last_grid = Vector2(-1, -1)
	_key_peel_angle = 0.0
	_key_peel_cd = 0.0
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	# Pre-roll parcel identity so the REAL object sits under the scratch mask (A3 + S4)
	var pre: Dictionary = GameState.ensure_current_parcel(tier)
	preview_obj = DataRegistry.get_object_def(String(pre.get("obj_id", "")))
	preview_tex = _load_preview_texture(preview_obj)
	is_golden = bool(pre.get("is_golden", false))
	match3_row = (pre.get("match3_row", []) as Array).duplicate()
	is_match3_win = bool(pre.get("is_match3_win", false))

	hp.resize(total_cells)
	max_hp.resize(total_cells)
	base_cols.resize(total_cells)
	_hit_cooldown.fill(0.0)
	cleared_cells = 0
	is_open = false
	open_anim = 0.0
	seal_broken = false
	seal_radius = int(pdef.get("seal_radius", 7))
	seal_hp = maxi(1, int(pdef["hp"]))
	seal_center = Vector2i(
		clampi(int(pre.get("seal_x", 40)), 22, GRID_W - 22),
		clampi(int(pre.get("seal_y", 26)), 16, GRID_H - 16)
	)
	var c_dk := Color(String(pdef["col_dk"]))
	var c_mid := Color(String(pdef["col_mid"]))
	var c_lt := Color(String(pdef["col_lt"]))
	var c_seal: Color = Palette.GOLD if is_golden else Color(String(pdef["seal_col"]))
	var base_h: int = int(pdef["hp"])

	for y in range(GRID_H):
		for x in range(GRID_W):
			var idx: int = y * GRID_W + x
			var h: int = base_h
			var col: Color = c_mid
			if tier == 0:
				if y == int(abs(x - GRID_W * 0.5) * 0.45) + 4 or y == int(abs(x - GRID_W * 0.5) * 0.45) + 5:
					col = c_dk
				elif y >= 24 and y <= 27:
					col = Palette.NICOTINE
				elif (x + y) % 11 == 0:
					col = c_lt
			elif tier == 1:
				if ((x + y) / 4) % 3 == 0:
					col = c_lt
				elif ((x + y) / 4) % 3 == 2:
					col = c_dk
			elif tier == 2:
				if abs(x - GRID_W / 2) <= 1 or abs(y - GRID_H / 2) <= 1:
					col = Palette.NICOTINE_LT
					h = base_h + 1
				elif x % 8 == 0 or y % 8 == 0:
					col = c_dk
				elif (x + y) % 9 == 0:
					col = c_lt
			elif tier == 3:
				if y % 6 == 0 or y % 6 == 1:
					col = c_dk
				elif y % 6 == 2:
					col = c_lt
				if x < 4 or x >= GRID_W - 4:
					col = Palette.STEEL_LT
					h = base_h + 1
			elif tier == 4:
				if (y >= 8 and y <= 14) or (y >= 21 and y <= 27) or (y >= 34 and y <= 40):
					col = Palette.INK
					h = base_h + 1
				elif (x + y * 2) % 7 == 0:
					col = c_lt
			else:
				if x % 16 == 0 or y % 13 == 0:
					col = Palette.CYAN_DK
					h = base_h + 1
				elif (x < 6 or x >= GRID_W - 6) and (y < 6 or y >= GRID_H - 6):
					col = Palette.GOLD_DK
					h = base_h + 1
				elif (x + y) % 10 == 0:
					col = c_lt
			var dist: float = Vector2(x - seal_center.x, y - seal_center.y).length()
			if dist <= seal_radius:
				col = c_seal.darkened(0.28) if dist > seal_radius - 2.0 else c_seal
				if dist < 2.2:
					col = Palette.WHITE
			if x == 0 or y == 0 or x == GRID_W - 1 or y == GRID_H - 1:
				col = Palette.INK
			hp[idx] = h
			max_hp[idx] = h
			base_cols[idx] = col
	_rebuild_image()
	progress_changed.emit(0.0)
	queue_redraw()

func _process(delta: float) -> void:
	if GameState.is_paused():
		return
	for i in range(total_cells):
		if _hit_cooldown[i] > 0.0:
			_hit_cooldown[i] = maxf(0.0, _hit_cooldown[i] - delta)
	if _key_peel_cd > 0.0:
		_key_peel_cd = maxf(0.0, _key_peel_cd - delta)
	if is_open:
		open_anim = minf(1.0, open_anim + delta * 3.2)
		queue_redraw()
	elif _dirty:
		_rebuild_image()
		_dirty = false
		queue_redraw()

# Accessible keyboard / one-button peel (U2) — exact same power, threshold & reward as mouse drag
func keyboard_scratch_step(dt: float) -> void:
	if is_open or not GameState.in_game or GameState.is_paused():
		return
	_key_peel_cd -= dt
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
		var lmb_held: bool = _is_scratching or ((mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0)
		if lmb_held:
			_is_scratching = true
			var gp: Vector2 = _to_grid(mm.position)
			if _last_grid.x < 0.0:
				# Clean re-entry after leaving parcel: start new stroke without slashing across (U3)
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
		# Only break the stroke segment, not the hold state (U3)
		_last_grid = Vector2(-1, -1)
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_is_scratching = false
		queue_redraw()

func _to_grid(local_pos: Vector2) -> Vector2:
	return Vector2(local_pos.x / CELL_PX, local_pos.y / CELL_PX)

func _scratch_line(a: Vector2, b: Vector2, r_cells: float, power: int) -> void:
	var dist: float = a.distance_to(b)
	var steps: int = maxi(1, int(ceil(dist * 1.25)))
	for i in range(steps + 1):
		var p: Vector2 = a.lerp(b, float(i) / float(steps))
		scratch_circle(p.x, p.y, r_cells, power)

func scratch_circle(gx: float, gy: float, r_cells: float, power: int, from_helper: bool = false) -> int:
	if is_open:
		return 0
	var min_x: int = maxi(0, int(floor(gx - r_cells)))
	var max_x: int = mini(GRID_W - 1, int(ceil(gx + r_cells)))
	var min_y: int = maxi(0, int(floor(gy - r_cells)))
	var max_y: int = mini(GRID_H - 1, int(ceil(gy + r_cells)))
	var dmg: int = 0
	var hit_seal: bool = false
	var r2: float = r_cells * r_cells
	var sample_col: Color = Palette.PAPER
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
			_hit_cooldown[idx] = 0.075
			var new_hp: int = maxi(0, int(hp[idx]) - power)
			hp[idx] = new_hp
			sample_col = base_cols[idx]
			dmg += 1
			if not seal_broken and Vector2(x - seal_center.x, y - seal_center.y).length() <= seal_radius:
				hit_seal = true
			if new_hp == 0:
				cleared_cells += 1
	if dmg > 0:
		_dirty = true
		var pdef: Dictionary = DataRegistry.get_parcel(tier)
		var gpos: Vector2 = global_position + Vector2(gx * CELL_PX, gy * CELL_PX)
		debris_emitted.emit(gpos, sample_col, clampi(dmg / 3 + 1, 1, 6))
		if not from_helper:
			GameState.bump_combo(0.008 * minf(dmg, 8))
			AudioSynth.play_scratch(int(pdef["material"]), GameState.combo)
		if hit_seal and not seal_broken:
			seal_hp -= 1
			if seal_hp <= 0:
				_break_seal()
		var eff_pct: float = get_effective_progress()
		progress_changed.emit(eff_pct)
		if eff_pct >= 1.0:
			force_open()
	return dmg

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
	_dirty = true
	var gpos: Vector2 = global_position + Vector2(seal_center.x * CELL_PX, seal_center.y * CELL_PX)
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	debris_emitted.emit(gpos, Color(String(pdef["seal_col"])), 18)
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

# Keep helper beetles out of the central seal/gesture target zone (A5)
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
	_rebuild_image()
	progress_changed.emit(1.0)
	mask_opened.emit(tier, seal_broken, is_match3_win, is_golden)
	queue_redraw()

func _rebuild_image() -> void:
	for y in range(GRID_H):
		for x in range(GRID_W):
			var idx: int = y * GRID_W + x
			var h: int = int(hp[idx])
			if h == 0:
				_mask_img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var col: Color = base_cols[idx]
			var mh: int = maxi(1, int(max_hp[idx]))
			if h < mh:
				# Visible fiber/tear scratches rather than flat uniform darkening (U3)
				var streak: bool = ((x + y * 2) % 3 == 0) or ((x * 3 - y) % 5 == 0)
				col = col.lightened(0.18) if streak else col.darkened(0.32)
			var edge: bool = false
			if (x > 0 and hp[idx - 1] == 0) or (x < GRID_W - 1 and hp[idx + 1] == 0) \
				or (y > 0 and hp[idx - GRID_W] == 0) or (y < GRID_H - 1 and hp[idx + GRID_W] == 0):
				edge = true
			if edge:
				col = Palette.INK
			_mask_img.set_pixel(x, y, col)
	_mask_tex.update(_mask_img)

func _draw() -> void:
	var w: float = float(GRID_W * CELL_PX)
	var h: float = float(GRID_H * CELL_PX)
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	var thickness: float = 10.0 + float(tier) * 2.5

	# 2.5D grounded shadow & cardboard/metal thickness
	draw_rect(Rect2(14, 14 + thickness * 0.6, w, h), Color(0.01, 0.02, 0.03, 0.68))
	draw_rect(Rect2(0, h, w, thickness), Color(String(pdef["col_dk"])).darkened(0.35))
	draw_rect(Rect2(0, h + thickness - 2, w, 2), Palette.INK)
	draw_rect(Rect2(w - 2, h, 2, thickness), Palette.INK)
	draw_rect(Rect2(0, h, 2, thickness), Palette.INK)
	draw_rect(Rect2(w, 6, 8, h + thickness - 6), Color(String(pdef["col_dk"])).darkened(0.45))
	draw_rect(Rect2(w + 6, 6, 2, h + thickness - 6), Palette.INK)

	# --- Real object reveal layer underneath the scratch mask (A3) ---
	var r_str: String = String(preview_obj.get("rarity", "safe"))
	var r_col: Color = Palette.RARITY_COLOR.get(r_str, Palette.TOXIC)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	draw_rect(Rect2(8, 8, w - 16, h - 16), Color("#151C25"))
	draw_rect(Rect2(8, 8, w - 16, h - 16), r_col.darkened(0.25), false, 3.0)
	# Subtle packing foam grid
	for i in range(6):
		draw_rect(Rect2(20, 26.0 + i * 44.0, w - 40, 1), Color(0.35, 0.42, 0.50, 0.16))

	if not match3_row.is_empty():
		var syms: Array = ["₮", "♦", "7"]
		var scols: Array = [Palette.GOLD, Palette.TOXIC, Palette.CYAN]
		var font: Font = Palette.get_title_font()
		for i in range(3):
			var bx: float = 72.0 + i * 116.0
			var by: float = 98.0
			var s_idx: int = int(match3_row[i])
			draw_rect(Rect2(bx, by, 96, 108), Palette.INK)
			draw_rect(Rect2(bx + 3, by + 3, 90, 102), scols[s_idx].darkened(0.65))
			draw_rect(Rect2(bx + 3, by + 3, 90, 102), scols[s_idx], false, 3.0)
			draw_string(font, Vector2(bx + 24, by + 72), String(syms[s_idx]), HORIZONTAL_ALIGNMENT_LEFT, -1, 38, scols[s_idx])
	else:
		# Large centered real item artwork emerging right as the player tears the wrap!
		var font_t: Font = Palette.get_title_font()
		var ui_f: Font = Palette.get_ui_font()
		var code_txt: String = String(preview_obj.get("code", "ЛОТ-???"))
		draw_string(font_t, Vector2(24, 38), "156 // " + code_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, r_col)
		if preview_tex != null:
			var box_sz: float = 196.0
			var bx: float = (w - box_sz) * 0.5
			var by: float = (h - box_sz) * 0.5 - 4.0
			draw_rect(Rect2(bx - 6, by - 6, box_sz + 12, box_sz + 12), Color(0, 0, 0, 0.55))
			draw_texture_rect(preview_tex, Rect2(bx, by, box_sz, box_sz), false)
			draw_rect(Rect2(bx - 2, by - 2, box_sz + 4, box_sz + 4), r_col, false, 2.0)
		var name_txt: String = Loc.pick(String(preview_obj.get("name_ru", "")), String(preview_obj.get("name_en", "")))
		draw_string(ui_f, Vector2(24, h - 22), name_txt, HORIZONTAL_ALIGNMENT_CENTER, w - 48, 16, Palette.WHITE)

	# Tearable pixel mask over the real object
	draw_texture_rect(_mask_tex, Rect2(0, 0, w, h), false)

	# Crisp seal glyph & gesture cue ring on first parcel
	if not seal_broken and not is_open:
		var sp: Vector2 = Vector2(seal_center.x * CELL_PX, seal_center.y * CELL_PX)
		var f: Font = Palette.get_ui_font()
		if int(GameState.data.get("opened_count", 0)) == 0 and not GameState.is_reduced_motion():
			var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
			draw_arc(sp, seal_radius * CELL_PX + 10.0 + pulse * 8.0, 0.0, TAU, 24, Color(1.0, 0.85, 0.35, 0.72), 3.0)
		draw_string(f, sp + Vector2(-24, 5), Loc.pick("ДЫМ", "DYM"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.INK)

	draw_rect(Rect2(0, 0, w, h), Palette.GOLD if is_golden else Palette.INK, false, 4.0 if is_golden else 3.0)

	if is_open and open_anim < 0.35 and not GameState.is_reduced_motion():
		var a: float = (0.35 - open_anim) / 0.35
		draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, a * 0.75))

	if not is_open and _hover_pos.x >= 0.0 and _hover_pos.y >= 0.0:
		var r_px: float = GameState.get_scratch_radius() * 1.45
		var pow_lv: int = int(GameState.stats.get("power", 1.0))
		var cur_col: Color = Palette.GOLD if pow_lv < 2 else (Palette.BURN if pow_lv < 3 else Palette.TOXIC)
		draw_arc(_hover_pos, r_px, 0.0, TAU, 16, Palette.INK, 4.0)
		draw_arc(_hover_pos, r_px, 0.0, TAU, 16, cur_col, 2.0)
		draw_rect(Rect2(_hover_pos - Vector2(2, 2), Vector2(4, 4)), cur_col)

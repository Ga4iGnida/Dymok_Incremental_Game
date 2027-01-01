class_name MaskCanvas
extends Control

signal mask_opened(tier: int, seal_broken: bool, match3: bool, is_golden: bool)
signal debris_emitted(global_pos: Vector2, col: Color, count: int)
signal seal_popped(global_pos: Vector2)
signal progress_changed(pct: float)

const GRID_W := 80
const GRID_H := 52
const CELL_PX := 6 # 80*6 = 480, 52*6 = 312 (жирный, кайфовый скретч на 1280x720 / 2560x1440!)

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
var match3_row: Array = [] # [sym0, sym1, sym2]
var is_match3_win: bool = false
var is_open: bool = false
var open_anim: float = 0.0
var _hover_pos: Vector2 = Vector2(-100, -100)
var _is_scratching: bool = false
var _last_grid: Vector2 = Vector2(-1, -1)
var _mask_img: Image
var _mask_tex: ImageTexture
var _dirty: bool = false
var _rng := RandomNumberGenerator.new()
var _hit_cooldown: PackedFloat32Array = PackedFloat32Array()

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

func spawn_parcel(new_tier: int) -> void:
	tier = clampi(new_tier, 0, DataRegistry.PARCELS.size() - 1)
	_is_scratching = false
	_last_grid = Vector2(-1, -1)
	var pdef := DataRegistry.get_parcel(tier)
	hp.resize(total_cells)
	max_hp.resize(total_cells)
	base_cols.resize(total_cells)
	_hit_cooldown.fill(0.0)
	cleared_cells = 0
	is_open = false
	open_anim = 0.0
	seal_broken = false
	is_golden = tier >= 1 and _rng.randf() < 0.16
	seal_radius = int(pdef.get("seal_radius", 7))
	seal_hp = maxi(1, int(pdef["hp"]))
	seal_center = Vector2i(
		_rng.randi_range(20, GRID_W - 20),
		_rng.randi_range(16, GRID_H - 16)
	)
	var c_dk := Color(String(pdef["col_dk"]))
	var c_mid := Color(String(pdef["col_mid"]))
	var c_lt := Color(String(pdef["col_lt"]))
	var c_seal := Palette.GOLD if is_golden else Color(String(pdef["seal_col"]))
	var base_h := int(pdef["hp"])
	var is_scratcher := bool(pdef.get("is_scratcher", false))
	match3_row.clear()
	is_match3_win = false
	if is_scratcher:
		var win_chance := clampf(float(GameState.stats.get("match3_chance", 0.22)), 0.05, 0.90)
		is_match3_win = _rng.randf() < win_chance
		if is_match3_win:
			var s := _rng.randi_range(0, 2)
			match3_row = [s, s, s]
		else:
			match3_row = [_rng.randi_range(0, 2), _rng.randi_range(0, 2), _rng.randi_range(0, 2)]
			if match3_row[0] == match3_row[1] and match3_row[1] == match3_row[2]:
				match3_row[2] = (match3_row[2] + 1) % 3

	for y in range(GRID_H):
		for x in range(GRID_W):
			var idx := y * GRID_W + x
			var h := base_h
			var col := c_mid
			# Детали поверхности по материалу (чёткие пиксельные полосы, без шума-мыла)
			if tier == 0:
				# Конверт: клапан-треугольник и полоса скотча
				if y == int(abs(x - GRID_W * 0.5) * 0.45) + 4 or y == int(abs(x - GRID_W * 0.5) * 0.45) + 5:
					col = c_dk
				elif y >= 24 and y <= 27:
					col = Palette.NICOTINE
				elif (x + y) % 11 == 0:
					col = c_lt
			elif tier == 1:
				# Скретч-фольга: диагональные полосы блика
				if ((x + y) / 4) % 3 == 0:
					col = c_lt
				elif ((x + y) / 4) % 3 == 2:
					col = c_dk
			elif tier == 2:
				# Сургучный пакет: перевязь бечёвки
				if abs(x - GRID_W / 2) <= 1 or abs(y - GRID_H / 2) <= 1:
					col = Palette.NICOTINE_LT
					h = base_h + 1
				elif (x % 8 == 0 or y % 8 == 0):
					col = c_dk
				elif (x + y) % 9 == 0:
					col = c_lt
			elif tier == 3:
				# Жестянка с рёбрами
				if y % 6 == 0 or y % 6 == 1:
					col = c_dk
				elif y % 6 == 2:
					col = c_lt
				if x < 4 or x >= GRID_W - 4:
					col = Palette.STEEL_LT
					h = base_h + 1
			elif tier == 4:
				# Досье [УДАЛЕНО]: чёрные полосы цензуры
				if (y >= 8 and y <= 14) or (y >= 21 and y <= 27) or (y >= 34 and y <= 40):
					col = Palette.INK
					h = base_h + 1
				elif (x + y * 2) % 7 == 0:
					col = c_lt
			else:
				# Короб «Партия №001»: решётка и углы-болты
				if x % 16 == 0 or y % 13 == 0:
					col = Palette.CYAN_DK
					h = base_h + 1
				elif (x < 6 or x >= GRID_W - 6) and (y < 6 or y >= GRID_H - 6):
					col = Palette.GOLD_DK
					h = base_h + 1
				elif ((x + y) % 10 == 0):
					col = c_lt
			# Красная/акцентная пломба
			var dist := Vector2(x - seal_center.x, y - seal_center.y).length()
			if dist <= seal_radius:
				col = c_seal.darkened(0.28) if dist > seal_radius - 2.0 else c_seal
				if dist < 2.2:
					col = Palette.WHITE
			# Рамка посылки
			if x == 0 or y == 0 or x == GRID_W - 1 or y == GRID_H - 1:
				col = Palette.INK
			hp[idx] = h
			max_hp[idx] = h
			base_cols[idx] = col
	_rebuild_image()
	progress_changed.emit(0.0)
	queue_redraw()

func _process(delta: float) -> void:
	for i in range(total_cells):
		if _hit_cooldown[i] > 0.0:
			_hit_cooldown[i] = maxf(0.0, _hit_cooldown[i] - delta)
	if is_open:
		open_anim = minf(1.0, open_anim + delta * 3.2)
		queue_redraw()
	elif _dirty:
		_rebuild_image()
		_dirty = false
		queue_redraw()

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
				var gp := _to_grid(mb.position)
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
		if _is_scratching:
			var gp := _to_grid(mm.position)
			if _last_grid.x < 0.0:
				_last_grid = gp
			_scratch_line(_last_grid, gp, GameState.get_scratch_radius() / CELL_PX * 1.45, GameState.get_scratch_power())
			_last_grid = gp
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_hover_pos = Vector2(-100, -100)
		_is_scratching = false
		_last_grid = Vector2(-1, -1)
		queue_redraw()

func _to_grid(local_pos: Vector2) -> Vector2:
	return Vector2(local_pos.x / CELL_PX, local_pos.y / CELL_PX)

func _scratch_line(a: Vector2, b: Vector2, r_cells: float, power: int) -> void:
	var dist := a.distance_to(b)
	var steps := maxi(1, int(ceil(dist * 1.25)))
	for i in range(steps + 1):
		var p := a.lerp(b, float(i) / float(steps))
		scratch_circle(p.x, p.y, r_cells, power)

func scratch_circle(gx: float, gy: float, r_cells: float, power: int, from_helper: bool = false) -> int:
	if is_open:
		return 0
	var min_x := maxi(0, int(floor(gx - r_cells)))
	var max_x := mini(GRID_W - 1, int(ceil(gx + r_cells)))
	var min_y := maxi(0, int(floor(gy - r_cells)))
	var max_y := mini(GRID_H - 1, int(ceil(gy + r_cells)))
	var dmg := 0
	var hit_seal := false
	var r2 := r_cells * r_cells
	var sample_col := Palette.PAPER
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx := float(x) - gx
			var dy := float(y) - gy
			if dx * dx + dy * dy > r2:
				continue
			var idx := y * GRID_W + x
			if hp[idx] == 0:
				continue
			if _hit_cooldown[idx] > 0.0 and not from_helper:
				continue
			_hit_cooldown[idx] = 0.075
			var new_hp := maxi(0, int(hp[idx]) - power)
			hp[idx] = new_hp
			sample_col = base_cols[idx]
			dmg += 1
			if not seal_broken and Vector2(x - seal_center.x, y - seal_center.y).length() <= seal_radius:
				hit_seal = true
			if new_hp == 0:
				cleared_cells += 1
	if dmg > 0:
		_dirty = true
		var pdef := DataRegistry.get_parcel(tier)
		var gpos := global_position + Vector2(gx * CELL_PX, gy * CELL_PX)
		debris_emitted.emit(gpos, sample_col, clampi(dmg / 3 + 1, 1, 6))
		if not from_helper:
			GameState.bump_combo(0.008 * minf(dmg, 8))
			AudioSynth.play_scratch(int(pdef["material"]), GameState.combo)
		if hit_seal and not seal_broken:
			seal_hp -= 1
			if seal_hp <= 0:
				_break_seal()
		var pct := float(cleared_cells) / float(total_cells)
		progress_changed.emit(pct)
		var threshold := float(pdef["open_pct"]) - float(GameState.stats.get("open_cut", 0.0))
		if pct >= maxf(0.45, threshold):
			force_open()
	return dmg

func break_seal_by_helper() -> void:
	if not is_open and not seal_broken:
		_break_seal()

func _break_seal() -> void:
	seal_broken = true
	AudioSynth.play("seal", 1.0, -2.0)
	var blast_r := (seal_radius + 6.0) * (1.0 + float(GameState.stats.get("seal_bonus", 0.0)))
	var r2 := blast_r * blast_r
	var min_x := maxi(0, int(floor(seal_center.x - blast_r)))
	var max_x := mini(GRID_W - 1, int(ceil(seal_center.x + blast_r)))
	var min_y := maxi(0, int(floor(seal_center.y - blast_r)))
	var max_y := mini(GRID_H - 1, int(ceil(seal_center.y + blast_r)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx := float(x - seal_center.x)
			var dy := float(y - seal_center.y)
			if dx * dx + dy * dy <= r2:
				var idx := y * GRID_W + x
				if hp[idx] > 0:
					hp[idx] = 0
					cleared_cells += 1
	_dirty = true
	var gpos := global_position + Vector2(seal_center.x * CELL_PX, seal_center.y * CELL_PX)
	var pdef := DataRegistry.get_parcel(tier)
	debris_emitted.emit(gpos, Color(String(pdef["seal_col"])), 18)
	seal_popped.emit(gpos)
	GameState.bump_combo(0.28)
	GameState.screen_fx.emit(4.5, Color(String(pdef["seal_col"])))
	var pct := float(cleared_cells) / float(total_cells)
	progress_changed.emit(pct)
	var threshold := float(pdef["open_pct"]) - float(GameState.stats.get("open_cut", 0.0))
	if pct >= maxf(0.45, threshold):
		force_open()

func find_uncleared_cell() -> Vector2:
	for _attempt in range(18):
		var x := _rng.randi_range(2, GRID_W - 3)
		var y := _rng.randi_range(2, GRID_H - 3)
		if hp[y * GRID_W + x] > 0:
			return Vector2(x, y)
	for y in range(GRID_H):
		for x in range(GRID_W):
			if hp[y * GRID_W + x] > 0:
				return Vector2(x, y)
	return Vector2(GRID_W * 0.5, GRID_H * 0.5)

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
			var idx := y * GRID_W + x
			var h := int(hp[idx])
			if h == 0:
				_mask_img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var col := base_cols[idx]
			var mh := maxi(1, int(max_hp[idx]))
			if h < mh:
				# Потёртый / треснутый слой
				col = col.darkened(0.26)
			# Чёткая тёмная кромка на краю разрыва!
			var edge := false
			if (x > 0 and hp[idx - 1] == 0) or (x < GRID_W - 1 and hp[idx + 1] == 0) \
				or (y > 0 and hp[idx - GRID_W] == 0) or (y < GRID_H - 1 and hp[idx + GRID_W] == 0):
				edge = true
			if edge:
				col = Palette.INK
			_mask_img.set_pixel(x, y, col)
	_mask_tex.update(_mask_img)

func _draw() -> void:
	var w := float(GRID_W * CELL_PX)
	var h := float(GRID_H * CELL_PX)
	var pdef := DataRegistry.get_parcel(tier)
	var thickness := 10.0 + float(tier) * 2.5

	# 2.5D глубокая тень на коврике
	draw_rect(Rect2(14, 14 + thickness * 0.6, w, h), Color(0.01, 0.02, 0.03, 0.72))
	# 2.5D толщина боковой грани коробки/жестянки
	draw_rect(Rect2(0, h, w, thickness), Color(String(pdef["col_dk"])).darkened(0.35))
	draw_rect(Rect2(0, h + thickness - 2, w, 2), Palette.INK)
	draw_rect(Rect2(w - 2, h, 2, thickness), Palette.INK)
	draw_rect(Rect2(0, h, 2, thickness), Palette.INK)
	# Правая кромка-фаска (2.5D)
	draw_rect(Rect2(w, 6, 8, h + thickness - 6), Color(String(pdef["col_dk"])).darkened(0.45))
	draw_rect(Rect2(w + 6, 6, 2, h + thickness - 6), Palette.INK)

	# Внутренний слой-сюрприз (виден сквозь дырки в маске!)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	draw_rect(Rect2(6, 6, w - 12, h - 12), Palette.CONCRETE_DK)
	draw_rect(Rect2(6, 6, w - 12, h - 12), Palette.STEEL_LT, false, 2.0)
	# Декоративные линии архивного бланка
	for i in range(6):
		var ly := 28.0 + i * 44.0
		draw_rect(Rect2(24, ly, w - 48, 2), Color(0.28, 0.34, 0.42, 0.45))

	# Если скретч-билет — показываем символы 3-в-ряд!
	if not match3_row.is_empty():
		var syms := ["₮", "♦", "7"]
		var scols := [Palette.GOLD, Palette.TOXIC, Palette.CYAN]
		var font := Palette.get_title_font()
		for i in range(3):
			var bx := 72.0 + i * 116.0
			var by := 98.0
			var s_idx := int(match3_row[i])
			draw_rect(Rect2(bx, by, 96, 108), Palette.INK)
			draw_rect(Rect2(bx + 3, by + 3, 90, 102), scols[s_idx].darkened(0.65))
			draw_rect(Rect2(bx + 3, by + 3, 90, 102), scols[s_idx], false, 3.0)
			draw_string(font, Vector2(bx + 24, by + 72), syms[s_idx], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, scols[s_idx])
	else:
		# Штамп «СЕКРЕТНО / ДЫМ'ОК» внутри
		var font_t := Palette.get_title_font()
		var accent := Color(String(pdef["seal_col"]))
		draw_string(font_t, Vector2(36, 68), "ОТД.156 // " + String(pdef["id"]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, accent.darkened(0.2))
		draw_rect(Rect2(w * 0.5 - 56, h * 0.5 - 56, 112, 112), Palette.BG_ROOM)
		draw_rect(Rect2(w * 0.5 - 56, h * 0.5 - 56, 112, 112), accent, false, 3.0)
		draw_string(font_t, Vector2(w * 0.5 - 26, h * 0.5 + 16), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, accent)

	# Пиксельная маска сверху
	draw_texture_rect(_mask_tex, Rect2(0, 0, w, h), false)

	# Текстовая метка поверх нетронутой пломбы
	if not seal_broken and not is_open:
		var sp := Vector2(seal_center.x * CELL_PX, seal_center.y * CELL_PX)
		var f := Palette.get_ui_font()
		draw_string(f, sp + Vector2(-24, 5), "ДЫМ", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.INK)

	# Наружный контур посылки (золотая рамка на бонусной посылке!)
	draw_rect(Rect2(0, 0, w, h), Palette.GOLD if is_golden else Palette.INK, false, 4.0 if is_golden else 3.0)

	# Вспышка при полном вскрытии
	if is_open and open_anim < 0.35:
		var a := (0.35 - open_anim) / 0.35
		draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, a * 0.85))

	# Кастомный курсор инструмента (скребок -> резак -> термошпатель -> лазер)
	if not is_open and _hover_pos.x >= 0.0 and _hover_pos.y >= 0.0:
		var r_px := GameState.get_scratch_radius() * 1.45
		var pow_lv := int(GameState.stats.get("power", 1.0))
		var cur_col := Palette.GOLD if pow_lv < 2 else (Palette.BURN if pow_lv < 3 else Palette.TOXIC)
		draw_arc(_hover_pos, r_px, 0.0, TAU, 16, Palette.INK, 4.0)
		draw_arc(_hover_pos, r_px, 0.0, TAU, 16, cur_col, 2.0)
		draw_rect(Rect2(_hover_pos - Vector2(2, 2), Vector2(4, 4)), cur_col)

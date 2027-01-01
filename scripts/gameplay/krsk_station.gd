class_name KrskStation
extends Control

signal request_open_tree(node_id: String)

const KRSK_ROOM_PATH := "res://assets/art/krsk_room.png"

var _room_tex: Texture2D = null
var _lock_panel: PanelContainer
var _lock_lbl: Label
var _lock_why: Label
var _lock_bar: ProgressBar
var _lock_prog_lbl: Label
var _lock_tree_btn: Button
var _rate_lbl: Label
var _mult_lbl: Label
var _pres_bar: ProgressBar
var _btn_vent: Button
var _btn_condense: Button
var _btn_comp: Button
var _btn_valve: Button
var _btn_sync: Button
var _lore_lbl: Label
var _bubbles: Array = []
var _pipe_t: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(KRSK_ROOM_PATH):
		_room_tex = load(KRSK_ROOM_PATH) as Texture2D
	for _i in range(22):
		_bubbles.append({
			"x": _rng.randf_range(160.0, 440.0),
			"y": _rng.randf_range(170.0, 520.0),
			"spd": _rng.randf_range(24.0, 62.0),
			"sz": _rng.randf_range(6.0, 14.0),
		})
	_build_ui()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	_refresh()

func _build_ui() -> void:
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(0, 74)
	title.size = Vector2(1280, 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(title, Palette.CYAN, 20, true)
	add_child(title)

	_lock_panel = PanelContainer.new()
	_lock_panel.position = Vector2(260, 190)
	_lock_panel.size = Vector2(760, 320)
	_lock_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.CYAN, 22, 6))
	add_child(_lock_panel)

	var lv := VBoxContainer.new()
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_theme_constant_override("separation", 14)
	_lock_panel.add_child(lv)

	_lock_lbl = Label.new()
	_lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lock_lbl, Palette.CYAN, 17, true)
	lv.add_child(_lock_lbl)

	_lock_why = Label.new()
	_lock_why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lock_why, Palette.PAPER_LT, 15)
	lv.add_child(_lock_why)

	_lock_bar = ProgressBar.new()
	_lock_bar.custom_minimum_size = Vector2(560, 20)
	_lock_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_lock_bar.min_value = 0.0
	_lock_bar.max_value = 100.0
	_lock_bar.show_percentage = false
	var lbg := StyleBoxFlat.new()
	lbg.bg_color = Palette.BG_DEEP
	lbg.border_color = Palette.STEEL_LT
	lbg.set_border_width_all(2)
	var lfg := StyleBoxFlat.new()
	lfg.bg_color = Palette.CYAN
	_lock_bar.add_theme_stylebox_override("background", lbg)
	_lock_bar.add_theme_stylebox_override("fill", lfg)
	lv.add_child(_lock_bar)

	_lock_prog_lbl = Label.new()
	_lock_prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_lock_prog_lbl, Palette.CYAN, 14)
	lv.add_child(_lock_prog_lbl)

	_lock_tree_btn = Button.new()
	_lock_tree_btn.custom_minimum_size = Vector2(300, 44)
	_lock_tree_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_lock_tree_btn, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 13, true)
	_lock_tree_btn.pressed.connect(func(): request_open_tree.emit("unlock_krsk"))
	lv.add_child(_lock_tree_btn)

	_rate_lbl = Label.new()
	_rate_lbl.position = Vector2(560, 152)
	_rate_lbl.size = Vector2(620, 30)
	Palette.style_label(_rate_lbl, Palette.CYAN, 18, true)
	add_child(_rate_lbl)

	_mult_lbl = Label.new()
	_mult_lbl.position = Vector2(560, 190)
	_mult_lbl.size = Vector2(640, 28)
	Palette.style_label(_mult_lbl, Palette.TOXIC, 16)
	add_child(_mult_lbl)

	_pres_bar = ProgressBar.new()
	_pres_bar.position = Vector2(560, 240)
	_pres_bar.size = Vector2(580, 26)
	_pres_bar.min_value = 0.0
	_pres_bar.max_value = 100.0
	_pres_bar.show_percentage = true
	var pbg := StyleBoxFlat.new()
	pbg.bg_color = Palette.BG_DEEP
	pbg.border_color = Palette.STEEL_LT
	pbg.set_border_width_all(2)
	var pfg := StyleBoxFlat.new()
	pfg.bg_color = Palette.BURN
	_pres_bar.add_theme_stylebox_override("background", pbg)
	_pres_bar.add_theme_stylebox_override("fill", pfg)
	add_child(_pres_bar)

	_btn_vent = Button.new()
	_btn_vent.position = Vector2(560, 286)
	_btn_vent.size = Vector2(280, 48)
	Palette.style_button(_btn_vent, Palette.MAT, Palette.CYAN, Palette.WHITE, 14)
	_btn_vent.pressed.connect(func(): GameState.krsk_vent())
	add_child(_btn_vent)

	_btn_condense = Button.new()
	_btn_condense.position = Vector2(860, 286)
	_btn_condense.size = Vector2(280, 48)
	Palette.style_button(_btn_condense, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 14)
	_btn_condense.pressed.connect(func(): GameState.krsk_condense())
	add_child(_btn_condense)

	_btn_comp = Button.new()
	_btn_comp.position = Vector2(560, 360)
	_btn_comp.size = Vector2(580, 44)
	Palette.style_button(_btn_comp, Palette.CONCRETE, Palette.GOLD, Palette.PAPER_LT, 14)
	_btn_comp.pressed.connect(func(): GameState.krsk_buy("comp"))
	add_child(_btn_comp)

	_btn_valve = Button.new()
	_btn_valve.position = Vector2(560, 416)
	_btn_valve.size = Vector2(580, 44)
	Palette.style_button(_btn_valve, Palette.CONCRETE, Palette.TOXIC, Palette.PAPER_LT, 14)
	_btn_valve.pressed.connect(func(): GameState.krsk_buy("valve"))
	add_child(_btn_valve)

	_btn_sync = Button.new()
	_btn_sync.position = Vector2(560, 472)
	_btn_sync.size = Vector2(580, 44)
	Palette.style_button(_btn_sync, Palette.CONCRETE, Palette.CYAN, Palette.PAPER_LT, 14)
	_btn_sync.pressed.connect(func(): GameState.krsk_buy("sync"))
	add_child(_btn_sync)

	_lore_lbl = Label.new()
	_lore_lbl.position = Vector2(560, 540)
	_lore_lbl.size = Vector2(580, 96)
	_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lore_lbl, Palette.MUTED, 15)
	add_child(_lore_lbl)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if GameState.is_paused():
		queue_redraw()
		return
	_pipe_t += dt
	for b in _bubbles:
		b["y"] = float(b["y"]) - float(b["spd"]) * dt
		if float(b["y"]) < 168.0:
			b["y"] = 516.0
			b["x"] = _rng.randf_range(160.0, 440.0)
	if GameState.is_krsk_unlocked():
		var p: float = float(GameState.data["krsk_pressure"])
		_pres_bar.value = p
		_rate_lbl.text = Loc.tf("krsk_mist_rate", [GameState.get_krsk_mist_rate()])
		var redline: bool = p >= 75.0
		var est: float = round((2.5 + p * 0.16) * (1.0 + int(GameState.data["krsk_comp_lv"]) * 0.45) * float(GameState.stats["mist_mult"]) * (1.25 if redline else 1.0))
		if redline:
			_btn_condense.text = Loc.tf("krsk_surge_ready", [Palette.fmt_num(est)])
			Palette.style_button(_btn_condense, Palette.RUST, Palette.AMBER, Palette.WHITE, 13, false)
		else:
			_btn_condense.text = Loc.tf("krsk_condense", [Palette.fmt_num(est)])
			Palette.style_button(_btn_condense, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 13, false)
	queue_redraw()

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("krsk_title")
	var unlocked := GameState.is_krsk_unlocked()
	_lock_panel.visible = not unlocked
	_lock_lbl.text = Loc.t("krsk_locked_msg")
	_lock_why.text = Loc.t("krsk_why")
	_lock_tree_btn.text = Loc.t("btn_open_in_tree")
	var lt_cash: float = float(GameState.data.get("lifetime_tugriki", 0.0))
	_lock_bar.value = clampf(lt_cash / DataRegistry.KRSK_UNLOCK_COST * 100.0, 0.0, 100.0)
	_lock_prog_lbl.text = Loc.tf("lock_progress", [Palette.fmt_num(lt_cash), Palette.fmt_num(DataRegistry.KRSK_UNLOCK_COST)])
	for c in [_rate_lbl, _mult_lbl, _pres_bar, _btn_vent, _btn_condense, _btn_comp, _btn_valve, _btn_sync, _lore_lbl]:
		c.visible = unlocked
	if unlocked:
		var syn := GameState.get_krsk_synergy()
		_mult_lbl.text = Loc.tf("krsk_mult_info", [float(syn["cash"]), float(syn["ash"]), float(syn["slot"])])
		_btn_vent.text = Loc.t("krsk_vent")
		_lore_lbl.text = Loc.t("krsk_lore")
		var c1 := GameState.krsk_upgrade_cost("comp")
		var c2 := GameState.krsk_upgrade_cost("valve")
		var c3 := GameState.krsk_upgrade_cost("sync")
		_btn_comp.text = Loc.tf("krsk_upg_tank", [int(GameState.data["krsk_comp_lv"]), Palette.fmt_num(c1)])
		_btn_comp.disabled = float(GameState.data["tugriki"]) < c1
		_btn_valve.text = Loc.tf("krsk_upg_valve", [int(GameState.data["krsk_valve_lv"]), Palette.fmt_num(c2)])
		_btn_valve.disabled = float(GameState.data["ash"]) < c2
		_btn_sync.text = Loc.tf("krsk_upg_link", [int(GameState.data["krsk_sync_lv"]), Palette.fmt_num(c3)])
		_btn_sync.disabled = float(GameState.data["mist"]) < c3

func _draw() -> void:
	var w: float = maxf(1280.0, size.x)
	var h: float = maxf(720.0, size.y)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	if _room_tex != null:
		draw_texture_rect(_room_tex, Rect2(0, 44, w, h - 44.0), false)
		# Subtle dark scrim on right control panel side for crisp UI readability
		draw_rect(Rect2(532, 128, 636, 520), Color(0.03, 0.05, 0.08, 0.62))
	else:
		draw_rect(Rect2(0, 52, w, 480), Palette.CONCRETE_DK)
		for sx in range(0, int(w) + 160, 160):
			draw_rect(Rect2(sx, 52, 2, 480), Palette.BG_ROOM)
		draw_rect(Rect2(0, 290, w, 2), Palette.BG_ROOM)
		draw_rect(Rect2(0, 532, w, h - 532.0), Palette.BG_ROOM)
		draw_rect(Rect2(0, 532, w, 6), Palette.STEEL_DK)
	if not GameState.is_krsk_unlocked():
		return
	# 2.5D Дымовой Контейнер Красноярска + трубы на НСК!
	draw_rect(Rect2(0, 320, 140, 28), Palette.STEEL)
	draw_rect(Rect2(0, 320, 140, 28), Palette.INK, false, 3.0)
	draw_rect(Rect2(126, 314, 14, 40), Palette.STEEL_LT)
	draw_rect(Rect2(126, 314, 14, 40), Palette.INK, false, 2.0)
	draw_rect(Rect2(470, 380, 90, 24), Palette.STEEL_DK)
	draw_rect(Rect2(470, 380, 90, 24), Palette.INK, false, 3.0)
	# Импульсы тумана в трубе НСК—КРСК
	if int(GameState.data.get("krsk_sync_lv", 0)) > 0 or GameState.active_buffs.has("krsk_surge"):
		var pulse_col := Palette.AMBER if GameState.active_buffs.has("krsk_surge") else Palette.CYAN
		for pi in range(3):
			var px := 112.0 - fmod(_pipe_t * 68.0 + float(pi) * 40.0, 112.0)
			draw_rect(Rect2(px, 328, 12, 12), pulse_col)

	var tx := 140.0
	var ty := 144.0
	var tw := 330.0
	var th := 406.0
	# Предупреждающий подиум под баком (чёрно-жёлтые полосы)
	draw_rect(Rect2(tx - 12, ty + th, tw + 24, 24), Palette.INK)
	for hi in range(0, int(tw + 16), 28):
		draw_rect(Rect2(tx - 8 + hi, ty + th + 4, 14, 16), Palette.GOLD_DK)
	draw_rect(Rect2(tx + 16, ty + 16, tw, th), Color(0, 0, 0, 0.72))
	draw_rect(Rect2(tx, ty, tw, th), Palette.STEEL_DK)
	draw_rect(Rect2(tx + 16, ty + 20, tw - 32, th - 40), Palette.BG_DEEP)
	# Заклёпки корпуса бака
	for rpt in [Vector2(tx + 6, ty + 6), Vector2(tx + tw - 12, ty + 6), Vector2(tx + 6, ty + th - 12), Vector2(tx + tw - 12, ty + th - 12)]:
		draw_rect(Rect2(rpt, Vector2(6, 6)), Palette.STEEL_LT)
	# Иней на крышке бака (-36°C) и маховик вентиля сверху
	for fi in range(6):
		draw_rect(Rect2(tx + 18.0 + fi * 52.0, ty - 4.0, 22, 6), Palette.CYAN.lightened(0.55))
	draw_rect(Rect2(tx + tw * 0.5 - 8.0, ty - 22.0, 16, 20), Palette.STEEL)
	draw_rect(Rect2(tx + tw * 0.5 - 30.0, ty - 26.0, 60, 8), Palette.RED_DK)
	draw_rect(Rect2(tx + tw * 0.5 - 30.0, ty - 26.0, 60, 8), Palette.INK, false, 2.0)
	# Мерные риски 25% / 50% / 75% слева на стекле
	for ti in [0.25, 0.50, 0.75]:
		var tick_y: float = ty + th - 22.0 - (60.0 + float(ti) * (th - 104.0))
		draw_rect(Rect2(tx + 16, tick_y, 16, 2), Color(0.85, 0.92, 0.98, 0.55))
	# Уровень давления и тумана внутри стеклянного бака
	var p := clampf(float(GameState.data["krsk_pressure"]) / 100.0, 0.0, 1.0)
	var fill_h := 60.0 + p * (th - 104.0)
	var fog_col := Palette.RED if p > 0.85 else (Palette.MAGENTA if p > 0.6 else Palette.CYAN)
	draw_rect(Rect2(tx + 18, ty + th - 22 - fill_h, tw - 36, fill_h), fog_col.darkened(0.45))
	draw_rect(Rect2(tx + 18, ty + th - 22 - fill_h, tw - 36, 6), fog_col)
	# Пузырьки тумана
	for b in _bubbles:
		var bx := float(b["x"])
		var by := float(b["y"])
		if by > ty + th - 22 - fill_h:
			var sz := float(b["sz"])
			draw_rect(Rect2(bx, by, sz, sz), fog_col.lightened(0.25))
	# Решётка стекла, LED разгона и болты
	draw_rect(Rect2(tx, ty, tw, th), Palette.INK, false, 4.0)
	draw_rect(Rect2(tx + 16, ty + 20, tw - 32, th - 40), Palette.STEEL_LT, false, 3.0)
	var rl_on: bool = p >= 0.75 and (int(Time.get_ticks_msec() / 160) % 2 == 0)
	draw_rect(Rect2(tx + 28, ty + 32, 16, 16), Palette.AMBER if rl_on else Palette.STEEL_DK)
	draw_rect(Rect2(tx + 28, ty + 32, 16, 16), Palette.INK, false, 2.0)
	draw_string(Palette.get_title_font(), Vector2(tx + 82, ty + 52), "KRSK-01", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Palette.PAPER_LT)
	# Скобки зоны разгона 75–94% на шкале давления
	var rz_x0: float = _pres_bar.position.x + _pres_bar.size.x * 0.75
	var rz_x1: float = _pres_bar.position.x + _pres_bar.size.x * 0.94
	var rz_y: float = _pres_bar.position.y - 4.0
	draw_rect(Rect2(rz_x0, rz_y, rz_x1 - rz_x0, 3.0), Palette.AMBER)
	draw_rect(Rect2(rz_x0, rz_y, 2.0, _pres_bar.size.y + 8.0), Palette.AMBER)
	draw_rect(Rect2(rz_x1 - 2.0, rz_y, 2.0, _pres_bar.size.y + 8.0), Palette.AMBER)
	draw_string(Palette.get_ui_font(), Vector2(_pres_bar.position.x, _pres_bar.position.y - 10.0), Loc.t("krsk_redline_hint"), HORIZONTAL_ALIGNMENT_LEFT, 580, 13, Palette.AMBER if p >= 0.75 else Palette.MUTED)

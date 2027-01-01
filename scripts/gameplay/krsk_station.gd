class_name KrskStation
extends Control

var _lock_lbl: Label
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
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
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

	_lock_lbl = Label.new()
	_lock_lbl.position = Vector2(220, 250)
	_lock_lbl.size = Vector2(840, 170)
	_lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lock_lbl, Palette.CYAN, 20, true)
	add_child(_lock_lbl)

	_rate_lbl = Label.new()
	_rate_lbl.position = Vector2(560, 152)
	_rate_lbl.size = Vector2(620, 30)
	Palette.style_label(_rate_lbl, Palette.CYAN, 18, true)
	add_child(_rate_lbl)

	_mult_lbl = Label.new()
	_mult_lbl.position = Vector2(560, 190)
	_mult_lbl.size = Vector2(640, 28)
	Palette.style_label(_mult_lbl, Palette.TOXIC, 15)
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
	Palette.style_label(_lore_lbl, Palette.MUTED, 14)
	add_child(_lore_lbl)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	for b in _bubbles:
		b["y"] = float(b["y"]) - float(b["spd"]) * dt
		if float(b["y"]) < 168.0:
			b["y"] = 516.0
			b["x"] = _rng.randf_range(160.0, 440.0)
	if GameState.is_krsk_unlocked():
		_pres_bar.value = float(GameState.data["krsk_pressure"])
		_rate_lbl.text = Loc.tf("krsk_mist_rate", [GameState.get_krsk_mist_rate()])
		var est: float = round((2.5 + float(GameState.data["krsk_pressure"]) * 0.16) * (1.0 + int(GameState.data["krsk_comp_lv"]) * 0.45) * float(GameState.stats["mist_mult"]))
		_btn_condense.text = Loc.tf("krsk_condense", [Palette.fmt_num(est)])
	queue_redraw()

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("krsk_title")
	var unlocked := GameState.is_krsk_unlocked()
	_lock_lbl.visible = not unlocked
	_lock_lbl.text = Loc.t("krsk_locked_msg")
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
	draw_rect(Rect2(0, 0, size.x, size.y), Palette.BG_DEEP)
	draw_rect(Rect2(0, 52, size.x, 480), Palette.CONCRETE_DK)
	draw_rect(Rect2(0, 532, size.x, 188), Palette.BG_ROOM)
	if not GameState.is_krsk_unlocked():
		return
	# 2.5D Дымовой Контейнер Красноярска + трубы на НСК!
	draw_rect(Rect2(0, 320, 140, 28), Palette.STEEL)
	draw_rect(Rect2(0, 320, 140, 28), Palette.INK, false, 3.0)
	draw_rect(Rect2(470, 380, 90, 24), Palette.STEEL_DK)
	draw_rect(Rect2(470, 380, 90, 24), Palette.INK, false, 3.0)

	var tx := 140.0
	var ty := 144.0
	var tw := 330.0
	var th := 406.0
	draw_rect(Rect2(tx + 16, ty + 16, tw, th), Color(0, 0, 0, 0.72))
	draw_rect(Rect2(tx, ty, tw, th), Palette.STEEL_DK)
	draw_rect(Rect2(tx + 16, ty + 20, tw - 32, th - 40), Palette.BG_DEEP)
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
	# Решётка стекла и болты
	draw_rect(Rect2(tx, ty, tw, th), Palette.INK, false, 4.0)
	draw_rect(Rect2(tx + 16, ty + 20, tw - 32, th - 40), Palette.STEEL_LT, false, 3.0)
	draw_string(Palette.get_title_font(), Vector2(tx + 82, ty + 52), "KRSK-01", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Palette.PAPER_LT)

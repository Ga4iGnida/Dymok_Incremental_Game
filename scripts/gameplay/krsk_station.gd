class_name KrskStation
extends Control

signal request_open_tree(node_id: String)

const KRSK_ROOM_PATH := "res://assets/art/krsk_room.png"
const KRSK_TANK_PATH := "res://assets/art/krsk_tank.png"
const KRSK_GAUGE_PATH := "res://assets/art/krsk_gauge.png"

var _room_tex: Texture2D = null
var _tank_tex: Texture2D = null
var _gauge_tex: Texture2D = null
var _lock_panel: PanelContainer
var _lock_lbl: Label
var _lock_why: Label
var _lock_bar: ProgressBar
var _lock_prog_lbl: Label
var _lock_tree_btn: Button
var _rate_lbl: Label
var _mult_lbl: Label
var _pres_lbl: Label
var _btn_vent: Button
var _btn_condense: Button
var _btn_comp: Button
var _btn_valve: Button
var _btn_sync: Button
var _btn_protocol_answer: Button
var _lore_lbl: Label
var _bubbles: Array = []
var _pipe_t: float = 0.0
var _vent_anim: float = 0.0
var _condense_anim: float = 0.0
var _last_condense_style: String = ""
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(KRSK_ROOM_PATH):
		_room_tex = load(KRSK_ROOM_PATH) as Texture2D
	if ResourceLoader.exists(KRSK_TANK_PATH):
		_tank_tex = load(KRSK_TANK_PATH) as Texture2D
	if ResourceLoader.exists(KRSK_GAUGE_PATH):
		_gauge_tex = load(KRSK_GAUGE_PATH) as Texture2D
	for _i in range(20):
		_bubbles.append({
			"x": _rng.randf_range(176.0, 424.0),
			"y": _rng.randf_range(210.0, 500.0),
			"spd": _rng.randf_range(24.0, 58.0),
			"sz": _rng.randf_range(6.0, 13.0),
		})
	_build_ui()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_refresh()
	)
	visibility_changed.connect(_refresh)
	_refresh()

func _build_ui() -> void:
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(0, 68)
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
	_rate_lbl.position = Vector2(720, 148)
	_rate_lbl.size = Vector2(450, 32)
	Palette.style_label(_rate_lbl, Palette.CYAN, 18, true)
	add_child(_rate_lbl)

	_mult_lbl = Label.new()
	_mult_lbl.position = Vector2(720, 188)
	_mult_lbl.size = Vector2(450, 28)
	Palette.style_label(_mult_lbl, Palette.TOXIC, 15)
	add_child(_mult_lbl)

	_pres_lbl = Label.new()
	_pres_lbl.position = Vector2(720, 224)
	_pres_lbl.size = Vector2(450, 28)
	Palette.style_label(_pres_lbl, Palette.AMBER, 15)
	add_child(_pres_lbl)

	_btn_vent = Button.new()
	_btn_vent.position = Vector2(560, 290)
	_btn_vent.size = Vector2(280, 48)
	Palette.style_button(_btn_vent, Palette.MAT, Palette.CYAN, Palette.WHITE, 13)
	_btn_vent.pressed.connect(func():
		_vent_anim = 1.0
		if int(GameState.data.get("protocol_stage", 0)) == 1:
			GameState.answer_krsk_protocol()
		else:
			GameState.krsk_vent()
	)
	add_child(_btn_vent)

	_btn_condense = Button.new()
	_btn_condense.position = Vector2(860, 290)
	_btn_condense.size = Vector2(280, 48)
	Palette.style_button(_btn_condense, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 13)
	_btn_condense.pressed.connect(func():
		_condense_anim = 1.0
		GameState.krsk_condense()
	)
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

	_btn_protocol_answer = Button.new()
	_btn_protocol_answer.position = Vector2(560, 526)
	_btn_protocol_answer.size = Vector2(580, 46)
	_btn_protocol_answer.visible = false
	Palette.style_button(_btn_protocol_answer, Palette.CYAN_DK, Palette.GOLD, Palette.WHITE, 13, true)
	_btn_protocol_answer.pressed.connect(func(): GameState.answer_krsk_protocol())
	add_child(_btn_protocol_answer)

	_lore_lbl = Label.new()
	_lore_lbl.position = Vector2(560, 578)
	_lore_lbl.size = Vector2(580, 82)
	_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lore_lbl, Palette.PAPER_LT, 14)
	add_child(_lore_lbl)

func handle_key(keycode: int) -> bool:
	if not visible or not GameState.is_krsk_unlocked() or GameState.is_paused():
		return false
	if keycode == KEY_V:
		_vent_anim = 1.0
		if int(GameState.data.get("protocol_stage", 0)) == 1:
			GameState.answer_krsk_protocol()
		else:
			GameState.krsk_vent()
		return true
	if keycode == KEY_C:
		_condense_anim = 1.0
		GameState.krsk_condense()
		return true
	return false

func _update_live_readouts() -> void:
	if not GameState.is_krsk_unlocked():
		return
	var p: float = float(GameState.data["krsk_pressure"])
	var prev: Dictionary = GameState.get_krsk_condense_preview()
	_rate_lbl.text = Loc.tf("krsk_mist_rate", [GameState.get_krsk_mist_rate()])
	if bool(prev["in_danger"]):
		_pres_lbl.text = Loc.t("krsk_danger_zone")
		_pres_lbl.add_theme_color_override("font_color", Palette.RED_LT)
	elif bool(prev["in_redline"]):
		_pres_lbl.text = Loc.tf("krsk_overdrive_lbl", [int(p)])
		_pres_lbl.add_theme_color_override("font_color", Palette.AMBER)
	else:
		_pres_lbl.text = "%s: %d%%" % [Loc.t("krsk_pressure"), int(p)]
		_pres_lbl.add_theme_color_override("font_color", Palette.CYAN)
	if not bool(prev["can_condense"]):
		_btn_condense.text = Loc.tf("krsk_need_more", [int(prev["need_more"])])
		_btn_condense.disabled = true
	else:
		_btn_condense.disabled = false
		if bool(prev["in_redline"]):
			_btn_condense.text = Loc.tf("krsk_surge_key", [Palette.fmt_num(float(prev["est_mist"]))])
			if _last_condense_style != "surge":
				_last_condense_style = "surge"
				Palette.style_button(_btn_condense, Palette.RUST, Palette.AMBER, Palette.WHITE, 13, false)
		else:
			_btn_condense.text = Loc.tf("krsk_condense_key", [Palette.fmt_num(float(prev["est_mist"]))])
			if _last_condense_style != "normal":
				_last_condense_style = "normal"
				Palette.style_button(_btn_condense, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 13, false)

func _process(delta: float) -> void:
	if not visible:
		return
	var dt: float = minf(delta, 0.05)
	if GameState.is_paused():
		queue_redraw()
		return
	_pipe_t += dt
	if _vent_anim > 0.0:
		_vent_anim = maxf(0.0, _vent_anim - dt * 1.1)
	if _condense_anim > 0.0:
		_condense_anim = maxf(0.0, _condense_anim - dt * 1.1)
	for b in _bubbles:
		b["y"] = float(b["y"]) - float(b["spd"]) * dt
		if float(b["y"]) < 236.0:
			b["y"] = 436.0
			b["x"] = _rng.randf_range(0.0, 190.0)
	_update_live_readouts()
	queue_redraw()

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("krsk_title")
	var unlocked: bool = GameState.is_krsk_unlocked()
	_lock_panel.visible = not unlocked
	_lock_lbl.text = Loc.t("krsk_locked_msg")
	_lock_why.text = Loc.t("krsk_why")
	_lock_tree_btn.text = Loc.t("btn_open_in_tree")
	var lt_cash: float = float(GameState.data.get("lifetime_tugriki", 0.0))
	_lock_bar.value = clampf(lt_cash / DataRegistry.KRSK_UNLOCK_COST * 100.0, 0.0, 100.0)
	_lock_prog_lbl.text = Loc.tf("lock_progress", [Palette.fmt_num(lt_cash), Palette.fmt_num(DataRegistry.KRSK_UNLOCK_COST)])
	for c in [_rate_lbl, _mult_lbl, _pres_lbl, _btn_vent, _btn_condense, _btn_comp, _btn_valve, _btn_sync, _lore_lbl]:
		c.visible = unlocked
	if not unlocked:
		if _btn_protocol_answer != null:
			_btn_protocol_answer.visible = false
	if unlocked:
		var syn: Dictionary = GameState.get_krsk_synergy()
		_mult_lbl.text = Loc.tf("krsk_mult_info", [float(syn["cash"]), float(syn["ash"]), float(syn["slot"])])
		_btn_vent.text = Loc.t("krsk_vent_pts")
		var pstage: int = int(GameState.data.get("protocol_stage", 0))
		if _btn_protocol_answer != null:
			_btn_protocol_answer.visible = (pstage == 1)
			_btn_protocol_answer.disabled = false
			_btn_protocol_answer.text = Loc.t("krsk_answer_knock_btn")
		if pstage == 1:
			_lore_lbl.text = Loc.t("krsk_knock_banner")
			_lore_lbl.add_theme_color_override("font_color", Palette.CYAN)
		elif pstage == 2:
			_lore_lbl.text = Loc.t("krsk_answered_banner")
			_lore_lbl.add_theme_color_override("font_color", Palette.TOXIC)
		else:
			_lore_lbl.text = Loc.t("krsk_lore")
			_lore_lbl.add_theme_color_override("font_color", Palette.PAPER_LT)
		var c1: float = GameState.krsk_upgrade_cost("comp")
		var c2: float = GameState.krsk_upgrade_cost("valve")
		var c3: float = GameState.krsk_upgrade_cost("sync")
		_btn_comp.text = Loc.tf("krsk_upg_tank", [int(GameState.data["krsk_comp_lv"]), Palette.fmt_num(c1)])
		_btn_comp.disabled = float(GameState.data["tugriki"]) < c1
		_btn_valve.text = Loc.tf("krsk_upg_valve", [int(GameState.data["krsk_valve_lv"]), Palette.fmt_num(c2)])
		_btn_valve.disabled = float(GameState.data["ash"]) < c2
		_btn_sync.text = Loc.tf("krsk_upg_link", [int(GameState.data["krsk_sync_lv"]), Palette.fmt_num(c3)])
		_btn_sync.disabled = float(GameState.data["mist"]) < c3
		_update_live_readouts()

func _draw() -> void:
	var w: float = maxf(1280.0, size.x)
	var h: float = maxf(720.0, size.y)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	if _room_tex != null:
		draw_texture_rect(_room_tex, Rect2(0, 44, w, h - 44.0), false)
		draw_rect(Rect2(532, 128, 636, 520), Color(0.03, 0.05, 0.08, 0.72))
	if not GameState.is_krsk_unlocked():
		return

	# Pipe flow pulses NSK <-> KRSK
	if int(GameState.data.get("krsk_sync_lv", 0)) > 0 or GameState.active_buffs.has("krsk_surge"):
		var pulse_col: Color = Palette.AMBER if GameState.active_buffs.has("krsk_surge") else Palette.CYAN
		for pi in range(3):
			var px: float = 112.0 - fmod(_pipe_t * 68.0 + float(pi) * 40.0, 112.0)
			draw_rect(Rect2(px, 326, 12, 12), pulse_col)

	# 1. Painterly frosted steel tank grounded firmly on floor grate (y=604)!
	var tx: float = 110.0
	var ty: float = 104.0
	var tw: float = 362.0
	var th: float = 500.0
	var p: float = clampf(float(GameState.data["krsk_pressure"]) / 100.0, 0.0, 1.0)
	var glass_x: float = tx + 70.0
	var glass_y: float = ty + 136.0
	var glass_w: float = 211.0
	var glass_h: float = 215.0
	# Layered grounded feet contact shadow on grate
	draw_rect(Rect2(tx + 18.0, ty + th - 14.0, tw - 36.0, 18.0), Color(0.01, 0.02, 0.04, 0.56))
	draw_rect(Rect2(tx + 44.0, ty + th - 8.0, 72.0, 10.0), Color(0.0, 0.01, 0.02, 0.72))
	draw_rect(Rect2(tx + tw - 116.0, ty + th - 8.0, 72.0, 10.0), Color(0.0, 0.01, 0.02, 0.72))
	# Dark interior chamber backdrop behind mist
	draw_rect(Rect2(glass_x, glass_y, glass_w, glass_h), Color(0.03, 0.05, 0.09, 0.96))
	var fill_h: float = 24.0 + p * (glass_h - 28.0)
	var top_y: float = glass_y + glass_h - fill_h
	var fog_col: Color = Palette.RED if p >= 0.95 else (Palette.AMBER if p >= 0.75 else Palette.CYAN)
	# Volumetric 5-band translucent mist depth instead of flat rectangle
	for bi in range(5):
		var frac0: float = float(bi) / 5.0
		var bh: float = fill_h / 5.0 + 1.0
		var by0: float = top_y + frac0 * fill_h
		var band_col: Color = fog_col.lightened(0.18 * (1.0 - frac0)).darkened(0.48 * frac0)
		draw_rect(Rect2(glass_x + 2, by0, glass_w - 4, bh), Color(band_col.r, band_col.g, band_col.b, 0.42 + frac0 * 0.34))
	# Animated translucent wave meniscus along top mist surface
	var reduced: bool = GameState.is_reduced_motion()
	for wx in range(0, int(glass_w - 6), 8):
		var wave_off: float = 0.0 if reduced else sin(_pipe_t * 3.4 + float(wx) * 0.07) * 3.0
		draw_rect(Rect2(glass_x + 2 + wx, top_y + wave_off - 2.0, 9.0, 5.0), Color(fog_col.lightened(0.32).r, fog_col.lightened(0.32).g, fog_col.lightened(0.32).b, 0.65))
	# Soft translucent circular mist wisps & bubbles inside fluid volume
	for b in _bubbles:
		var bx: float = glass_x + fmod(float(b["x"]), glass_w - 22.0) + 10.0
		var by: float = float(b["y"])
		if by > top_y + 4.0 and by < glass_y + glass_h - 10.0:
			var rad: float = float(b["sz"]) * 0.55
			draw_circle(Vector2(bx, by), rad, Color(fog_col.lightened(0.3).r, fog_col.lightened(0.3).g, fog_col.lightened(0.3).b, 0.32))
			draw_circle(Vector2(bx - rad * 0.3, by - rad * 0.3), maxf(1.2, rad * 0.32), Color(1.0, 1.0, 1.0, 0.40))
	# Subtle vertical glass specular glare inside sight-glass
	draw_rect(Rect2(glass_x + 12.0, glass_y + 6.0, 10.0, glass_h - 12.0), Color(0.88, 0.96, 1.0, 0.11))
	draw_rect(Rect2(glass_x + 26.0, glass_y + 10.0, 4.0, glass_h - 24.0), Color(0.88, 0.96, 1.0, 0.07))
	draw_rect(Rect2(glass_x + glass_w - 14.0, glass_y + 8.0, 6.0, glass_h - 16.0), Color(0.88, 0.96, 1.0, 0.06))

	# 2. Illustrated frosted steel tank shell OVER fluid so real ice crystals frame the mist!
	if _tank_tex != null:
		draw_texture_rect(_tank_tex, Rect2(tx, ty, tw, th), false)

	# 3. Subtle crisp graduation ticks along left glass edge (25/50/75/95%)
	for ti in [0.25, 0.50, 0.75, 0.95]:
		var tick_y: float = glass_y + glass_h - (22.0 + float(ti) * (glass_h - 26.0))
		var tcol: Color = Palette.RED_LT if ti >= 0.95 else (Palette.AMBER if ti >= 0.75 else Color(0.90, 0.96, 1.0, 0.65))
		draw_rect(Rect2(glass_x + 6, tick_y, 16, 2), tcol)

	# 4. Physical brass analog pressure gauge with trembling needle! (A6!)
	var gx: float = 556.0
	var gy: float = 136.0
	if _gauge_tex != null:
		draw_texture_rect(_gauge_tex, Rect2(gx, gy, 140, 140), false)
	var gc := Vector2(gx + 70.0, gy + 70.0)
	var jitter: float = 0.0
	if p >= 0.75 and not GameState.is_reduced_motion():
		jitter = sin(_pipe_t * 28.0) * (0.04 if p < 0.95 else 0.11)
	var ang: float = deg_to_rad(135.0 + p * 270.0) + jitter
	var tip: Vector2 = gc + Vector2(cos(ang), sin(ang)) * 46.0
	draw_line(gc, tip, Palette.INK, 6.0)
	draw_line(gc, tip, Palette.RED if p >= 0.75 else Palette.INK, 3.0)
	draw_circle(gc, 7.0, Palette.INK)
	draw_circle(gc, 4.0, Palette.GOLD)

	# N1: Pulsing cyan coax knock ring when waiting for Vzlyotka valve answer
	if int(GameState.data.get("protocol_stage", 0)) == 1:
		var pulse_r: float = 76.0 if GameState.is_reduced_motion() else (74.0 + 10.0 * absf(sin(_pipe_t * 4.5)))
		var pulse_a: float = 0.72 if GameState.is_reduced_motion() else (0.35 + 0.45 * absf(sin(_pipe_t * 4.5)))
		draw_arc(gc, pulse_r, 0.0, TAU, 36, Color(Palette.CYAN.r, Palette.CYAN.g, Palette.CYAN.b, pulse_a), 3.0)

	# A6: Active valve steam puffs & condensation conduit surge
	if _vent_anim > 0.0:
		for si in range(5):
			var rise: float = (1.0 - _vent_anim) * (46.0 + float(si) * 26.0)
			var sx: float = tx + 332.0 + sin(_pipe_t * 6.0 + float(si) * 1.4) * 18.0
			var sy: float = ty + 210.0 - rise
			var sr: float = 16.0 + float(si) * 8.0
			draw_circle(Vector2(sx, sy), sr, Color(0.84, 0.96, 1.0, _vent_anim * 0.42))
	if _condense_anim > 0.0:
		draw_rect(Rect2(glass_x + 4, glass_y + 4, glass_w - 8, glass_h - 8), Color(Palette.CYAN.r, Palette.CYAN.g, Palette.CYAN.b, _condense_anim * 0.30))
		draw_rect(Rect2(0, 322, 128, 22), Color(Palette.AMBER.r, Palette.AMBER.g, Palette.AMBER.b, _condense_anim * 0.55))

class_name V2Slot777View
extends Control

signal request_close

var _room_tex: Texture2D
var _cab_tex: Texture2D
var _reel_tex: Dictionary = {}
var _stage: Control
var _cur_panel: PanelContainer
var _cur_lbl: Label
var _panel: PanelContainer
var _title_lbl: Label
var _badge_lbl: Label
var _bal_lbl: Label
var _earn_lbl: Label
var _voucher_lbl: Label
var _res_lbl: Label
var _odds_lbl: Label
var _btn_forecast: Button
var _btn_spin: Button
var _btn_back: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_room_tex = load("res://assets/v2/slot_room_v2.png") as Texture2D if ResourceLoader.exists("res://assets/v2/slot_room_v2.png") else null
	_cab_tex = load("res://assets/v2/slot_cabinet_v2.png") as Texture2D if ResourceLoader.exists("res://assets/v2/slot_cabinet_v2.png") else null
	for pair in [[7, "reel_7"], [1, "reel_pack"], [2, "reel_bust"], [0, "reel_idle"]]:
		var rp: String = "res://assets/v2/" + String(pair[1]) + ".png"
		if ResourceLoader.exists(rp):
			_reel_tex[int(pair[0])] = load(rp) as Texture2D
	_build()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()
	call_deferred("_layout")

func _exit_tree() -> void:
	if V2State.state_changed.is_connected(_refresh):
		V2State.state_changed.disconnect(_refresh)
	if V2State.settings_changed.is_connected(_refresh):
		V2State.settings_changed.disconnect(_refresh)
	_room_tex = null
	_cab_tex = null
	_reel_tex.clear()

func _build() -> void:
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_stage)
	add_child(_stage)

	_cur_panel = PanelContainer.new()
	_cur_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.08, 0.06, 0.07, 0.92), V2Palette.AMBER, 8, 1))
	add_child(_cur_panel)
	_cur_lbl = Label.new()
	V2Palette.style_label(_cur_lbl, V2Palette.AMBER, "small", true)
	_cur_panel.add_child(_cur_lbl)

	_panel = PanelContainer.new()
	_panel.clip_contents = true
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.08, 0.06, 0.07, 0.94), V2Palette.AMBER, 16, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(108, 42)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_badge_lbl = Label.new()
	_badge_lbl.custom_minimum_size = Vector2(220, 0)
	_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_badge_lbl, V2Palette.CYAN, "small", true)
	v.add_child(_badge_lbl)

	_bal_lbl = Label.new()
	V2Palette.style_label(_bal_lbl, V2Palette.AMBER, "header", true)
	v.add_child(_bal_lbl)

	_earn_lbl = Label.new()
	_earn_lbl.custom_minimum_size = Vector2(220, 0)
	_earn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_earn_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_earn_lbl)

	_voucher_lbl = Label.new()
	_voucher_lbl.custom_minimum_size = Vector2(220, 0)
	_voucher_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_voucher_lbl, V2Palette.CYAN, "small", true)
	v.add_child(_voucher_lbl)

	_btn_forecast = Button.new()
	_btn_forecast.name = "BtnSlotForecast"
	_btn_forecast.custom_minimum_size = Vector2(0, 48)
	_btn_forecast.pressed.connect(func(): V2State.use_777_forecast())
	v.add_child(_btn_forecast)

	_btn_spin = Button.new()
	_btn_spin.name = "BtnSlotSpin"
	_btn_spin.custom_minimum_size = Vector2(0, 54)
	_btn_spin.pressed.connect(func(): V2State.spin_777())
	v.add_child(_btn_spin)

	_odds_lbl = Label.new()
	_odds_lbl.custom_minimum_size = Vector2(220, 0)
	_odds_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_odds_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_odds_lbl)

	var res_box := PanelContainer.new()
	res_box.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 10, 1))
	_res_lbl = Label.new()
	_res_lbl.custom_minimum_size = Vector2(200, 0)
	_res_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_res_lbl, V2Palette.PAPER, "body", true)
	res_box.add_child(_res_lbl)
	v.add_child(res_box)

func _reel_symbol(v: int) -> String:
	match v:
		7: return "7"
		1: return "+"
		2: return "×"
		_: return "·"

func _reel_color(v: int) -> Color:
	match v:
		7: return V2Palette.AMBER
		1: return V2Palette.CYAN
		2: return V2Palette.CORAL
		_: return V2Palette.PAPER_MUTED

func _draw_stage() -> void:
	var vs: Vector2 = _stage.size
	_stage.draw_rect(Rect2(Vector2.ZERO, vs), V2Palette.NIGHT_DEEP)
	if _room_tex != null:
		var tsz := Vector2(768.0, 512.0)
		var k: float = maxf(vs.x / tsz.x, vs.y / tsz.y)
		var dsz := tsz * k
		var rr := Rect2(round((vs.x - dsz.x) * 0.5), round((vs.y - dsz.y) * 0.5), round(dsz.x), round(dsz.y))
		_stage.draw_texture_rect(_room_tex, rr, false)
	if _cab_tex != null:
		# Exact clean foot coordinates measured by tools/gen_v2_p5a_art.py (240x240):
		# foot_y_norm = 0.942, left_foot x=(0.021..0.183), right_foot x=(0.683..0.842)
		var left_w: float = vs.x - _panel.size.x - 36.0
		var csz: float = clampf(minf(left_w * 0.78, vs.y * 0.64), 250.0, 460.0)
		var counter_y: float = round(vs.y * 0.865)
		var cx: float = round(maxf(csz * 0.5 + 24.0, left_w * 0.44))
		var cab_top: float = round(counter_y - csz * 0.942)
		var cab_r := Rect2(round(cx - csz * 0.5), cab_top, csz, csz)
		# Tight warm-brown under-base & per-foot contact shadows (no floating black saucer!)
		_stage.draw_set_transform(Vector2(cab_r.position.x + csz * 0.44, counter_y + 2.0), 0.0, Vector2(1.0, 0.09))
		_stage.draw_circle(Vector2.ZERO, csz * 0.43, Color(0.06, 0.04, 0.02, 0.42))
		_stage.draw_set_transform(Vector2(cab_r.position.x + csz * 0.105, counter_y + 1.0), 0.0, Vector2(1.0, 0.18))
		_stage.draw_circle(Vector2.ZERO, csz * 0.095, Color(0.02, 0.01, 0.01, 0.76))
		_stage.draw_set_transform(Vector2(cab_r.position.x + csz * 0.762, counter_y + 1.0), 0.0, Vector2(1.0, 0.18))
		_stage.draw_circle(Vector2.ZERO, csz * 0.095, Color(0.02, 0.01, 0.01, 0.76))
		_stage.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_stage.draw_texture_rect(_cab_tex, cab_r, false)

		# Curved mechanical drum recesses + original pixel-art emblems + glass highlight
		var reels: Array = V2State.profile.get("slot_last_reels", [0, 0, 0])
		var x_spans := [[0.121, 0.329], [0.350, 0.558], [0.579, 0.788]]
		for i in range(3):
			var sp: Array = x_spans[i]
			var wr := Rect2(
				round(cab_r.position.x + cab_r.size.x * float(sp[0])),
				round(cab_r.position.y + cab_r.size.y * 0.367),
				round(cab_r.size.x * (float(sp[1]) - float(sp[0]))),
				round(cab_r.size.y * 0.200)
			)
			# Drum curvature shading (dark top/bottom, slightly lit center)
			_stage.draw_rect(wr, Color(0.09, 0.10, 0.11, 0.92), true)
			_stage.draw_rect(Rect2(wr.position, Vector2(wr.size.x, wr.size.y * 0.22)), Color(0.02, 0.02, 0.03, 0.70), true)
			_stage.draw_rect(Rect2(wr.position.x, wr.end.y - wr.size.y * 0.22, wr.size.x, wr.size.y * 0.22), Color(0.02, 0.02, 0.03, 0.72), true)
			_stage.draw_rect(Rect2(wr.position.x + 2.0, wr.position.y + wr.size.y * 0.28, wr.size.x - 4.0, wr.size.y * 0.44), Color(0.16, 0.18, 0.20, 0.36), true)
			var rv: int = int(reels[i]) if i < reels.size() else 0
			var em_tex: Texture2D = _reel_tex.get(rv, _reel_tex.get(0))
			if em_tex != null:
				var esz: float = round(minf(wr.size.x, wr.size.y) * 0.78)
				var er := Rect2(round(wr.get_center().x - esz * 0.5), round(wr.get_center().y - esz * 0.5), esz, esz)
				_stage.draw_texture_rect(em_tex, er, false)
			# Thin upper-left glass highlight
			_stage.draw_line(Vector2(wr.position.x + 4.0, wr.position.y + 4.0), Vector2(wr.end.x - 8.0, wr.position.y + 4.0), Color(0.95, 0.90, 0.75, 0.18), 1.5)
			_stage.draw_rect(wr, Color(0.18, 0.13, 0.09, 0.75), false, 1.5)

func _refresh() -> void:
	if _title_lbl == null:
		return
	var tok: int = V2State.get_tokens_777()
	var sigs: int = int(V2State.get_meta_data().get("signatures_avail", 0))
	var ptt: int = int(V2State.profile.get("packs_toward_token", 0))
	var vf: int = int(V2State.profile.get("voucher_forecast", 0))
	var vd: int = int(V2State.profile.get("voucher_double", 0))
	var out_k: String = String(V2State.profile.get("slot_last_outcome", ""))

	_cur_lbl.text = V2Loc.tf("top_bar_cur", [V2Palette.fmt_rub(V2State.get_cash()), tok, sigs])
	_title_lbl.text = V2Loc.t("slot_title")
	_badge_lbl.text = V2Loc.t("slot_badge")
	_bal_lbl.text = V2Loc.tf("slot_balance", [tok])
	_earn_lbl.text = V2Loc.tf("slot_earn_hint", [ptt])
	_voucher_lbl.text = V2Loc.tf("voucher_badge", [vf, vd])
	_odds_lbl.text = V2Loc.t("slot_odds")
	_btn_forecast.text = V2Loc.t("slot_forecast_btn")
	_btn_spin.text = V2Loc.t("slot_spin_btn")
	_btn_back.text = V2Loc.t("btn_back")
	_btn_forecast.disabled = (tok < 1)
	_btn_spin.disabled = (tok < 1)
	V2Palette.style_button(_btn_forecast, "secondary", "small", true)
	V2Palette.style_button(_btn_spin, "primary", "small", true)
	V2Palette.style_button(_btn_back, "ghost", "small")

	if out_k == "forecast":
		_res_lbl.text = V2Loc.t("slot_res_forecast")
		V2Palette.style_label(_res_lbl, V2Palette.CYAN, "body", true)
	elif out_k == "double":
		_res_lbl.text = V2Loc.t("slot_res_double")
		V2Palette.style_label(_res_lbl, V2Palette.AMBER, "body", true)
	elif out_k == "bonus_pack":
		_res_lbl.text = V2Loc.t("slot_res_bonus_pack")
		V2Palette.style_label(_res_lbl, V2Palette.CYAN, "body", true)
	elif out_k == "bust":
		_res_lbl.text = V2Loc.t("slot_res_bust")
		V2Palette.style_label(_res_lbl, V2Palette.CORAL, "body", true)
	else:
		_res_lbl.text = V2Loc.t("slot_res_none" if tok > 0 else "slot_no_tokens")
		V2Palette.style_label(_res_lbl, V2Palette.PAPER_MUTED, "small", false)

	_stage.queue_redraw()
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = get_viewport_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		vs = size
	position = Vector2.ZERO
	size = vs
	if _stage != null:
		_stage.position = Vector2.ZERO
		_stage.size = vs
	var compact: bool = vs.x < 1480.0
	var pad: float = 16.0 if compact else 28.0
	var nav_h: float = 82.0
	_cur_panel.position = Vector2(pad, pad)
	_cur_panel.size = Vector2(minf(vs.x * 0.52, 540.0), 42.0)
	var pw: float = clampf(vs.x * (0.48 if compact else 0.42), 420.0, 560.0)
	var ph: float = maxf(260.0, vs.y - pad * 2.0 - nav_h)
	_panel.position = Vector2(vs.x - pw - pad, pad)
	_panel.size = Vector2(pw, ph)
	_stage.queue_redraw()

func focus_initial() -> void:
	if _btn_spin != null and not _btn_spin.disabled:
		_btn_spin.grab_focus()
	elif _btn_back != null:
		_btn_back.grab_focus()

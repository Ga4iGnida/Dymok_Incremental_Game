class_name V2FirstRun
extends Control

signal completed

var _sel_font: String = "pixel"
var _sel_scale: float = 1.0
var _sel_lang: String = "ru"

var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _btn_lang: Button
var _card_pixel: PanelContainer
var _card_smooth: PanelContainer
var _btn_pick_pixel: Button
var _btn_pick_smooth: Button
var _scale_lbl: Label
var _scale_btns: Dictionary = {}
var _btn_start: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_sel_font = String(V2State.settings.get("font_mode", "pixel"))
	_sel_scale = float(V2State.settings.get("ui_scale", 1.0))
	_sel_lang = String(V2State.settings.get("lang", "ru"))
	_build()
	resized.connect(_layout)
	_refresh()
	_layout()
	call_deferred("_layout")

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = V2Palette.NIGHT
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 24, 2))
	add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 16)
	scroll.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	v.add_child(top)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_lang = Button.new()
	_btn_lang.custom_minimum_size = Vector2(96, 48)
	_btn_lang.pressed.connect(func():
		_sel_lang = "en" if _sel_lang == "ru" else "ru"
		V2Loc.set_lang(_sel_lang)
		_refresh()
	)
	top.add_child(_btn_lang)

	_sub_lbl = Label.new()
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 16)
	v.add_child(cards)

	var px_res := _make_sample_card("pixel")
	_card_pixel = px_res["panel"]
	_btn_pick_pixel = px_res["btn"]
	cards.add_child(_card_pixel)

	var sm_res := _make_sample_card("smooth")
	_card_smooth = sm_res["panel"]
	_btn_pick_smooth = sm_res["btn"]
	cards.add_child(_card_smooth)

	var scale_row := HBoxContainer.new()
	scale_row.add_theme_constant_override("separation", 12)
	v.add_child(scale_row)

	_scale_lbl = Label.new()
	_scale_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	V2Palette.style_label(_scale_lbl, V2Palette.PAPER, "body")
	scale_row.add_child(_scale_lbl)

	for sc_v in [1.0, 1.25, 1.5]:
		var sb := Button.new()
		sb.custom_minimum_size = Vector2(96, 48)
		sb.text = "%d%%" % int(round(sc_v * 100.0))
		var sv: float = sc_v
		sb.pressed.connect(func():
			_sel_scale = sv
			V2Palette.ui_scale = sv
			_refresh()
		)
		scale_row.add_child(sb)
		_scale_btns[str(sc_v)] = sb

	_btn_start = Button.new()
	_btn_start.custom_minimum_size = Vector2(300, 56)
	_btn_start.size_flags_horizontal = Control.SIZE_SHRINK_END
	_btn_start.pressed.connect(func():
		V2Audio.play("ui_click")
		V2State.complete_first_run(_sel_font, _sel_scale, _sel_lang)
		completed.emit()
	)
	v.add_child(_btn_start)

func _make_sample_card(mode: String) -> Dictionary:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 12)
	p.add_child(bv)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 50)
	btn.name = "Pick_" + mode
	btn.pressed.connect(func():
		_sel_font = mode
		V2Palette.font_mode = mode
		V2Audio.play("ui_click")
		_refresh()
	)
	bv.add_child(btn)

	var sh := Label.new()
	sh.name = "SampleHead"
	sh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(sh, V2Palette.AMBER, "header", true, mode)
	bv.add_child(sh)

	var sb := Label.new()
	sb.name = "SampleBody"
	sb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(sb, V2Palette.PAPER, "body", false, mode)
	bv.add_child(sb)

	return {"panel": p, "btn": btn}

func _refresh() -> void:
	V2Palette.font_mode = _sel_font
	V2Palette.ui_scale = _sel_scale
	_title_lbl.text = V2Loc.t("first_title")
	_sub_lbl.text = V2Loc.t("first_sub")
	_btn_lang.text = "RU / EN" if _sel_lang == "ru" else "EN / RU"
	V2Palette.style_button(_btn_lang, "secondary", "small", true)

	_btn_pick_pixel.text = V2Loc.t("font_pixel")
	_btn_pick_smooth.text = V2Loc.t("font_smooth")
	V2Palette.style_button(_btn_pick_pixel, "tab_active" if _sel_font == "pixel" else "secondary", "body", true)
	V2Palette.style_button(_btn_pick_smooth, "tab_active" if _sel_font == "smooth" else "secondary", "body", true)
	_card_pixel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.AMBER if _sel_font == "pixel" else V2Palette.EDGE, 16, 3 if _sel_font == "pixel" else 2))
	_card_smooth.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.AMBER if _sel_font == "smooth" else V2Palette.EDGE, 16, 3 if _sel_font == "smooth" else 2))

	for c in [_card_pixel, _card_smooth]:
		var sh := c.find_child("SampleHead", true, false) as Label
		var sb := c.find_child("SampleBody", true, false) as Label
		if sh != null:
			sh.text = V2Loc.t("sample_head")
		if sb != null:
			sb.text = V2Loc.t("sample_body")

	_scale_lbl.text = V2Loc.t("scale_label")
	for k in _scale_btns.keys():
		var b := _scale_btns[k] as Button
		var active: bool = is_equal_approx(float(k), _sel_scale)
		V2Palette.style_button(b, "tab_active" if active else "secondary", "small", active)

	_btn_start.text = V2Loc.t("first_start")
	V2Palette.style_button(_btn_start, "primary", "body", true)
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pad_x: float = 24.0 if vs.x >= 1100.0 else 12.0
	var pad_y: float = 24.0 if vs.y >= 700.0 else 12.0
	var pw: float = maxf(320.0, minf(1140.0, vs.x - pad_x * 2.0))
	var ph: float = maxf(260.0, minf(660.0, vs.y - pad_y * 2.0))
	_panel.position = Vector2(round((vs.x - pw) * 0.5), round((vs.y - ph) * 0.5))
	_panel.size = Vector2(pw, ph)

func focus_initial() -> void:
	if _btn_start != null:
		_btn_start.grab_focus()

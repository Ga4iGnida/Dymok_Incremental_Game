class_name V2GearView
extends Control

signal request_close

var _selected_id: String = "clamp"
var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _list_box: VBoxContainer
var _prev_img: TextureRect
var _prev_name: Label
var _prev_desc: Label
var _prev_bal: Label
var _btn_buy: Button
var _btn_back: Button
var _row_btns: Dictionary = {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 12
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

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09, 0.90)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.clip_contents = true
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 18, 2))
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
	_btn_back.custom_minimum_size = Vector2(116, 44)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_sub_lbl = Label.new()
	_sub_lbl.custom_minimum_size = Vector2(240, 0)
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	v.add_child(split)

	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_stretch_ratio = 1.25
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(sc)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 8)
	sc.add_child(_list_box)

	var prev := PanelContainer.new()
	prev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 14, 2))
	split.add_child(prev)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	prev.add_child(pv)

	_prev_img = TextureRect.new()
	_prev_img.custom_minimum_size = Vector2(96, 76)
	_prev_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prev_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prev_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pv.add_child(_prev_img)

	_prev_name = Label.new()
	_prev_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_name, V2Palette.AMBER, "header", true)
	pv.add_child(_prev_name)

	_prev_desc = Label.new()
	_prev_desc.custom_minimum_size = Vector2(200, 0)
	_prev_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_desc, V2Palette.PAPER, "body")
	pv.add_child(_prev_desc)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 6)
	pv.add_child(sp)

	_prev_bal = Label.new()
	_prev_bal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_bal, V2Palette.PAPER_MUTED, "small")
	pv.add_child(_prev_bal)

	_btn_buy = Button.new()
	_btn_buy.custom_minimum_size = Vector2(0, 50)
	_btn_buy.name = "BtnBuyGear"
	_btn_buy.pressed.connect(func():
		V2State.buy_gear(_selected_id)
		_refresh()
	)
	pv.add_child(_btn_buy)

func _refresh() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = V2Loc.t("gear_title")
	_sub_lbl.text = V2Loc.t("gear_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _list_box.get_children():
		_list_box.remove_child(ch)
		ch.queue_free()
	_row_btns.clear()

	var cash: int = V2State.get_cash()
	for gid in V2Catalog.GEAR_ORDER:
		var def: Dictionary = V2Catalog.GEAR_DEFS[gid]
		var cost: int = int(def["cost"])
		var req: String = String(def["req"])
		var owned: bool = V2State.has_gear(gid)
		var locked: bool = req != "" and not V2State.has_gear(req)
		var st_txt: String = V2Loc.t("gear_owned") if owned else (V2Loc.tf("gear_req_fmt", [V2Loc.t("gear_" + req + "_name")]) if locked else V2Palette.fmt_rub(cost))
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 48)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.text = "%s · %s" % [V2Loc.t("gear_" + gid + "_name"), st_txt]
		var g := String(gid)
		V2Palette.style_button(b, "tab_active" if g == _selected_id else ("accent" if owned else ("ghost" if locked else "secondary")), "small", g == _selected_id)
		b.pressed.connect(func():
			_selected_id = g
			V2Audio.play("ui_click")
			_refresh()
		)
		_list_box.add_child(b)
		_row_btns[g] = b

	var sdef: Dictionary = V2Catalog.GEAR_DEFS[_selected_id]
	var prop_path: String = String(sdef["prop"])
	if ResourceLoader.exists(prop_path):
		_prev_img.texture = load(prop_path) as Texture2D
	var scost: int = int(sdef["cost"])
	var sreq: String = String(sdef["req"])
	var sowned: bool = V2State.has_gear(_selected_id)
	var slocked: bool = sreq != "" and not V2State.has_gear(sreq)
	_prev_name.text = V2Loc.t("gear_" + _selected_id + "_name")
	_prev_desc.text = V2Loc.t("gear_" + _selected_id + "_desc")
	if sowned:
		_prev_bal.text = V2Loc.t("gear_owned")
		_btn_buy.text = V2Loc.t("gear_owned")
		_btn_buy.disabled = true
	elif slocked:
		_prev_bal.text = V2Loc.tf("gear_req_fmt", [V2Loc.t("gear_" + sreq + "_name")])
		_btn_buy.text = _prev_bal.text
		_btn_buy.disabled = true
	elif cash < scost:
		_prev_bal.text = V2Loc.tf("gear_short", [V2Palette.fmt_rub(scost - cash)])
		_btn_buy.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(scost)])
		_btn_buy.disabled = true
	else:
		_prev_bal.text = V2Loc.tf("gear_after_bal", [V2Palette.fmt_rub(cash - scost)])
		_btn_buy.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(scost)])
		_btn_buy.disabled = false
	V2Palette.style_button(_btn_buy, "primary", "small", true)
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 1020.0)
	var ph: float = minf(vs.y - 40.0, 560.0)
	_panel.reset_size()
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _row_btns.has(_selected_id):
		(_row_btns[_selected_id] as Button).grab_focus()

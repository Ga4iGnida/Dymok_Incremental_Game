class_name V2GearView
extends Control

signal request_close

var _selected_id: String = "clamp"
var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _list_box: VBoxContainer
var _prev_name: Label
var _prev_desc: Label
var _prev_fx: Label
var _prev_bal: Label
var _btn_buy: Button
var _btn_back: Button
var _row_btns: Dictionary = {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = V2Palette.NIGHT
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 20, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(120, 48)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_sub_lbl = Label.new()
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 18)
	v.add_child(split)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 10)
	split.add_child(_list_box)

	for gid in ["clamp", "loupe", "feeder"]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 60)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var g := String(gid)
		b.pressed.connect(func():
			_selected_id = g
			V2Audio.play("ui_click")
			_refresh()
		)
		_list_box.add_child(b)
		_row_btns[g] = b

	var prev := PanelContainer.new()
	prev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 16, 2))
	split.add_child(prev)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 12)
	prev.add_child(pv)

	_prev_name = Label.new()
	_prev_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_name, V2Palette.AMBER, "header", true)
	pv.add_child(_prev_name)

	_prev_desc = Label.new()
	_prev_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_desc, V2Palette.PAPER, "body")
	pv.add_child(_prev_desc)

	_prev_fx = Label.new()
	_prev_fx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_fx, V2Palette.CYAN, "small")
	pv.add_child(_prev_fx)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(sp)

	_prev_bal = Label.new()
	_prev_bal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_bal, V2Palette.PAPER_MUTED, "small")
	pv.add_child(_prev_bal)

	_btn_buy = Button.new()
	_btn_buy.custom_minimum_size = Vector2(0, 56)
	_btn_buy.name = "BtnBuyGear"
	_btn_buy.pressed.connect(func():
		V2State.buy_gear(_selected_id)
		_refresh()
	)
	pv.add_child(_btn_buy)

func _refresh() -> void:
	_title_lbl.text = V2Loc.t("gear_title")
	_sub_lbl.text = V2Loc.t("gear_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")
	var cash: int = V2State.get_cash()
	for gid in ["clamp", "loupe", "feeder"]:
		var b := _row_btns[gid] as Button
		var cost: int = int(V2State.GEAR_DEFS[gid]["cost"])
		var req: String = String(V2State.GEAR_DEFS[gid]["req"])
		var owned: bool = V2State.has_gear(gid)
		var locked: bool = req != "" and not V2State.has_gear(req)
		var status: String = V2Loc.t("gear_owned") if owned else (V2Loc.t("gear_locked_clamp") if locked else (V2Palette.fmt_rub(cost) if cash >= cost else V2Loc.tf("gear_short", [V2Palette.fmt_rub(cost - cash)])))
		b.text = "%s · %s" % [V2Loc.t("gear_" + gid + "_name"), status]
		var var_name := "tab_active" if gid == _selected_id else ("accent" if owned else "secondary")
		V2Palette.style_button(b, var_name, "body", gid == _selected_id)

	var scost: int = int(V2State.GEAR_DEFS[_selected_id]["cost"])
	var sreq: String = String(V2State.GEAR_DEFS[_selected_id]["req"])
	var sowned: bool = V2State.has_gear(_selected_id)
	var slocked: bool = sreq != "" and not V2State.has_gear(sreq)
	_prev_name.text = V2Loc.t("gear_" + _selected_id + "_name")
	_prev_desc.text = V2Loc.t("gear_" + _selected_id + "_desc")
	_prev_fx.text = V2Loc.t("gear_" + _selected_id + "_fx")
	if sowned:
		_prev_bal.text = V2Loc.t("gear_owned")
		_btn_buy.text = V2Loc.t("gear_owned")
		_btn_buy.disabled = true
	elif slocked:
		_prev_bal.text = V2Loc.t("gear_locked_clamp")
		_btn_buy.text = V2Loc.t("gear_locked_clamp")
		_btn_buy.disabled = true
	elif cash < scost:
		_prev_bal.text = V2Loc.tf("gear_short", [V2Palette.fmt_rub(scost - cash)])
		_btn_buy.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(scost)])
		_btn_buy.disabled = true
	else:
		_prev_bal.text = V2Loc.tf("gear_after_bal", [V2Palette.fmt_rub(cash - scost)])
		_btn_buy.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(scost)])
		_btn_buy.disabled = false
	V2Palette.style_button(_btn_buy, "primary", "body", true)
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pad: float = 24.0 if vs.x >= 1100.0 else 12.0
	_panel.position = Vector2(pad, pad)
	_panel.size = Vector2(maxf(320.0, vs.x - pad * 2.0), maxf(260.0, vs.y - pad * 2.0))

func focus_initial() -> void:
	if _row_btns.has(_selected_id):
		(_row_btns[_selected_id] as Button).grab_focus()

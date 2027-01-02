class_name V2OrdersView
extends Control

signal request_close

var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _btn_back: Button
var _body: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()
	call_deferred("_layout")

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09, 0.90)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 20, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(120, 44)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_sub_lbl = Label.new()
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 12)
	sc.add_child(_body)

func _order_text(o: Dictionary) -> String:
	var kind: String = String(o.get("kind", "showcase"))
	var t: Dictionary = V2Catalog.ORDER_TEMPLATES.get(kind, V2Catalog.ORDER_TEMPLATES["showcase"])
	var tmpl: String = V2Loc.pick(String(t["ru"]), String(t["en"]))
	return tmpl % [int(o.get("progress", 0)), int(o.get("target", 1))]

func _refresh() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = V2Loc.t("ord_title")
	_sub_lbl.text = V2Loc.t("ord_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()

	var ords: Dictionary = V2State.get_orders()
	var act: Dictionary = ords.get("active", {})
	var rew: int = int(act.get("reward", 160))
	if String(act.get("kind", "")) == "archive" and V2State.has_gear("return_run"):
		rew += 60

	# Active Order Card
	var ac := PanelContainer.new()
	ac.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.AMBER, 16, 2))
	var av := VBoxContainer.new()
	av.add_theme_constant_override("separation", 8)
	ac.add_child(av)
	var ah := Label.new()
	ah.text = V2Loc.tf("ord_active_hdr", [V2Palette.fmt_rub(rew)])
	V2Palette.style_label(ah, V2Palette.AMBER, "body", true)
	av.add_child(ah)
	var al := Label.new()
	al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	al.text = _order_text(act)
	V2Palette.style_label(al, V2Palette.PAPER, "header", true)
	av.add_child(al)
	var go_btn := Button.new()
	go_btn.custom_minimum_size = Vector2(180, 44)
	go_btn.text = V2Loc.t("ord_go_desk")
	V2Palette.style_button(go_btn, "primary", "small", true)
	go_btn.pressed.connect(func(): request_close.emit())
	av.add_child(go_btn)
	_body.add_child(ac)

	# Alternative Offers
	var oh := Label.new()
	oh.text = V2Loc.t("ord_offers_hdr")
	V2Palette.style_label(oh, V2Palette.CYAN, "body", true)
	_body.add_child(oh)

	var offers: Array = ords.get("offers", [])
	for i in range(offers.size()):
		var o: Dictionary = offers[i]
		var oc := PanelContainer.new()
		oc.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 12, 1))
		var ohb := HBoxContainer.new()
		ohb.add_theme_constant_override("separation", 12)
		oc.add_child(ohb)
		var ol := Label.new()
		ol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ol.text = "%s · +%s" % [_order_text(o), V2Palette.fmt_rub(int(o.get("reward", 160)))]
		V2Palette.style_label(ol, V2Palette.PAPER, "body")
		ohb.add_child(ol)
		var sw := Button.new()
		sw.custom_minimum_size = Vector2(140, 44)
		sw.text = V2Loc.t("ord_swap_btn")
		sw.name = "BtnSwapOrder%d" % i
		V2Palette.style_button(sw, "secondary", "small", true)
		var idx: int = i
		sw.pressed.connect(func(): V2State.swap_order(idx))
		ohb.add_child(sw)
		_body.add_child(oc)

	# 777 Token Explanation Card (separate from rubles!)
	var cc: int = int(ords.get("completed_count", 0))
	var tc := PanelContainer.new()
	tc.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.NIGHT_DEEP, V2Palette.CYAN if V2State.is_777_unlocked() else V2Palette.EDGE, 14, 2))
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 6)
	tc.add_child(tv)
	var th := Label.new()
	th.text = V2Loc.tf("ord_tok_hdr", [V2State.get_tokens_777()])
	V2Palette.style_label(th, V2Palette.CYAN, "body", true)
	tv.add_child(th)
	var td := Label.new()
	td.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if V2State.is_777_unlocked():
		td.text = V2Loc.tf("ord_tok_desc", [cc % 2])
	else:
		td.text = V2Loc.tf("ord_tok_locked", [mini(2, cc)])
	V2Palette.style_label(td, V2Palette.PAPER_MUTED, "small")
	tv.add_child(td)
	_body.add_child(tc)

	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 900.0)
	var ph: float = minf(vs.y - 24.0, 640.0)
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

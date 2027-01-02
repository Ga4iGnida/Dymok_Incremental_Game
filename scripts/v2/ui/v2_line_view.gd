class_name V2LineView
extends Control

signal request_close
signal pulled_to_desk

var _panel: PanelContainer
var _title_lbl: Label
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

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 12)
	sc.add_child(_body)

func _refresh() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = V2Loc.t("line_title")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()

	# Flow Banner & Rule Toggle
	var fc := PanelContainer.new()
	fc.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN, 12, 2))
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 8)
	fc.add_child(fv)
	var fl := Label.new()
	fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fl.text = V2Loc.t("line_flow_hdr")
	V2Palette.style_label(fl, V2Palette.CYAN, "small", true)
	fv.add_child(fl)

	if V2State.has_gear("feeder"):
		var sm: Dictionary = V2State.get_shiftmate()
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 12)
		fv.add_child(rh)
		var rl := Label.new()
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.text = V2Loc.t("line_rule_auto" if bool(sm.get("enabled", true)) else "line_rule_off")
		V2Palette.style_label(rl, V2Palette.PAPER, "body")
		rh.add_child(rl)
		var tb := Button.new()
		tb.custom_minimum_size = Vector2(140, 44)
		tb.text = V2Loc.t("sm_toggle_on" if bool(sm.get("enabled", true)) else "sm_toggle_off")
		V2Palette.style_button(tb, "accent" if bool(sm.get("enabled", true)) else "secondary", "small", true)
		tb.pressed.connect(func(): V2State.toggle_shiftmate())
		rh.add_child(tb)
		var st_lbl := Label.new()
		st_lbl.text = V2Loc.t(String(sm.get("status_key", "sm_idle")))
		if String(sm.get("status_key", "")) == "sm_working":
			var pct: int = clampi(int(round(float(sm.get("progress", 0.0)) / maxf(1.0, float(sm.get("duration", 8.0))) * 100.0)), 0, 100)
			st_lbl.text = V2Loc.tf("sm_working", [int(sm.get("reserved_units", 3)), pct])
		V2Palette.style_label(st_lbl, V2Palette.AMBER, "small")
		fv.add_child(st_lbl)
	else:
		var nf := Label.new()
		nf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nf.text = V2Loc.t("line_no_feeder")
		V2Palette.style_label(nf, V2Palette.PAPER_MUTED, "small")
		fv.add_child(nf)
	_body.add_child(fc)

	# Next 3 Queue Forecast
	var qh := Label.new()
	qh.text = V2Loc.t("line_queue_hdr")
	V2Palette.style_label(qh, V2Palette.AMBER, "body", true)
	_body.add_child(qh)
	var fc_list: Array = V2State.get_queue_forecast()
	if fc_list.is_empty():
		var qe := Label.new()
		qe.text = V2Loc.t("goal_reload")
		V2Palette.style_label(qe, V2Palette.PAPER_MUTED, "small")
		_body.add_child(qe)
	for entry in fc_list:
		var b: Dictionary = entry["batch"]
		var it: Dictionary = V2Catalog.get_item(String(b.get("item_id", "clean_pack")))
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 10, 1))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		var bl := Label.new()
		bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.text = "%s · %s (%d)" % [String(b.get("carrier", "L")), V2Loc.pick(String(it["ru"]), String(it["en"])), int(b.get("units", 3))]
		V2Palette.style_label(bl, V2Palette.PAPER, "small")
		h.add_child(bl)
		var fl2 := Label.new()
		fl2.text = V2Loc.t(String(entry["fc_key"]))
		V2Palette.style_label(fl2, V2Palette.CYAN if String(entry["fc_key"]) == "line_fc_take" else V2Palette.AMBER, "small", true)
		h.add_child(fl2)
		_body.add_child(row)

	# 3-slot Exception Tray
	var tray: Array = V2State.get_exception_tray()
	var th := Label.new()
	th.text = V2Loc.tf("line_tray_hdr", [tray.size()])
	V2Palette.style_label(th, V2Palette.CORAL if not tray.is_empty() else V2Palette.PAPER, "body", true)
	_body.add_child(th)
	if tray.is_empty():
		var te := Label.new()
		te.text = V2Loc.t("line_tray_empty")
		V2Palette.style_label(te, V2Palette.PAPER_MUTED, "small")
		_body.add_child(te)
	for tb_v in tray:
		var tb2: Dictionary = tb_v
		var it2: Dictionary = V2Catalog.get_item(String(tb2.get("item_id", "006")))
		var tr := PanelContainer.new()
		tr.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CORAL, 10, 1))
		var thb := HBoxContainer.new()
		thb.add_theme_constant_override("separation", 10)
		tr.add_child(thb)
		var tl := Label.new()
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.text = "%s · %s" % [String(tb2.get("carrier", "F")), V2Loc.pick(String(it2["ru"]), String(it2["en"]))]
		V2Palette.style_label(tl, V2Palette.PAPER, "small")
		thb.add_child(tl)
		var pull := Button.new()
		pull.custom_minimum_size = Vector2(150, 42)
		pull.text = V2Loc.t("line_take_tray")
		pull.disabled = not V2State.get_active_batch().is_empty()
		V2Palette.style_button(pull, "primary", "small", true)
		var bid: String = String(tb2.get("batch_id", ""))
		pull.pressed.connect(func():
			if V2State.select_batch(bid):
				pulled_to_desk.emit()
		)
		thb.add_child(pull)
		_body.add_child(tr)

	# Built-in Shredder (no scrap currency!)
	var cartons: Array = V2State.get_empty_cartons()
	var sc := PanelContainer.new()
	sc.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.NIGHT_DEEP, V2Palette.EDGE, 14, 2))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 8)
	sc.add_child(sv)
	var sh := Label.new()
	sh.text = V2Loc.tf("line_shred_hdr", [cartons.size()])
	V2Palette.style_label(sh, V2Palette.AMBER, "body", true)
	sv.add_child(sh)
	var ss := Label.new()
	ss.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ss.text = V2Loc.t("line_shred_sub" if not cartons.is_empty() else "line_shred_empty")
	V2Palette.style_label(ss, V2Palette.PAPER_MUTED, "small")
	sv.add_child(ss)
	var sb_row := HBoxContainer.new()
	sb_row.add_theme_constant_override("separation", 12)
	var bi := Button.new()
	bi.name = "BtnShredInspect"
	bi.custom_minimum_size = Vector2(210, 44)
	bi.text = V2Loc.t("line_shred_inspect")
	bi.disabled = cartons.is_empty()
	V2Palette.style_button(bi, "accent", "small", true)
	bi.pressed.connect(func(): V2State.shred_inspect_next())
	sb_row.add_child(bi)
	var bc := Button.new()
	bc.name = "BtnShredClear"
	bc.custom_minimum_size = Vector2(180, 44)
	bc.text = V2Loc.t("line_shred_clear")
	bc.disabled = cartons.is_empty()
	V2Palette.style_button(bc, "secondary", "small", true)
	bc.pressed.connect(func(): V2State.shred_clear_all())
	sb_row.add_child(bc)
	sv.add_child(sb_row)
	_body.add_child(sc)

	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 960.0)
	var ph: float = minf(vs.y - 24.0, 660.0)
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

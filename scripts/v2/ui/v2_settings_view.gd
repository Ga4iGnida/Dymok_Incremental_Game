class_name V2SettingsView
extends Control

signal request_close

var _cat: String = "read" # "read" | "controls" | "audio" | "access" | "save"
var _panel: PanelContainer
var _title_lbl: Label
var _btn_back: Button
var _cat_btns: Dictionary = {}
var _body: VBoxContainer
var _reset_armed: bool = false
var _status_msg: String = ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 12
	_build()
	resized.connect(_layout)
	V2State.settings_changed.connect(_refresh)
	V2State.state_changed.connect(_refresh)
	V2State.save_error.connect(_on_save_error)
	_refresh()
	_layout()
	call_deferred("_layout")

func _on_save_error(msg: String) -> void:
	_status_msg = msg
	_refresh()

func _exit_tree() -> void:
	if V2State.settings_changed.is_connected(_refresh):
		V2State.settings_changed.disconnect(_refresh)
	if V2State.state_changed.is_connected(_refresh):
		V2State.state_changed.disconnect(_refresh)
	if V2State.save_error.is_connected(_on_save_error):
		V2State.save_error.disconnect(_on_save_error)

func _build() -> void:
	# Compact centered modal over dimmed room backdrop (no giant empty fullscreen box!)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09, 0.82)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 18, 2))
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
	_btn_back.custom_minimum_size = Vector2(116, 44)
	_btn_back.pressed.connect(func():
		_reset_armed = false
		request_close.emit()
	)
	top.add_child(_btn_back)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	v.add_child(split)

	# Left category rail
	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(190, 0)
	rail.add_theme_constant_override("separation", 8)
	split.add_child(rail)
	for cid in ["read", "controls", "audio", "access", "save"]:
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(0, 44)
		cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var c := String(cid)
		cb.pressed.connect(func():
			_cat = c
			_reset_armed = false
			V2Audio.play("ui_click")
			_refresh()
		)
		rail.add_child(cb)
		_cat_btns[c] = cb

	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(sc)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 12)
	sc.add_child(_body)

func _clear_body() -> void:
	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()

func _add_row_toggle(label_txt: String, val_txt: String, on_press: Callable, variant: String = "secondary") -> Button:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = label_txt
	V2Palette.style_label(l, V2Palette.PAPER, "body")
	h.add_child(l)
	var b := Button.new()
	b.custom_minimum_size = Vector2(200, 44)
	b.text = val_txt
	V2Palette.style_button(b, variant, "small", true)
	b.pressed.connect(on_press)
	h.add_child(b)
	_body.add_child(h)
	return b

func _refresh() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = V2Loc.t("set_title")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")
	for cid in _cat_btns.keys():
		var cb := _cat_btns[cid] as Button
		cb.text = V2Loc.t("set_cat_" + String(cid))
		V2Palette.style_button(cb, "tab_active" if String(cid) == _cat else "secondary", "small", String(cid) == _cat)

	_clear_body()
	match _cat:
		"read":
			_add_row_toggle(V2Loc.t("set_lang"), "Русский" if V2Loc.lang == "ru" else "English", func():
				V2State.update_setting("lang", "en" if V2Loc.lang == "ru" else "ru")
			)
			_add_row_toggle(V2Loc.t("set_font"), V2Loc.t("font_pixel" if V2Palette.font_mode == "pixel" else "font_smooth"), func():
				V2State.update_setting("font_mode", "smooth" if V2Palette.font_mode == "pixel" else "pixel")
			, "accent")
			var sc_row := HBoxContainer.new()
			sc_row.add_theme_constant_override("separation", 8)
			var sl := Label.new()
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl.text = V2Loc.t("scale_label")
			V2Palette.style_label(sl, V2Palette.PAPER, "body")
			sc_row.add_child(sl)
			for sv in [1.0, 1.25, 1.5]:
				var sb := Button.new()
				sb.custom_minimum_size = Vector2(82, 44)
				sb.text = "%d%%" % int(round(sv * 100.0))
				var v_sc: float = sv
				V2Palette.style_button(sb, "tab_active" if is_equal_approx(V2Palette.ui_scale, sv) else "secondary", "small", true)
				sb.pressed.connect(func(): V2State.update_setting("ui_scale", v_sc))
				sc_row.add_child(sb)
			_body.add_child(sc_row)
			var sample_card := PanelContainer.new()
			sample_card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.AMBER, 14, 2))
			var svb := VBoxContainer.new()
			svb.add_theme_constant_override("separation", 4)
			sample_card.add_child(svb)
			var sh := Label.new()
			sh.text = V2Loc.t("sample_head")
			V2Palette.style_label(sh, V2Palette.AMBER, "body", true)
			svb.add_child(sh)
			var sb_lbl := Label.new()
			sb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sb_lbl.text = V2Loc.t("sample_body")
			V2Palette.style_label(sb_lbl, V2Palette.PAPER, "small")
			svb.add_child(sb_lbl)
			_body.add_child(sample_card)
		"controls":
			var cl := Label.new()
			cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cl.text = V2Loc.t("set_ctrl_desc")
			V2Palette.style_label(cl, V2Palette.PAPER, "body")
			_body.add_child(cl)
		"audio":
			_add_row_toggle(V2Loc.t("set_mute"), "ON" if V2Audio.muted else "OFF", func():
				V2State.update_setting("muted", not V2Audio.muted)
			, "danger" if V2Audio.muted else "secondary")
			for pair in [["set_sfx", "sfx_volume"], ["set_amb", "ambient_volume"], ["set_mus", "music_volume"]]:
				var key := String(pair[1])
				var cur_v: int = int(round(float(V2State.settings.get(key, 0.5)) * 100.0))
				_add_row_toggle(V2Loc.t(String(pair[0])), "%d%%" % cur_v, func():
					var nxt: float = float((cur_v + 25) % 125) / 100.0
					V2State.update_setting(key, nxt)
				)
		"access":
			var rm: bool = bool(V2State.settings.get("reduced_motion", false))
			_add_row_toggle(V2Loc.t("set_reduced"), "ON" if rm else "OFF", func():
				V2State.update_setting("reduced_motion", not rm)
			, "tab_active" if rm else "secondary")
			var hc: bool = bool(V2State.settings.get("high_contrast", false))
			_add_row_toggle(V2Loc.t("set_contrast"), "ON" if hc else "OFF", func():
				V2State.update_setting("high_contrast", not hc)
			, "tab_active" if hc else "secondary")
		"save":
			var info := Label.new()
			info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.text = _status_msg if _status_msg != "" else V2Loc.tf("set_save_ok", [int(V2State.profile.get("revision", 0))])
			V2Palette.style_label(info, V2Palette.CORAL if _status_msg != "" else V2Palette.CYAN, "body")
			_body.add_child(info)
			var b_row := HBoxContainer.new()
			b_row.add_theme_constant_override("separation", 10)
			var bexp := Button.new()
			bexp.custom_minimum_size = Vector2(180, 44)
			bexp.text = V2Loc.t("set_export")
			V2Palette.style_button(bexp, "accent", "small", true)
			bexp.pressed.connect(func():
				V2State.export_json()
				_status_msg = ""
				_refresh()
			)
			b_row.add_child(bexp)
			var bres := Button.new()
			bres.custom_minimum_size = Vector2(220, 44)
			bres.text = V2Loc.t("set_reset_confirm" if _reset_armed else "set_reset")
			V2Palette.style_button(bres, "danger", "small", true)
			bres.pressed.connect(func():
				if not _reset_armed:
					_reset_armed = true
					_refresh()
				else:
					_reset_armed = false
					V2State.reset_night()
					_refresh()
			)
			b_row.add_child(bres)
			_body.add_child(b_row)
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 900.0)
	var ph: float = minf(vs.y - 24.0, 560.0)
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

class_name SettingsView
extends Control

signal request_back

var _title: Label
var _stats: Label
var _hotkeys: Label
var _btn_lang: Button
var _btn_sound: Button
var _btn_motion: Button
var _btn_scale: Button
var _btn_save: Button
var _btn_back: Button
var _btn_exp: Button
var _btn_copy: Button
var _btn_imp: Button
var _btn_reset: Button
var _vol_lbl: Label
var _vol_slider: HSlider
var _mus_lbl: Label
var _mus_slider: HSlider
var _amb_lbl: Label
var _amb_slider: HSlider
var _vol_test: Button
var _btn_dl: Button
var _btn_ul: Button
var _web_file_cb = null
var _last_ul_rect_key: String = ""
var _msg: Label
var _msg_key: String = ""
var _msg_col: Color = Palette.GOLD
var _json_box: TextEdit
var _confirm_layer: Control
var _confirm_title: Label
var _confirm_body: Label
var _confirm_ok: Button
var _confirm_cancel: Button
var _confirm_mode: String = "" # "import" | "reset"
var _pending_import_raw: String = ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Palette.BG_DEEP
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.position = Vector2(160, 62)
	panel.size = Vector2(960, 632)
	panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.STEEL_LT, 18, 6))
	add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	v.add_child(hdr)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(130, 36)
	_btn_back.pressed.connect(func(): request_back.emit())
	hdr.add_child(_btn_back)

	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_title, Palette.GOLD, 20, true)
	hdr.add_child(_title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(130, 0)
	hdr.add_child(spacer)

	_stats = Label.new()
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_stats, Palette.TOXIC, 14)
	v.add_child(_stats)

	var row1 := HBoxContainer.new()
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	row1.add_theme_constant_override("separation", 10)
	v.add_child(row1)

	_btn_lang = Button.new()
	_btn_lang.custom_minimum_size = Vector2(200, 40)
	_btn_lang.clip_text = true
	_btn_lang.pressed.connect(func(): GameState.toggle_lang())
	row1.add_child(_btn_lang)

	_btn_sound = Button.new()
	_btn_sound.custom_minimum_size = Vector2(180, 40)
	_btn_sound.clip_text = true
	_btn_sound.pressed.connect(func(): GameState.toggle_mute())
	row1.add_child(_btn_sound)

	_btn_motion = Button.new()
	_btn_motion.custom_minimum_size = Vector2(240, 40)
	_btn_motion.clip_text = true
	_btn_motion.pressed.connect(func():
		GameState.set_reduced_motion(not GameState.is_reduced_motion())
		AudioSynth.play("tab", 1.0, -9.0)
	)
	row1.add_child(_btn_motion)

	_btn_scale = Button.new()
	_btn_scale.custom_minimum_size = Vector2(140, 40)
	_btn_scale.clip_text = true
	_btn_scale.pressed.connect(func():
		var cur_s: float = float(GameState.settings.get("ui_scale", 1.0))
		var nxt_s: float = 1.25 if cur_s < 1.15 else (1.5 if cur_s < 1.4 else 1.0)
		GameState.set_ui_scale(nxt_s)
		AudioSynth.play("tab", 1.05, -9.0)
	)
	row1.add_child(_btn_scale)

	_btn_save = Button.new()
	_btn_save.custom_minimum_size = Vector2(170, 40)
	_btn_save.clip_text = true
	_btn_save.pressed.connect(func():
		var saved: bool = GameState.save_now()
		_set_msg("set_saved" if saved else ("set_save_locked" if GameState.save_locked else "set_save_failed"), Palette.TOXIC if saved else Palette.RED_LT)
		AudioSynth.play("buy" if saved else "error", 1.0, -7.0)
	)
	row1.add_child(_btn_save)

	var vol_row := HBoxContainer.new()
	vol_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vol_row.add_theme_constant_override("separation", 14)
	v.add_child(vol_row)

	_vol_lbl = Label.new()
	_vol_lbl.custom_minimum_size = Vector2(220, 0)
	Palette.style_label(_vol_lbl, Palette.PAPER_LT, 14)
	vol_row.add_child(_vol_lbl)

	_vol_slider = HSlider.new()
	_vol_slider.min_value = 0.0
	_vol_slider.max_value = 100.0
	_vol_slider.step = 5.0
	_vol_slider.custom_minimum_size = Vector2(320, 26)
	_vol_slider.value = float(GameState.settings.get("sfx_volume", 0.75)) * 100.0
	_vol_slider.value_changed.connect(func(val: float):
		GameState.set_sfx_volume(val / 100.0, false)
		_vol_lbl.text = Loc.tf("sfx_vol", [int(round(val))])
	)
	_vol_slider.drag_ended.connect(func(_ch: bool):
		GameState.set_sfx_volume(_vol_slider.value / 100.0, true)
	)
	vol_row.add_child(_vol_slider)

	_vol_test = Button.new()
	_vol_test.custom_minimum_size = Vector2(120, 32)
	Palette.style_button(_vol_test, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 12)
	_vol_test.pressed.connect(func(): AudioSynth.play("note_chime", 1.0, -7.0))
	vol_row.add_child(_vol_test)

	var mus_row := HBoxContainer.new()
	mus_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mus_row.add_theme_constant_override("separation", 14)
	v.add_child(mus_row)

	_mus_lbl = Label.new()
	_mus_lbl.custom_minimum_size = Vector2(220, 0)
	Palette.style_label(_mus_lbl, Palette.PAPER_LT, 13)
	mus_row.add_child(_mus_lbl)

	_mus_slider = HSlider.new()
	_mus_slider.min_value = 0.0
	_mus_slider.max_value = 100.0
	_mus_slider.step = 5.0
	_mus_slider.custom_minimum_size = Vector2(260, 22)
	_mus_slider.value = float(GameState.settings.get("music_volume", 0.55)) * 100.0
	_mus_slider.value_changed.connect(func(val: float):
		GameState.set_music_volume(val / 100.0, false)
		_mus_lbl.text = Loc.tf("music_vol", [int(round(val))])
	)
	_mus_slider.drag_ended.connect(func(_ch: bool):
		GameState.set_music_volume(_mus_slider.value / 100.0, true)
	)
	mus_row.add_child(_mus_slider)

	_amb_lbl = Label.new()
	_amb_lbl.custom_minimum_size = Vector2(160, 0)
	Palette.style_label(_amb_lbl, Palette.PAPER_LT, 13)
	mus_row.add_child(_amb_lbl)

	_amb_slider = HSlider.new()
	_amb_slider.min_value = 0.0
	_amb_slider.max_value = 100.0
	_amb_slider.step = 5.0
	_amb_slider.custom_minimum_size = Vector2(180, 22)
	_amb_slider.value = float(GameState.settings.get("ambient_volume", 0.60)) * 100.0
	_amb_slider.value_changed.connect(func(val: float):
		GameState.set_ambient_volume(val / 100.0, false)
		_amb_lbl.text = Loc.tf("amb_vol", [int(round(val))])
	)
	_amb_slider.drag_ended.connect(func(_ch: bool):
		GameState.set_ambient_volume(_amb_slider.value / 100.0, true)
	)
	mus_row.add_child(_amb_slider)

	_json_box = TextEdit.new()
	_json_box.custom_minimum_size = Vector2(0, 148)
	_json_box.placeholder_text = Loc.t("set_json_placeholder")
	_json_box.add_theme_font_override("font", Palette.get_ui_font())
	_json_box.add_theme_font_size_override("font_size", 13)
	_json_box.add_theme_color_override("font_color", Palette.PAPER_LT)
	_json_box.add_theme_stylebox_override("normal", Palette.make_panel(Palette.BG_DEEP, Palette.STEEL, 8, 0))
	v.add_child(_json_box)

	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 10)
	v.add_child(row2)

	_btn_exp = Button.new()
	_btn_exp.custom_minimum_size = Vector2(190, 40)
	_btn_exp.pressed.connect(func():
		var txt: String = GameState.export_save()
		_json_box.text = txt
		_set_msg("set_exported_box", Palette.CYAN)
		AudioSynth.play("coin", 1.1, -6.0)
	)
	row2.add_child(_btn_exp)

	_btn_copy = Button.new()
	_btn_copy.custom_minimum_size = Vector2(170, 40)
	_btn_copy.pressed.connect(func():
		if _json_box.text.strip_edges() == "":
			_json_box.text = GameState.export_save()
		DisplayServer.clipboard_set(_json_box.text)
		# Honest status: clipboard can be blocked on headless/browser contexts (S6)
		var clip: String = DisplayServer.clipboard_get()
		if clip == _json_box.text and clip != "":
			_set_msg("set_copied", Palette.TOXIC)
		else:
			_set_msg("set_copy_manual", Palette.GOLD)
		AudioSynth.play("coin", 1.0, -8.0)
	)
	row2.add_child(_btn_copy)

	_btn_imp = Button.new()
	_btn_imp.custom_minimum_size = Vector2(190, 40)
	_btn_imp.pressed.connect(_on_import_clicked)
	row2.add_child(_btn_imp)

	_btn_reset = Button.new()
	_btn_reset.custom_minimum_size = Vector2(210, 40)
	_btn_reset.pressed.connect(_on_reset_clicked)
	row2.add_child(_btn_reset)

	_btn_dl = Button.new()
	_btn_dl.custom_minimum_size = Vector2(210, 38)
	Palette.style_button(_btn_dl, Palette.MAT, Palette.CYAN, Palette.WHITE, 12)
	_btn_dl.pressed.connect(func():
		var raw: PackedByteArray = GameState.export_save().to_utf8_buffer()
		if OS.has_feature("web"):
			JavaScriptBridge.download_buffer(raw, "dymok_save.json", "application/json")
			_set_msg("set_downloaded", Palette.CYAN)
	)

	_btn_ul = Button.new()
	_btn_ul.custom_minimum_size = Vector2(210, 38)
	Palette.style_button(_btn_ul, Palette.MAT, Palette.GOLD, Palette.WHITE, 12)
	_btn_ul.pressed.connect(func():
		if OS.has_feature("web"):
			if _web_file_cb == null:
				_web_file_cb = JavaScriptBridge.create_callback(_on_web_file_loaded)
			var win = JavaScriptBridge.get_interface("window")
			if win != null:
				win.dymokPickJsonFile(_web_file_cb)
	)

	var web_row := HBoxContainer.new()
	web_row.alignment = BoxContainer.ALIGNMENT_CENTER
	web_row.add_theme_constant_override("separation", 14)
	web_row.visible = OS.has_feature("web")
	web_row.add_child(_btn_dl)
	web_row.add_child(_btn_ul)
	v.add_child(web_row)

	_msg = Label.new()
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_msg, Palette.GOLD, 14)
	v.add_child(_msg)

	_hotkeys = Label.new()
	_hotkeys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hotkeys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_hotkeys, Palette.MUTED, 13)
	v.add_child(_hotkeys)

	_build_confirm_overlay()
	if OS.has_feature("web"):
		_web_file_cb = JavaScriptBridge.create_callback(_on_web_file_loaded)
		var win = JavaScriptBridge.get_interface("window")
		if win != null:
			win.dymokRegisterJsonCallback(_web_file_cb)

	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_refresh()
	)
	GameState.settings_changed.connect(_refresh)
	GameState.save_status_changed.connect(func(ok: bool, _msg_txt: String):
		if not ok:
			_set_msg("set_storage_warn" if OS.has_feature("web") else "set_save_failed", Palette.RED_LT)
	)
	GameState.run_replaced.connect(_close_confirm)
	visibility_changed.connect(func():
		if not visible:
			_close_confirm()
		_sync_web_upload_overlay()
	)
	_refresh()

func _process(_delta: float) -> void:
	if OS.has_feature("web"):
		_sync_web_upload_overlay()

func _sync_web_upload_overlay() -> void:
	if not OS.has_feature("web"):
		return
	var show_ul: bool = is_visible_in_tree() and not is_confirm_open() and _btn_ul != null and _btn_ul.is_visible_in_tree()
	var r: Rect2 = _btn_ul.get_global_rect() if show_ul else Rect2()
	var vp: Vector2 = get_viewport_rect().size
	var key: String = "%s:%d:%d:%d:%d:%d:%d" % [str(show_ul), int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y), int(vp.x), int(vp.y)]
	if key == _last_ul_rect_key:
		return
	_last_ul_rect_key = key
	if show_ul:
		JavaScriptBridge.eval("window.dymokPlaceUploadOverlay && window.dymokPlaceUploadOverlay(true, %d, %d, %d, %d);" % [int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)])
	else:
		JavaScriptBridge.eval("window.dymokPlaceUploadOverlay && window.dymokPlaceUploadOverlay(false, 0, 0, 0, 0);")

func _build_confirm_overlay() -> void:
	_confirm_layer = Control.new()
	_confirm_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_layer.visible = false
	add_child(_confirm_layer)
	_confirm_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.84)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_layer.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var card := PanelContainer.new()
	card.position = Vector2(300, 210)
	card.size = Vector2(680, 290)
	card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.GOLD, 22, 8))
	_confirm_layer.add_child(card)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 16)
	card.add_child(cv)

	_confirm_title = Label.new()
	_confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_confirm_title, Palette.GOLD, 18, true)
	cv.add_child(_confirm_title)

	_confirm_body = Label.new()
	_confirm_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_confirm_body, Palette.PAPER_LT, 15)
	cv.add_child(_confirm_body)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 20)
	cv.add_child(brow)

	_confirm_cancel = Button.new()
	_confirm_cancel.custom_minimum_size = Vector2(220, 44)
	Palette.style_button(_confirm_cancel, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 14)
	_confirm_cancel.pressed.connect(_close_confirm)
	brow.add_child(_confirm_cancel)

	_confirm_ok = Button.new()
	_confirm_ok.custom_minimum_size = Vector2(240, 44)
	Palette.style_button(_confirm_ok, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 14, true)
	_confirm_ok.pressed.connect(_execute_confirm)
	brow.add_child(_confirm_ok)
	_confirm_cancel.focus_neighbor_right = _confirm_ok.get_path()
	_confirm_ok.focus_neighbor_left = _confirm_cancel.get_path()

func _on_web_file_loaded(args: Array) -> void:
	if args.is_empty():
		return
	_json_box.text = String(args[0])
	_on_import_clicked()

func _on_import_clicked() -> void:
	var preview: Dictionary = GameState.preview_import(_json_box.text)
	if not bool(preview.get("ok", false)):
		var rsn: String = String(preview.get("reason", "parse_error"))
		var key: String = "set_bad_json"
		if rsn == "empty":
			key = "set_imp_empty"
		elif rsn == "malformed":
			key = "set_imp_malformed"
		elif rsn == "foreign":
			key = "set_imp_foreign"
		elif rsn == "future_version":
			key = "set_imp_future"
		_set_msg(key, Palette.RED_LT)
		AudioSynth.play("error", 1.0, -6.0)
		return
	_pending_import_raw = _json_box.text
	_confirm_mode = "import"
	var cur: Dictionary = preview["current"]
	var cand: Dictionary = preview["summary"]
	_confirm_title.text = Loc.t("set_imp_preview_title")
	_confirm_body.text = Loc.tf("set_imp_preview_body", [
		int(cur["shift"]), Palette.fmt_num(float(cur["tugriki"])), int(cur["catalog_count"]), int(cur["notes_count"]),
		int(cand["shift"]), Palette.fmt_num(float(cand["tugriki"])), int(cand["catalog_count"]), int(cand["notes_count"]),
	])
	_confirm_cancel.text = Loc.t("set_cancel")
	_confirm_ok.text = Loc.t("set_imp_confirm")
	Palette.style_button(_confirm_ok, Palette.MAT, Palette.GOLD, Palette.WHITE, 13, true)
	_confirm_layer.visible = true
	_sync_web_upload_overlay()
	_confirm_cancel.grab_focus()
	AudioSynth.play("audit", 1.0, -8.0)

func _on_reset_clicked() -> void:
	_confirm_mode = "reset"
	_confirm_title.text = Loc.t("set_reset_title")
	_confirm_body.text = Loc.t("set_reset_body")
	_confirm_cancel.text = Loc.t("set_cancel")
	_confirm_ok.text = Loc.t("set_reset_confirm")
	Palette.style_button(_confirm_ok, Palette.RED_DK, Palette.RED_LT, Palette.WHITE, 12, true)
	_confirm_layer.visible = true
	_sync_web_upload_overlay()
	_confirm_cancel.grab_focus()
	AudioSynth.play("audit", 1.0, -6.0)

func _execute_confirm() -> void:
	var mode: String = _confirm_mode
	var raw: String = _pending_import_raw
	_close_confirm()
	if mode == "import":
		if GameState.import_save(raw):
			_set_msg("set_imported", Palette.TOXIC)
			if not AudioSynth.muted:
				AudioSynth.play("buy", 1.0, -7.0)
		else:
			_set_msg("set_save_failed", Palette.RED_LT)
			AudioSynth.play("error", 1.0, -6.0)
	elif mode == "reset":
		if GameState.wipe_all():
			_json_box.text = ""
			_set_msg("set_saved", Palette.TOXIC)
		else:
			_set_msg("set_save_failed", Palette.RED_LT)
			AudioSynth.play("error", 1.0, -6.0)

func _set_msg(key: String, col: Color) -> void:
	_msg_key = key
	_msg_col = col
	if _msg != null:
		_msg.text = Loc.t(key)
		_msg.add_theme_color_override("font_color", col)

func _close_confirm() -> void:
	_confirm_mode = ""
	_pending_import_raw = ""
	if _confirm_layer != null:
		_confirm_layer.visible = false
	_sync_web_upload_overlay()

func is_confirm_open() -> bool:
	return _confirm_layer != null and _confirm_layer.visible

func close_confirm() -> void:
	_close_confirm()

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

func _refresh() -> void:
	_title.text = Loc.t("set_title")
	_btn_back.text = Loc.t("set_back")
	_btn_lang.text = Loc.t("set_lang")
	_btn_sound.text = Loc.t("set_sound_off") if AudioSynth.muted else Loc.t("set_sound_on")
	_btn_motion.text = Loc.t("set_motion_off") if GameState.is_reduced_motion() else Loc.t("set_motion_on")
	if _btn_scale != null:
		_btn_scale.text = Loc.tf("set_ui_scale", [int(round(float(GameState.settings.get("ui_scale", 1.0)) * 100.0))])
		Palette.style_button(_btn_scale, Palette.CONCRETE, Palette.GOLD, Palette.WHITE, 12)
	_btn_save.text = Loc.t("set_save_now")
	_btn_exp.text = Loc.t("set_export")
	_btn_copy.text = Loc.t("set_copy")
	_btn_imp.text = Loc.t("set_import")
	_btn_reset.text = Loc.t("set_reset")
	Palette.style_button(_btn_back, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	Palette.style_button(_btn_lang, Palette.CONCRETE, Palette.NICOTINE, Palette.WHITE, 13)
	Palette.style_button(_btn_sound, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	Palette.style_button(_btn_motion, Palette.MAT if GameState.is_reduced_motion() else Palette.CONCRETE, Palette.CYAN if GameState.is_reduced_motion() else Palette.STEEL_LT, Palette.WHITE, 12)
	Palette.style_button(_btn_save, Palette.MAT, Palette.TOXIC, Palette.WHITE, 13)
	Palette.style_button(_btn_exp, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 13)
	Palette.style_button(_btn_copy, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 12)
	Palette.style_button(_btn_imp, Palette.CONCRETE, Palette.GOLD, Palette.WHITE, 13)
	Palette.style_button(_btn_reset, Palette.RED_DK, Palette.RED_LT, Palette.WHITE, 12)
	var secs: int = int(float(GameState.data.get("total_playtime", 0.0)))
	var ts: String = "%02d:%02d" % [secs / 60, secs % 60]
	_stats.text = Loc.tf("set_stats", [
		int(GameState.data["shift"]),
		int(GameState.data["opened_count"]),
		int(GameState.data["prestige"]),
		ts,
	])
	if _vol_slider != null:
		var pct: int = int(round(float(GameState.settings.get("sfx_volume", 0.75)) * 100.0))
		_vol_slider.set_value_no_signal(float(pct))
		_vol_lbl.text = Loc.tf("sfx_vol", [pct])
		_vol_test.text = Loc.t("vol_test")
	if _mus_slider != null:
		var mpct: int = int(round(float(GameState.settings.get("music_volume", 0.55)) * 100.0))
		_mus_slider.set_value_no_signal(float(mpct))
		_mus_lbl.text = Loc.tf("music_vol", [mpct])
	if _amb_slider != null:
		var apct: int = int(round(float(GameState.settings.get("ambient_volume", 0.60)) * 100.0))
		_amb_slider.set_value_no_signal(float(apct))
		_amb_lbl.text = Loc.tf("amb_vol", [apct])
	if _btn_dl != null:
		_btn_dl.text = Loc.t("set_download_web")
	if _btn_ul != null:
		_btn_ul.text = Loc.t("set_upload_web")
	_hotkeys.text = Loc.t("set_hotkeys_ext")
	if _json_box != null:
		_json_box.placeholder_text = Loc.t("set_json_placeholder")
	if GameState.save_locked:
		_msg.text = Loc.t("set_save_locked")
		_msg.add_theme_color_override("font_color", Palette.RED_LT)
	elif _msg_key != "":
		_msg.text = Loc.t(_msg_key)
		_msg.add_theme_color_override("font_color", _msg_col)
	if _confirm_layer != null and _confirm_layer.visible:
		_confirm_cancel.text = Loc.t("set_cancel")
		if _confirm_mode == "reset":
			_confirm_title.text = Loc.t("set_reset_title")
			_confirm_body.text = Loc.t("set_reset_body")
			_confirm_ok.text = Loc.t("set_reset_confirm")
		elif _confirm_mode == "import":
			_confirm_title.text = Loc.t("set_imp_preview_title")
			_confirm_ok.text = Loc.t("set_imp_confirm")

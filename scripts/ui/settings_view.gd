class_name SettingsView
extends Control

var _title: Label
var _stats: Label
var _hotkeys: Label
var _btn_lang: Button
var _btn_sound: Button
var _btn_save: Button
var _btn_exp: Button
var _btn_imp: Button
var _btn_reset: Button
var _vol_lbl: Label
var _vol_slider: HSlider
var _vol_test: Button
var _msg: Label
var _json_box: TextEdit
var _reset_armed: bool = false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Palette.BG_DEEP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var panel := PanelContainer.new()
	panel.position = Vector2(210, 86)
	panel.size = Vector2(860, 580)
	panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.STEEL_LT, 20, 6))
	add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_title, Palette.GOLD, 20, true)
	v.add_child(_title)

	_stats = Label.new()
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_stats, Palette.TOXIC, 15)
	v.add_child(_stats)

	var row1 := HBoxContainer.new()
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	row1.add_theme_constant_override("separation", 14)
	v.add_child(row1)

	_btn_lang = Button.new()
	_btn_lang.custom_minimum_size = Vector2(220, 42)
	_btn_lang.pressed.connect(func(): GameState.toggle_lang())
	row1.add_child(_btn_lang)

	_btn_sound = Button.new()
	_btn_sound.custom_minimum_size = Vector2(220, 42)
	_btn_sound.pressed.connect(func(): GameState.toggle_mute())
	row1.add_child(_btn_sound)

	_btn_save = Button.new()
	_btn_save.custom_minimum_size = Vector2(220, 42)
	_btn_save.pressed.connect(func():
		_msg.text = Loc.t("set_saved") if GameState.save_now() else Loc.t("set_save_failed")
		AudioSynth.play("buy", 1.0, -7.0)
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
	_vol_slider.custom_minimum_size = Vector2(300, 26)
	_vol_slider.value = float(GameState.data.get("sfx_volume", 0.75)) * 100.0
	_vol_slider.value_changed.connect(func(val: float):
		GameState.set_sfx_volume(val / 100.0)
		_vol_lbl.text = Loc.tf("sfx_vol", [int(round(val))])
	)
	vol_row.add_child(_vol_slider)

	_vol_test = Button.new()
	_vol_test.custom_minimum_size = Vector2(120, 32)
	Palette.style_button(_vol_test, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 12)
	_vol_test.pressed.connect(func(): AudioSynth.play("note_chime", 1.0, -7.0))
	vol_row.add_child(_vol_test)

	_json_box = TextEdit.new()
	_json_box.custom_minimum_size = Vector2(0, 190)
	_json_box.placeholder_text = "{ JSON save data }"
	_json_box.add_theme_font_override("font", Palette.get_ui_font())
	_json_box.add_theme_font_size_override("font_size", 13)
	_json_box.add_theme_color_override("font_color", Palette.PAPER_LT)
	_json_box.add_theme_stylebox_override("normal", Palette.make_panel(Palette.BG_DEEP, Palette.STEEL, 8, 0))
	v.add_child(_json_box)

	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 14)
	v.add_child(row2)

	_btn_exp = Button.new()
	_btn_exp.custom_minimum_size = Vector2(220, 42)
	_btn_exp.pressed.connect(func():
		var txt := GameState.export_save()
		_json_box.text = txt
		DisplayServer.clipboard_set(txt)
		_msg.text = Loc.t("set_exported")
		AudioSynth.play("coin", 1.1, -6.0)
	)
	row2.add_child(_btn_exp)

	_btn_imp = Button.new()
	_btn_imp.custom_minimum_size = Vector2(220, 42)
	_btn_imp.pressed.connect(func():
		if GameState.import_save(_json_box.text):
			_msg.text = Loc.t("set_imported")
			AudioSynth.play("open_thaumiel", 1.0, -5.0)
		else:
			_msg.text = Loc.t("set_bad_json")
			AudioSynth.play("error", 1.0, -6.0)
	)
	row2.add_child(_btn_imp)

	_btn_reset = Button.new()
	_btn_reset.custom_minimum_size = Vector2(240, 42)
	_btn_reset.pressed.connect(func():
		if not _reset_armed:
			_reset_armed = true
			_btn_reset.text = Loc.t("set_reset_confirm")
			AudioSynth.play("audit", 1.0, -6.0)
		else:
			_reset_armed = false
			GameState.wipe_all()
			_json_box.text = ""
			_msg.text = Loc.t("set_saved")
	)
	row2.add_child(_btn_reset)

	_msg = Label.new()
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_msg, Palette.GOLD, 15)
	v.add_child(_msg)

	_hotkeys = Label.new()
	_hotkeys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hotkeys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_hotkeys, Palette.MUTED, 14)
	v.add_child(_hotkeys)

	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	_title.text = Loc.t("set_title")
	_btn_lang.text = Loc.t("set_lang")
	_btn_sound.text = Loc.t("set_sound_off") if AudioSynth.muted else Loc.t("set_sound_on")
	_btn_save.text = Loc.t("set_save_now")
	_btn_exp.text = Loc.t("set_export")
	_btn_imp.text = Loc.t("set_import")
	if not _reset_armed:
		_btn_reset.text = Loc.t("set_reset")
	Palette.style_button(_btn_lang, Palette.CONCRETE, Palette.NICOTINE, Palette.WHITE, 13)
	Palette.style_button(_btn_sound, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	Palette.style_button(_btn_save, Palette.MAT, Palette.TOXIC, Palette.WHITE, 13)
	Palette.style_button(_btn_exp, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 13)
	Palette.style_button(_btn_imp, Palette.CONCRETE, Palette.GOLD, Palette.WHITE, 13)
	Palette.style_button(_btn_reset, Palette.RED_DK, Palette.RED_LT, Palette.WHITE, 12)
	var secs := int(float(GameState.data.get("total_playtime", 0.0)))
	var ts := "%02d:%02d" % [secs / 60, secs % 60]
	_stats.text = Loc.tf("set_stats", [
		int(GameState.data["shift"]),
		int(GameState.data["opened_count"]),
		int(GameState.data["prestige"]),
		ts,
	])
	if _vol_slider != null:
		var pct: int = int(round(float(GameState.data.get("sfx_volume", 0.75)) * 100.0))
		_vol_slider.set_value_no_signal(float(pct))
		_vol_lbl.text = Loc.tf("sfx_vol", [pct])
		_vol_test.text = Loc.t("vol_test")
	_hotkeys.text = Loc.t("set_hotkeys_ext")

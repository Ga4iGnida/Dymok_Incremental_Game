class_name EndingView
extends Control

signal closed
signal prestiged

var _title: Label
var _summary: Label
var _body: Label
var _perk_a_lbl: Label
var _perk_b_lbl: Label
var _choice_box: HBoxContainer
var _post_info: Label
var _post_box: HBoxContainer
var _btn_a: Button
var _btn_b: Button
var _btn_keep: Button
var _btn_pres: Button
var _pres_confirm_box: HBoxContainer
var _pres_confirm_lbl: Label
var _btn_pres_cancel: Button
var _btn_pres_yes: Button
var _epi_box: HBoxContainer
var _btn_epi_next: Button
var _btn_epi_skip: Button
var _epi_beats: Array = []
var _epi_idx: int = 0
var _epi_ending: String = ""
var _pending_next_mult: float = 1.65

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.94)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.position = Vector2(140, 74)
	panel.size = Vector2(1000, 576)
	panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.CYAN, 24, 8))
	add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_title, Palette.CYAN, 23, true)
	v.add_child(_title)

	_summary = Label.new()
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_summary, Palette.GOLD, 13)
	v.add_child(_summary)

	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(920, 175)
	Palette.style_label(_body, Palette.PAPER_LT, 16)
	v.add_child(_body)

	_choice_box = HBoxContainer.new()
	_choice_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_choice_box.add_theme_constant_override("separation", 28)
	v.add_child(_choice_box)

	var col_a := VBoxContainer.new()
	col_a.add_theme_constant_override("separation", 6)
	_btn_a = Button.new()
	_btn_a.custom_minimum_size = Vector2(400, 68)
	Palette.style_button(_btn_a, Palette.MAT, Palette.CYAN, Palette.WHITE, 14)
	_btn_a.pressed.connect(func(): _pick("a"))
	col_a.add_child(_btn_a)
	_perk_a_lbl = Label.new()
	_perk_a_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_perk_a_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perk_a_lbl.custom_minimum_size = Vector2(400, 36)
	Palette.style_label(_perk_a_lbl, Palette.CYAN, 12)
	col_a.add_child(_perk_a_lbl)
	_choice_box.add_child(col_a)

	var col_b := VBoxContainer.new()
	col_b.add_theme_constant_override("separation", 6)
	_btn_b = Button.new()
	_btn_b.custom_minimum_size = Vector2(400, 68)
	Palette.style_button(_btn_b, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 14)
	_btn_b.pressed.connect(func(): _pick("b"))
	col_b.add_child(_btn_b)
	_perk_b_lbl = Label.new()
	_perk_b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_perk_b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perk_b_lbl.custom_minimum_size = Vector2(400, 36)
	Palette.style_label(_perk_b_lbl, Palette.GOLD, 12)
	col_b.add_child(_perk_b_lbl)
	_choice_box.add_child(col_b)

	_post_info = Label.new()
	_post_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_post_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_post_info.visible = false
	Palette.style_label(_post_info, Palette.TOXIC, 13)
	v.add_child(_post_info)

	_post_box = HBoxContainer.new()
	_post_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_post_box.add_theme_constant_override("separation", 28)
	_post_box.visible = false
	v.add_child(_post_box)

	_btn_keep = Button.new()
	_btn_keep.custom_minimum_size = Vector2(300, 52)
	Palette.style_button(_btn_keep, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 14)
	_btn_keep.pressed.connect(func():
		visible = false
		closed.emit()
	)
	_post_box.add_child(_btn_keep)

	_btn_pres = Button.new()
	_btn_pres.custom_minimum_size = Vector2(380, 52)
	Palette.style_button(_btn_pres, Palette.MAGENTA_DK, Palette.GOLD, Palette.WHITE, 14, true)
	_btn_pres.pressed.connect(func():
		_post_box.visible = false
		var cur_mult: float = GameState.get_prestige_mult()
		_pres_confirm_lbl.text = Loc.tf("end_pres_compare", [cur_mult, _pending_next_mult])
		_btn_pres_cancel.text = Loc.t("set_cancel")
		_btn_pres_yes.text = Loc.tf("end_pres_confirm_yes", [_pending_next_mult])
		_pres_confirm_box.visible = true
		_btn_pres_cancel.grab_focus()
		AudioSynth.play("audit", 1.0, -7.0)
	)
	_post_box.add_child(_btn_pres)

	_pres_confirm_box = HBoxContainer.new()
	_pres_confirm_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_pres_confirm_box.add_theme_constant_override("separation", 18)
	_pres_confirm_box.visible = false
	v.add_child(_pres_confirm_box)

	_pres_confirm_lbl = Label.new()
	Palette.style_label(_pres_confirm_lbl, Palette.GOLD, 13)
	_pres_confirm_box.add_child(_pres_confirm_lbl)

	_btn_pres_cancel = Button.new()
	_btn_pres_cancel.custom_minimum_size = Vector2(160, 46)
	Palette.style_button(_btn_pres_cancel, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 13)
	_btn_pres_cancel.pressed.connect(func():
		_pres_confirm_box.visible = false
		_post_box.visible = true
		_btn_keep.grab_focus()
	)
	_pres_confirm_box.add_child(_btn_pres_cancel)

	_btn_pres_yes = Button.new()
	_btn_pres_yes.custom_minimum_size = Vector2(260, 46)
	Palette.style_button(_btn_pres_yes, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 13, true)
	_btn_pres_yes.pressed.connect(func():
		_pres_confirm_box.visible = false
		GameState.trigger_prestige()
		visible = false
		prestiged.emit()
	)
	_pres_confirm_box.add_child(_btn_pres_yes)

	_epi_box = HBoxContainer.new()
	_epi_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_epi_box.add_theme_constant_override("separation", 18)
	_epi_box.visible = false
	v.add_child(_epi_box)

	_btn_epi_next = Button.new()
	_btn_epi_next.custom_minimum_size = Vector2(240, 48)
	Palette.style_button(_btn_epi_next, Palette.MAT, Palette.CYAN, Palette.WHITE, 13, true)
	_btn_epi_next.pressed.connect(advance_epilogue)
	_epi_box.add_child(_btn_epi_next)

	_btn_epi_skip = Button.new()
	_btn_epi_skip.custom_minimum_size = Vector2(200, 48)
	Palette.style_button(_btn_epi_skip, Palette.CONCRETE, Palette.STEEL_LT, Palette.PAPER_LT, 12)
	_btn_epi_skip.pressed.connect(skip_epilogue)
	_epi_box.add_child(_btn_epi_skip)

func open_ending() -> void:
	_title.text = Loc.t("end_title")
	_update_summary()
	var already_chosen: String = String(GameState.data.get("cycle_ending_chosen", ""))
	if already_chosen in ["a", "b"]:
		_show_post(already_chosen)
		visible = true
		return
	_body.text = Loc.t("end_intro")
	_btn_a.text = Loc.t("end_choice_a")
	_btn_b.text = Loc.t("end_choice_b")
	_perk_a_lbl.text = Loc.t("end_perk_a")
	_perk_b_lbl.text = Loc.t("end_perk_b")
	_choice_box.visible = true
	_post_info.visible = false
	_post_box.visible = false
	_pres_confirm_box.visible = false
	_epi_box.visible = false
	visible = true
	_btn_a.grab_focus()

func _update_summary() -> void:
	var c_secs: int = int(float(GameState.data.get("cycle_playtime", 0.0)))
	var t_secs: int = int(float(GameState.data.get("total_playtime", 0.0)))
	var cts: String = "%02d:%02d" % [c_secs / 60, c_secs % 60]
	var tts: String = "%02d:%02d" % [t_secs / 60, t_secs % 60]
	_summary.text = Loc.tf("end_summary_line", [
		tts,
		int(GameState.data.get("shift", 1)),
		int(GameState.data.get("opened_count", 0)),
		GameState.data.get("catalog", {}).size(),
		GameState.data.get("notes", []).size(),
	])
	if _post_box != null and _post_box.visible:
		var d_obj: int = int(GameState.last_ending_delta.get("obj", 0))
		var d_note: int = int(GameState.last_ending_delta.get("note", 0))
		_summary.text += "\n" + Loc.tf("end_delta_line", [d_obj, d_note, cts, tts])

func can_close_post() -> bool:
	return _post_box.visible

func _pick(ending_id: String) -> void:
	GameState.choose_ending(ending_id)
	_epi_ending = ending_id
	_epi_idx = 0
	if ending_id == "a":
		_epi_beats = [
			Loc.pick("06:12 · Напарник с Взлётки стучит по коаксиалу: «Держи скобу, я варю снизу».", "06:12 · Vzlyotka knocks on the coax: 'Hold the bracket, I'm welding from below.'"),
			Loc.pick("06:40 · Гул в плитке стихает. На кассе выходит акт: «бой, списано». Л. расписалась без вопросов.", "06:40 · Floor hum dies down. Register prints: 'breakage write-off'. L. signed off quietly."),
			Loc.tf("end_a_text", [int(round((1.0 + float(int(GameState.data["prestige"]) + 1) * 0.65 - 1.0) * 100.0))]),
		]
	else:
		_epi_beats = [
			Loc.pick("06:05 · Выводишь камеру на Короб-1998 и крутишь ценник ×10. Чат рвёт ленту за секунду.", "06:05 · You point the stream at Crate-1998 and flip the tag to ×10. Chat melts down instantly."),
			Loc.pick("06:33 · У двери очередь до соседнего КБ. Из «ДуюДыма» звонят с матом. ККТ выплёвывает штраф и премию одной подписью.", "06:33 · Line stretches past the corner store. DuyuDym calls furious. KKT prints a fine and a bonus on one slip."),
			Loc.tf("end_b_text", [int(round((1.0 + float(int(GameState.data["prestige"]) + 1) * 0.65 - 1.0) * 100.0))]),
		]
	_title.text = Loc.pick("ФИНАЛ A — ТИХАЯ СМЕНА", "ENDING A — QUIET SHIFT") if ending_id == "a" else Loc.pick("ФИНАЛ B — ХАЙП НА АРВИТО", "ENDING B — ARVITO HYPE")
	_title.add_theme_color_override("font_color", Palette.CYAN if ending_id == "a" else Palette.GOLD)
	_body.text = String(_epi_beats[0])
	_choice_box.visible = false
	_post_box.visible = false
	_post_info.visible = false
	_pres_confirm_box.visible = false
	_btn_epi_next.text = Loc.t("end_next_btn")
	_btn_epi_skip.text = Loc.t("end_skip_btn")
	_epi_box.visible = true
	_btn_epi_next.grab_focus()

func advance_epilogue() -> void:
	if not _epi_box.visible:
		return
	_epi_idx += 1
	if _epi_idx >= _epi_beats.size() - 1:
		_show_post(_epi_ending)
	else:
		_body.text = String(_epi_beats[_epi_idx])

func skip_epilogue() -> void:
	if _epi_box.visible:
		_show_post(_epi_ending)

func _show_post(ending_id: String) -> void:
	var next_mult: float = 1.0 + float(int(GameState.data["prestige"]) + 1) * 0.65
	_pending_next_mult = next_mult
	var bonus_pct: int = int(round((next_mult - 1.0) * 100.0))
	_title.text = Loc.pick("ФИНАЛ A — ТИХАЯ СМЕНА", "ENDING A — QUIET SHIFT") if ending_id == "a" else Loc.pick("ФИНАЛ B — ХАЙП НА АРВИТО", "ENDING B — ARVITO HYPE")
	_title.add_theme_color_override("font_color", Palette.CYAN if ending_id == "a" else Palette.GOLD)
	_body.text = Loc.tf("end_a_text" if ending_id == "a" else "end_b_text", [bonus_pct])
	var unlocked_e: Array = GameState.data.get("endings_unlocked", [])
	var e_str: String = ", ".join(unlocked_e).to_upper() if not unlocked_e.is_empty() else Loc.t("end_none")
	_post_info.text = Loc.tf("end_kept_line", [e_str, next_mult]) + "\n" + Loc.t("end_cycle_locked") + "\n" + Loc.t("end_reset_line")
	_post_info.visible = true
	_choice_box.visible = false
	_epi_box.visible = false
	_pres_confirm_box.visible = false
	_btn_keep.text = Loc.t("end_keep_playing")
	_btn_pres.text = Loc.tf("end_prestige", [next_mult])
	_post_box.visible = true
	_update_summary()
	_btn_keep.grab_focus()

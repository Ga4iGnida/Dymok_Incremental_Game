class_name PerkDraftView
extends Control

signal picked
signal deferred_closed

var _header: Label
var _sub: Label
var _cards_row: HBoxContainer
var _save_err_bar: PanelContainer
var _save_err_lbl: Label
var _btn_err_retry: Button
var _btn_err_export: Button
var _btn_err_defer: Button
var _failed_perk_id: String = ""
var _mode: String = "none" # "none" | "choice" | "receipt" | "fallback"
var _last_choices: Array = []
var _last_fail_info: Dictionary = {}
var _action_btns: Array[Button] = []
var _dismiss_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.86)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_header = Label.new()
	_header.position = Vector2(140, 110)
	_header.size = Vector2(1000, 48)
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_header, Palette.GOLD, 22, true)
	add_child(_header)

	_sub = Label.new()
	_sub.position = Vector2(140, 162)
	_sub.size = Vector2(1000, 28)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_sub, Palette.TOXIC, 14)
	add_child(_sub)

	_cards_row = HBoxContainer.new()
	_cards_row.position = Vector2(160, 210)
	_cards_row.size = Vector2(960, 320)
	_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_row.add_theme_constant_override("separation", 28)
	add_child(_cards_row)

	# RC7 Blocker 1: Inline write-failure recovery bar (Retry / Export JSON / Exit to Desk)
	_save_err_bar = PanelContainer.new()
	_save_err_bar.position = Vector2(160, 548)
	_save_err_bar.size = Vector2(960, 118)
	_save_err_bar.visible = false
	_save_err_bar.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.18, 0.05, 0.06, 0.96), Palette.RED_LT, 12, 6))
	add_child(_save_err_bar)

	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 8)
	_save_err_bar.add_child(ev)

	_save_err_lbl = Label.new()
	_save_err_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_err_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_save_err_lbl, Palette.RED_LT, 13, false, 1.25)
	ev.add_child(_save_err_lbl)

	var erow := HBoxContainer.new()
	erow.alignment = BoxContainer.ALIGNMENT_CENTER
	erow.add_theme_constant_override("separation", 14)
	ev.add_child(erow)

	_btn_err_retry = Button.new()
	_btn_err_retry.custom_minimum_size = Vector2(210, 38)
	Palette.style_button(_btn_err_retry, Palette.MAT, Palette.GOLD, Palette.WHITE, 12, true, 1.20)
	_btn_err_retry.pressed.connect(func():
		if _failed_perk_id != "" and GameState.pick_perk(_failed_perk_id):
			_failed_perk_id = ""
			_save_err_bar.visible = false
			visible = false
			_mode = "none"
			_clear_cards()
			picked.emit()
		else:
			_refresh_save_err()
	)
	erow.add_child(_btn_err_retry)

	_btn_err_export = Button.new()
	_btn_err_export.custom_minimum_size = Vector2(230, 38)
	Palette.style_button(_btn_err_export, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 12, true, 1.20)
	_btn_err_export.pressed.connect(func(): GameState.export_current_json_now())
	erow.add_child(_btn_err_export)

	_btn_err_defer = Button.new()
	_btn_err_defer.custom_minimum_size = Vector2(240, 38)
	Palette.style_button(_btn_err_defer, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 12, true, 1.20)
	_btn_err_defer.pressed.connect(defer_close)
	erow.add_child(_btn_err_defer)

	GameState.lang_changed.connect(_on_lang_changed)

func _refresh_save_err() -> void:
	if _save_err_bar == null:
		return
	_save_err_lbl.text = Loc.t("save_modal_err_msg")
	_btn_err_retry.text = Loc.t("save_modal_retry")
	_btn_err_export.text = Loc.t("save_modal_export")
	_btn_err_defer.text = Loc.t("save_modal_defer")

func has_save_error() -> bool:
	return _save_err_bar != null and _save_err_bar.visible

func defer_close() -> void:
	_save_err_bar.visible = false
	_failed_perk_id = ""
	visible = false
	_mode = "none"
	_clear_cards()
	deferred_closed.emit()

func _clear_cards() -> void:
	_action_btns.clear()
	_dismiss_btn = null
	for ch in _cards_row.get_children():
		_cards_row.remove_child(ch)
		ch.queue_free()

func is_dismissible() -> bool:
	return _mode in ["receipt", "fallback"]

func dismiss() -> void:
	if not is_dismissible():
		return
	visible = false
	_mode = "none"
	_clear_cards()
	picked.emit()

func pick_by_index(idx: int) -> bool:
	if _mode != "choice" or idx < 0 or idx >= _action_btns.size():
		return false
	var btn: Button = _action_btns[idx]
	if btn != null and is_instance_valid(btn):
		btn.pressed.emit()
		return true
	return false

func _on_lang_changed() -> void:
	if not visible:
		return
	var had_err: bool = _save_err_bar != null and _save_err_bar.visible
	var prev_failed: String = _failed_perk_id
	if _mode == "choice":
		show_choices(_last_choices)
	elif _mode == "receipt":
		show_failure_receipt(_last_fail_info)
	elif _mode == "fallback":
		show_choices([])
	if had_err:
		_failed_perk_id = prev_failed
		_refresh_save_err()
		_save_err_bar.visible = true

func show_failure_receipt(info: Dictionary) -> void:
	_save_err_bar.visible = false
	_failed_perk_id = ""
	_last_fail_info = info.duplicate(true)
	_mode = "receipt"
	_clear_cards()
	_header.text = Loc.t("audit_fail_title")
	_header.add_theme_color_override("font_color", Palette.RED_LT)
	_sub.text = ""

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 250)
	card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.CONCRETE_DK, Palette.RED_LT, 20, 6))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	card.add_child(v)

	var body := Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(body, Palette.PAPER_LT, 16)
	var name_txt: String = Loc.pick(String(info.get("name_ru", "")), String(info.get("name_en", "")))
	var fines_n: int = maxi(1, int(info.get("fines", 1)))
	var fine_sum: String = Palette.fmt_num(float(info.get("fine_total", 0.0)))
	body.text = Loc.tf("audit_fail_body", [name_txt, fines_n, fine_sum])
	v.add_child(body)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(320, 46)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.text = Loc.t("audit_fail_continue")
	Palette.style_button(btn, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 13, true)
	btn.pressed.connect(dismiss)
	v.add_child(btn)
	_dismiss_btn = btn
	_cards_row.add_child(card)
	visible = true
	btn.grab_focus()

func show_choices(choices: Array) -> void:
	_save_err_bar.visible = false
	_failed_perk_id = ""
	_last_choices = choices.duplicate(true)
	_clear_cards()
	if choices.is_empty():
		_mode = "fallback"
		_header.text = Loc.t("audit_survived")
		_header.add_theme_color_override("font_color", Palette.GOLD)
		_sub.text = ""
		var fb := Button.new()
		fb.custom_minimum_size = Vector2(320, 48)
		fb.text = Loc.t("perk_empty_continue")
		Palette.style_button(fb, Palette.MAT, Palette.GOLD, Palette.WHITE, 14, true)
		fb.pressed.connect(dismiss)
		_dismiss_btn = fb
		_cards_row.add_child(fb)
		visible = true
		fb.grab_focus()
		return

	_mode = "choice"
	var was_active: bool = bool(GameState.last_audit_result.get("active_clear", true))
	_header.text = Loc.t("audit_handled" if was_active else "audit_waited_out")
	_header.add_theme_color_override("font_color", Palette.GOLD if was_active else Palette.CYAN)
	_sub.text = Loc.tf("perk_owned_count", [GameState.data.get("perks", []).size(), DataRegistry.PERKS.size()])
	for p in choices:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(290, 300)
		card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.CONCRETE_DK, Palette.GOLD, 16, 6))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 14)
		card.add_child(v)

		var t := Label.new()
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Palette.style_label(t, Palette.TOXIC, 18, true)
		t.text = Loc.pick(String(p.get("name_ru", "")), String(p.get("name_en", "")))
		v.add_child(t)

		var d := Label.new()
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(250, 130)
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Palette.style_label(d, Palette.PAPER_LT, 16)
		d.text = Loc.pick(String(p.get("desc_ru", "")), String(p.get("desc_en", "")))
		v.add_child(d)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 44)
		btn.text = Loc.t("perk_pick")
		Palette.style_button(btn, Palette.TOXIC_DK, Palette.WHITE, Palette.WHITE, 14, true)
		var pid: String = String(p.get("id", ""))
		btn.pressed.connect(func():
			if GameState.pick_perk(pid):
				_failed_perk_id = ""
				_save_err_bar.visible = false
				visible = false
				_mode = "none"
				_clear_cards()
				picked.emit()
			else:
				_failed_perk_id = pid
				_refresh_save_err()
				_save_err_bar.visible = true
				_btn_err_retry.grab_focus()
		)
		v.add_child(btn)
		_action_btns.append(btn)
		_cards_row.add_child(card)
	for i in range(_action_btns.size()):
		if i > 0:
			_action_btns[i].focus_neighbor_left = _action_btns[i - 1].get_path()
		if i + 1 < _action_btns.size():
			_action_btns[i].focus_neighbor_right = _action_btns[i + 1].get_path()
	visible = true
	if not _action_btns.is_empty():
		_action_btns[0].grab_focus()

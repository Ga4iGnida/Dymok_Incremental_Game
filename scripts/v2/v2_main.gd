class_name V2Main
extends Control

# DYM'OK V2 — «Вторая подпись» (P1 Vertical Slice)
# Exact §9 Responsive Screen Contract (Standard 1600x934, Compact 1280x720@150%, Narrow fallback)

var _screen: String = "firstrun" # "firstrun" | "title" | "desk" | "gear" | "journal" | "settings"
var _settings_return: String = "desk"
var _last_log_line: String = ""
var _hint_override: String = ""
var _phase_lock_key: bool = false
var _narrow_details_open: bool = false

# Top-level surfaces
var _first_run: V2FirstRun
var _title: V2TitleView
var _desk_shell: Control
var _gear_view: V2GearView
var _journal_view: V2JournalView
var _settings_view: V2SettingsView
var _pause_overlay: V2PauseOverlay

# Desk Shell widgets
var _hdr_panel: PanelContainer
var _hdr_brand: Label
var _hdr_addr: Label
var _hdr_cash: Label
var _hdr_pause: Button
var _goal_panel: PanelContainer
var _goal_lbl: Label
var _desk_canvas: V2DeskCanvas
var _right_card: PanelContainer
var _rc_scroll: ScrollContainer
var _rc_title: Label
var _rc_declared: Label
var _rc_found: Label
var _rc_story: Label
var _rc_calc: Label
var _rc_sm_lbl: Label
var _rc_sm_btn: Button
var _rc_actions: VBoxContainer
var _rc_primary: Button
var _rc_secondary: Button
var _rc_tertiary: Button
var _log_panel: PanelContainer
var _log_lbl: Label
var _log_btn: Button
var _nav_panel: PanelContainer
var _nav_desk: Button
var _nav_gear: Button
var _nav_journal: Button
var _nav_settings: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_all()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	V2State.pause_changed.connect(_on_pause_changed)
	V2State.toast_posted.connect(func(txt: String):
		_last_log_line = txt
		_refresh_log_strip()
	)
	V2State.save_error.connect(func(msg: String):
		_last_log_line = msg
		_refresh_log_strip()
	)

	var first_done: bool = bool(V2State.settings.get("first_run_done", false))
	_show_screen("title" if first_done else "firstrun")
	V2Audio.start_room_audio()
	_layout()

func _build_all() -> void:
	var bg := ColorRect.new()
	bg.color = V2Palette.NIGHT
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_build_desk_shell()

	_first_run = V2FirstRun.new()
	_first_run.completed.connect(func(): _show_screen("desk"))
	add_child(_first_run)

	_title = V2TitleView.new()
	_title.request_start.connect(func(): _show_screen("desk"))
	_title.request_settings.connect(func():
		_settings_return = "title"
		_show_screen("settings")
	)
	add_child(_title)

	_gear_view = V2GearView.new()
	_gear_view.request_close.connect(func(): _show_screen("desk"))
	add_child(_gear_view)

	_journal_view = V2JournalView.new()
	_journal_view.request_close.connect(func(): _show_screen("desk"))
	add_child(_journal_view)

	_settings_view = V2SettingsView.new()
	_settings_view.request_close.connect(func(): _show_screen(_settings_return))
	add_child(_settings_view)

	_pause_overlay = V2PauseOverlay.new()
	_pause_overlay.visible = false
	_pause_overlay.request_resume.connect(func(): V2State.pop_pause("manual"))
	_pause_overlay.request_settings.connect(func():
		V2State.pop_pause("manual")
		_settings_return = "desk"
		_show_screen("settings")
	)
	_pause_overlay.request_title.connect(func():
		V2State.clear_pause()
		_show_screen("title")
	)
	add_child(_pause_overlay)

func _build_desk_shell() -> void:
	_desk_shell = Control.new()
	_desk_shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_desk_shell)

	# 1. Header
	_hdr_panel = PanelContainer.new()
	_hdr_panel.clip_contents = true
	_hdr_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 10, 2))
	_desk_shell.add_child(_hdr_panel)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 12)
	_hdr_panel.add_child(hh)

	_hdr_brand = Label.new()
	V2Palette.style_label(_hdr_brand, V2Palette.AMBER, "header", true)
	hh.add_child(_hdr_brand)

	_hdr_addr = Label.new()
	_hdr_addr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hdr_addr.clip_text = true
	V2Palette.style_label(_hdr_addr, V2Palette.PAPER_MUTED, "small")
	hh.add_child(_hdr_addr)

	_hdr_cash = Label.new()
	_hdr_cash.name = "HdrCash"
	_hdr_cash.clip_text = false
	V2Palette.style_label(_hdr_cash, V2Palette.CYAN, "header", true)
	hh.add_child(_hdr_cash)

	_hdr_pause = Button.new()
	_hdr_pause.custom_minimum_size = Vector2(0, 44)
	_hdr_pause.name = "BtnPause"
	_hdr_pause.pressed.connect(func(): V2State.push_pause("manual"))
	hh.add_child(_hdr_pause)

	# 2. Single Goal Strip
	_goal_panel = PanelContainer.new()
	_goal_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 8, 1))
	_desk_shell.add_child(_goal_panel)
	_goal_lbl = Label.new()
	_goal_lbl.name = "GoalLabel"
	_goal_lbl.clip_text = true
	V2Palette.style_label(_goal_lbl, V2Palette.AMBER, "body", false)
	_goal_panel.add_child(_goal_lbl)

	# 3. Pixel Desk Canvas
	_desk_canvas = V2DeskCanvas.new()
	_desk_canvas.request_hint.connect(func(txt: String):
		_hint_override = txt
		_refresh_right_card()
	)
	_desk_canvas.carrier_completed.connect(func(open_mode: String):
		_phase_lock_key = true
		_hint_override = ""
		var ab: Dictionary = V2State.get_active_batch()
		if not ab.is_empty():
			V2State.complete_carrier_open(String(ab.get("batch_id", "")), open_mode)
	)
	_desk_canvas.batch_selected.connect(func(_bid: String):
		_hint_override = ""
		_desk_canvas.grab_focus()
	)
	_desk_shell.add_child(_desk_canvas)

	# 4. Right Action Card (Scrollable top + Anchored bottom buttons!)
	_right_card = PanelContainer.new()
	_right_card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 14, 2))
	_desk_shell.add_child(_right_card)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	_right_card.add_child(rv)

	_rc_scroll = ScrollContainer.new()
	_rc_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rc_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(_rc_scroll)

	var text_v := VBoxContainer.new()
	text_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_v.add_theme_constant_override("separation", 8)
	_rc_scroll.add_child(text_v)

	_rc_title = Label.new()
	_rc_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_title, V2Palette.AMBER, "header", true)
	text_v.add_child(_rc_title)

	_rc_declared = Label.new()
	_rc_declared.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_declared, V2Palette.PAPER_MUTED, "small")
	text_v.add_child(_rc_declared)

	_rc_found = Label.new()
	_rc_found.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_found, V2Palette.CYAN, "body", true)
	text_v.add_child(_rc_found)

	_rc_story = Label.new()
	_rc_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_story, V2Palette.PAPER, "small")
	text_v.add_child(_rc_story)

	_rc_calc = Label.new()
	_rc_calc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_calc, V2Palette.AMBER, "small", true)
	text_v.add_child(_rc_calc)

	var sm_row := HBoxContainer.new()
	sm_row.add_theme_constant_override("separation", 8)
	text_v.add_child(sm_row)
	_rc_sm_lbl = Label.new()
	_rc_sm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rc_sm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_sm_lbl, V2Palette.CYAN, "small")
	sm_row.add_child(_rc_sm_lbl)
	_rc_sm_btn = Button.new()
	_rc_sm_btn.custom_minimum_size = Vector2(110, 40)
	_rc_sm_btn.pressed.connect(func(): V2State.toggle_shiftmate())
	sm_row.add_child(_rc_sm_btn)

	_rc_actions = VBoxContainer.new()
	_rc_actions.add_theme_constant_override("separation", 8)
	rv.add_child(_rc_actions)

	_rc_primary = Button.new()
	_rc_primary.name = "BtnPrimary"
	_rc_primary.custom_minimum_size = Vector2(0, 52)
	_rc_primary.clip_text = true
	_rc_primary.pressed.connect(_on_primary_pressed)
	_rc_actions.add_child(_rc_primary)

	_rc_secondary = Button.new()
	_rc_secondary.name = "BtnSecondary"
	_rc_secondary.custom_minimum_size = Vector2(0, 48)
	_rc_secondary.clip_text = true
	_rc_secondary.pressed.connect(_on_secondary_pressed)
	_rc_actions.add_child(_rc_secondary)

	_rc_tertiary = Button.new()
	_rc_tertiary.name = "BtnTertiary"
	_rc_tertiary.custom_minimum_size = Vector2(0, 44)
	_rc_tertiary.clip_text = true
	_rc_tertiary.pressed.connect(_on_tertiary_pressed)
	_rc_actions.add_child(_rc_tertiary)

	# 5. Single-line Journal Strip
	_log_panel = PanelContainer.new()
	_log_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 6, 1))
	_desk_shell.add_child(_log_panel)
	var lh := HBoxContainer.new()
	lh.add_theme_constant_override("separation", 12)
	_log_panel.add_child(lh)
	_log_lbl = Label.new()
	_log_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_lbl.clip_text = true
	V2Palette.style_label(_log_lbl, V2Palette.PAPER_MUTED, "small")
	lh.add_child(_log_lbl)
	_log_btn = Button.new()
	_log_btn.custom_minimum_size = Vector2(128, 32)
	_log_btn.pressed.connect(func(): _show_screen("journal"))
	lh.add_child(_log_btn)

	# 6. Bottom Navigation Bar (NO locked complex tabs before tutorial!)
	_nav_panel = PanelContainer.new()
	_nav_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 8, 2))
	_desk_shell.add_child(_nav_panel)
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 10)
	_nav_panel.add_child(nh)

	_nav_desk = _make_nav_btn("desk", nh)
	_nav_gear = _make_nav_btn("gear", nh)
	_nav_journal = _make_nav_btn("journal", nh)
	_nav_settings = _make_nav_btn("settings", nh)

func _make_nav_btn(target: String, parent: Control) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(120, 48)
	b.name = "Nav_" + target
	b.pressed.connect(func():
		V2Audio.play("ui_click")
		if target == "settings":
			_settings_return = "desk"
		_show_screen(target)
	)
	parent.add_child(b)
	return b

func _show_screen(screen: String) -> void:
	_screen = screen
	V2State.in_game = (screen == "desk")
	_first_run.visible = (screen == "firstrun")
	_title.visible = (screen == "title")
	_desk_shell.visible = (screen == "desk")
	_gear_view.visible = (screen == "gear")
	_journal_view.visible = (screen == "journal")
	_settings_view.visible = (screen == "settings")
	if screen == "desk":
		V2State.pop_pause("settings")
	elif screen in ["gear", "journal", "settings"]:
		V2State.push_pause("settings")
	_refresh()
	_layout()
	match screen:
		"firstrun":
			_first_run._layout()
			_first_run.focus_initial()
		"title":
			_title._layout()
			_title.focus_initial()
		"gear":
			_gear_view._layout()
			_gear_view.focus_initial()
		"journal":
			_journal_view._layout()
			_journal_view.focus_initial()
		"settings":
			_settings_view._layout()
			_settings_view.focus_initial()
		"desk":
			if _rc_primary.visible:
				_rc_primary.grab_focus()
			else:
				_desk_canvas.grab_focus()

func _on_pause_changed() -> void:
	var show_p: bool = (V2State.pause_reasons.has("manual") or V2State.pause_reasons.has("focus_lost")) and _screen == "desk"
	_pause_overlay.visible = show_p
	if show_p:
		_pause_overlay.focus_initial()
	elif _screen == "desk" and _rc_primary.visible:
		_rc_primary.grab_focus()

func _process(_delta: float) -> void:
	if _screen == "desk" and V2State.has_gear("feeder"):
		var sm: Dictionary = V2State.get_shiftmate()
		_rc_sm_lbl.visible = true
		_rc_sm_btn.visible = true
		if V2State.is_paused() or not bool(sm.get("enabled", true)):
			_rc_sm_lbl.text = V2Loc.t("sm_paused")
		elif bool(sm.get("running", false)):
			var pct: int = clampi(int(round(float(sm.get("progress", 0.0)) / maxf(1.0, float(sm.get("duration", 6.0))) * 100.0)), 0, 100)
			_rc_sm_lbl.text = V2Loc.tf("sm_working", [pct])
		else:
			_rc_sm_lbl.text = V2Loc.t("sm_idle")
		_rc_sm_btn.text = V2Loc.t("sm_toggle_on" if bool(sm.get("enabled", true)) else "sm_toggle_off")
	else:
		_rc_sm_lbl.visible = false
		_rc_sm_btn.visible = false

func _refresh() -> void:
	var compact: bool = _is_compact()
	_hdr_brand.text = V2Loc.t("brand")
	_hdr_addr.text = V2Loc.t("addr_short" if compact else "addr_full")
	_hdr_cash.text = V2Loc.tf("cash_short" if compact else "cash_label", [V2Palette.fmt_rub(V2State.get_cash())])
	_hdr_pause.text = V2Loc.t("btn_menu" if compact else "btn_pause")
	V2Palette.style_label(_hdr_brand, V2Palette.AMBER, "body" if compact else "header", true)
	V2Palette.style_label(_hdr_cash, V2Palette.CYAN, "body" if compact else "header", true)
	V2Palette.style_button(_hdr_pause, "secondary", "small", true)
	_layout()

	_goal_lbl.text = _get_goal_text()
	_refresh_right_card()
	_refresh_log_strip()

	var tut_step: int = int(V2State.profile.get("tutorial_step", 0))
	_nav_desk.text = V2Loc.t("nav_desk")
	_nav_gear.text = V2Loc.t("nav_gear")
	_nav_journal.text = V2Loc.t("nav_receipts" if compact else "nav_journal")
	_nav_settings.text = V2Loc.t("nav_more" if compact else "nav_settings")
	# §9: Show only Desk + Journal at start; reveal Gear right when Clamp becomes relevant (tut_step >= 1)
	_nav_gear.visible = (tut_step >= 1)
	V2Palette.style_button(_nav_desk, "tab_active" if _screen == "desk" else "secondary", "small", _screen == "desk")
	V2Palette.style_button(_nav_gear, "primary" if (tut_step == 1 and not V2State.has_gear("clamp")) else ("tab_active" if _screen == "gear" else "secondary"), "small", tut_step == 1)
	V2Palette.style_button(_nav_journal, "tab_active" if _screen == "journal" else "secondary", "small", _screen == "journal")
	V2Palette.style_button(_nav_settings, "tab_active" if _screen == "settings" else "secondary", "small", _screen == "settings")
	V2Palette.reapply_fonts_recursive(self)

func _get_goal_text() -> String:
	var ab: Dictionary = V2State.get_active_batch()
	var tut: int = int(V2State.profile.get("tutorial_step", 0))
	if tut == 0:
		if String(ab.get("state", "")) == "EVALUATING":
			return V2Loc.t("goal_005_post")
		return V2Loc.t("goal_005_open")
	if tut == 1 and not V2State.has_gear("clamp"):
		return V2Loc.tf("goal_buy_clamp", [V2Palette.fmt_rub(V2State.get_cash())])
	if ab.is_empty():
		if V2State.get_manifest_remaining() <= 0:
			return V2Loc.t("goal_reload")
		return V2Loc.tf("goal_pick_batch", [V2State.get_manifest_remaining()])
	if String(ab.get("state", "")) == "EVALUATING":
		return V2Loc.t("goal_eval")
	return V2Loc.t("goal_open_C" if String(ab.get("carrier", "L")) == "C" else "goal_open_L")

func _refresh_log_strip() -> void:
	_log_btn.text = V2Loc.t("j_all_btn")
	V2Palette.style_button(_log_btn, "ghost", "small")
	if _last_log_line != "":
		_log_lbl.text = _last_log_line
	else:
		var led: Array = V2State.profile.get("ledger", [])
		if led.is_empty():
			_log_lbl.text = V2Loc.t("title_isolated")
		else:
			var e: Dictionary = led[0]
			var d: int = int(e.get("delta", 0))
			_log_lbl.text = "%s · %s%s" % [V2Loc.pick(String(e.get("ru", "")), String(e.get("en", ""))), ("+" if d >= 0 else ""), V2Palette.fmt_rub(d)]

func _refresh_right_card() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	var tut: int = int(V2State.profile.get("tutorial_step", 0))
	_rc_primary.visible = false
	_rc_secondary.visible = false
	_rc_tertiary.visible = false
	_rc_calc.visible = true
	_rc_story.visible = true

	if tut == 1 and not V2State.has_gear("clamp") and ab.is_empty():
		_rc_title.text = V2Loc.t("gear_clamp_name")
		_rc_declared.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(40)])
		_rc_found.text = V2Loc.t("gear_clamp_fx")
		_rc_story.text = V2Loc.t("gear_clamp_desc")
		_rc_calc.text = V2Loc.tf("gear_after_bal", [V2Palette.fmt_rub(maxi(0, V2State.get_cash() - 40))])
		_rc_primary.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(40)])
		_rc_primary.visible = true
		V2Palette.style_button(_rc_primary, "primary", "small", true)
		return

	if ab.is_empty():
		if V2State.get_manifest_remaining() <= 0:
			_rc_title.text = V2Loc.t("goal_reload")
			_rc_declared.text = ""
			_rc_found.text = ""
			_rc_story.text = V2Loc.t("pick_sub")
			_rc_calc.visible = false
			_rc_primary.text = V2Loc.t("batch_reload")
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)
		else:
			_rc_title.text = V2Loc.t("pick_title")
			_rc_declared.text = V2Loc.tf("goal_pick_batch", [V2State.get_manifest_remaining()])
			_rc_found.text = V2Loc.t("pick_sub")
			_rc_story.text = ""
			_rc_calc.visible = false
		return

	var st: String = String(ab.get("state", ""))
	var kind: String = String(ab.get("kind", "item_005"))
	var carrier: String = String(ab.get("carrier", "L"))
	var base: int = int(ab.get("base_rub", 40))
	var bonus: int = int(ab.get("bonus_rub", 80))

	if st == "OPENING" and carrier == "L":
		var is_tut: bool = (kind == "item_005")
		_rc_title.text = V2Loc.t("item_005_title" if is_tut else "item_clean_title")
		_rc_declared.text = V2Loc.t("item_005_declared" if is_tut else "item_clean_declared")
		_rc_found.text = _hint_override if _hint_override != "" else V2Loc.t("l_hint_grabbed" if _desk_canvas.is_grabbed() else "l_hint_idle")
		_rc_story.text = V2Loc.t("l_btn_step_long") + "\n" + V2Loc.t("l_btn_step_short") if not is_tut else ""
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(bonus)]) if not is_tut else V2Loc.tf("item_005_post", [])
		if not _desk_canvas.is_grabbed():
			_rc_primary.text = V2Loc.t("l_btn_step_tab")
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)
		elif is_tut:
			_rc_primary.text = V2Loc.t("l_end_tut")
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)
			_rc_secondary.text = V2Loc.t("l_btn_release")
			_rc_secondary.visible = true
			V2Palette.style_button(_rc_secondary, "ghost", "small")
		else:
			_rc_primary.text = V2Loc.t("l_btn_step_long")
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "accent", "small", true)
			_rc_secondary.text = V2Loc.t("l_btn_step_short")
			_rc_secondary.visible = true
			V2Palette.style_button(_rc_secondary, "secondary", "small", true)
			_rc_tertiary.text = V2Loc.t("l_btn_release")
			_rc_tertiary.visible = true
			V2Palette.style_button(_rc_tertiary, "ghost", "small")
		return

	if st == "OPENING" and carrier == "C":
		_rc_title.text = V2Loc.t("item_017_title")
		_rc_declared.text = V2Loc.t("c_badge_train")
		_rc_found.text = _hint_override if _hint_override != "" else V2Loc.t("c_hint_pick")
		_rc_story.text = V2Loc.t("item_017_story")
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(bonus)])
		_rc_primary.text = V2Loc.t("c_btn_diff")
		_rc_primary.visible = true
		V2Palette.style_button(_rc_primary, "accent", "small", true)
		_rc_secondary.text = V2Loc.t("c_btn_quick")
		_rc_secondary.visible = true
		V2Palette.style_button(_rc_secondary, "secondary", "small")
		return

	# EVALUATING phase
	var om: String = String(ab.get("open_mode", ""))
	if kind == "item_005":
		_rc_title.text = V2Loc.t("item_005_title")
		_rc_declared.text = V2Loc.t("item_005_declared")
		_rc_found.text = V2Loc.t("item_005_found")
		_rc_story.text = V2Loc.t("item_005_story")
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(40), V2Palette.fmt_rub(0)])
		_rc_primary.text = V2Loc.t("item_005_post")
		_rc_primary.visible = true
		V2Palette.style_button(_rc_primary, "primary", "small", true)
	elif kind == "receipt_017":
		var can_b: bool = (om == "match")
		_rc_title.text = V2Loc.t("item_017_title")
		_rc_declared.text = V2Loc.t("item_017_declared")
		_rc_found.text = V2Loc.t("item_017_found")
		_rc_story.text = V2Loc.t("eval_saved_ev" if can_b else "eval_no_bonus")
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(bonus if can_b else 0)])
		if can_b:
			_rc_primary.text = V2Loc.tf("post_save_ev", [V2Palette.fmt_rub(base + bonus)])
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)
			_rc_secondary.text = V2Loc.tf("post_quick_ret", [V2Palette.fmt_rub(base)])
			_rc_secondary.visible = true
			V2Palette.style_button(_rc_secondary, "secondary", "small")
		else:
			_rc_primary.text = V2Loc.tf("post_quick_ret", [V2Palette.fmt_rub(base)])
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)
	else:
		var can_bl: bool = (om == "long")
		_rc_title.text = V2Loc.t("item_clean_title")
		_rc_declared.text = V2Loc.t("item_clean_declared")
		_rc_found.text = V2Loc.t("item_clean_found" if can_bl else "item_clean_found_short")
		_rc_story.text = V2Loc.t("item_clean_story")
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(bonus if can_bl else 0)])
		if can_bl:
			_rc_primary.text = V2Loc.tf("post_save_ev", [V2Palette.fmt_rub(base + bonus)])
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)
			_rc_secondary.text = V2Loc.tf("post_quick_ret", [V2Palette.fmt_rub(base)])
			_rc_secondary.visible = true
			V2Palette.style_button(_rc_secondary, "secondary", "small")
		else:
			_rc_primary.text = V2Loc.tf("post_quick_ret", [V2Palette.fmt_rub(base)])
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "primary", "small", true)

func _on_primary_pressed() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	var tut: int = int(V2State.profile.get("tutorial_step", 0))
	if tut == 1 and not V2State.has_gear("clamp") and ab.is_empty():
		V2State.buy_gear("clamp")
		return
	if ab.is_empty() and V2State.get_manifest_remaining() <= 0:
		V2State.reload_manifest_12()
		return
	var st: String = String(ab.get("state", ""))
	var bid: String = String(ab.get("batch_id", ""))
	var kind: String = String(ab.get("kind", ""))
	var carrier: String = String(ab.get("carrier", "L"))
	if st == "OPENING" and carrier == "L":
		if not _desk_canvas.is_grabbed():
			_desk_canvas.trigger_step_grab_tab()
			_refresh_right_card()
		elif kind == "item_005":
			_desk_canvas.trigger_step_end("tutorial")
		else:
			_desk_canvas.trigger_step_end("long")
	elif st == "OPENING" and carrier == "C":
		_desk_canvas.toggle_show_diff()
	elif st == "EVALUATING":
		_phase_lock_key = true
		var om: String = String(ab.get("open_mode", ""))
		var want_ev: bool = (kind == "item_005") or (kind == "receipt_017" and om == "match") or (kind == "clean_3" and om == "long")
		V2State.post_batch_verdict(bid, "save_evidence" if want_ev else "quick_return")

func _on_secondary_pressed() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	var st: String = String(ab.get("state", ""))
	var bid: String = String(ab.get("batch_id", ""))
	var carrier: String = String(ab.get("carrier", "L"))
	var kind: String = String(ab.get("kind", ""))
	if st == "OPENING" and carrier == "L":
		if kind == "item_005":
			_desk_canvas.trigger_step_release()
			_refresh_right_card()
		else:
			_desk_canvas.trigger_step_end("short")
	elif st == "OPENING" and carrier == "C":
		_phase_lock_key = true
		V2State.complete_carrier_open(bid, "quick_skip")
	elif st == "EVALUATING":
		_phase_lock_key = true
		V2State.post_batch_verdict(bid, "quick_return")

func _on_tertiary_pressed() -> void:
	_desk_canvas.trigger_step_release()
	_refresh_right_card()

func _is_compact() -> bool:
	return size.x < 1480.0 or V2Palette.ui_scale >= 1.4

func _layout() -> void:
	if _hdr_panel == null:
		return
	var w: float = size.x
	var h: float = size.y
	var compact: bool = _is_compact()
	var pad_x: float = 16.0 if compact else 32.0
	var pad_y: float = 14.0 if compact else 24.0
	var gap: float = 14.0 if compact else 20.0
	var hdr_h: float = 68.0 if compact else 64.0
	var goal_h: float = 58.0 if compact else 52.0
	var log_h: float = 0.0 if compact else 42.0
	var nav_h: float = 70.0 if compact else 64.0

	var usable_w: float = w - pad_x * 2.0
	_hdr_panel.position = Vector2(pad_x, pad_y)
	_hdr_panel.size = Vector2(usable_w, hdr_h)

	var y: float = pad_y + hdr_h + 10.0
	_goal_panel.position = Vector2(pad_x, y)
	_goal_panel.size = Vector2(usable_w, goal_h)
	y += goal_h + 10.0

	var bottom_total: float = nav_h + (log_h + 8.0 if log_h > 0.0 else 0.0) + pad_y + 10.0
	var work_h: float = maxf(260.0, h - y - bottom_total)

	# Narrow fallback if width < 560 + 420 + 16 = 996
	if usable_w < 996.0:
		_desk_canvas.position = Vector2(pad_x, y)
		_desk_canvas.size = Vector2(usable_w, work_h * 0.62)
		_right_card.position = Vector2(pad_x, y + work_h * 0.62 + 8.0)
		_right_card.size = Vector2(usable_w, work_h * 0.38 - 8.0)
	else:
		var card_w: float = 496.0 if compact else 412.0
		var desk_w: float = usable_w - card_w - gap
		_desk_canvas.position = Vector2(pad_x, y)
		_desk_canvas.size = Vector2(desk_w, work_h)
		_right_card.position = Vector2(pad_x + desk_w + gap, y)
		_right_card.size = Vector2(card_w, work_h)

	var by: float = h - pad_y - nav_h
	_nav_panel.position = Vector2(pad_x, by)
	_nav_panel.size = Vector2(usable_w, nav_h)
	_log_panel.visible = (log_h > 0.0)
	if log_h > 0.0:
		_log_panel.position = Vector2(pad_x, by - log_h - 8.0)
		_log_panel.size = Vector2(usable_w, log_h)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed:
		_phase_lock_key = false
		return
	if ke.echo:
		return
	var k: int = ke.keycode
	if _pause_overlay.visible:
		if k == KEY_ESCAPE:
			V2State.pop_pause("manual")
			get_viewport().set_input_as_handled()
		return
	if _screen == "settings" and k == KEY_ESCAPE:
		_show_screen(_settings_return)
		get_viewport().set_input_as_handled()
		return
	if (_screen == "gear" or _screen == "journal") and k == KEY_ESCAPE:
		_show_screen("desk")
		get_viewport().set_input_as_handled()
		return
	if _screen != "desk":
		return
	# Phase transition guard: ignore held/double Enter right after a carrier finishes!
	if _phase_lock_key and (k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE):
		get_viewport().set_input_as_handled()
		return
	# Desk handles its own Escape (release grab) before Pause opens!
	if _desk_canvas.handle_key(ke):
		_refresh_right_card()
		get_viewport().set_input_as_handled()
		return
	if k == KEY_ESCAPE:
		V2State.push_pause("manual")
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		V2Save.write_profile(V2State.profile)
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _screen == "desk":
			V2State.push_pause("focus_lost")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		V2State.pop_pause("focus_lost")

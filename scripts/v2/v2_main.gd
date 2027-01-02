class_name V2Main
extends Control

# DYM'OK V2 P2 — «Вторая подпись»
# Exact §9 Responsive Screen Contract (Standard 1600x934, Compact 1280x720@150%, Narrow fallback)

var _screen: String = "firstrun" # "firstrun" | "title" | "desk" | "orders" | "gear" | "line" | "journal" | "settings"
var _settings_return: String = "desk"
var _last_log_line: String = ""
var _hint_override: String = ""
var _phase_lock_key: bool = false

# Top-level surfaces
var _first_run: V2FirstRun
var _title: V2TitleView
var _desk_shell: Control
var _orders_view: V2OrdersView
var _gear_view: V2GearView
var _line_view: V2LineView
var _journal_view: V2JournalView
var _settings_view: V2SettingsView
var _pause_overlay: V2PauseOverlay

# Desk Shell widgets
var _hdr_panel: PanelContainer
var _hdr_brand: Label
var _hdr_addr: Label
var _hdr_manifest: Label
var _hdr_tok: Label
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
var _rc_order_card: PanelContainer
var _rc_order_lbl: Label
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
var _nav_orders: Button
var _nav_gear: Button
var _nav_line: Button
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

	_orders_view = V2OrdersView.new()
	_orders_view.request_close.connect(func(): _show_screen("desk"))
	add_child(_orders_view)

	_gear_view = V2GearView.new()
	_gear_view.request_close.connect(func(): _show_screen("desk"))
	add_child(_gear_view)

	_line_view = V2LineView.new()
	_line_view.request_close.connect(func(): _show_screen("desk"))
	_line_view.pulled_to_desk.connect(func(): _show_screen("desk"))
	add_child(_line_view)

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

	_hdr_manifest = Label.new()
	V2Palette.style_label(_hdr_manifest, V2Palette.PAPER_MUTED, "small", true)
	hh.add_child(_hdr_manifest)

	_hdr_tok = Label.new()
	V2Palette.style_label(_hdr_tok, V2Palette.CYAN, "small", true)
	hh.add_child(_hdr_tok)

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

	# 4. Right Action Card (Structured top + Order Mini-Strip + Anchored bottom buttons)
	_right_card = PanelContainer.new()
	_right_card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 14, 2))
	_desk_shell.add_child(_right_card)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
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

	_rc_order_card = PanelContainer.new()
	_rc_order_card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 8, 1))
	text_v.add_child(_rc_order_card)
	_rc_order_lbl = Label.new()
	_rc_order_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_order_lbl, V2Palette.PAPER_MUTED, "small")
	_rc_order_card.add_child(_rc_order_lbl)

	var sm_row := HBoxContainer.new()
	sm_row.add_theme_constant_override("separation", 8)
	text_v.add_child(sm_row)
	_rc_sm_lbl = Label.new()
	_rc_sm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rc_sm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_rc_sm_lbl, V2Palette.CYAN, "small")
	sm_row.add_child(_rc_sm_lbl)
	_rc_sm_btn = Button.new()
	_rc_sm_btn.custom_minimum_size = Vector2(104, 38)
	_rc_sm_btn.pressed.connect(func(): V2State.toggle_shiftmate())
	sm_row.add_child(_rc_sm_btn)

	_rc_actions = VBoxContainer.new()
	_rc_actions.add_theme_constant_override("separation", 6)
	rv.add_child(_rc_actions)

	_rc_primary = Button.new()
	_rc_primary.name = "BtnPrimary"
	_rc_primary.custom_minimum_size = Vector2(0, 48)
	_rc_primary.clip_text = true
	_rc_primary.pressed.connect(_on_primary_pressed)
	_rc_actions.add_child(_rc_primary)

	_rc_secondary = Button.new()
	_rc_secondary.name = "BtnSecondary"
	_rc_secondary.custom_minimum_size = Vector2(0, 44)
	_rc_secondary.clip_text = true
	_rc_secondary.pressed.connect(_on_secondary_pressed)
	_rc_actions.add_child(_rc_secondary)

	_rc_tertiary = Button.new()
	_rc_tertiary.name = "BtnTertiary"
	_rc_tertiary.custom_minimum_size = Vector2(0, 40)
	_rc_tertiary.clip_text = true
	_rc_tertiary.pressed.connect(_on_tertiary_pressed)
	_rc_actions.add_child(_rc_tertiary)

	# 5. Reserved Log Strip
	_log_panel = PanelContainer.new()
	_log_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.NIGHT_DEEP, V2Palette.EDGE, 8, 1))
	_desk_shell.add_child(_log_panel)
	var lh := HBoxContainer.new()
	lh.add_theme_constant_override("separation", 10)
	_log_panel.add_child(lh)
	_log_lbl = Label.new()
	_log_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_lbl.clip_text = true
	V2Palette.style_label(_log_lbl, V2Palette.PAPER_MUTED, "small")
	lh.add_child(_log_lbl)
	_log_btn = Button.new()
	_log_btn.custom_minimum_size = Vector2(124, 30)
	_log_btn.pressed.connect(func(): _show_screen("journal"))
	lh.add_child(_log_btn)

	# 6. Bottom Nav
	_nav_panel = PanelContainer.new()
	_nav_panel.clip_contents = true
	_nav_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 8, 2))
	_desk_shell.add_child(_nav_panel)
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 8)
	_nav_panel.add_child(nh)

	_nav_desk = _make_nav_btn("Desk", func(): _show_screen("desk"))
	_nav_orders = _make_nav_btn("Orders", func(): _show_screen("orders"))
	_nav_gear = _make_nav_btn("Gear", func(): _show_screen("gear"))
	_nav_line = _make_nav_btn("Line", func(): _show_screen("line"))
	_nav_journal = _make_nav_btn("Journal", func(): _show_screen("journal"))
	_nav_settings = _make_nav_btn("Settings", func():
		_settings_return = "desk"
		_show_screen("settings")
	)
	for nb in [_nav_desk, _nav_orders, _nav_gear, _nav_line, _nav_journal, _nav_settings]:
		nh.add_child(nb)

func _make_nav_btn(nm: String, cb: Callable) -> Button:
	var b := Button.new()
	b.name = "Nav" + nm
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 44)
	b.clip_text = true
	b.pressed.connect(cb)
	return b

func _show_screen(screen: String) -> void:
	_screen = screen
	_first_run.visible = (screen == "firstrun")
	_title.visible = (screen == "title")
	_desk_shell.visible = (screen in ["desk", "orders", "gear", "line", "journal", "settings"])
	_orders_view.visible = (screen == "orders")
	_gear_view.visible = (screen == "gear")
	_line_view.visible = (screen == "line")
	_journal_view.visible = (screen == "journal")
	_settings_view.visible = (screen == "settings")
	V2State.in_game = (screen == "desk")
	if screen == "desk":
		V2State.pop_pause("settings")
	elif screen in ["orders", "gear", "line", "journal", "settings"]:
		V2State.push_pause("settings")
	_refresh()
	_layout()
	match screen:
		"firstrun": _first_run._layout(); _first_run.focus_initial()
		"title": _title._layout(); _title.focus_initial()
		"orders": _orders_view._layout(); _orders_view.focus_initial()
		"gear": _gear_view._layout(); _gear_view.focus_initial()
		"line": _line_view._layout(); _line_view.focus_initial()
		"journal": _journal_view._layout(); _journal_view.focus_initial()
		"settings": _settings_view._layout(); _settings_view.focus_initial()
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
		var sk: String = String(sm.get("status_key", "sm_idle"))
		if V2State.is_paused() or not bool(sm.get("enabled", true)):
			_rc_sm_lbl.text = V2Loc.t("sm_paused")
		elif sk == "sm_working":
			var pct: int = clampi(int(round(float(sm.get("progress", 0.0)) / maxf(1.0, float(sm.get("duration", 8.0))) * 100.0)), 0, 100)
			_rc_sm_lbl.text = V2Loc.tf("sm_working", [int(sm.get("reserved_units", 3)), pct])
		else:
			_rc_sm_lbl.text = V2Loc.t(sk)
		_rc_sm_btn.text = V2Loc.t("sm_toggle_on" if bool(sm.get("enabled", true)) else "sm_toggle_off")
	else:
		_rc_sm_lbl.visible = false
		_rc_sm_btn.visible = false

func _refresh() -> void:
	var compact: bool = _is_compact()
	_hdr_brand.text = V2Loc.t("brand")
	_hdr_addr.text = V2Loc.t("addr_short" if compact else "addr_full")
	_hdr_manifest.visible = not compact
	_hdr_manifest.text = V2Loc.tf("manifest_short", [V2State.get_manifest_remaining()])
	_hdr_tok.visible = V2State.is_777_unlocked() and not compact
	_hdr_tok.text = V2Loc.tf("tok_short", [V2State.get_tokens_777()])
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
	_nav_orders.text = V2Loc.t("nav_orders")
	_nav_gear.text = V2Loc.t("nav_gear")
	_nav_line.text = V2Loc.t("nav_line")
	_nav_journal.text = V2Loc.t("nav_receipts" if compact else "nav_journal")
	_nav_settings.text = V2Loc.t("nav_more" if compact else "nav_settings")
	_nav_orders.visible = (tut_step >= 2)
	_nav_gear.visible = (tut_step >= 1)
	_nav_line.visible = V2State.has_gear("feeder") or not V2State.get_exception_tray().is_empty() or not V2State.get_empty_cartons().is_empty()
	V2Palette.style_button(_nav_desk, "tab_active" if _screen == "desk" else "secondary", "small", _screen == "desk")
	V2Palette.style_button(_nav_orders, "tab_active" if _screen == "orders" else "secondary", "small", _screen == "orders")
	V2Palette.style_button(_nav_gear, "primary" if (tut_step == 1 and not V2State.has_gear("clamp")) else ("tab_active" if _screen == "gear" else "secondary"), "small", tut_step == 1)
	V2Palette.style_button(_nav_line, "tab_active" if _screen == "line" else "secondary", "small", _screen == "line")
	V2Palette.style_button(_nav_journal, "tab_active" if _screen == "journal" else "secondary", "small", _screen == "journal")
	V2Palette.style_button(_nav_settings, "tab_active" if _screen == "settings" else "secondary", "small", _screen == "settings")
	V2Palette.reapply_fonts_recursive(self)

func _get_goal_text() -> String:
	var ab: Dictionary = V2State.get_active_batch()
	var tut: int = int(V2State.profile.get("tutorial_step", 0))
	if tut == 0:
		return V2Loc.t("goal_005_post" if String(ab.get("state", "")) == "EVALUATING" else "goal_005_open")
	if tut == 1 and not V2State.has_gear("clamp"):
		return V2Loc.tf("goal_buy_clamp", [V2Palette.fmt_rub(V2State.get_cash())])
	if ab.is_empty():
		return V2Loc.t("goal_reload") if V2State.get_cart_choices().is_empty() else V2Loc.tf("goal_pick_batch", [V2State.get_manifest_remaining()])
	if String(ab.get("state", "")) == "EVALUATING":
		return V2Loc.t("goal_eval")
	match String(ab.get("carrier", "L")):
		"F": return V2Loc.t("goal_open_F")
		"P": return V2Loc.t("goal_open_P")
		"C": return V2Loc.t("goal_open_C")
		_: return V2Loc.t("goal_open_L")

func _refresh_log_strip() -> void:
	_log_btn.text = V2Loc.t("j_all_btn")
	V2Palette.style_button(_log_btn, "ghost", "small")
	if _last_log_line != "":
		_log_lbl.text = _last_log_line
	else:
		var led: Array = V2State.profile.get("ledger", [])
		if led.is_empty():
			_log_lbl.text = V2Loc.t("title_sub")
		else:
			var e: Dictionary = led[0]
			var d: int = int(e.get("delta", 0))
			_log_lbl.text = "%s · %s%s" % [V2Loc.pick(String(e.get("ru", "")), String(e.get("en", ""))), ("+" if d >= 0 else ""), V2Palette.fmt_rub(d)]

func _refresh_right_card() -> void:
	_rc_primary.visible = false
	_rc_secondary.visible = false
	_rc_tertiary.visible = false
	_rc_calc.text = ""
	_rc_story.text = ""

	# Active Order Mini-Strip (always keeps Right Card grounded & useful!)
	var tut: int = int(V2State.profile.get("tutorial_step", 0))
	var act_o: Dictionary = V2State.get_orders().get("active", {})
	if tut >= 2 and not act_o.is_empty():
		var ot: Dictionary = V2Catalog.ORDER_TEMPLATES.get(String(act_o.get("kind", "showcase")), V2Catalog.ORDER_TEMPLATES["showcase"])
		var otxt: String = V2Loc.pick(String(ot["ru"]), String(ot["en"])) % [int(act_o.get("progress", 0)), int(act_o.get("target", 1))]
		_rc_order_card.visible = true
		_rc_order_lbl.text = V2Loc.tf("ord_mini_fmt", [otxt])
	else:
		_rc_order_card.visible = false

	var ab: Dictionary = V2State.get_active_batch()
	if tut == 1 and not V2State.has_gear("clamp") and ab.is_empty():
		_rc_title.text = V2Loc.t("gear_clamp_name")
		_rc_declared.text = V2Loc.t("gear_clamp_desc")
		_rc_found.text = V2Loc.t("gear_clamp_fx")
		_rc_primary.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(40)])
		_rc_primary.visible = true
		_rc_primary.disabled = (V2State.get_cash() < 40)
		V2Palette.style_button(_rc_primary, "primary", "small", true)
		return
	if ab.is_empty():
		_rc_title.text = V2Loc.t("pick_title")
		_rc_declared.text = _get_goal_text()
		_rc_found.text = V2Loc.t("pick_sub")
		return

	var st: String = String(ab.get("state", ""))
	var item_id: String = String(ab.get("item_id", "005"))
	var carrier: String = String(ab.get("carrier", "L"))
	var it: Dictionary = V2Catalog.get_item(item_id)
	var base: int = int(ab.get("base_rub", 40))
	var bonus: int = int(ab.get("bonus_rub", 0))
	var is_clean: bool = bool(ab.get("is_clean", false))

	if st == "OPENING":
		_rc_title.text = V2Loc.pick(String(it["ru"]), String(it["en"]))
		_rc_declared.text = V2Loc.pick(String(it["source_ru"]), String(it["source_en"]))
		_rc_story.text = V2Loc.pick(String(it["decl_ru"]), String(it["decl_en"]))
		if carrier == "L":
			var is_tut: bool = (item_id == "005")
			_rc_found.text = _hint_override if _hint_override != "" else (V2Loc.t("l_hint_grabbed") if _desk_canvas.is_grabbed() else V2Loc.t("l_hint_idle"))
			if not _desk_canvas.is_grabbed():
				_rc_primary.text = V2Loc.t("l_step_grab")
				_rc_primary.visible = true
				_rc_primary.disabled = false
				V2Palette.style_button(_rc_primary, "primary", "small", true)
			elif is_tut:
				_rc_primary.text = V2Loc.t("l_step_open")
				_rc_primary.visible = true
				V2Palette.style_button(_rc_primary, "primary", "small", true)
				_rc_secondary.text = V2Loc.t("l_step_cancel")
				_rc_secondary.visible = true
				V2Palette.style_button(_rc_secondary, "ghost", "small")
			else:
				_rc_primary.text = V2Loc.t("l_step_long")
				_rc_primary.visible = true
				V2Palette.style_button(_rc_primary, "primary", "small", true)
				_rc_secondary.text = V2Loc.t("l_step_short")
				_rc_secondary.visible = true
				V2Palette.style_button(_rc_secondary, "secondary", "small")
				_rc_tertiary.text = V2Loc.t("l_step_cancel")
				_rc_tertiary.visible = true
				V2Palette.style_button(_rc_tertiary, "ghost", "small")
		elif carrier == "F":
			var pa: bool = bool(ab.get("f_peeled_a", false))
			var pb: bool = bool(ab.get("f_peeled_b", false))
			_rc_found.text = _hint_override if _hint_override != "" else V2Loc.t("f_hint_pick")
			_rc_calc.text = V2Loc.t("f_copier_safe" if V2State.has_gear("copier") else "f_warn_both")
			if pa or pb:
				_rc_primary.text = V2Loc.t("f_done_btn")
				_rc_primary.visible = true
				V2Palette.style_button(_rc_primary, "primary", "small", true)
			else:
				_rc_primary.text = V2Loc.t("f_peel_a")
				_rc_primary.visible = true
				V2Palette.style_button(_rc_primary, "primary", "small", true)
				_rc_secondary.text = V2Loc.t("f_peel_b")
				_rc_secondary.visible = true
				V2Palette.style_button(_rc_secondary, "secondary", "small")
		elif carrier == "P":
			var matched: bool = bool(ab.get("p_seal_matched", false))
			var photo: bool = bool(ab.get("p_photographed", false))
			var recrimp: bool = bool(it.get("recrimped", false))
			_rc_found.text = _hint_override if _hint_override != "" else (V2Loc.t("p_hint_recrimped") if (matched and recrimp and not photo) else V2Loc.t("p_hint_match"))
			if not photo:
				_rc_secondary.text = V2Loc.t("p_photo_btn")
				_rc_secondary.visible = true
				V2Palette.style_button(_rc_secondary, "accent", "small", true)
			if matched:
				_rc_primary.text = V2Loc.t("p_open_btn" if (not recrimp or photo) else "p_force_btn")
				_rc_primary.visible = true
				V2Palette.style_button(_rc_primary, "primary", "small", true)
		elif carrier == "C":
			_rc_found.text = _hint_override if _hint_override != "" else V2Loc.t("c_hint_pick")
			_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(bonus)])
			_rc_primary.text = V2Loc.t("c_btn_diff")
			_rc_primary.visible = true
			V2Palette.style_button(_rc_primary, "accent", "small", true)
			_rc_secondary.text = V2Loc.tf("c_btn_quick", [V2Palette.fmt_rub(base)])
			_rc_secondary.visible = true
			V2Palette.style_button(_rc_secondary, "secondary", "small")
		return

	# EVALUATING
	var om: String = String(ab.get("open_mode", ""))
	_rc_title.text = V2Loc.pick(String(it["ru"]), String(it["en"]))
	_rc_declared.text = V2Loc.pick(String(it["decl_ru"]), String(it["decl_en"]))
	_rc_found.text = V2Loc.pick(String(it["found_ru"]), String(it["found_en"]))
	_rc_story.text = V2Loc.pick(String(it["note_ru"]), String(it["note_en"]))
	if item_id == "005":
		_rc_calc.text = V2Loc.t("eval_saved_ev")
		_rc_primary.text = V2Loc.t("item_005_post")
		_rc_primary.visible = true
		V2Palette.style_button(_rc_primary, "primary", "small", true)
	elif is_clean:
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(0)])
		_rc_primary.text = V2Loc.tf("post_quick_ret", [V2Palette.fmt_rub(base)])
		_rc_primary.visible = true
		V2Palette.style_button(_rc_primary, "primary", "small", true)
	else:
		var eligible: bool = om in ["long", "f_intact", "f_copier", "p_photo", "match"]
		_rc_calc.text = V2Loc.tf("eval_calc", [V2Palette.fmt_rub(base), V2Palette.fmt_rub(bonus if eligible else 0)])
		if om == "f_both":
			_rc_calc.text += "\n" + V2Loc.t("eval_compromised")
		elif om == "p_forced":
			_rc_calc.text += "\n" + V2Loc.t("eval_no_photo")
		if eligible:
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
	var st: String = String(ab.get("state", ""))
	var bid: String = String(ab.get("batch_id", ""))
	var item_id: String = String(ab.get("item_id", ""))
	var carrier: String = String(ab.get("carrier", "L"))
	if st == "OPENING":
		match carrier:
			"L":
				if not _desk_canvas.is_grabbed():
					_desk_canvas.trigger_step_grab_tab()
					_refresh_right_card()
				elif item_id == "005":
					_desk_canvas.trigger_step_end("tutorial")
				else:
					_desk_canvas.trigger_step_end("long")
			"F":
				var pa: bool = bool(ab.get("f_peeled_a", false))
				var pb: bool = bool(ab.get("f_peeled_b", false))
				if not pa and not pb:
					V2State.peel_tag_field(bid, "A")
				else:
					var it: Dictionary = V2Catalog.get_item(item_id)
					var tgt: String = String(it.get("target_field", "A"))
					var got_tgt: bool = (tgt == "A" and pa) or (tgt == "B" and pb)
					var mode: String = "f_both" if (pa and pb and not V2State.has_gear("copier")) else ("f_copier" if (pa and pb) else ("f_intact" if got_tgt else "quick_skip"))
					_phase_lock_key = true
					V2State.complete_carrier_open(bid, mode)
			"P":
				var it_p: Dictionary = V2Catalog.get_item(item_id)
				var recrimp: bool = bool(it_p.get("recrimped", false))
				_phase_lock_key = true
				V2State.complete_carrier_open(bid, "p_photo" if (not recrimp or bool(ab.get("p_photographed", false))) else "p_forced")
			"C":
				_desk_canvas.toggle_show_diff()
	elif st == "EVALUATING":
		_phase_lock_key = true
		var om: String = String(ab.get("open_mode", ""))
		var want_ev: bool = (item_id == "005") or (om in ["long", "f_intact", "f_copier", "p_photo", "match"])
		V2State.post_batch_verdict(bid, "save_evidence" if want_ev else "quick_return")

func _on_secondary_pressed() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	var st: String = String(ab.get("state", ""))
	var bid: String = String(ab.get("batch_id", ""))
	var carrier: String = String(ab.get("carrier", "L"))
	if st == "OPENING":
		match carrier:
			"L":
				if String(ab.get("item_id", "")) == "005":
					_desk_canvas.trigger_step_release()
					_refresh_right_card()
				else:
					_desk_canvas.trigger_step_end("short")
			"F":
				V2State.peel_tag_field(bid, "B")
			"P":
				V2State.photograph_seal(bid)
			"C":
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
	var goal_h: float = 54.0 if compact else 50.0
	var log_h: float = 0.0 if compact else 42.0
	var nav_h: float = 66.0 if compact else 62.0

	var usable_w: float = w - pad_x * 2.0
	_hdr_panel.position = Vector2(pad_x, pad_y)
	_hdr_panel.size = Vector2(usable_w, hdr_h)

	var y: float = pad_y + hdr_h + 10.0
	_goal_panel.position = Vector2(pad_x, y)
	_goal_panel.size = Vector2(usable_w, goal_h)
	y += goal_h + 10.0

	var bottom_total: float = nav_h + (log_h + 8.0 if log_h > 0.0 else 0.0) + pad_y + 10.0
	var work_h: float = maxf(260.0, h - y - bottom_total)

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
	if _screen in ["orders", "gear", "line", "journal"] and k == KEY_ESCAPE:
		_show_screen("desk")
		get_viewport().set_input_as_handled()
		return
	if _screen != "desk":
		return
	if _phase_lock_key and k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		get_viewport().set_input_as_handled()
		return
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
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		if _screen == "desk":
			V2State.push_pause("focus_lost")
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN]:
		V2State.pop_pause("focus_lost")

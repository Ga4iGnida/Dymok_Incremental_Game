class_name V2Main
extends Control

# DYM'OK V2 P2b — Physical Desk Loop (Buy 1/5/10/max -> Stacks -> Manual/Auto -> XP/Levels -> Profit/Loss)
# Minimal nav: Desk, Gear, Case 39/40, Settings (NO receipt ledger!). ZERO gesture-clone buttons!

var _screen: String = "firstrun" # "firstrun" | "title" | "desk" | "krsk" | "slot777" | "meta" | "gear" | "case" | "settings" | "ending"
var _settings_return: String = "desk"
var _hint_override: String = ""
var _phase_lock_key: bool = false

var _first_run: V2FirstRun
var _title: V2TitleView
var _desk_shell: Control
var _krsk_view: V2KrskView
var _slot_view: V2Slot777View
var _meta_view: V2MetaView
var _ending_view: V2EndingView
var _gear_view: V2GearView
var _case_view: V2JournalView
var _settings_view: V2SettingsView
var _pause_overlay: V2PauseOverlay

var _hdr_panel: PanelContainer
var _hdr_brand: Label
var _hdr_addr: Label
var _hdr_case: Label
var _hdr_cash: Label
var _hdr_pause: Button
var _goal_panel: PanelContainer
var _goal_lbl: Label
var _desk_canvas: V2DeskCanvas
var _right_panel: PanelContainer
var _right_body: VBoxContainer
var _nav_panel: PanelContainer
var _nav_box: HBoxContainer
var _nav_desk: Button
var _nav_krsk: Button
var _nav_777: Button
var _nav_meta: Button
var _nav_gear: Button
var _nav_case: Button
var _nav_settings: Button

var _sell_btn: Button = null
var _f_finish_btn: Button = null
var _buy_btns: Dictionary = {} # "L_1" -> Button
var _cost_prev_lbls: Dictionary = {} # "L" -> Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_all()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	V2State.pause_changed.connect(_on_pause_changed)
	V2State.toast_posted.connect(_on_toast_posted)
	var first_done: bool = bool(V2State.settings.get("first_run_done", false))
	_show_screen("title" if first_done else "firstrun")
	V2Audio.start_room_audio()
	_layout()

func _on_toast_posted(txt: String) -> void:
	_hint_override = txt
	_refresh_goal()

func _exit_tree() -> void:
	if V2State.state_changed.is_connected(_refresh):
		V2State.state_changed.disconnect(_refresh)
	if V2State.settings_changed.is_connected(_refresh):
		V2State.settings_changed.disconnect(_refresh)
	if V2State.pause_changed.is_connected(_on_pause_changed):
		V2State.pause_changed.disconnect(_on_pause_changed)
	if V2State.toast_posted.is_connected(_on_toast_posted):
		V2State.toast_posted.disconnect(_on_toast_posted)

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

	_krsk_view = V2KrskView.new()
	_krsk_view.request_close.connect(func(): _show_screen("desk"))
	_krsk_view.ending_triggered.connect(func(code: String, is_replay: bool): _open_ending(code, is_replay))
	add_child(_krsk_view)

	_slot_view = V2Slot777View.new()
	_slot_view.request_close.connect(func(): _show_screen("desk"))
	add_child(_slot_view)

	_meta_view = V2MetaView.new()
	_meta_view.request_close.connect(func(): _show_screen("desk"))
	_meta_view.handover_completed.connect(func(_ni: int): _show_screen("desk"))
	add_child(_meta_view)

	_gear_view = V2GearView.new()
	_gear_view.request_close.connect(func(): _show_screen("desk"))
	add_child(_gear_view)

	_case_view = V2JournalView.new()
	_case_view.request_close.connect(func(): _show_screen("desk"))
	_case_view.request_replay_ending.connect(func(code: String): _open_ending(code, true))
	add_child(_case_view)

	_ending_view = V2EndingView.new()
	_ending_view.request_stay.connect(func(): _show_screen("desk"))
	_ending_view.request_meta.connect(func(): _show_screen("meta"))
	_ending_view.request_menu.connect(func(): _show_screen("title"))
	add_child(_ending_view)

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

	_hdr_case = Label.new()
	V2Palette.style_label(_hdr_case, V2Palette.PAPER_MUTED, "small", true)
	hh.add_child(_hdr_case)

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

	_goal_panel = PanelContainer.new()
	_goal_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 8, 1))
	_desk_shell.add_child(_goal_panel)
	_goal_lbl = Label.new()
	_goal_lbl.clip_text = true
	V2Palette.style_label(_goal_lbl, V2Palette.AMBER, "body", false)
	_goal_panel.add_child(_goal_lbl)

	_desk_canvas = V2DeskCanvas.new()
	_desk_canvas.request_hint.connect(func(txt: String):
		_hint_override = txt
		_refresh_goal()
	)
	_desk_shell.add_child(_desk_canvas)

	_right_panel = PanelContainer.new()
	_right_panel.clip_contents = true
	_right_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 12, 2))
	_desk_shell.add_child(_right_panel)
	var rsc := ScrollContainer.new()
	rsc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_right_panel.add_child(rsc)
	_right_body = VBoxContainer.new()
	_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_body.add_theme_constant_override("separation", 8)
	rsc.add_child(_right_body)

	_nav_panel = PanelContainer.new()
	_nav_panel.clip_contents = true
	_nav_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 8, 2))
	_desk_shell.add_child(_nav_panel)
	_nav_box = HBoxContainer.new()
	_nav_box.add_theme_constant_override("separation", 6)
	_nav_panel.add_child(_nav_box)
	_nav_desk = _make_nav("Desk", func(): _show_screen("desk"))
	_nav_krsk = _make_nav("KRSK", func(): _show_screen("krsk"))
	_nav_777 = _make_nav("777", func(): _show_screen("slot777"))
	_nav_meta = _make_nav("Meta", func(): _show_screen("meta"))
	_nav_gear = _make_nav("Gear", func(): _show_screen("gear"))
	_nav_case = _make_nav("Case", func(): _show_screen("case"))
	_nav_settings = _make_nav("Settings", func():
		_settings_return = "desk"
		_show_screen("settings")
	)
	for nb in [_nav_desk, _nav_krsk, _nav_777, _nav_meta, _nav_gear, _nav_case, _nav_settings]:
		_nav_box.add_child(nb)

func _make_nav(nm: String, cb: Callable) -> Button:
	var b := Button.new()
	b.name = "Nav" + nm
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 44)
	b.clip_text = true
	b.pressed.connect(cb)
	return b

func _open_ending(code: String, is_replay: bool) -> void:
	_ending_view.show_ending(code, is_replay)
	_show_screen("ending")

func _show_screen(screen: String) -> void:
	_screen = screen
	_first_run.visible = (screen == "firstrun")
	_title.visible = (screen == "title")
	_desk_shell.visible = (screen in ["desk", "krsk", "slot777", "meta", "gear", "case", "settings"])
	var show_desk_content: bool = (screen in ["desk", "gear", "case", "settings"])
	_hdr_panel.visible = show_desk_content
	_goal_panel.visible = show_desk_content
	_desk_canvas.visible = show_desk_content
	_right_panel.visible = show_desk_content
	_krsk_view.visible = (screen == "krsk")
	_slot_view.visible = (screen == "slot777")
	_meta_view.visible = (screen == "meta")
	_gear_view.visible = (screen == "gear")
	_case_view.visible = (screen == "case")
	_settings_view.visible = (screen == "settings")
	_ending_view.visible = (screen == "ending")
	# Keep nav bar visible on top of KRSK, 777 & Meta
	_nav_panel.z_index = 5
	V2State.in_game = (screen == "desk")
	if screen == "desk":
		V2State.pop_pause("settings")
	elif screen in ["krsk", "slot777", "meta", "gear", "case", "settings", "ending"]:
		V2State.push_pause("settings")
	_refresh()
	_layout()
	match screen:
		"firstrun": _first_run._layout(); _first_run.focus_initial()
		"title": _title._layout(); _title.focus_initial()
		"krsk": _krsk_view._layout(); _krsk_view.focus_initial()
		"slot777": _slot_view._layout(); _slot_view.focus_initial()
		"meta": _meta_view._layout(); _meta_view.focus_initial()
		"gear": _gear_view._layout(); _gear_view.focus_initial()
		"case": _case_view._layout(); _case_view.focus_initial()
		"settings": _settings_view._layout(); _settings_view.focus_initial()
		"ending": _ending_view._layout(); _ending_view.focus_initial()
		"desk": _desk_canvas.grab_focus()

func _on_pause_changed() -> void:
	var show_p: bool = (V2State.pause_reasons.has("manual") or V2State.pause_reasons.has("focus_lost")) and _screen == "desk"
	_pause_overlay.visible = show_p
	if show_p:
		_pause_overlay.focus_initial()
	elif _screen == "desk":
		_desk_canvas.grab_focus()

func _is_compact() -> bool:
	return size.x < 1480.0 or V2Palette.ui_scale >= 1.4

func _refresh_goal() -> void:
	var ap: Dictionary = V2State.get_active_pack()
	if _hint_override != "":
		_goal_lbl.text = _hint_override
		return
	var role_c: String = V2State.get_active_role()
	var ni: int = int(V2State.get_meta_data().get("night_index", 1))
	var pref: String = (V2Loc.tf("desk_badge_role", [ni, V2Loc.t("meta_branch_" + role_c if role_c != "" else "meta_role_std")]) + " · ") if ni > 1 else ""
	if ap.is_empty():
		var tut: int = int(V2State.profile.get("tutorial_step", 0))
		_goal_lbl.text = pref + V2Loc.t("goal_buy_first" if tut == 1 else "goal_pick_stack")
		return
	if String(ap.get("state", "")) == "EVALUATING":
		_goal_lbl.text = pref + V2Loc.t("goal_eval")
		return
	if bool(ap.get("is_tutorial", false)):
		_goal_lbl.text = pref + V2Loc.t("goal_005_open")
		return
	match String(ap.get("cat", "L")):
		"F": _goal_lbl.text = V2Loc.t("goal_open_F")
		"P": _goal_lbl.text = V2Loc.t("goal_open_P")
		"C": _goal_lbl.text = V2Loc.t("goal_open_C")
		"K": _goal_lbl.text = V2Loc.t("goal_open_K")
		"S": _goal_lbl.text = V2Loc.t("goal_open_S")
		_: _goal_lbl.text = V2Loc.t("goal_open_L")

func _refresh() -> void:
	var compact: bool = _is_compact()
	var is_link_role: bool = (V2State.get_active_role() == "link")
	_hdr_brand.text = V2Loc.t("brand")
	_hdr_addr.text = V2Loc.t(("addr_krsk_short" if compact else "addr_krsk") if is_link_role else ("addr_short" if compact else "addr_full"))
	_hdr_case.visible = not compact
	_hdr_case.text = V2Loc.tf("case_short", [V2State.get_collection_count()])
	_hdr_cash.text = V2Loc.tf("cash_short" if compact else "cash_label", [V2Palette.fmt_rub(V2State.get_cash())])
	_hdr_pause.text = V2Loc.t("btn_menu" if compact else "btn_pause")
	V2Palette.style_label(_hdr_brand, V2Palette.AMBER, "body" if compact else "header", true)
	V2Palette.style_label(_hdr_cash, V2Palette.CYAN, "body" if compact else "header", true)
	V2Palette.style_button(_hdr_pause, "secondary", "small", true)
	_layout()

	_hint_override = ""
	_refresh_goal()
	_rebuild_right_panel()

	var st_story: Dictionary = V2State.get_story()
	var show_krsk: bool = bool(st_story.get("krsk_unlocked", false))
	var show_777: bool = (V2State.get_tokens_777() > 0 or int(V2State.profile.get("slot_total_used", 0)) > 0 or show_krsk)
	var show_meta: bool = V2State.is_meta_unlocked()
	_nav_box.add_theme_constant_override("separation", 3 if compact else 6)
	_nav_krsk.visible = show_krsk
	_nav_777.visible = show_777
	_nav_meta.visible = show_meta
	_nav_desk.text = V2Loc.t("nav_desk")
	_nav_krsk.text = V2Loc.t("nav_krsk")
	_nav_777.text = V2Loc.t("nav_777")
	_nav_meta.text = V2Loc.t("nav_meta")
	_nav_gear.text = V2Loc.t("nav_gear_short" if compact else "nav_gear")
	_nav_case.text = V2Loc.t("nav_case_short" if compact else "nav_case")
	_nav_settings.text = V2Loc.t("nav_more" if compact else "nav_settings")
	V2Palette.style_button(_nav_desk, "tab_active" if _screen == "desk" else "secondary", "small", _screen == "desk")
	V2Palette.style_button(_nav_krsk, "tab_active" if _screen == "krsk" else "secondary", "small", _screen == "krsk")
	V2Palette.style_button(_nav_777, "tab_active" if _screen == "slot777" else "secondary", "small", _screen == "slot777")
	V2Palette.style_button(_nav_meta, "tab_active" if _screen == "meta" else "secondary", "small", _screen == "meta")
	V2Palette.style_button(_nav_gear, "tab_active" if _screen == "gear" else "secondary", "small", _screen == "gear")
	V2Palette.style_button(_nav_case, "tab_active" if _screen == "case" else "secondary", "small", _screen == "case")
	V2Palette.style_button(_nav_settings, "tab_active" if _screen == "settings" else "secondary", "small", _screen == "settings")
	V2Palette.reapply_fonts_recursive(self)

func _rebuild_right_panel() -> void:
	for ch in _right_body.get_children():
		_right_body.remove_child(ch)
		ch.queue_free()
	_sell_btn = null
	_f_finish_btn = null
	_buy_btns.clear()
	_cost_prev_lbls.clear()

	var ap: Dictionary = V2State.get_active_pack()
	if not ap.is_empty():
		_build_active_pack_card(ap)
		return
	_build_supplier_shelf()

func _build_active_pack_card(ap: Dictionary) -> void:
	var cat: String = String(ap.get("cat", "L"))
	var st: String = String(ap.get("state", "OPENING"))
	var it: Dictionary = V2Catalog.get_item(String(ap.get("item_id", "clean_pack")))
	var stat: Dictionary = V2State.get_cat_stat(cat)
	var lv: int = int(stat["lv"])
	var rng: Vector2i = V2Catalog.get_display_range(cat, lv)

	var t_lbl := Label.new()
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_lbl.text = V2Loc.t("cat_" + cat + "_name") + " · Lv.%d" % lv
	V2Palette.style_label(t_lbl, V2Palette.AMBER, "header", true)
	_right_body.add_child(t_lbl)

	if st == "OPENING":
		var info := Label.new()
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var bonus_pct: int = int(round((V2Catalog.category_mult(lv) - 1.0) * 100.0))
		info.text = V2Loc.tf("shelf_lv_bonus", [lv, int(stat["xp"]), V2Catalog.xp_for_next_level(lv), bonus_pct]) + "\n" + V2Loc.tf("shelf_avg_range", [V2Palette.fmt_rub(V2Catalog.get_expected_value(cat, lv, V2State.has_gear("loupe"))), V2Palette.fmt_rub(rng.x), V2Palette.fmt_rub(rng.y)])
		V2Palette.style_label(info, V2Palette.PAPER_MUTED, "small")
		_right_body.add_child(info)

		var h_box := PanelContainer.new()
		h_box.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN, 10, 1))
		var hl := Label.new()
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var hkey: String = "hint_L_grab" if cat == "L" else ("hint_F_play" if cat == "F" else ("hint_P_play" if cat == "P" else ("hint_C_play" if cat == "C" else ("hint_K_play" if cat == "K" else "hint_S_play"))))
		hl.text = V2Loc.t(hkey)
		V2Palette.style_label(hl, V2Palette.CYAN, "body")
		h_box.add_child(hl)
		_right_body.add_child(h_box)

		# NO free gesture-clone buttons! Only F finish-inspection after player scratched >=1 zone!
		if cat == "F":
			var sc: Array = ap.get("f_scratched", [false, false, false])
			if bool(sc[0]) or bool(sc[1]) or bool(sc[2]):
				_f_finish_btn = Button.new()
				_f_finish_btn.custom_minimum_size = Vector2(0, 48)
				_f_finish_btn.text = V2Loc.t("hint_F_finish")
				V2Palette.style_button(_f_finish_btn, "primary", "small", true)
				var pid: String = String(ap.get("pack_id", ""))
				_f_finish_btn.pressed.connect(func(): V2State.finish_F_inspection(pid))
				_right_body.add_child(_f_finish_btn)
	else:
		var iname := Label.new()
		iname.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		iname.text = V2Loc.pick(String(it["ru"]), String(it["en"]))
		V2Palette.style_label(iname, V2Palette.CYAN if String(ap.get("rarity", "")) != "dud" else V2Palette.CORAL, "body", true)
		_right_body.add_child(iname)

		var inote := Label.new()
		inote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inote.text = V2Loc.pick(String(it["note_ru"]), String(it["note_en"]))
		V2Palette.style_label(inote, V2Palette.PAPER, "small")
		_right_body.add_child(inote)

		if bool(ap.get("tag_torn", false)):
			var tl := Label.new()
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tl.text = V2Loc.t("eval_torn_tag")
			V2Palette.style_label(tl, V2Palette.CORAL, "small", true)
			_right_body.add_child(tl)
		elif bool(ap.get("mistake_made", false)):
			var ml := Label.new()
			ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ml.text = V2Loc.t("eval_mistake_tag")
			V2Palette.style_label(ml, V2Palette.CORAL, "small", true)
			_right_body.add_child(ml)

		var cost_l := Label.new()
		cost_l.text = V2Loc.tf("eval_cost_line", [V2Palette.fmt_rub(int(ap["cost"])), V2Palette.fmt_rub(int(ap["final_payout"]))])
		V2Palette.style_label(cost_l, V2Palette.PAPER_MUTED, "small")
		_right_body.add_child(cost_l)

		var net: int = int(ap["net_profit"])
		var xp_g: int = 0 if bool(ap.get("is_rescue", false)) else 12
		var net_l := Label.new()
		net_l.text = V2Loc.tf("eval_profit_line" if net >= 0 else "eval_loss_line", [V2Palette.fmt_rub(net), xp_g])
		V2Palette.style_label(net_l, V2Palette.CYAN if net >= 0 else V2Palette.CORAL, "body", true)
		_right_body.add_child(net_l)

		_sell_btn = Button.new()
		_sell_btn.name = "BtnSell"
		_sell_btn.custom_minimum_size = Vector2(0, 50)
		_sell_btn.text = V2Loc.tf("eval_sell_btn", [V2Palette.fmt_rub(int(ap["final_payout"]))])
		V2Palette.style_button(_sell_btn, "primary" if net >= 0 else "danger", "small", true)
		var pid2: String = String(ap.get("pack_id", ""))
		_sell_btn.pressed.connect(func():
			_phase_lock_key = true
			V2State.sell_active_pack(pid2)
		)
		_right_body.add_child(_sell_btn)

func _build_supplier_shelf() -> void:
	var sh_t := Label.new()
	sh_t.text = V2Loc.t("shelf_title")
	V2Palette.style_label(sh_t, V2Palette.AMBER, "header", true)
	_right_body.add_child(sh_t)

	if V2State.can_use_rescue():
		var rc := PanelContainer.new()
		rc.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CORAL, 10, 2))
		var rv := VBoxContainer.new()
		rv.add_theme_constant_override("separation", 6)
		rc.add_child(rv)
		var rl := Label.new()
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.text = V2Loc.t("rescue_desc")
		V2Palette.style_label(rl, V2Palette.CORAL, "small")
		rv.add_child(rl)
		var rb := Button.new()
		rb.custom_minimum_size = Vector2(0, 44)
		rb.text = V2Loc.t("rescue_btn")
		V2Palette.style_button(rb, "primary", "small", true)
		rb.pressed.connect(func(): V2State.start_rescue_pack())
		rv.add_child(rb)
		_right_body.add_child(rc)

	var cap: int = V2State.get_stack_cap()
	var auto_q: Array = V2State.get_auto_queue()
	for cat in V2Catalog.PACK_ORDER:
		var def: Dictionary = V2Catalog.PACK_DEFS[cat]
		var st: Dictionary = V2State.get_cat_stat(cat)
		var unlocked: bool = bool(st["unlocked"])
		var lv: int = int(st["lv"])
		var xp: int = int(st["xp"])
		var xp_need: int = V2Catalog.xp_for_next_level(lv)
		var bonus_pct: int = int(round((V2Catalog.category_mult(lv) - 1.0) * 100.0))
		var cost: int = V2State.get_pack_cost(cat)
		var cnt: int = V2State.get_stack_count(cat)
		var auto_cnt: int = 0
		for aq_item in auto_q:
			if String((aq_item as Dictionary).get("cat", "")) == cat:
				auto_cnt += 1
		var rng: Vector2i = V2Catalog.get_display_range(cat, lv)
		var ev: int = V2Catalog.get_expected_value(cat, lv, V2State.has_gear("loupe"))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN if cnt > 0 else V2Palette.EDGE, 8, 1))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var hdr_row := HBoxContainer.new()
		var hdr := Label.new()
		hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr.text = V2Loc.t("cat_" + cat + "_name")
		V2Palette.style_label(hdr, V2Palette.AMBER if unlocked else V2Palette.EDGE_LT, "small", true)
		hdr_row.add_child(hdr)
		var pr_lbl := Label.new()
		pr_lbl.text = V2Loc.tf("shelf_unit_price", [V2Palette.fmt_rub(cost)])
		V2Palette.style_label(pr_lbl, V2Palette.CYAN if unlocked else V2Palette.EDGE_LT, "small", true)
		hdr_row.add_child(pr_lbl)
		cv.add_child(hdr_row)

		if not unlocked:
			var ul := Label.new()
			ul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if bool(def.get("requires_krsk", false)):
				ul.text = V2Loc.t("shelf_locked_krsk")
			else:
				ul.text = V2Loc.tf("shelf_locked_fmt", [V2Loc.t("cat_" + String(def["unlock_cat"]) + "_name"), int(def["unlock_lv"]), V2Palette.fmt_rub(int(def["unlock_cash"]))])
			V2Palette.style_label(ul, V2Palette.PAPER_MUTED, "small")
			cv.add_child(ul)
			_right_body.add_child(card)
			continue

		var xp_lbl := Label.new()
		xp_lbl.text = V2Loc.tf("shelf_lv_bonus", [lv, xp, xp_need, bonus_pct])
		V2Palette.style_label(xp_lbl, V2Palette.PAPER, "small")
		cv.add_child(xp_lbl)

		var pb := ProgressBar.new()
		pb.min_value = 0.0
		pb.max_value = float(xp_need)
		pb.value = float(xp)
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 6)
		cv.add_child(pb)

		var ml := Label.new()
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.text = V2Loc.tf("shelf_avg_range", [V2Palette.fmt_rub(ev), V2Palette.fmt_rub(rng.x), V2Palette.fmt_rub(rng.y)])
		V2Palette.style_label(ml, V2Palette.PAPER_MUTED, "small")
		cv.add_child(ml)

		var cost_prev := Label.new()
		cost_prev.name = "CostPrev_" + String(cat)
		cost_prev.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cost_prev.text = V2Loc.tf("shelf_preview_default", [V2Palette.fmt_rub(cost * 5), V2Palette.fmt_rub(cost * 10)])
		V2Palette.style_label(cost_prev, V2Palette.AMBER, "small")
		_cost_prev_lbls[String(cat)] = cost_prev

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		cv.add_child(row)
		var max_b: int = V2State.get_max_buyable(cat)
		var compact_card: bool = _is_compact()
		for qm in ["1", "5", "10", "max"]:
			var b := Button.new()
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 36)
			b.clip_text = true
			if qm == "1":
				b.text = V2Loc.tf("shelf_buy_1_short" if compact_card else "shelf_buy_1", [V2Palette.fmt_rub(cost)])
				b.size_flags_stretch_ratio = 1.6 if compact_card else 2.1
			elif qm == "max":
				b.text = V2Loc.t("shelf_buy_max_0") if compact_card else (V2Loc.tf("shelf_buy_max", [max_b]) if max_b > 0 else V2Loc.t("shelf_buy_max_0"))
				b.size_flags_stretch_ratio = 1.0 if compact_card else 1.2
			else:
				b.text = qm
				b.size_flags_stretch_ratio = 0.65
			b.disabled = (max_b <= 0) or (qm != "max" and max_b < int(qm))
			V2Palette.style_button(b, "primary" if (qm == "1" and not b.disabled) else "secondary", "small", qm == "1")
			var c_id := String(cat)
			var q_mode := String(qm)
			var qty_prev: int = maxi(1, max_b) if q_mode == "max" else int(q_mode)
			var tot_prev: int = qty_prev * cost
			var prev_cb := func():
				cost_prev.text = V2Loc.tf("shelf_preview_exact", [qty_prev, V2Palette.fmt_rub(tot_prev)])
			b.mouse_entered.connect(prev_cb)
			b.focus_entered.connect(prev_cb)
			b.pressed.connect(func(): V2State.buy_packs(c_id, q_mode))
			row.add_child(b)
			_buy_btns[cat + "_" + qm] = b
		cv.add_child(cost_prev)

		# Always stack counts & auto-button on separate clean full-width lines (fixes 1600x934 overlap!)
		if cnt > 0 or auto_cnt > 0:
			var sl := Label.new()
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sl.text = V2Loc.tf("shelf_counts", [cnt, cap, auto_cnt])
			V2Palette.style_label(sl, V2Palette.CYAN, "small")
			cv.add_child(sl)
			if V2State.has_gear("auto_opener") and cnt > 0 and V2State.get_active_contract() != "one_line":
				var ab_c := Button.new()
				ab_c.custom_minimum_size = Vector2(0, 34)
				ab_c.text = V2Loc.tf("shelf_to_auto", [mini(5, cnt)])
				V2Palette.style_button(ab_c, "accent", "small", true)
				var c_id_c := String(cat)
				ab_c.pressed.connect(func(): V2State.send_to_auto(c_id_c, 5))
				cv.add_child(ab_c)
		_right_body.add_child(card)

func _layout() -> void:
	if _hdr_panel == null:
		return
	var w: float = size.x
	var h: float = size.y
	var compact: bool = _is_compact()
	var pad_x: float = 16.0 if compact else 28.0
	var pad_y: float = 12.0 if compact else 20.0
	var gap: float = 12.0 if compact else 18.0
	var hdr_h: float = 64.0 if compact else 60.0
	var goal_h: float = 50.0 if compact else 46.0
	var nav_h: float = 62.0 if compact else 58.0
	var usable_w: float = w - pad_x * 2.0

	_hdr_panel.position = Vector2(pad_x, pad_y)
	_hdr_panel.size = Vector2(usable_w, hdr_h)
	var y: float = pad_y + hdr_h + 8.0
	_goal_panel.position = Vector2(pad_x, y)
	_goal_panel.size = Vector2(usable_w, goal_h)
	y += goal_h + 8.0
	var work_h: float = maxf(260.0, h - y - nav_h - pad_y - 10.0)
	var card_w: float = 490.0 if compact else 430.0
	var desk_w: float = usable_w - card_w - gap
	_desk_canvas.position = Vector2(pad_x, y)
	_desk_canvas.size = Vector2(desk_w, work_h)
	_right_panel.position = Vector2(pad_x + desk_w + gap, y)
	_right_panel.size = Vector2(card_w, work_h)
	_nav_panel.position = Vector2(pad_x, h - pad_y - nav_h)
	_nav_panel.size = Vector2(usable_w, nav_h)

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
	if _screen == "meta" and _meta_view.is_confirm_open() and k == KEY_ESCAPE:
		_meta_view.close_confirm()
		get_viewport().set_input_as_handled()
		return
	if _screen in ["krsk", "slot777", "meta", "gear", "case"] and k == KEY_ESCAPE:
		_show_screen("desk")
		get_viewport().set_input_as_handled()
		return
	if _screen == "ending" and k in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER]:
		_show_screen("desk")
		get_viewport().set_input_as_handled()
		return
	if _screen != "desk":
		return
	if _phase_lock_key and k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		get_viewport().set_input_as_handled()
		return
	if _desk_canvas.handle_key(ke):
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

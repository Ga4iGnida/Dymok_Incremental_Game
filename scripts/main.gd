extends Control

var _stage: Control
var _desk: DeskStation
var _slot: SlotStation
var _krsk: KrskStation
var _tree: SkillTreeView
var _catalog: CatalogView
var _settings: SettingsView
var _hud: GameHUD
var _perk_draft: PerkDraftView
var _ending: EndingView
var _pause_layer: Control
var _pause_title: Label
var _pause_hint: Label
var _pause_resume: Button
var _pause_save: Button
var _pause_settings: Button
var _title_layer: Control
var _title_sub: Label
var _title_flavor: Label
var _title_btn: Button
var _title_lang: Button
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_timer: float = 0.0
var _flash_rect: ColorRect
var _flash_alpha: float = 0.0
var _shake: float = 0.0
var _cur_tab: String = "desk"
var _rng := RandomNumberGenerator.new()

func _fit_full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.size = Vector2(1280, 720)

func _ready() -> void:
	_rng.randomize()
	_fit_full(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_stage = Control.new()
	add_child(_stage)
	_fit_full(_stage)

	_desk = DeskStation.new()
	_desk.request_ending.connect(func():
		GameState.set_modal_pause(true)
		_ending.open_ending()
	)
	_desk.request_open_tree.connect(_open_tree_node)
	_stage.add_child(_desk)
	_fit_full(_desk)

	_slot = SlotStation.new()
	_slot.visible = false
	_slot.request_open_tree.connect(_open_tree_node)
	_stage.add_child(_slot)
	_fit_full(_slot)

	_krsk = KrskStation.new()
	_krsk.visible = false
	_krsk.request_open_tree.connect(_open_tree_node)
	_stage.add_child(_krsk)
	_fit_full(_krsk)

	_tree = SkillTreeView.new()
	_tree.visible = false
	_stage.add_child(_tree)
	_fit_full(_tree)

	_catalog = CatalogView.new()
	_catalog.visible = false
	_stage.add_child(_catalog)
	_fit_full(_catalog)

	_settings = SettingsView.new()
	_settings.visible = false
	_stage.add_child(_settings)
	_fit_full(_settings)

	_hud = GameHUD.new()
	_hud.visible = false
	_hud.tab_selected.connect(_switch_tab)
	add_child(_hud)

	_toast_panel = PanelContainer.new()
	_toast_panel.position = Vector2(280, 668)
	_toast_panel.size = Vector2(720, 38)
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.GOLD, 8, 4))
	add_child(_toast_panel)

	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Palette.style_label(_toast_lbl, Palette.GOLD, 13, false)
	_toast_panel.add_child(_toast_lbl)

	_perk_draft = PerkDraftView.new()
	_perk_draft.visible = false
	_perk_draft.picked.connect(func(): GameState.set_modal_pause(false))
	add_child(_perk_draft)
	_fit_full(_perk_draft)

	_ending = EndingView.new()
	_ending.visible = false
	_ending.closed.connect(func(): GameState.set_modal_pause(false))
	_ending.prestiged.connect(func():
		GameState.set_modal_pause(false)
		_switch_tab("desk")
		_desk.mask.spawn_parcel(0)
	)
	add_child(_ending)
	_fit_full(_ending)

	_build_pause_overlay()
	_fit_full(_pause_layer)

	_flash_rect = ColorRect.new()
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_rect)
	_fit_full(_flash_rect)

	_build_title()
	_fit_full(_title_layer)

	GameState.toast_posted.connect(_show_toast)
	GameState.screen_fx.connect(_trigger_fx)
	GameState.audit_finished.connect(func(_ok, choices):
		GameState.set_modal_pause(true)
		_perk_draft.show_choices(choices)
	)
	GameState.pause_changed.connect(func(is_p: bool):
		_pause_layer.visible = is_p and GameState.in_game
		if is_p:
			_refresh_pause_overlay()
	)
	GameState.run_replaced.connect(func():
		_pause_layer.visible = false
		_perk_draft.visible = false
		_ending.visible = false
	)
	GameState.lang_changed.connect(func():
		_refresh_title()
		_refresh_pause_overlay()
	)

func _build_pause_overlay() -> void:
	_pause_layer = Control.new()
	_pause_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_layer.visible = false
	add_child(_pause_layer)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(dim)

	var card := PanelContainer.new()
	card.position = Vector2(390, 210)
	card.size = Vector2(500, 300)
	card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.AMBER, 22, 8))
	_pause_layer.add_child(card)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	_pause_title = Label.new()
	_pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_pause_title, Palette.AMBER, 22, true)
	v.add_child(_pause_title)

	_pause_hint = Label.new()
	_pause_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_pause_hint, Palette.PAPER_LT, 13)
	v.add_child(_pause_hint)

	_pause_resume = Button.new()
	_pause_resume.custom_minimum_size = Vector2(320, 44)
	_pause_resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_pause_resume, Palette.MAT, Palette.AMBER, Palette.WHITE, 14, true)
	_pause_resume.pressed.connect(func(): GameState.set_paused(false))
	v.add_child(_pause_resume)

	_pause_save = Button.new()
	_pause_save.custom_minimum_size = Vector2(320, 38)
	_pause_save.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_pause_save, Palette.CONCRETE, Palette.TOXIC, Palette.WHITE, 13)
	_pause_save.pressed.connect(func():
		var saved: bool = GameState.save_now()
		_show_toast(Loc.t("set_saved") if saved else Loc.t("set_save_failed"), Palette.TOXIC if saved else Palette.RED_LT)
		AudioSynth.play("buy", 1.0, -7.0)
	)
	v.add_child(_pause_save)

	_pause_settings = Button.new()
	_pause_settings.custom_minimum_size = Vector2(320, 38)
	_pause_settings.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_pause_settings, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	_pause_settings.pressed.connect(func():
		GameState.set_paused(false)
		_switch_tab("settings")
	)
	v.add_child(_pause_settings)
	_refresh_pause_overlay()

func _refresh_pause_overlay() -> void:
	if _pause_layer == null:
		return
	_pause_title.text = Loc.t("paused_title")
	_pause_hint.text = Loc.t("paused_hint")
	_pause_resume.text = Loc.t("resume_btn")
	_pause_save.text = Loc.t("set_save_now")
	_pause_settings.text = Loc.t("pause_open_settings")

func _build_title() -> void:
	_title_layer = Control.new()
	_title_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_title_layer)

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.06, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_layer.add_child(dim)

	var card := PanelContainer.new()
	card.position = Vector2(260, 140)
	card.size = Vector2(760, 440)
	card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.GOLD, 28, 10))
	_title_layer.add_child(card)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	card.add_child(v)

	var logo := Label.new()
	logo.name = "Logo"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(logo, Palette.GOLD, 28, true)
	logo.text = Loc.t("game_title")
	v.add_child(logo)

	_title_sub = Label.new()
	_title_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_title_sub, Palette.RED_LT, 14, true)
	v.add_child(_title_sub)

	_title_flavor = Label.new()
	_title_flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_title_flavor, Palette.PAPER_LT, 18)
	v.add_child(_title_flavor)

	_title_btn = Button.new()
	_title_btn.custom_minimum_size = Vector2(360, 62)
	_title_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_title_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 18, true)
	_title_btn.pressed.connect(_start_game)
	v.add_child(_title_btn)

	_title_lang = Button.new()
	_title_lang.custom_minimum_size = Vector2(180, 38)
	_title_lang.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_title_lang, Palette.CONCRETE, Palette.NICOTINE, Palette.WHITE, 13)
	_title_lang.pressed.connect(func(): GameState.toggle_lang())
	v.add_child(_title_lang)

	_refresh_title()

func _refresh_title() -> void:
	if _title_layer == null:
		return
	var logo := _title_layer.find_child("Logo", true, false) as Label
	if logo != null:
		logo.text = Loc.t("game_title")
	_title_sub.text = Loc.t("game_subtitle")
	_title_flavor.text = Loc.t("title_flavor")
	var has_progress := int(GameState.data.get("opened_count", 0)) > 0
	_title_btn.text = Loc.t("btn_continue") if has_progress else Loc.t("btn_start")
	_title_lang.text = "RU / EN  (" + Loc.lang.to_upper() + ")"

func _start_game() -> void:
	AudioSynth.play("stamp", 1.0, -3.0)
	_title_layer.visible = false
	_hud.visible = true
	GameState.in_game = true
	_switch_tab("desk")
	_trigger_fx(3.0, Palette.GOLD)
	if int(GameState.data.get("opened_count", 0)) == 0:
		_show_toast(Loc.t("dir_first_pack"), Palette.GOLD)

func _open_tree_node(node_id: String) -> void:
	_switch_tab("tree")
	_tree.focus_node(node_id)

func _switch_tab(tab_id: String) -> void:
	_cur_tab = tab_id
	_toast_panel.visible = false
	_toast_timer = 0.0
	_flash_alpha = 0.0
	_flash_rect.color = Color(1, 1, 1, 0)
	if tab_id == "catalog":
		var unread_before: int = GameState.unread_notes
		if unread_before > 0:
			_catalog.open_with_mode("notes", unread_before)
		GameState.mark_notes_read()
	_hud.set_active_tab(tab_id)
	var views := {
		"desk": _desk,
		"777": _slot,
		"krsk": _krsk,
		"tree": _tree,
		"catalog": _catalog,
		"settings": _settings,
	}
	for k in views.keys():
		var v: Control = views[k]
		if k == tab_id:
			v.visible = true
			_fit_full(v)
			v.modulate.a = 0.0
			var tw := create_tween()
			tw.tween_property(v, "modulate:a", 1.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			v.queue_redraw()
		else:
			v.visible = false
	AudioSynth.play("tab", 1.0, -10.0)

func _show_toast(text: String, col: Color) -> void:
	_toast_lbl.text = text
	_toast_lbl.add_theme_color_override("font_color", col)
	_toast_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, col, 8, 4))
	_toast_panel.visible = true
	_toast_timer = 2.6

func _trigger_fx(shake: float, flash_col: Color) -> void:
	if _cur_tab != "desk":
		return
	_shake = maxf(_shake, minf(shake, 6.0))
	_flash_rect.color = Color(flash_col.r, flash_col.g, flash_col.b, 0.16)
	_flash_alpha = 0.16

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - dt * 24.0)
		_stage.position = Vector2(round(_rng.randf_range(-_shake, _shake)), round(_rng.randf_range(-_shake, _shake)))
	elif _stage.position != Vector2.ZERO:
		_stage.position = Vector2.ZERO
	if _flash_alpha > 0.0:
		_flash_alpha = maxf(0.0, _flash_alpha - dt * 1.4)
		var c := _flash_rect.color
		_flash_rect.color = Color(c.r, c.g, c.b, _flash_alpha)
	if _toast_timer > 0.0:
		_toast_timer -= dt
		if _toast_timer <= 0.0:
			_toast_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not GameState.in_game:
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner is TextEdit:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if _perk_draft.visible:
			return
		if _ending.visible:
			if k == KEY_ESCAPE and _ending.can_close_post():
				_ending.visible = false
				GameState.set_modal_pause(false)
			return
		match k:
			KEY_P: GameState.toggle_pause()
			KEY_SPACE:
				if not GameState.is_paused():
					GameState.stamp_action()
			KEY_1:
				GameState.set_paused(false)
				_switch_tab("desk")
			KEY_2:
				GameState.set_paused(false)
				_switch_tab("777")
			KEY_3:
				GameState.set_paused(false)
				_switch_tab("krsk")
			KEY_4:
				GameState.set_paused(false)
				_switch_tab("tree")
			KEY_5:
				GameState.set_paused(false)
				_switch_tab("catalog")
			KEY_6:
				GameState.set_paused(false)
				_switch_tab("settings")
			KEY_M: GameState.toggle_mute()
			KEY_L: GameState.toggle_lang()
			KEY_ESCAPE:
				if GameState.paused:
					GameState.set_paused(false)
				elif _cur_tab != "desk":
					_switch_tab("desk")
				else:
					GameState.toggle_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		GameState.save_now()

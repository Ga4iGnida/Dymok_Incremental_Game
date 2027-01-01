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
var _title_layer: Control
var _title_sub: Label
var _title_flavor: Label
var _title_btn: Button
var _title_lang: Button
var _toast_lbl: Label
var _toast_timer: float = 0.0
var _flash_rect: ColorRect
var _flash_alpha: float = 0.0
var _shake: float = 0.0
var _cur_tab: String = "desk"
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)

	_desk = DeskStation.new()
	_desk.request_ending.connect(func(): _ending.open_ending())
	_desk.request_open_tree.connect(_open_tree_node)
	_stage.add_child(_desk)

	_slot = SlotStation.new()
	_slot.visible = false
	_slot.request_open_tree.connect(_open_tree_node)
	_stage.add_child(_slot)

	_krsk = KrskStation.new()
	_krsk.visible = false
	_krsk.request_open_tree.connect(_open_tree_node)
	_stage.add_child(_krsk)

	_tree = SkillTreeView.new()
	_tree.visible = false
	_stage.add_child(_tree)

	_catalog = CatalogView.new()
	_catalog.visible = false
	_stage.add_child(_catalog)

	_settings = SettingsView.new()
	_settings.visible = false
	_stage.add_child(_settings)

	_hud = GameHUD.new()
	_hud.visible = false
	_hud.tab_selected.connect(_switch_tab)
	add_child(_hud)

	_toast_lbl = Label.new()
	_toast_lbl.position = Vector2(280, 62)
	_toast_lbl.size = Vector2(720, 32)
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_lbl.visible = false
	Palette.style_label(_toast_lbl, Palette.GOLD, 16, true)
	add_child(_toast_lbl)

	_perk_draft = PerkDraftView.new()
	_perk_draft.visible = false
	add_child(_perk_draft)

	_ending = EndingView.new()
	_ending.visible = false
	_ending.prestiged.connect(func():
		_switch_tab("desk")
		_desk.mask.spawn_parcel(0)
	)
	add_child(_ending)

	_flash_rect = ColorRect.new()
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_flash_rect)

	_build_title()

	GameState.toast_posted.connect(_show_toast)
	GameState.screen_fx.connect(_trigger_fx)
	GameState.audit_finished.connect(func(_ok, choices):
		_perk_draft.show_choices(choices)
	)
	GameState.lang_changed.connect(_refresh_title)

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
	if tab_id == "catalog":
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
			v.position = Vector2(28, 0)
			var tw := create_tween()
			tw.tween_property(v, "position", Vector2.ZERO, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		else:
			v.visible = false
	AudioSynth.play("coin", 0.92, -10.0)

func _show_toast(text: String, col: Color) -> void:
	_toast_lbl.text = text
	_toast_lbl.add_theme_color_override("font_color", col)
	_toast_lbl.visible = true
	_toast_timer = 2.6

func _trigger_fx(shake: float, flash_col: Color) -> void:
	_shake = maxf(_shake, shake)
	_flash_rect.color = Color(flash_col.r, flash_col.g, flash_col.b, 0.24)
	_flash_alpha = 0.24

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
			_toast_lbl.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not GameState.in_game:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		match k:
			KEY_SPACE: GameState.stamp_action()
			KEY_1: _switch_tab("desk")
			KEY_2: _switch_tab("777")
			KEY_3: _switch_tab("krsk")
			KEY_4: _switch_tab("tree")
			KEY_5: _switch_tab("catalog")
			KEY_6: _switch_tab("settings")
			KEY_M: GameState.toggle_mute()
			KEY_L: GameState.toggle_lang()
			KEY_ESCAPE:
				if _cur_tab != "desk":
					_switch_tab("desk")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		GameState.save_now()

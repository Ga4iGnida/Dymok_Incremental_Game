extends Control

const TITLE_ART_PATH := "res://assets/art/title_doorway.png"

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
var _title_art: TextureRect
var _title_sub: Label
var _title_meta: Label
var _title_backup_lbl: Label
var _title_btn: Button
var _title_settings_btn: Button
var _title_lang: Button
var _recovery_layer: Control
var _rec_title: Label
var _rec_body: Label
var _rec_raw_box: TextEdit
var _rec_fresh_armed: bool = false
var _rec_fresh_btn: Button
var _rec_btn_bak: Button
var _rec_btn_raw: Button
var _beat_panel: PanelContainer
var _beat_title_lbl: Label
var _beat_body_lbl: Label
var _beat_timer: float = 0.0
var _active_beat: Dictionary = {}
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_timer: float = 0.0
var _toast_queue: Array[Dictionary] = []
var _flash_rect: ColorRect
var _flash_alpha: float = 0.0
var _shake: float = 0.0
var _cur_tab: String = "desk"
var _return_to_pause: bool = false
var _settings_from_title: bool = false
var _perk_draft_deferred: bool = false
var _rng := RandomNumberGenerator.new()

func _fit_full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _ready() -> void:
	_rng.randomize()
	_fit_full(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_stage = Control.new()
	_stage.visible = false # Standalone title: NEVER let desk/shredder peek behind Title! (A1)
	add_child(_stage)
	_fit_full(_stage)

	_desk = DeskStation.new()
	_desk.request_ending.connect(func():
		GameState.set_modal_pause(true)
		_ending.open_ending()
	)
	_desk.request_open_tree.connect(_open_tree_node)
	_desk.request_open_krsk.connect(func(): _switch_tab("krsk"))
	_desk.request_open_pending_perk.connect(func():
		_perk_draft_deferred = false
		_sync_pending_perk_modal()
	)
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
	_settings.request_back.connect(_handle_settings_back)
	_stage.add_child(_settings)
	_fit_full(_settings)

	_hud = GameHUD.new()
	_hud.visible = false
	_hud.tab_selected.connect(func(tid: String):
		if _pause_layer.visible or _perk_draft.visible or _ending.visible or _recovery_layer.visible:
			_hud.set_active_tab(_cur_tab)
			return
		_switch_tab(tid)
	)
	add_child(_hud)

	_toast_panel = PanelContainer.new()
	_toast_panel.position = Vector2(220, 622)
	_toast_panel.size = Vector2(840, 38)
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

	# Non-blocking cinematic Story Beat subtitle strip (bottom edge, MOUSE_FILTER_IGNORE so it never eats clicks!)
	_beat_panel = PanelContainer.new()
	_beat_panel.position = Vector2(220, 666)
	_beat_panel.size = Vector2(840, 48)
	_beat_panel.visible = false
	_beat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_beat_panel.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.04, 0.05, 0.09, 0.92), Palette.CYAN, 8, 4))
	add_child(_beat_panel)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	_beat_panel.add_child(bv)
	_beat_title_lbl = Label.new()
	_beat_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_beat_title_lbl, Palette.CYAN, 13, true)
	bv.add_child(_beat_title_lbl)
	_beat_body_lbl = Label.new()
	_beat_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_beat_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_beat_body_lbl, Palette.PAPER_LT, 12)
	bv.add_child(_beat_body_lbl)

	_perk_draft = PerkDraftView.new()
	_perk_draft.visible = false
	_perk_draft.picked.connect(func():
		_perk_draft_deferred = false
		_recompute_pause_reasons()
		if _desk.is_result_open():
			_desk._result_next_btn.grab_focus()
	)
	_perk_draft.deferred_closed.connect(func():
		_perk_draft_deferred = true
		_recompute_pause_reasons()
		_desk._refresh()
	)
	add_child(_perk_draft)
	_fit_full(_perk_draft)

	_ending = EndingView.new()
	_ending.visible = false
	_ending.closed.connect(func():
		_recompute_pause_reasons()
		_restore_scene_audio_after_ending()
	)
	_ending.deferred_closed.connect(func():
		_recompute_pause_reasons()
		_restore_scene_audio_after_ending()
	)
	_ending.prestiged.connect(func():
		_recompute_pause_reasons()
		_switch_tab("desk")
		_desk.ensure_parcel_ready()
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

	_build_recovery_overlay()
	_fit_full(_recovery_layer)

	GameState.toast_posted.connect(_show_toast)
	GameState.screen_fx.connect(_trigger_fx)
	GameState.save_status_changed.connect(func(ok: bool, _msg: String):
		if not ok:
			_show_toast(Loc.t("save_warn_banner"), Palette.RED_LT)
	)
	GameState.audit_finished.connect(func(survived: bool, choices: Array):
		_perk_draft_deferred = false
		if survived:
			_perk_draft.show_choices(choices)
		else:
			_perk_draft.show_failure_receipt(GameState.last_audit_result)
		_recompute_pause_reasons()
	)
	GameState.pause_changed.connect(func(_is_p: bool):
		_pause_layer.visible = GameState.paused and GameState.in_game and not _settings.visible
		if _pause_layer.visible:
			_refresh_pause_overlay()
			_pause_resume.grab_focus()
		elif _perk_draft.visible:
			pass
		elif _desk != null and _desk.is_result_open():
			_desk._result_next_btn.grab_focus()
	)
	GameState.run_replaced.connect(func():
		_pause_layer.visible = false
		_perk_draft.visible = false
		_perk_draft_deferred = false
		_ending.visible = false
		_return_to_pause = false
		_refresh_title()
		_recompute_pause_reasons()
		if GameState.in_game and not _title_layer.visible and not _settings.visible:
			_sync_pending_perk_modal()
	)
	GameState.lang_changed.connect(func():
		_refresh_title()
		_refresh_pause_overlay()
		_refresh_recovery_overlay()
		_refresh_beat_banner()
		# Clear pre-formatted transient toast so zero stale-locale banners linger
		_toast_panel.visible = false
		_toast_timer = 0.0
	)
	GameState.story_beat_triggered.connect(_show_story_beat)
	GameState.coax_knocked.connect(func(): _trigger_fx(4.0, Palette.CYAN))
	GameState.settings_changed.connect(func(): Palette.reapply_scale_recursive(self))
	GameState.recovery_needed.connect(_show_recovery)

	GameState.ending_triggered.connect(func(eid: String):
		AudioSynth.set_scene_audio("end_a" if eid == "a" else "end_b")
	)
	if GameState.load_status == "needs_recovery":
		_show_recovery({"error": GameState.recovery_error, "raw": GameState.recovery_raw})
	else:
		AudioSynth.set_scene_audio("title")
		_title_btn.grab_focus()

func _build_pause_overlay() -> void:
	_pause_layer = Control.new()
	_pause_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_layer.visible = false
	add_child(_pause_layer)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.80)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_layer.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var card := PanelContainer.new()
	card.position = Vector2(390, 200)
	card.size = Vector2(500, 320)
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
	_pause_resume.pressed.connect(func():
		_return_to_pause = false
		GameState.set_paused(false)
	)
	v.add_child(_pause_resume)

	_pause_save = Button.new()
	_pause_save.custom_minimum_size = Vector2(320, 38)
	_pause_save.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_pause_save, Palette.CONCRETE, Palette.TOXIC, Palette.WHITE, 13)
	_pause_save.pressed.connect(func():
		var saved: bool = GameState.save_now()
		_show_toast(Loc.t("set_saved") if saved else Loc.t("set_save_failed"), Palette.TOXIC if saved else Palette.RED_LT)
		AudioSynth.play("buy" if saved else "error", 1.0, -7.0)
	)
	v.add_child(_pause_save)

	_pause_settings = Button.new()
	_pause_settings.custom_minimum_size = Vector2(320, 38)
	_pause_settings.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_pause_settings, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	_pause_settings.pressed.connect(func():
		# Keep manual pause active so Esc/Back returns right to Pause! (U1)
		_return_to_pause = true
		_pause_layer.visible = false
		_switch_tab("settings")
		_settings.focus_initial()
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
	_title_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_title_layer)

	# Full-bleed doorway pixel-art scene (Gazelle outside Nemirovicha 156, zero HUD! A1)
	_title_art = TextureRect.new()
	_title_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_title_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_title_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(TITLE_ART_PATH):
		_title_art.texture = load(TITLE_ART_PATH) as Texture2D
	_title_layer.add_child(_title_art)
	_title_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Soft horizontal gradient scrim so editorial title block reads cleanly without a hard seam
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	grad.colors = PackedColorArray([
		Color(0.03, 0.04, 0.07, 0.84),
		Color(0.03, 0.04, 0.07, 0.56),
		Color(0.03, 0.04, 0.07, 0.0),
	])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 256
	grad_tex.fill_from = Vector2(0.0, 0.5)
	grad_tex.fill_to = Vector2(1.0, 0.5)
	var left_scrim := TextureRect.new()
	left_scrim.texture = grad_tex
	left_scrim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	left_scrim.position = Vector2(0, 0)
	left_scrim.size = Vector2(680, 720)
	left_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(left_scrim)

	var left_box := VBoxContainer.new()
	left_box.position = Vector2(56, 136)
	left_box.size = Vector2(440, 460)
	left_box.add_theme_constant_override("separation", 18)
	_title_layer.add_child(left_box)

	var logo := Label.new()
	logo.name = "Logo"
	logo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(logo, Palette.GOLD, 30, true)
	logo.text = Loc.t("game_title")
	left_box.add_child(logo)

	_title_sub = Label.new()
	_title_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_title_sub, Palette.PAPER_LT, 16)
	left_box.add_child(_title_sub)

	_title_meta = Label.new()
	Palette.style_label(_title_meta, Palette.CYAN, 13)
	left_box.add_child(_title_meta)

	_title_backup_lbl = Label.new()
	_title_backup_lbl.visible = false
	_title_backup_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_title_backup_lbl, Palette.AMBER, 13)
	left_box.add_child(_title_backup_lbl)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	left_box.add_child(spacer)

	_title_btn = Button.new()
	_title_btn.custom_minimum_size = Vector2(360, 62)
	_title_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	Palette.style_button(_title_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 16, true)
	_title_btn.pressed.connect(_start_game)
	left_box.add_child(_title_btn)

	var sec_row := HBoxContainer.new()
	sec_row.add_theme_constant_override("separation", 12)
	left_box.add_child(sec_row)

	_title_settings_btn = Button.new()
	_title_settings_btn.custom_minimum_size = Vector2(190, 40)
	Palette.style_button(_title_settings_btn, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	_title_settings_btn.pressed.connect(_open_settings_from_title)
	sec_row.add_child(_title_settings_btn)

	_title_lang = Button.new()
	_title_lang.custom_minimum_size = Vector2(158, 40)
	Palette.style_button(_title_lang, Palette.CONCRETE, Palette.NICOTINE, Palette.WHITE, 13)
	_title_lang.pressed.connect(func(): GameState.toggle_lang())
	sec_row.add_child(_title_lang)

	_refresh_title()

func _refresh_title() -> void:
	if _title_layer == null:
		return
	var logo := _title_layer.find_child("Logo", true, false) as Label
	if logo != null:
		logo.text = Loc.t("game_title")
	_title_sub.text = Loc.t("title_tagline")
	var prestige_n: int = int(GameState.data.get("prestige", 0))
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	var has_progress: bool = opened_n > 0 or prestige_n > 0
	var is_fresh_audit: bool = prestige_n > 0 and opened_n == 0
	if is_fresh_audit:
		_title_meta.visible = true
		_title_meta.text = Loc.tf("title_audit_plus_meta", [
			prestige_n,
			(GameState.data.get("catalog", {}) as Dictionary).size(),
			(GameState.data.get("notes", []) as Array).size(),
		])
	elif has_progress:
		_title_meta.visible = true
		_title_meta.text = Loc.tf("title_continue_meta", [
			int(GameState.data.get("shift", 1)),
			(GameState.data.get("catalog", {}) as Dictionary).size(),
			(GameState.data.get("notes", []) as Array).size(),
		])
	else:
		_title_meta.visible = false
	_title_backup_lbl.visible = (GameState.load_status == "recovered_backup")
	_title_backup_lbl.text = Loc.t("title_backup_note")
	_title_btn.text = Loc.t("btn_new_shift_plus") if is_fresh_audit else (Loc.t("btn_continue") if has_progress else Loc.t("btn_start"))
	_title_settings_btn.text = Loc.t("title_settings")
	_title_lang.text = "RU / EN  (" + Loc.lang.to_upper() + ")"

func _build_recovery_overlay() -> void:
	_recovery_layer = Control.new()
	_recovery_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_recovery_layer.visible = false
	add_child(_recovery_layer)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.90)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_recovery_layer.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var card := PanelContainer.new()
	card.position = Vector2(260, 140)
	card.size = Vector2(760, 440)
	card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.RED_LT, 22, 8))
	_recovery_layer.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	_rec_title = Label.new()
	_rec_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_rec_title, Palette.RED_LT, 20, true)
	v.add_child(_rec_title)

	_rec_body = Label.new()
	_rec_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rec_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_rec_body, Palette.PAPER_LT, 14)
	v.add_child(_rec_body)

	_rec_raw_box = TextEdit.new()
	_rec_raw_box.custom_minimum_size = Vector2(0, 170)
	_rec_raw_box.editable = false
	_rec_raw_box.visible = false
	_rec_raw_box.add_theme_font_override("font", Palette.get_ui_font())
	_rec_raw_box.add_theme_font_size_override("font_size", 12)
	v.add_child(_rec_raw_box)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)

	_rec_btn_bak = Button.new()
	_rec_btn_bak.custom_minimum_size = Vector2(210, 44)
	_rec_btn_bak.text = Loc.t("rec_try_bak")
	Palette.style_button(_rec_btn_bak, Palette.MAT, Palette.CYAN, Palette.WHITE, 12)
	_rec_btn_bak.pressed.connect(func():
		if GameState.try_recover_backup():
			_recovery_layer.visible = false
			_refresh_title()
			_title_btn.grab_focus()
	)
	row.add_child(_rec_btn_bak)

	_rec_btn_raw = Button.new()
	_rec_btn_raw.custom_minimum_size = Vector2(210, 44)
	_rec_btn_raw.text = Loc.t("rec_copy_raw")
	Palette.style_button(_rec_btn_raw, Palette.CONCRETE, Palette.GOLD, Palette.WHITE, 12)
	_rec_btn_raw.pressed.connect(func():
		_rec_raw_box.text = GameState.recovery_raw
		_rec_raw_box.visible = true
	)
	row.add_child(_rec_btn_raw)

	_rec_fresh_btn = Button.new()
	_rec_fresh_btn.custom_minimum_size = Vector2(230, 44)
	_rec_fresh_btn.text = Loc.t("rec_fresh")
	Palette.style_button(_rec_fresh_btn, Palette.RED_DK, Palette.RED_LT, Palette.WHITE, 12)
	_rec_fresh_btn.pressed.connect(func():
		if not _rec_fresh_armed:
			_rec_fresh_armed = true
			_rec_fresh_btn.text = Loc.t("rec_fresh_confirm")
		else:
			if GameState.wipe_all():
				_rec_fresh_armed = false
				_recovery_layer.visible = false
				_recompute_pause_reasons()
				_refresh_title()
				_title_btn.grab_focus()
			else:
				_show_toast(Loc.t("set_save_failed"), Palette.RED_LT)
	)
	row.add_child(_rec_fresh_btn)

func _refresh_recovery_overlay() -> void:
	if _recovery_layer == null or not _recovery_layer.visible:
		return
	_rec_title.text = Loc.t("rec_title")
	_rec_body.text = Loc.t("rec_body")
	if _rec_btn_bak != null:
		_rec_btn_bak.text = Loc.t("rec_try_bak")
	if _rec_btn_raw != null:
		_rec_btn_raw.text = Loc.t("rec_copy_raw")
	if _rec_fresh_btn != null:
		_rec_fresh_btn.text = Loc.t("rec_fresh_confirm") if _rec_fresh_armed else Loc.t("rec_fresh")

func _show_recovery(_info: Dictionary) -> void:
	_rec_fresh_armed = false
	_rec_raw_box.visible = false
	_recovery_layer.visible = true
	_refresh_recovery_overlay()
	_recompute_pause_reasons()
	if _rec_btn_bak != null:
		_rec_btn_bak.grab_focus()

func _restore_scene_audio_after_ending() -> void:
	var climax_active: bool = bool(GameState.data.get("vault_unlocked", false)) and String(GameState.data.get("ending_seen", "")) == ""
	AudioSynth.set_scene_audio("climax" if climax_active else _cur_tab)

func _recompute_pause_reasons() -> void:
	if _desk != null and _desk.is_result_open() and _cur_tab == "desk" and GameState.in_game:
		GameState.combo_paused = true
		GameState.push_pause_reason("reading")
	else:
		if _desk != null and _desk.is_result_open():
			GameState.combo_paused = false
		GameState.pop_pause_reason("reading")
	var modal_up: bool = (_perk_draft != null and _perk_draft.visible) \
		or (_ending != null and _ending.visible) \
		or (_recovery_layer != null and _recovery_layer.visible) \
		or (_settings != null and _settings.visible and _settings.is_confirm_open())
	if modal_up:
		GameState.push_pause_reason("modal")
	else:
		GameState.pop_pause_reason("modal")
	if _settings_from_title or (GameState.in_game and not GameState.is_station_live(_cur_tab)):
		GameState.push_pause_reason("menu_tab")
	else:
		GameState.pop_pause_reason("menu_tab")

func _sync_pending_perk_modal() -> void:
	if _perk_draft_deferred:
		return
	if not GameState.in_game or _title_layer.visible or _recovery_layer.visible or _settings.visible or _ending.visible:
		return
	if not GameState.pending_perk_choices.is_empty() and not _perk_draft.visible:
		_perk_draft.show_choices(GameState.pending_perk_choices)
		_recompute_pause_reasons()

func _show_story_beat(beat: Dictionary) -> void:
	_active_beat = beat
	_beat_timer = 4.6
	_refresh_beat_banner()
	_beat_panel.visible = true

func _refresh_beat_banner() -> void:
	if _beat_panel == null or _active_beat.is_empty():
		return
	_beat_title_lbl.text = "★ " + Loc.pick(String(_active_beat.get("title_ru", "")), String(_active_beat.get("title_en", "")))
	_beat_body_lbl.text = Loc.pick(String(_active_beat.get("ru", "")), String(_active_beat.get("en", "")))

func _open_settings_from_title() -> void:
	_settings_from_title = true
	_title_layer.visible = false
	_stage.visible = true
	_hud.visible = false
	_switch_tab("settings")
	_settings.focus_initial()

func _handle_settings_back() -> void:
	if _settings_from_title:
		_settings_from_title = false
		_settings.visible = false
		_stage.visible = false
		_title_layer.visible = true
		GameState.pop_pause_reason("menu_tab")
		_refresh_title()
		_title_btn.grab_focus()
	elif _return_to_pause:
		_return_to_pause = false
		_settings.visible = false
		_switch_tab("desk")
		GameState.push_pause_reason("manual")
		_pause_layer.visible = true
		_refresh_pause_overlay()
		_pause_resume.grab_focus()
	else:
		_switch_tab("desk")
		_sync_pending_perk_modal()
	_recompute_pause_reasons()

func _start_game() -> void:
	AudioSynth.play("stamp", 1.0, -3.0)
	_title_layer.visible = false
	_stage.visible = true
	_hud.visible = true
	GameState.in_game = true
	_desk.ensure_parcel_ready()
	_switch_tab("desk")
	_sync_pending_perk_modal()
	_recompute_pause_reasons()
	_trigger_fx(3.0, Palette.GOLD)

func _open_tree_node(node_id: String) -> void:
	_switch_tab("tree")
	_tree.focus_node(node_id)

func _switch_tab(tab_id: String) -> void:
	_cur_tab = tab_id
	_flash_alpha = 0.0
	_flash_rect.color = Color(1, 1, 1, 0)
	# Freeze timers on non-live menu tabs (U1!)
	if GameState.is_station_live(tab_id):
		GameState.pop_pause_reason("menu_tab")
	else:
		GameState.push_pause_reason("menu_tab")
	if tab_id in ["desk", "777", "krsk"]:
		var climax_active: bool = tab_id == "desk" and bool(GameState.data.get("vault_unlocked", false)) and String(GameState.data.get("ending_seen", "")) == ""
		AudioSynth.set_scene_audio("climax" if climax_active else tab_id)
	GameState.notify_station_visited(tab_id)
	_hud.set_active_tab(tab_id)
	var views: Dictionary = {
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
			if GameState.is_reduced_motion():
				v.modulate.a = 1.0
			else:
				v.modulate.a = 0.0
				var tw := create_tween()
				tw.tween_property(v, "modulate:a", 1.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			v.queue_redraw()
		else:
			v.visible = false
	_recompute_pause_reasons()
	if tab_id != "settings" and not _pause_layer.visible:
		_sync_pending_perk_modal()
	if tab_id == "desk" and _desk.is_result_open() and not _perk_draft.visible and not _pause_layer.visible:
		_desk._result_next_btn.grab_focus()
	AudioSynth.play("tab", 1.0, -10.0)

func _show_toast(text: String, col: Color) -> void:
	if _toast_panel.visible and _toast_timer > 0.35:
		if _toast_queue.size() < 5:
			_toast_queue.append({"text": text, "col": col})
		return
	_display_toast(text, col)

func _display_toast(text: String, col: Color) -> void:
	_toast_lbl.text = text
	_toast_lbl.add_theme_color_override("font_color", col)
	_toast_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, col, 8, 4))
	_toast_panel.visible = true
	_toast_timer = 2.6

func _trigger_fx(shake: float, flash_col: Color) -> void:
	if not (_cur_tab in ["desk", "777", "krsk"]) or GameState.is_reduced_motion():
		return
	if _cur_tab == "desk":
		_shake = maxf(_shake, minf(shake, 6.0))
	_flash_rect.color = Color(flash_col.r, flash_col.g, flash_col.b, 0.16)
	_flash_alpha = 0.16

func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	if _shake > 0.0 and not GameState.is_reduced_motion():
		_shake = maxf(0.0, _shake - dt * 24.0)
		_stage.position = Vector2(round(_rng.randf_range(-_shake, _shake)), round(_rng.randf_range(-_shake, _shake)))
	elif _stage.position != Vector2.ZERO:
		_stage.position = Vector2.ZERO
	if _flash_alpha > 0.0:
		_flash_alpha = maxf(0.0, _flash_alpha - dt * 1.4)
		var c: Color = _flash_rect.color
		_flash_rect.color = Color(c.r, c.g, c.b, _flash_alpha)
	if _toast_timer > 0.0:
		_toast_timer -= dt
		if _toast_timer <= 0.0:
			if not _toast_queue.is_empty():
				var nxt: Dictionary = _toast_queue.pop_front()
				_display_toast(String(nxt["text"]), nxt["col"])
			else:
				_toast_panel.visible = false
	if _beat_timer > 0.0:
		_beat_timer -= dt
		if _beat_timer <= 0.0:
			_beat_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var k: int = (event as InputEventKey).keycode
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	if focus_owner is TextEdit:
		if k == KEY_ESCAPE:
			focus_owner.release_focus()
		return
	# Recovery modal blocks all background hotkeys (U2)
	if _recovery_layer.visible:
		return
	# Settings confirm modal intercepts Esc cleanly (S1, S5)
	if _settings.visible and _settings.is_confirm_open():
		if k == KEY_ESCAPE:
			_settings.close_confirm()
		return
	# Settings opened from Title supports Esc -> Title (U1)
	if _settings_from_title:
		if k == KEY_ESCAPE:
			_handle_settings_back()
		return
	# Title screen keyboard shortcuts (U2!)
	if _title_layer.visible:
		if k == KEY_ENTER or k == KEY_KP_ENTER:
			_start_game()
		elif k == KEY_L:
			GameState.toggle_lang()
		elif k == KEY_S:
			_open_settings_from_title()
		return
	if not GameState.in_game:
		return
	# Manual pause overlay strictly owns input (blocks 1-6, Space, R, F, X!)
	if _pause_layer.visible:
		if k == KEY_P or k == KEY_ESCAPE:
			_return_to_pause = false
			GameState.set_paused(false)
		return
	if _perk_draft.visible:
		if _perk_draft.has_save_error() and k == KEY_ESCAPE:
			_perk_draft.defer_close()
		elif _perk_draft.is_dismissible() and (k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_ESCAPE):
			_perk_draft.dismiss()
		elif k == KEY_1 or k == KEY_2 or k == KEY_3:
			_perk_draft.pick_by_index(k - KEY_1)
		return
	if _ending.visible:
		if _ending.has_save_error() and k == KEY_ESCAPE:
			_ending.defer_close()
		elif _ending._epi_box.visible:
			if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
				_ending.advance_epilogue()
			elif k == KEY_ESCAPE:
				_ending.skip_epilogue()
		elif k == KEY_ESCAPE and _ending.can_close_post():
			_ending.close_post()
		return
	# First-discovery Result Card absorbs Enter/Space & allows P/Esc pause cleanly (U1/U4)
	if _cur_tab == "desk" and _desk.is_result_open():
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			_desk.dismiss_result_if_open()
		elif k == KEY_P or k == KEY_ESCAPE:
			GameState.set_paused(true)
		return
	# Station-local keyboard shortcuts (U2, G1, G11)
	if not GameState.is_paused():
		if _cur_tab == "desk" and _desk.handle_key(k):
			return
		elif _cur_tab == "777" and _slot.handle_key(k):
			return
		elif _cur_tab == "krsk" and _krsk.handle_key(k):
			return
	if _cur_tab == "tree" and _tree.handle_key(k):
		return
	match k:
		KEY_P:
			if _return_to_pause and _settings.visible:
				_handle_settings_back()
			else:
				GameState.toggle_pause()
		KEY_SPACE:
			if not GameState.is_paused():
				GameState.stamp_action()
		KEY_1:
			_return_to_pause = false
			GameState.set_paused(false)
			_switch_tab("desk")
		KEY_2:
			_return_to_pause = false
			GameState.set_paused(false)
			_switch_tab("777")
		KEY_3:
			_return_to_pause = false
			GameState.set_paused(false)
			_switch_tab("krsk")
		KEY_4:
			_return_to_pause = false
			GameState.set_paused(false)
			_switch_tab("tree")
		KEY_5:
			_return_to_pause = false
			GameState.set_paused(false)
			_switch_tab("catalog")
		KEY_6:
			_return_to_pause = false
			GameState.set_paused(false)
			_switch_tab("settings")
		KEY_M: GameState.toggle_mute()
		KEY_L: GameState.toggle_lang()
		KEY_ESCAPE:
			if _settings.visible and _return_to_pause:
				_handle_settings_back()
			elif GameState.paused:
				GameState.set_paused(false)
			elif _cur_tab != "desk":
				_switch_tab("desk")
			else:
				GameState.toggle_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		GameState.save_now()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if GameState.in_game:
			GameState.push_pause_reason("focus_lost")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		GameState.pop_pause_reason("focus_lost")

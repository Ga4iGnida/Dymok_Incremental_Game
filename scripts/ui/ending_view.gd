class_name EndingView
extends Control

signal closed
signal deferred_closed
signal prestiged

const SCENE_A_PATH := "res://assets/art/ending_a_scene.png"
const SCENE_B_PATH := "res://assets/art/ending_b_scene.png"

var _tex_a: Texture2D = null
var _tex_b: Texture2D = null
var _mode: String = "choice" # "choice" | "epilogue" | "post" | "pres_confirm"

var _bg_dim: ColorRect
var _scene_clip: Control
var _scene_art: TextureRect
var _scrim: ColorRect
var _panel: PanelContainer
var _epi_top_pill: PanelContainer
var _epi_title_lbl: Label
var _epi_beat_lbl: Label
var _epi_sub_panel: Control
var _epi_sub_lbl: Label
var _epi_box: HBoxContainer
var _btn_epi_next: Button
var _btn_epi_skip: Button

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
var _save_err_bar: PanelContainer
var _save_err_lbl: Label
var _btn_err_retry: Button
var _btn_err_export: Button
var _btn_err_defer: Button
var _failed_action: String = "" # "a" | "b" | "prestige"

var _epi_beats: Array = []
var _epi_idx: int = 0
var _epi_ending: String = ""
var _pending_next_mult: float = 1.65
var _cam_target_pos: Vector2 = Vector2.ZERO
var _cam_target_size: Vector2 = Vector2(1280, 360)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(SCENE_A_PATH):
		_tex_a = load(SCENE_A_PATH) as Texture2D
	if ResourceLoader.exists(SCENE_B_PATH):
		_tex_b = load(SCENE_B_PATH) as Texture2D

	# Completely opaque backdrop so HUD/desk NEVER peeks through!
	_bg_dim = ColorRect.new()
	_bg_dim.color = Color(0.02, 0.03, 0.05, 1.0)
	_bg_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg_dim)

	# Full-bleed clipped illustration stage with TRUE proportional panorama framing
	_scene_clip = Control.new()
	_scene_clip.clip_contents = true
	_scene_clip.position = Vector2(0, 0)
	_scene_clip.size = Vector2(1280, 540)
	_scene_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scene_clip)

	_scene_art = TextureRect.new()
	_scene_art.position = Vector2(0, 0)
	_scene_art.size = Vector2(1280, 360)
	_scene_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scene_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_scene_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_scene_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene_art.visible = false
	_scene_clip.add_child(_scene_art)

	_scrim = ColorRect.new()
	_scrim.color = Color(0.02, 0.03, 0.05, 0.62)
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scrim)

	# Cinematic Epilogue Chrome (hidden during choice/post)
	_epi_top_pill = PanelContainer.new()
	_epi_top_pill.position = Vector2(36, 26)
	_epi_top_pill.size = Vector2(540, 48)
	_epi_top_pill.visible = false
	_epi_top_pill.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.03, 0.04, 0.07, 0.80), Palette.CYAN, 12, 4))
	add_child(_epi_top_pill)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	_epi_top_pill.add_child(top_h)

	_epi_title_lbl = Label.new()
	_epi_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Palette.style_label(_epi_title_lbl, Palette.CYAN, 16, true)
	top_h.add_child(_epi_title_lbl)

	_epi_beat_lbl = Label.new()
	Palette.style_label(_epi_beat_lbl, Palette.GOLD, 12)
	top_h.add_child(_epi_beat_lbl)

	_epi_sub_panel = Control.new()
	_epi_sub_panel.position = Vector2(0, 520)
	_epi_sub_panel.size = Vector2(1280, 200)
	_epi_sub_panel.visible = false
	add_child(_epi_sub_panel)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.40, 1.0])
	grad.colors = PackedColorArray([
		Color(0.02, 0.03, 0.05, 0.0),
		Color(0.02, 0.03, 0.05, 0.82),
		Color(0.02, 0.03, 0.05, 0.94),
	])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.width = 64
	gtex.height = 128
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	var sub_bg := TextureRect.new()
	sub_bg.texture = gtex
	sub_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	sub_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epi_sub_panel.add_child(sub_bg)

	_epi_sub_lbl = Label.new()
	_epi_sub_lbl.position = Vector2(88, 42)
	_epi_sub_lbl.size = Vector2(1104, 82)
	_epi_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_epi_sub_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_epi_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_epi_sub_lbl, Palette.WHITE, 18)
	_epi_sub_panel.add_child(_epi_sub_lbl)

	_epi_box = HBoxContainer.new()
	_epi_box.position = Vector2(360, 134)
	_epi_box.size = Vector2(560, 48)
	_epi_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_epi_box.add_theme_constant_override("separation", 18)
	_epi_box.visible = false
	_epi_sub_panel.add_child(_epi_box)

	_btn_epi_next = Button.new()
	_btn_epi_next.custom_minimum_size = Vector2(240, 46)
	Palette.style_button(_btn_epi_next, Palette.MAT, Palette.CYAN, Palette.WHITE, 13, true)
	_btn_epi_next.pressed.connect(advance_epilogue)
	_epi_box.add_child(_btn_epi_next)

	_btn_epi_skip = Button.new()
	_btn_epi_skip.custom_minimum_size = Vector2(200, 46)
	Palette.style_button(_btn_epi_skip, Palette.CONCRETE, Palette.STEEL_LT, Palette.PAPER_LT, 12)
	_btn_epi_skip.pressed.connect(skip_epilogue)
	_epi_box.add_child(_btn_epi_skip)

	# Compact Centered Card for Choice & Post-Ending Summary
	_panel = PanelContainer.new()
	_panel.position = Vector2(180, 108)
	_panel.size = Vector2(920, 496)
	_panel.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.05, 0.06, 0.10, 0.92), Palette.CYAN, 22, 8))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(v)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_title, Palette.CYAN, 22, true)
	v.add_child(_title)

	_summary = Label.new()
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_summary, Palette.GOLD, 13)
	v.add_child(_summary)

	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(840, 152)
	Palette.style_label(_body, Palette.PAPER_LT, 15)
	v.add_child(_body)

	_choice_box = HBoxContainer.new()
	_choice_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_choice_box.add_theme_constant_override("separation", 24)
	v.add_child(_choice_box)

	var col_a := VBoxContainer.new()
	col_a.add_theme_constant_override("separation", 6)
	_btn_a = Button.new()
	_btn_a.custom_minimum_size = Vector2(380, 64)
	Palette.style_button(_btn_a, Palette.MAT, Palette.CYAN, Palette.WHITE, 13)
	_btn_a.pressed.connect(func(): _pick("a"))
	col_a.add_child(_btn_a)
	_perk_a_lbl = Label.new()
	_perk_a_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_perk_a_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perk_a_lbl.custom_minimum_size = Vector2(380, 36)
	Palette.style_label(_perk_a_lbl, Palette.CYAN, 12)
	col_a.add_child(_perk_a_lbl)
	_choice_box.add_child(col_a)

	var col_b := VBoxContainer.new()
	col_b.add_theme_constant_override("separation", 6)
	_btn_b = Button.new()
	_btn_b.custom_minimum_size = Vector2(380, 64)
	Palette.style_button(_btn_b, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 13)
	_btn_b.pressed.connect(func(): _pick("b"))
	col_b.add_child(_btn_b)
	_perk_b_lbl = Label.new()
	_perk_b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_perk_b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perk_b_lbl.custom_minimum_size = Vector2(380, 36)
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
	_post_box.add_theme_constant_override("separation", 24)
	_post_box.visible = false
	v.add_child(_post_box)

	_btn_keep = Button.new()
	_btn_keep.custom_minimum_size = Vector2(280, 48)
	Palette.style_button(_btn_keep, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 13)
	_btn_keep.pressed.connect(close_post)
	_post_box.add_child(_btn_keep)

	_btn_pres = Button.new()
	_btn_pres.custom_minimum_size = Vector2(360, 48)
	Palette.style_button(_btn_pres, Palette.MAGENTA_DK, Palette.GOLD, Palette.WHITE, 13, true)
	_btn_pres.pressed.connect(func():
		_mode = "pres_confirm"
		_post_box.visible = false
		_render_pres_confirm()
		_pres_confirm_box.visible = true
		_btn_pres_cancel.grab_focus()
		AudioSynth.play("audit", 1.0, -7.0)
	)
	_post_box.add_child(_btn_pres)

	_pres_confirm_box = HBoxContainer.new()
	_pres_confirm_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_pres_confirm_box.add_theme_constant_override("separation", 16)
	_pres_confirm_box.visible = false
	v.add_child(_pres_confirm_box)

	_pres_confirm_lbl = Label.new()
	Palette.style_label(_pres_confirm_lbl, Palette.GOLD, 12)
	_pres_confirm_box.add_child(_pres_confirm_lbl)

	_btn_pres_cancel = Button.new()
	_btn_pres_cancel.custom_minimum_size = Vector2(150, 44)
	Palette.style_button(_btn_pres_cancel, Palette.CONCRETE, Palette.CYAN, Palette.WHITE, 12)
	_btn_pres_cancel.pressed.connect(func():
		_mode = "post"
		_pres_confirm_box.visible = false
		_post_box.visible = true
		_btn_keep.grab_focus()
	)
	_pres_confirm_box.add_child(_btn_pres_cancel)

	_btn_pres_yes = Button.new()
	_btn_pres_yes.custom_minimum_size = Vector2(240, 44)
	Palette.style_button(_btn_pres_yes, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 12, true)
	_btn_pres_yes.pressed.connect(func():
		if GameState.trigger_prestige():
			_failed_action = ""
			_save_err_bar.visible = false
			_pres_confirm_box.visible = false
			visible = false
			prestiged.emit()
		else:
			_failed_action = "prestige"
			_refresh_save_err()
			_save_err_bar.visible = true
			_btn_err_retry.grab_focus()
	)
	_pres_confirm_box.add_child(_btn_pres_yes)

	# RC7 Blocker 1: Inline write-failure recovery bar for Ending A/B & Prestige
	_save_err_bar = PanelContainer.new()
	_save_err_bar.position = Vector2(180, 608)
	_save_err_bar.size = Vector2(920, 104)
	_save_err_bar.visible = false
	_save_err_bar.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.18, 0.05, 0.06, 0.96), Palette.RED_LT, 10, 6))
	add_child(_save_err_bar)

	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 6)
	_save_err_bar.add_child(ev)

	_save_err_lbl = Label.new()
	_save_err_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_err_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_save_err_lbl, Palette.RED_LT, 12, false, 1.20)
	ev.add_child(_save_err_lbl)

	var erow := HBoxContainer.new()
	erow.alignment = BoxContainer.ALIGNMENT_CENTER
	erow.add_theme_constant_override("separation", 12)
	ev.add_child(erow)

	_btn_err_retry = Button.new()
	_btn_err_retry.custom_minimum_size = Vector2(200, 36)
	Palette.style_button(_btn_err_retry, Palette.MAT, Palette.GOLD, Palette.WHITE, 12, true, 1.20)
	_btn_err_retry.pressed.connect(func():
		if _failed_action == "prestige":
			if GameState.trigger_prestige():
				_failed_action = ""
				_save_err_bar.visible = false
				_pres_confirm_box.visible = false
				visible = false
				prestiged.emit()
		elif _failed_action in ["a", "b"]:
			_pick(_failed_action)
	)
	erow.add_child(_btn_err_retry)

	_btn_err_export = Button.new()
	_btn_err_export.custom_minimum_size = Vector2(220, 36)
	Palette.style_button(_btn_err_export, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 12, true, 1.20)
	_btn_err_export.pressed.connect(func(): GameState.export_current_json_now())
	erow.add_child(_btn_err_export)

	_btn_err_defer = Button.new()
	_btn_err_defer.custom_minimum_size = Vector2(230, 36)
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
	_failed_action = ""
	visible = false
	deferred_closed.emit()

func close_post() -> void:
	_save_err_bar.visible = false
	_failed_action = ""
	visible = false
	closed.emit()

func _process(delta: float) -> void:
	if not visible or not _scene_art.visible:
		return
	if GameState.is_reduced_motion():
		_scene_art.position = _cam_target_pos
		_scene_art.size = _cam_target_size
		_scene_art.scale = Vector2.ONE
		return
	var dt: float = minf(delta, 0.05)
	_scene_art.position = _scene_art.position.lerp(_cam_target_pos, dt * 3.5)
	_scene_art.size = _scene_art.size.lerp(_cam_target_size, dt * 3.5)
	_scene_art.scale = Vector2.ONE

func _apply_camera_beat(ending_id: String, beat_idx: int) -> void:
	_scene_art.texture = _tex_a if ending_id == "a" else _tex_b
	_scene_art.visible = (_scene_art.texture != null)
	if _scene_art.texture == null:
		return
	var tsz: Vector2 = _scene_art.texture.get_size()
	var aspect: float = maxf(1.0, tsz.x / maxf(1.0, tsz.y))
	var wide_h: float = 1280.0 / aspect
	var wide_y: float = (540.0 - wide_h) * 0.5
	if GameState.is_reduced_motion() or beat_idx >= 2:
		# Exact proportional panoramic wide letterbox (zero distortion!)
		_cam_target_size = Vector2(1280.0, wide_h)
		_cam_target_pos = Vector2(0.0, wide_y)
	else:
		# Crisp proportional horizontal pan across 520px-tall native artwork
		var pan_h: float = 520.0
		var pan_w: float = pan_h * aspect
		var max_shift: float = maxf(0.0, pan_w - 1280.0)
		_cam_target_size = Vector2(pan_w, pan_h)
		if beat_idx == 0:
			_cam_target_pos = Vector2(0.0, 10.0)
		else:
			_cam_target_pos = Vector2(-max_shift, 10.0)
	_scene_art.scale = Vector2.ONE
	if GameState.is_reduced_motion() or beat_idx == 0:
		_scene_art.size = _cam_target_size
		_scene_art.position = _cam_target_pos

func _build_epi_beats(ending_id: String) -> Array:
	var l_extra: String = Loc.t("epi_a_l_reconciled" if ending_id == "a" else "epi_b_l_reconciled") if bool(GameState.data.get("l_folder_reconciled", false)) else ""
	if ending_id == "a":
		return [Loc.t("end_epi_a_1"), Loc.t("end_epi_a_2") + l_extra, Loc.t("end_epi_a_3")]
	return [Loc.t("end_epi_b_1"), Loc.t("end_epi_b_2") + l_extra, Loc.t("end_epi_b_3")]

func _on_lang_changed() -> void:
	if not visible:
		return
	match _mode:
		"choice":
			_render_choice()
		"epilogue":
			_epi_beats = _build_epi_beats(_epi_ending)
			_render_epilogue_frame()
		"post":
			_show_post(_epi_ending)
		"pres_confirm":
			_show_post(_epi_ending)
			_mode = "pres_confirm"
			_post_box.visible = false
			_render_pres_confirm()
			_pres_confirm_box.visible = true

	if _save_err_bar != null and _save_err_bar.visible:
		_refresh_save_err()

func _render_pres_confirm() -> void:
	var cur_mult: float = GameState.get_prestige_mult()
	var unlocked_e: Array = GameState.data.get("endings_unlocked", [])
	var e_str: String = ", ".join(unlocked_e).to_upper() if not unlocked_e.is_empty() else Loc.t("end_none")
	_pres_confirm_lbl.text = Loc.tf("end_pres_compare", [
		cur_mult,
		_pending_next_mult,
		(GameState.data.get("catalog", {}) as Dictionary).size(),
		(GameState.data.get("notes", []) as Array).size(),
		e_str,
	])
	_btn_pres_cancel.text = Loc.t("set_cancel")
	_btn_pres_yes.text = Loc.tf("end_pres_confirm_yes", [_pending_next_mult])

func _render_choice() -> void:
	_title.text = Loc.t("end_title")
	_title.add_theme_color_override("font_color", Palette.CYAN)
	_body.text = Loc.t("end_intro")
	_btn_a.text = Loc.t("end_choice_a")
	_btn_b.text = Loc.t("end_choice_b")
	_perk_a_lbl.text = Loc.t("end_perk_a")
	_perk_b_lbl.text = Loc.t("end_perk_b")
	_update_summary()

func open_ending() -> void:
	_save_err_bar.visible = false
	_failed_action = ""
	var already_chosen: String = String(GameState.data.get("cycle_ending_chosen", ""))
	if already_chosen in ["a", "b"]:
		_epi_ending = already_chosen
		_show_post(already_chosen)
		visible = true
		return
	_mode = "choice"
	_scene_art.texture = _tex_a
	_scene_art.visible = (_tex_a != null)
	_scene_art.position = Vector2.ZERO
	_scene_art.scale = Vector2.ONE
	_scrim.color = Color(0.02, 0.03, 0.05, 0.72)
	_scrim.visible = true
	_epi_top_pill.visible = false
	_epi_sub_panel.visible = false
	_epi_box.visible = false
	_panel.visible = true
	_choice_box.visible = true
	_post_info.visible = false
	_post_box.visible = false
	_pres_confirm_box.visible = false
	_render_choice()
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
	if not GameState.choose_ending(ending_id):
		if String(GameState.data.get("cycle_ending_chosen", "")) == "":
			_failed_action = ending_id
			_refresh_save_err()
			_save_err_bar.visible = true
			_btn_err_retry.grab_focus()
		return
	_failed_action = ""
	_save_err_bar.visible = false
	_epi_ending = ending_id
	_epi_idx = 0
	_mode = "epilogue"
	_epi_beats = _build_epi_beats(ending_id)
	_panel.visible = false
	_choice_box.visible = false
	_post_box.visible = false
	_post_info.visible = false
	_pres_confirm_box.visible = false
	_scrim.visible = false
	_epi_top_pill.visible = true
	_epi_sub_panel.visible = true
	_epi_box.visible = true
	_render_epilogue_frame()
	_btn_epi_next.grab_focus()

func _render_epilogue_frame() -> void:
	var accent: Color = Palette.CYAN if _epi_ending == "a" else Palette.GOLD
	_epi_title_lbl.text = Loc.t("end_title_a" if _epi_ending == "a" else "end_title_b")
	_epi_title_lbl.add_theme_color_override("font_color", accent)
	_epi_top_pill.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.03, 0.04, 0.07, 0.80), accent, 12, 4))
	_epi_beat_lbl.text = Loc.tf("end_beat_fmt", [mini(_epi_idx + 1, 3), 3])
	_epi_sub_lbl.text = String(_epi_beats[clampi(_epi_idx, 0, _epi_beats.size() - 1)])
	_btn_epi_next.text = Loc.t("end_next_btn")
	_btn_epi_skip.text = Loc.t("end_skip_btn")
	_apply_camera_beat(_epi_ending, _epi_idx)

func advance_epilogue() -> void:
	if not _epi_box.visible:
		return
	_epi_idx += 1
	if _epi_idx >= _epi_beats.size():
		_show_post(_epi_ending)
	else:
		_render_epilogue_frame()

func skip_epilogue() -> void:
	if _epi_box.visible:
		_show_post(_epi_ending)

func _show_post(ending_id: String) -> void:
	_epi_ending = ending_id
	_mode = "post"
	var next_mult: float = 1.0 + float(int(GameState.data["prestige"]) + 1) * 0.65
	_pending_next_mult = next_mult
	var bonus_pct: int = int(round((next_mult - 1.0) * 100.0))
	var accent: Color = Palette.CYAN if ending_id == "a" else Palette.GOLD
	_apply_camera_beat(ending_id, 2)
	_scrim.color = Color(0.02, 0.03, 0.05, 0.60)
	_scrim.visible = true
	_epi_top_pill.visible = false
	_epi_sub_panel.visible = false
	_epi_box.visible = false
	_panel.visible = true
	_panel.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.05, 0.06, 0.10, 0.90), accent, 22, 8))
	_title.text = Loc.t("end_title_a" if ending_id == "a" else "end_title_b")
	_title.add_theme_color_override("font_color", accent)
	_body.text = Loc.tf("end_a_text" if ending_id == "a" else "end_b_text", [bonus_pct])
	var unlocked_e: Array = GameState.data.get("endings_unlocked", [])
	var e_str: String = ", ".join(unlocked_e).to_upper() if not unlocked_e.is_empty() else Loc.t("end_none")
	_post_info.text = Loc.tf("end_kept_line", [e_str, next_mult]) + "\n" + Loc.t("end_cycle_locked") + "\n" + Loc.t("end_reset_line")
	_post_info.visible = true
	_choice_box.visible = false
	_pres_confirm_box.visible = false
	_btn_keep.text = Loc.t("end_keep_playing")
	_btn_pres.text = Loc.tf("end_prestige", [next_mult])
	_post_box.visible = true
	_update_summary()
	_btn_keep.grab_focus()

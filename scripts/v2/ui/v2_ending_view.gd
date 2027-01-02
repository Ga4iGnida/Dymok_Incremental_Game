class_name V2EndingView
extends Control

signal request_stay
signal request_meta
signal request_menu

var _code: String = "A"
var _is_replay: bool = false
var _step: int = 1 # 1..3 interactive epilogue beats
var _tex_a: Texture2D
var _tex_b: Texture2D
var _bg: ColorRect
var _img: TextureRect
var _panel: PanelContainer
var _replay_lbl: Label
var _title_lbl: Label
var _step_lbl: Label
var _body_lbl: Label
var _stats_lbl: Label
var _step_row: HBoxContainer
var _btn_next: Button
var _btn_skip: Button
var _end_row: HBoxContainer
var _btn_stay: Button
var _btn_meta: Button
var _btn_menu: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex_a = load("res://assets/v2/ending_a_v2.png") as Texture2D if ResourceLoader.exists("res://assets/v2/ending_a_v2.png") else null
	_tex_b = load("res://assets/v2/ending_b_v2.png") as Texture2D if ResourceLoader.exists("res://assets/v2/ending_b_v2.png") else null
	_build()
	resized.connect(_layout)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()

func _exit_tree() -> void:
	if V2State.settings_changed.is_connected(_refresh):
		V2State.settings_changed.disconnect(_refresh)
	_tex_a = null
	_tex_b = null

func show_ending(code: String, is_replay: bool = false, start_step: int = 1) -> void:
	_code = "B" if code == "B" else "A"
	_is_replay = is_replay
	_step = clampi(start_step, 1, 3)
	_refresh()
	_layout()
	call_deferred("_layout")

func _build() -> void:
	_bg = ColorRect.new()
	_bg.color = V2Palette.NIGHT_DEEP
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	_panel = PanelContainer.new()
	_panel.clip_contents = true
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.AMBER, 16, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)

	_title_lbl = Label.new()
	_title_lbl.custom_minimum_size = Vector2(360, 0)
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_title_lbl.clip_text = true
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_step_lbl = Label.new()
	V2Palette.style_label(_step_lbl, V2Palette.CYAN, "small", true)
	top.add_child(_step_lbl)

	_replay_lbl = Label.new()
	V2Palette.style_label(_replay_lbl, V2Palette.CORAL, "small", true)
	v.add_child(_replay_lbl)

	var img_frame := PanelContainer.new()
	img_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	img_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img_frame.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.04, 0.05, 0.07, 1.0), Color(0.62, 0.48, 0.26, 0.90), 6, 2))
	v.add_child(img_frame)

	_img = TextureRect.new()
	_img.custom_minimum_size = Vector2(0, 290)
	_img.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img_frame.add_child(_img)

	_body_lbl = Label.new()
	_body_lbl.custom_minimum_size = Vector2(400, 0)
	_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_body_lbl, V2Palette.PAPER, "body")
	v.add_child(_body_lbl)

	_stats_lbl = Label.new()
	_stats_lbl.custom_minimum_size = Vector2(400, 0)
	_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_stats_lbl, V2Palette.CYAN, "small", true)
	v.add_child(_stats_lbl)

	_step_row = HBoxContainer.new()
	_step_row.add_theme_constant_override("separation", 12)
	v.add_child(_step_row)

	_btn_next = Button.new()
	_btn_next.name = "BtnEndNext"
	_btn_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_next.custom_minimum_size = Vector2(0, 48)
	_btn_next.pressed.connect(func():
		_step = mini(3, _step + 1)
		_refresh()
	)
	_step_row.add_child(_btn_next)

	_btn_skip = Button.new()
	_btn_skip.name = "BtnEndSkip"
	_btn_skip.custom_minimum_size = Vector2(180, 48)
	_btn_skip.pressed.connect(func():
		_step = 3
		_refresh()
	)
	_step_row.add_child(_btn_skip)

	_end_row = HBoxContainer.new()
	_end_row.add_theme_constant_override("separation", 10)
	v.add_child(_end_row)

	_btn_stay = Button.new()
	_btn_stay.name = "BtnEndStay"
	_btn_stay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_stay.custom_minimum_size = Vector2(0, 48)
	_btn_stay.pressed.connect(func(): request_stay.emit())
	_end_row.add_child(_btn_stay)

	_btn_meta = Button.new()
	_btn_meta.name = "BtnEndMeta"
	_btn_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_meta.custom_minimum_size = Vector2(0, 48)
	_btn_meta.pressed.connect(func(): request_meta.emit())
	_end_row.add_child(_btn_meta)

	_btn_menu = Button.new()
	_btn_menu.name = "BtnEndMenu"
	_btn_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_menu.custom_minimum_size = Vector2(0, 48)
	_btn_menu.pressed.connect(func(): request_menu.emit())
	_end_row.add_child(_btn_menu)

func _refresh() -> void:
	if _title_lbl == null:
		return
	var w: String = String(V2State.get_story().get("witness", "L"))
	if w != "L" and w != "T":
		w = "L"
	var pref: String = "end_b_" if _code == "B" else "end_a_"
	_img.texture = _tex_b if _code == "B" else _tex_a
	_replay_lbl.visible = _is_replay
	_replay_lbl.text = V2Loc.t("end_replay_tag")
	_title_lbl.text = V2Loc.t("end_b_title" if _code == "B" else "end_a_title")
	_step_lbl.text = V2Loc.tf("end_step_fmt", [_step])
	V2Palette.style_label(_title_lbl, V2Palette.CYAN if _code == "B" else V2Palette.AMBER, "header", true)

	if _step == 1:
		_body_lbl.text = V2Loc.t(pref + "s1")
	elif _step == 2:
		_body_lbl.text = V2Loc.t(pref + "s2_" + w)
	else:
		_body_lbl.text = V2Loc.t(pref + "s1") + "\n\n" + V2Loc.t(pref + "s2_" + w) + "\n\n" + V2Loc.t(pref + "s3")

	var w_lbl: String = "Л." if (V2Loc.lang == "ru" and w == "L") else ("Т." if V2Loc.lang == "ru" else w + ".")
	_stats_lbl.text = V2Loc.tf("end_stats_fmt", [
		V2Palette.fmt_rub(V2State.get_cash()),
		V2State.get_core_clue_count(),
		w_lbl,
		int(V2State.profile.get("slot_total_used", 0)),
	])
	_stats_lbl.visible = (_step == 3)
	_step_row.visible = (_step < 3)
	_end_row.visible = (_step == 3)
	_btn_next.text = V2Loc.t("end_next_btn")
	_btn_skip.text = V2Loc.t("end_skip_btn")
	_btn_stay.text = V2Loc.t("end_stay_btn")
	_btn_meta.text = V2Loc.t("end_meta_btn")
	_btn_menu.text = V2Loc.t("end_menu_btn")
	V2Palette.style_button(_btn_next, "primary", "small", true)
	V2Palette.style_button(_btn_skip, "secondary", "small")
	V2Palette.style_button(_btn_stay, "primary", "small", true)
	V2Palette.style_button(_btn_meta, "accent", "small", true)
	V2Palette.style_button(_btn_menu, "secondary", "small")
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = get_viewport_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		vs = size
	position = Vector2.ZERO
	size = vs
	if _bg != null:
		_bg.position = Vector2.ZERO
		_bg.size = vs
	var pw: float = minf(vs.x - 32.0, 1140.0)
	var ph: float = minf(vs.y - 32.0, 820.0)
	_panel.position = Vector2(round((vs.x - pw) * 0.5), round((vs.y - ph) * 0.5))
	_panel.size = Vector2(pw, ph)

func focus_initial() -> void:
	if _step < 3 and _btn_next != null:
		_btn_next.grab_focus()
	elif _btn_stay != null:
		_btn_stay.grab_focus()

class_name V2PauseOverlay
extends Control

signal request_resume
signal request_settings
signal request_title

var _card: PanelContainer
var _title_lbl: Label
var _reason_lbl: Label
var _btn_resume: Button
var _btn_settings: Button
var _btn_title: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_layout)
	V2State.settings_changed.connect(_refresh)
	V2State.pause_changed.connect(_refresh)
	_refresh()
	_layout()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.06, 0.08, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.AMBER, 24, 2))
	add_child(_card)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	_card.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	v.add_child(_title_lbl)

	_reason_lbl = Label.new()
	_reason_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reason_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_reason_lbl, V2Palette.PAPER, "small")
	v.add_child(_reason_lbl)

	_btn_resume = Button.new()
	_btn_resume.custom_minimum_size = Vector2(0, 52)
	_btn_resume.pressed.connect(func(): request_resume.emit())
	v.add_child(_btn_resume)

	_btn_settings = Button.new()
	_btn_settings.custom_minimum_size = Vector2(0, 48)
	_btn_settings.pressed.connect(func(): request_settings.emit())
	v.add_child(_btn_settings)

	_btn_title = Button.new()
	_btn_title.custom_minimum_size = Vector2(0, 48)
	_btn_title.pressed.connect(func(): request_title.emit())
	v.add_child(_btn_title)

func _refresh() -> void:
	_title_lbl.text = V2Loc.t("pause_title")
	_reason_lbl.text = V2Loc.t("pause_reason_focus" if V2State.pause_reasons.has("focus_lost") else "pause_reason_manual")
	_btn_resume.text = V2Loc.t("pause_resume")
	_btn_settings.text = V2Loc.t("pause_settings")
	_btn_title.text = V2Loc.t("pause_title_btn")
	V2Palette.style_button(_btn_resume, "primary", "body", true)
	V2Palette.style_button(_btn_settings, "secondary", "body")
	V2Palette.style_button(_btn_title, "ghost", "body")
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var cw: float = minf(480.0, size.x - 40.0)
	var ch: float = minf(360.0, size.y - 40.0)
	_card.position = Vector2(round((size.x - cw) * 0.5), round((size.y - ch) * 0.5))
	_card.size = Vector2(cw, ch)

func focus_initial() -> void:
	if _btn_resume != null:
		_btn_resume.grab_focus()

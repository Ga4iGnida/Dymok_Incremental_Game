class_name V2TitleView
extends Control

signal request_start
signal request_settings

var _bg_tex: Texture2D
var _card: PanelContainer
var _brand_lbl: Label
var _sub_lbl: Label
var _tag_lbl: Label
var _meta_lbl: Label
var _iso_lbl: Label
var _btn_start: Button
var _btn_settings: Button
var _btn_quit: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists("res://assets/v2/title_facade_v2.png"):
		_bg_tex = load("res://assets/v2/title_facade_v2.png") as Texture2D
	_build()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()

func _build() -> void:
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.06, 0.09, 0.12, 0.90), V2Palette.EDGE, 24, 2))
	add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_card.add_child(v)

	_brand_lbl = Label.new()
	V2Palette.style_label(_brand_lbl, V2Palette.AMBER, "title", true)
	v.add_child(_brand_lbl)

	_sub_lbl = Label.new()
	V2Palette.style_label(_sub_lbl, V2Palette.CYAN, "header", false)
	v.add_child(_sub_lbl)

	_tag_lbl = Label.new()
	_tag_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_tag_lbl, V2Palette.PAPER, "body")
	v.add_child(_tag_lbl)

	_meta_lbl = Label.new()
	_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_meta_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_meta_lbl)

	_iso_lbl = Label.new()
	_iso_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_iso_lbl, V2Palette.CYAN, "small")
	v.add_child(_iso_lbl)

	_btn_start = Button.new()
	_btn_start.custom_minimum_size = Vector2(280, 56)
	_btn_start.pressed.connect(func():
		V2Audio.play("ui_click")
		request_start.emit()
	)
	v.add_child(_btn_start)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)

	_btn_settings = Button.new()
	_btn_settings.custom_minimum_size = Vector2(180, 48)
	_btn_settings.pressed.connect(func():
		V2Audio.play("ui_click")
		request_settings.emit()
	)
	row.add_child(_btn_settings)

	_btn_quit = Button.new()
	_btn_quit.custom_minimum_size = Vector2(130, 48)
	_btn_quit.visible = not OS.has_feature("web")
	_btn_quit.pressed.connect(func(): get_tree().quit())
	row.add_child(_btn_quit)

func _refresh() -> void:
	_brand_lbl.text = V2Loc.t("brand")
	_sub_lbl.text = V2Loc.t("subtitle")
	_tag_lbl.text = V2Loc.t("title_tag")
	var has_prog: bool = int(V2State.profile.get("revision", 0)) > 0
	_meta_lbl.text = V2Loc.tf("title_last_check", [V2Palette.fmt_rub(V2State.get_cash()), (V2State.profile.get("ledger", []) as Array).size()])
	_iso_lbl.text = V2Loc.t("title_isolated")
	_btn_start.text = V2Loc.t("title_continue" if has_prog else "title_start")
	_btn_settings.text = V2Loc.t("title_settings")
	_btn_quit.text = V2Loc.t("title_quit")
	V2Palette.style_button(_btn_start, "primary", "body", true)
	V2Palette.style_button(_btn_settings, "secondary", "body")
	V2Palette.style_button(_btn_quit, "ghost", "body")
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var cw: float = minf(600.0, size.x - 48.0)
	var ch: float = minf(480.0, size.y - 48.0)
	_card.position = Vector2(40.0 if size.x >= 960.0 else 24.0, round((size.y - ch) * 0.5))
	_card.size = Vector2(cw, ch)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), V2Palette.NIGHT_DEEP)
	if _bg_tex != null:
		var tsz: Vector2 = _bg_tex.get_size()
		# Integer nearest scale covering safely with #101820 bleed if needed
		var k: float = maxf(1.0, floor(minf(size.x / tsz.x, size.y / tsz.y)))
		var draw_sz := tsz * k
		# If integer scale is smaller than viewport, use exact crisp cover
		if draw_sz.x < size.x * 0.9 or draw_sz.y < size.y * 0.9:
			var sc: float = maxf(size.x / tsz.x, size.y / tsz.y)
			draw_sz = tsz * sc
		var pos := Vector2(round((size.x - draw_sz.x) * 0.5), round((size.y - draw_sz.y) * 0.5))
		draw_texture_rect(_bg_tex, Rect2(pos, draw_sz), false)

func focus_initial() -> void:
	if _btn_start != null:
		_btn_start.grab_focus()

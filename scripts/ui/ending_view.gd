class_name EndingView
extends Control

signal closed
signal prestiged

var _title: Label
var _body: Label
var _choice_box: HBoxContainer
var _post_box: HBoxContainer
var _btn_a: Button
var _btn_b: Button
var _btn_keep: Button
var _btn_pres: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.94)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.position = Vector2(160, 100)
	panel.size = Vector2(960, 520)
	panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.CYAN, 26, 8))
	add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_title, Palette.CYAN, 24, true)
	v.add_child(_title)

	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(880, 240)
	Palette.style_label(_body, Palette.PAPER_LT, 17)
	v.add_child(_body)

	_choice_box = HBoxContainer.new()
	_choice_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_choice_box.add_theme_constant_override("separation", 28)
	v.add_child(_choice_box)

	_btn_a = Button.new()
	_btn_a.custom_minimum_size = Vector2(360, 74)
	Palette.style_button(_btn_a, Palette.MAT, Palette.CYAN, Palette.WHITE, 14)
	_btn_a.pressed.connect(func(): _pick("a"))
	_choice_box.add_child(_btn_a)

	_btn_b = Button.new()
	_btn_b.custom_minimum_size = Vector2(360, 74)
	Palette.style_button(_btn_b, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 14)
	_btn_b.pressed.connect(func(): _pick("b"))
	_choice_box.add_child(_btn_b)

	_post_box = HBoxContainer.new()
	_post_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_post_box.add_theme_constant_override("separation", 28)
	_post_box.visible = false
	v.add_child(_post_box)

	_btn_keep = Button.new()
	_btn_keep.custom_minimum_size = Vector2(300, 52)
	Palette.style_button(_btn_keep, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 14)
	_btn_keep.pressed.connect(func():
		visible = false
		closed.emit()
	)
	_post_box.add_child(_btn_keep)

	_btn_pres = Button.new()
	_btn_pres.custom_minimum_size = Vector2(360, 52)
	Palette.style_button(_btn_pres, Palette.MAGENTA_DK, Palette.GOLD, Palette.WHITE, 14, true)
	_btn_pres.pressed.connect(func():
		GameState.trigger_prestige()
		visible = false
		prestiged.emit()
	)
	_post_box.add_child(_btn_pres)

func open_ending() -> void:
	_title.text = Loc.t("end_title")
	_body.text = Loc.t("end_intro")
	_btn_a.text = Loc.t("end_choice_a")
	_btn_b.text = Loc.t("end_choice_b")
	_choice_box.visible = true
	_post_box.visible = false
	visible = true

func _pick(ending_id: String) -> void:
	GameState.choose_ending(ending_id)
	var next_mult := 1.0 + float(int(GameState.data["prestige"]) + 1) * 0.65
	var bonus_pct := int(round((next_mult - 1.0) * 100.0))
	_body.text = Loc.tf("end_a_text" if ending_id == "a" else "end_b_text", [bonus_pct])
	_choice_box.visible = false
	_btn_keep.text = Loc.t("end_keep_playing")
	_btn_pres.text = Loc.tf("end_prestige", [next_mult])
	_post_box.visible = true

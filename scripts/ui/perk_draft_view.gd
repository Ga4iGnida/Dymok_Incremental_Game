class_name PerkDraftView
extends Control

signal picked

var _header: Label
var _sub: Label
var _cards_row: HBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.86)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_header = Label.new()
	_header.position = Vector2(140, 110)
	_header.size = Vector2(1000, 48)
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_header, Palette.GOLD, 22, true)
	add_child(_header)

	_sub = Label.new()
	_sub.position = Vector2(140, 162)
	_sub.size = Vector2(1000, 28)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_sub, Palette.TOXIC, 14)
	add_child(_sub)

	_cards_row = HBoxContainer.new()
	_cards_row.position = Vector2(160, 210)
	_cards_row.size = Vector2(960, 320)
	_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_row.add_theme_constant_override("separation", 28)
	add_child(_cards_row)

func show_choices(choices: Array) -> void:
	_header.text = Loc.t("audit_survived")
	_sub.text = Loc.tf("perk_owned_count", [GameState.data.get("perks", []).size(), DataRegistry.PERKS.size()])
	for ch in _cards_row.get_children():
		ch.queue_free()
	for p in choices:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(290, 300)
		card.add_theme_stylebox_override("panel", Palette.make_panel(Palette.CONCRETE_DK, Palette.GOLD, 16, 6))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 14)
		card.add_child(v)

		var t := Label.new()
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Palette.style_label(t, Palette.TOXIC, 18, true)
		t.text = Loc.pick(p["name_ru"], p["name_en"])
		v.add_child(t)

		var d := Label.new()
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(250, 130)
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Palette.style_label(d, Palette.PAPER_LT, 16)
		d.text = Loc.pick(p["desc_ru"], p["desc_en"])
		v.add_child(d)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 44)
		btn.text = Loc.t("perk_pick")
		Palette.style_button(btn, Palette.TOXIC_DK, Palette.WHITE, Palette.WHITE, 14, true)
		var pid := String(p["id"])
		btn.pressed.connect(func():
			GameState.pick_perk(pid)
			visible = false
			picked.emit()
		)
		v.add_child(btn)
		_cards_row.add_child(card)
	visible = true

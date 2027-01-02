class_name V2JournalView
extends Control

# Repurposed cleanly as Дело 39/40 Story Finds Collection — NO receipt ledger tab!
signal request_close
signal request_replay_ending(code: String)

var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _story_lbl: Label
var _replay_row: HBoxContainer
var _btn_back: Button
var _list: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()
	call_deferred("_layout")

func _exit_tree() -> void:
	if V2State.state_changed.is_connected(_refresh):
		V2State.state_changed.disconnect(_refresh)
	if V2State.settings_changed.is_connected(_refresh):
		V2State.settings_changed.disconnect(_refresh)

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09, 0.90)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.clip_contents = true
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 18, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(116, 44)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_sub_lbl = Label.new()
	_sub_lbl.custom_minimum_size = Vector2(240, 0)
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	_story_lbl = Label.new()
	_story_lbl.custom_minimum_size = Vector2(240, 0)
	_story_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_story_lbl, V2Palette.CYAN, "small", true)
	v.add_child(_story_lbl)

	_replay_row = HBoxContainer.new()
	_replay_row.add_theme_constant_override("separation", 8)
	v.add_child(_replay_row)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	sc.add_child(_list)

func _refresh() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = V2Loc.t("case_title")
	_sub_lbl.text = V2Loc.t("case_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _list.get_children():
		_list.remove_child(ch)
		ch.queue_free()

	var col: Dictionary = V2State.profile.get("collection", {})
	var st_story: Dictionary = V2State.get_story()
	var parts: Array = []
	for cid in V2Catalog.CORE_CLUES:
		parts.append(("[%s]" % cid) if col.has(cid) else cid)
	_story_lbl.text = V2Loc.tf("krsk_clues_line", [V2State.get_core_clue_count()]) + "  ·  " + " → ".join(parts)

	for rch in _replay_row.get_children():
		_replay_row.remove_child(rch)
		rch.queue_free()
	var eu: Dictionary = st_story.get("endings_unlocked", {})
	for ec in ["A", "B"]:
		if bool(eu.get(ec, false)):
			var rb := Button.new()
			rb.custom_minimum_size = Vector2(0, 38)
			rb.text = V2Loc.t("case_replay_" + ec.to_lower())
			V2Palette.style_button(rb, "accent", "small", true)
			var code := String(ec)
			rb.pressed.connect(func(): request_replay_ending.emit(code))
			_replay_row.add_child(rb)
	_replay_row.visible = (_replay_row.get_child_count() > 0)

	if col.is_empty():
		var el := Label.new()
		el.text = V2Loc.t("case_empty")
		V2Palette.style_label(el, V2Palette.PAPER_MUTED, "body")
		_list.add_child(el)
	else:
		for k in col.keys():
			var a: Dictionary = col[k]
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN, 12, 2))
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 14)
			row.add_child(h)
			var tex_path: String = V2Catalog.get_item_sprite(String(a.get("id", "005")))
			if ResourceLoader.exists(tex_path):
				var tr := TextureRect.new()
				tr.texture = load(tex_path) as Texture2D
				tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				tr.custom_minimum_size = Vector2(72, 72)
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				h.add_child(tr)
			var bv := VBoxContainer.new()
			bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(bv)
			var tl := Label.new()
			tl.text = V2Loc.pick(String(a.get("ru", "")), String(a.get("en", "")))
			V2Palette.style_label(tl, V2Palette.AMBER, "body", true)
			bv.add_child(tl)
			var nl := Label.new()
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nl.text = V2Loc.pick(String(a.get("note_ru", "")), String(a.get("note_en", "")))
			V2Palette.style_label(nl, V2Palette.PAPER, "small")
			bv.add_child(nl)
			var src_val: String = String(a.get("source", ""))
			if src_val != "":
				var sl := Label.new()
				sl.text = V2Loc.tf("case_source_fmt", [src_val])
				V2Palette.style_label(sl, V2Palette.PAPER_MUTED, "small")
				bv.add_child(sl)
			_list.add_child(row)
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 960.0)
	var ph: float = minf(vs.y - 40.0, 560.0)
	_panel.reset_size()
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

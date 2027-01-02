class_name V2JournalView
extends Control

# Дело 39/40: 40 Finds (with free 1-slot target order) + 18 Notes + Ending Archive Replay.
signal request_close
signal request_replay_ending(code: String)

var _tab: String = "items" # "items" | "notes"
var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _story_lbl: Label
var _tab_items: Button
var _tab_notes: Button
var _replay_row: HBoxContainer
var _btn_back: Button
var _list: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 12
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

func set_tab(tab_name: String) -> void:
	_tab = "notes" if tab_name == "notes" else "items"
	_refresh()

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
	v.add_theme_constant_override("separation", 8)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(116, 42)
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

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	v.add_child(tab_row)
	_tab_items = Button.new()
	_tab_items.name = "TabCaseItems"
	_tab_items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_items.custom_minimum_size = Vector2(0, 40)
	_tab_items.pressed.connect(func(): set_tab("items"))
	tab_row.add_child(_tab_items)
	_tab_notes = Button.new()
	_tab_notes.name = "TabCaseNotes"
	_tab_notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_notes.custom_minimum_size = Vector2(0, 40)
	_tab_notes.pressed.connect(func(): set_tab("notes"))
	tab_row.add_child(_tab_notes)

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
	var col: Dictionary = V2State.profile.get("collection", {})
	var nu: Dictionary = V2State.get_meta_data().get("notes_unlocked", {})
	var ordered: String = String(V2State.get_meta_data().get("ordered_item_id", ""))
	_title_lbl.text = V2Loc.t("case_title")
	_sub_lbl.text = V2Loc.t("case_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	_tab_items.text = V2Loc.tf("case_tab_items", [col.size()])
	_tab_notes.text = V2Loc.tf("case_tab_notes", [nu.size()])
	V2Palette.style_button(_tab_items, "tab_active" if _tab == "items" else "secondary", "small", _tab == "items")
	V2Palette.style_button(_tab_notes, "tab_active" if _tab == "notes" else "secondary", "small", _tab == "notes")

	var parts: Array = []
	for cid in V2Catalog.CORE_CLUES:
		parts.append(("[%s]" % cid) if col.has(cid) else cid)
	_story_lbl.text = V2Loc.tf("krsk_clues_line", [V2State.get_core_clue_count()]) + "  ·  " + " → ".join(parts)

	for rch in _replay_row.get_children():
		_replay_row.remove_child(rch)
		rch.queue_free()
	var eu: Dictionary = V2State.get_meta_data().get("endings_archive", {})
	for ec in ["A", "B"]:
		if bool(eu.get(ec, false)) or bool((V2State.get_story().get("endings_unlocked", {}) as Dictionary).get(ec, false)):
			var rb := Button.new()
			rb.custom_minimum_size = Vector2(0, 36)
			rb.text = V2Loc.t("case_replay_" + ec.to_lower())
			V2Palette.style_button(rb, "accent", "small", true)
			var code := String(ec)
			rb.pressed.connect(func(): request_replay_ending.emit(code))
			_replay_row.add_child(rb)
	_replay_row.visible = (_replay_row.get_child_count() > 0)

	for ch in _list.get_children():
		_list.remove_child(ch)
		ch.queue_free()

	if _tab == "notes":
		_build_notes_list(nu)
	else:
		_build_items_list(col, ordered)
	V2Palette.reapply_fonts_recursive(self)

func _build_items_list(col: Dictionary, ordered: String) -> void:
	for iid in V2Catalog.ALL_ITEM_IDS:
		var it: Dictionary = V2Catalog.get_item(iid)
		var found: bool = col.has(iid)
		var cat: String = String(it.get("cat", "L"))
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN if found else (V2Palette.AMBER if ordered == iid else V2Palette.EDGE), 10, 2 if found else 1))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		row.add_child(h)

		var tex_path: String = V2Catalog.get_item_sprite(iid)
		if ResourceLoader.exists(tex_path):
			var tr := TextureRect.new()
			tr.texture = load(tex_path) as Texture2D
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.custom_minimum_size = Vector2(56, 56)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			if not found:
				tr.modulate = Color(0.25, 0.30, 0.34, 0.65)
			h.add_child(tr)

		var bv := VBoxContainer.new()
		bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(bv)
		if found:
			var tl := Label.new()
			tl.text = V2Loc.pick(String(it["ru"]), String(it["en"]))
			V2Palette.style_label(tl, V2Palette.AMBER, "body", true)
			bv.add_child(tl)
			var nl := Label.new()
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nl.text = V2Loc.pick(String(it["note_ru"]), String(it["note_en"]))
			V2Palette.style_label(nl, V2Palette.PAPER, "small")
			bv.add_child(nl)
			var src_val: String = String((col[iid] as Dictionary).get("source", ""))
			if src_val != "":
				var sl := Label.new()
				sl.text = V2Loc.tf("case_source_fmt", [src_val])
				V2Palette.style_label(sl, V2Palette.PAPER_MUTED, "small")
				bv.add_child(sl)
		else:
			var ul := Label.new()
			ul.text = "%s · ???" % iid
			V2Palette.style_label(ul, V2Palette.PAPER_MUTED, "body", true)
			bv.add_child(ul)
			var src_name: String = V2Loc.t("case_source_krsk") if cat == "KRSK" else V2Loc.t("cat_" + cat + "_name")
			var hl := Label.new()
			hl.text = V2Loc.tf("case_item_missing", [src_name])
			V2Palette.style_label(hl, V2Palette.PAPER_MUTED, "small")
			bv.add_child(hl)
			if cat != "KRSK" and V2State.is_cat_unlocked(cat):
				var ob := Button.new()
				ob.custom_minimum_size = Vector2(0, 32)
				if ordered == iid:
					ob.text = V2Loc.t("case_order_clear")
					V2Palette.style_button(ob, "tab_active", "small", true)
					ob.pressed.connect(func(): V2State.set_ordered_item(""))
				else:
					ob.text = V2Loc.t("case_order_btn")
					V2Palette.style_button(ob, "secondary", "small")
					var target_c := String(iid)
					ob.pressed.connect(func(): V2State.set_ordered_item(target_c))
				bv.add_child(ob)
		_list.add_child(row)

func _build_notes_list(nu: Dictionary) -> void:
	for nid in V2Catalog.NOTE_ORDER:
		var n: Dictionary = V2Catalog.NOTES[nid]
		var open_n: bool = bool(nu.get(nid, false))
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN if open_n else V2Palette.EDGE, 10, 1))
		var bv := VBoxContainer.new()
		bv.add_theme_constant_override("separation", 4)
		row.add_child(bv)
		if open_n:
			var tl := Label.new()
			tl.text = "%s · %s — %s" % [nid.to_upper(), V2Loc.pick(String(n["src_ru"]), String(n["src_en"])), V2Loc.pick(String(n["fact_ru"]), String(n["fact_en"]))]
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			V2Palette.style_label(tl, V2Palette.AMBER, "small", true)
			bv.add_child(tl)
			var vl := Label.new()
			vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vl.text = V2Loc.pick(String(n["ru"]), String(n["en"]))
			V2Palette.style_label(vl, V2Palette.PAPER, "small")
			bv.add_child(vl)
		else:
			var ll := Label.new()
			ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ll.text = "%s · %s" % [nid.to_upper(), V2Loc.tf("case_note_locked", [V2Loc.pick(String(n["hint_ru"]), String(n["hint_en"]))])]
			V2Palette.style_label(ll, V2Palette.PAPER_MUTED, "small")
			bv.add_child(ll)
		_list.add_child(row)

func _layout() -> void:
	var vs: Vector2 = get_viewport_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		vs = size
	var pw: float = minf(vs.x - 24.0, 980.0)
	var ph: float = minf(vs.y - 40.0, 620.0)
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

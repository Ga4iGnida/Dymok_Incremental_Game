class_name CatalogView
extends Control

var _mode: String = "objects" # "objects" | "notes"
var _filter: String = "all"
var _btn_objs: Button
var _btn_notes: Button
var _btn_all: Button
var _btn_mark_read: Button
var _filter_btns: Dictionary = {}
var _grid: GridContainer
var _notes_list: VBoxContainer
var _scroll: ScrollContainer
var _detail_icon: TextureRect
var _detail_title: Label
var _detail_meta: Label
var _detail_desc: Label
var _prog_bar: ProgressBar
var _prog_lbl: Label
var _unread_note_ids: Array = []
var _obj_cells: Dictionary = {} # oid -> {"btn", "icon", "lbl", "obj"}
var _last_notes_key: String = ""
var _focus_note_id: String = ""
var _render_key: String = ""
var _selected_id: String = ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_render_key = ""
		_refresh()
	)
	visibility_changed.connect(_refresh)
	_refresh()

func open_with_mode(m: String, unread_count: int = 0) -> void:
	_mode = m
	_unread_note_ids.clear()
	if m == "notes" and unread_count > 0:
		var notes_arr: Array = GameState.data.get("notes", [])
		var start_idx: int = maxi(0, notes_arr.size() - unread_count)
		for i in range(start_idx, notes_arr.size()):
			_unread_note_ids.append(String(notes_arr[i]))
	_refresh()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.BG_DEEP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var top := HBoxContainer.new()
	top.position = Vector2(28, 66)
	top.add_theme_constant_override("separation", 10)
	add_child(top)

	_btn_objs = Button.new()
	_btn_objs.custom_minimum_size = Vector2(210, 36)
	_btn_objs.pressed.connect(func():
		_mode = "objects"
		_refresh()
	)
	top.add_child(_btn_objs)

	_btn_notes = Button.new()
	_btn_notes.custom_minimum_size = Vector2(210, 36)
	_btn_notes.pressed.connect(func():
		_mode = "notes"
		_refresh()
	)
	top.add_child(_btn_notes)

	_btn_mark_read = Button.new()
	_btn_mark_read.custom_minimum_size = Vector2(180, 36)
	_btn_mark_read.visible = false
	Palette.style_button(_btn_mark_read, Palette.CONCRETE, Palette.GOLD, Palette.WHITE, 11)
	_btn_mark_read.pressed.connect(func():
		for nid in GameState.data.get("notes", []):
			GameState.mark_note_read(String(nid))
		_unread_note_ids.clear()
		_render_key = ""
		_refresh()
	)
	top.add_child(_btn_mark_read)

	for flt in ["all", "safe", "euclid", "keter", "thaumiel", "redacted"]:
		var fb := Button.new()
		fb.custom_minimum_size = Vector2(96, 36)
		fb.text = flt.to_upper() if flt != "all" else Loc.t("cat_all")
		if flt != "all":
			var short_ru := {"safe": "БЫТ", "euclid": "БРАК", "keter": "ЖУТЬ", "thaumiel": "ПРИВ", "redacted": "ЗАПР"}
			var short_en := {"safe": "MUND", "euclid": "DEF", "keter": "HNT", "thaumiel": "OLD", "redacted": "BOOT"}
			fb.text = Loc.pick(String(short_ru[flt]), String(short_en[flt]))
		if flt == "all":
			_btn_all = fb
		else:
			_filter_btns[flt] = fb
		Palette.style_button(fb, Palette.CONCRETE, Palette.RARITY_COLOR.get(flt, Palette.STEEL_LT), Palette.PAPER_LT, 11)
		fb.pressed.connect(func():
			_mode = "objects"
			_filter = flt
			_refresh()
		)
		top.add_child(fb)

	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(28, 116)
	_scroll.size = Vector2(780, 574)
	add_child(_scroll)

	_grid = GridContainer.new()
	_grid.columns = 6
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_grid)

	# T6: Build 40 object cell Buttons ONCE and update properties in-place!
	for obj in DataRegistry.OBJECTS:
		var oid := String(obj["id"])
		var cell := Button.new()
		cell.custom_minimum_size = Vector2(118, 92)
		var ic := TextureRect.new()
		ic.position = Vector2(35, 10)
		ic.size = Vector2(48, 48)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(ic)
		var lb := Label.new()
		lb.position = Vector2(4, 62)
		lb.size = Vector2(110, 22)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Palette.style_label(lb, Palette.STEEL, 10)
		cell.add_child(lb)
		var obj_ref: Dictionary = obj
		cell.pressed.connect(func():
			var found_now: bool = (GameState.data.get("catalog", {}) as Dictionary).has(oid)
			_show_object(obj_ref, found_now)
		)
		_grid.add_child(cell)
		_obj_cells[oid] = {"btn": cell, "icon": ic, "lbl": lb, "obj": obj_ref}

	_notes_list = VBoxContainer.new()
	_notes_list.add_theme_constant_override("separation", 10)
	_notes_list.custom_minimum_size = Vector2(740, 0)

	# Правая карточка детализации объекта
	var detail := PanelContainer.new()
	detail.position = Vector2(828, 116)
	detail.size = Vector2(424, 574)
	detail.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.STEEL_LT, 16, 5))
	add_child(detail)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 12)
	detail.add_child(dv)

	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(128, 128)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	dv.add_child(_detail_icon)

	_detail_title = Label.new()
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_detail_title, Palette.GOLD, 20)
	dv.add_child(_detail_title)

	_detail_meta = Label.new()
	Palette.style_label(_detail_meta, Palette.TOXIC, 14)
	dv.add_child(_detail_meta)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.custom_minimum_size = Vector2(380, 260)
	Palette.style_label(_detail_desc, Palette.PAPER_LT, 16)
	dv.add_child(_detail_desc)

	_prog_lbl = Label.new()
	Palette.style_label(_prog_lbl, Palette.GOLD, 12)
	dv.add_child(_prog_lbl)

	_prog_bar = ProgressBar.new()
	_prog_bar.custom_minimum_size = Vector2(380, 14)
	_prog_bar.min_value = 0.0
	_prog_bar.max_value = 100.0
	_prog_bar.show_percentage = false
	var cbg := StyleBoxFlat.new()
	cbg.bg_color = Palette.BG_DEEP
	cbg.border_color = Palette.STEEL_LT
	cbg.set_border_width_all(1)
	var cfg := StyleBoxFlat.new()
	cfg.bg_color = Palette.TOXIC
	_prog_bar.add_theme_stylebox_override("background", cbg)
	_prog_bar.add_theme_stylebox_override("fill", cfg)
	dv.add_child(_prog_bar)

func _refresh() -> void:
	if not is_visible_in_tree():
		return
	var cat: Dictionary = GameState.data.get("catalog", {})
	var notes: Array = GameState.data.get("notes", [])
	var key := JSON.stringify([Loc.lang, _mode, _filter, cat, notes, GameState.data.get("read_notes", []), Palette.font_scale])
	if key == _render_key:
		return
	_render_key = key
	_btn_objs.text = Loc.tf("cat_objects", [cat.size(), DataRegistry.OBJECTS.size()])
	_btn_notes.text = Loc.tf("cat_notes_unread", [notes.size(), DataRegistry.NOTES.size(), GameState.unread_notes]) if GameState.unread_notes > 0 else Loc.tf("cat_notes", [notes.size(), DataRegistry.NOTES.size()])
	if _btn_mark_read != null:
		_btn_mark_read.visible = (_mode == "notes" and GameState.unread_notes > 0)
		_btn_mark_read.text = Loc.pick("Прочитать все (%d)" % GameState.unread_notes, "Mark all read (%d)" % GameState.unread_notes)
	if _btn_all != null:
		_btn_all.visible = _mode == "objects"
		_btn_all.text = Loc.t("cat_all")
	var short_ru := {"safe": "БЫТ", "euclid": "БРАК", "keter": "ЖУТЬ", "thaumiel": "ПРИВ", "redacted": "ЗАПР"}
	var short_en := {"safe": "MUND", "euclid": "DEF", "keter": "HNT", "thaumiel": "OLD", "redacted": "BOOT"}
	for flt in _filter_btns.keys():
		var fb := _filter_btns[flt] as Button
		fb.visible = _mode == "objects"
		fb.text = Loc.pick(String(short_ru[flt]), String(short_en[flt]))
	if _prog_bar != null:
		var done_n: int = cat.size() if _mode == "objects" else notes.size()
		var tot_n: int = DataRegistry.OBJECTS.size() if _mode == "objects" else DataRegistry.NOTES.size()
		_prog_bar.value = clampf(float(done_n) / maxf(1.0, float(tot_n)) * 100.0, 0.0, 100.0)
		_prog_lbl.text = Loc.tf("cat_progress_bar", [done_n, tot_n])
	Palette.style_button(_btn_objs, Palette.MAT if _mode == "objects" else Palette.CONCRETE, Palette.GOLD if _mode == "objects" else Palette.STEEL_LT, Palette.WHITE, 13)
	Palette.style_button(_btn_notes, Palette.MAT if _mode == "notes" else Palette.CONCRETE, Palette.GOLD if _mode == "notes" else Palette.STEEL_LT, Palette.WHITE, 13)

	for ch in _scroll.get_children():
		_scroll.remove_child(ch)
	if _mode == "objects":
		_scroll.add_child(_grid)
		var first_obj: Dictionary = {}
		var selected_obj: Dictionary = {}
		for obj in DataRegistry.OBJECTS:
			var oid := String(obj["id"])
			var entry: Dictionary = _obj_cells[oid]
			var cell := entry["btn"] as Button
			var show_cell: bool = (_filter == "all" or obj["rarity"] == _filter)
			cell.visible = show_cell
			if not show_cell:
				continue
			var found := cat.has(oid)
			var rcol: Color = Palette.RARITY_COLOR.get(String(obj["rarity"]), Palette.TOXIC)
			Palette.style_button(cell, Palette.CONCRETE_DK if found else Palette.BG_ROOM, rcol if found else Palette.CONCRETE, Palette.WHITE, 11)
			var ic := entry["icon"] as TextureRect
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if found else CanvasItem.TEXTURE_FILTER_NEAREST
			ic.texture = PixelArt.get_object_art(obj) if found else PixelArt.get_silhouette(String(obj["icon"]), String(obj["rarity"]))
			var lb := entry["lbl"] as Label
			Palette.style_label(lb, rcol if found else Palette.STEEL, 10)
			lb.text = DataRegistry.format_code(String(obj["code"])) if found else "???"
			if first_obj.is_empty():
				first_obj = obj
			if oid == _selected_id:
				selected_obj = obj
		if selected_obj.is_empty():
			selected_obj = first_obj
		if not selected_obj.is_empty():
			_show_object(selected_obj, cat.has(selected_obj["id"]))
	else:
		_scroll.add_child(_notes_list)
		var notes_key := JSON.stringify([Loc.lang, notes, GameState.data.get("read_notes", []), Palette.font_scale])
		if notes_key != _last_notes_key:
			_last_notes_key = notes_key
			for ch in _notes_list.get_children():
				_notes_list.remove_child(ch)
				ch.queue_free()
			var restore_btn: Button = null
			for n in DataRegistry.NOTES:
				var nid: String = String(n["id"])
				var unlocked: bool = notes.has(nid)
				var is_unread: bool = unlocked and not GameState.is_note_read(nid)
				var raw_title: String = Loc.pick(String(n["title_ru"]), String(n["title_en"]))
				var clean_title: String = raw_title.replace("ЗАПИСКА #", "№").replace("NOTE #", "#").replace("ЗАПИСКА ", "№").replace("NOTE ", "#")
				var hint_d: Dictionary = DataRegistry.get_note_unlock_hint(nid)
				var body_txt: String = Loc.pick(String(n["ru"]), String(n["en"])) if unlocked else Loc.pick(String(hint_d.get("ru", "")), String(hint_d.get("en", "")))
				if unlocked:
					# U8: Focusable keyboard/mouse Button per unlocked note (keeps focus after marking read!)
					var nbtn := Button.new()
					nbtn.custom_minimum_size = Vector2(740, 0)
					nbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
					nbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					nbtn.focus_mode = Control.FOCUS_ALL
					var hdr_txt: String = (Loc.t("cat_unread_dot") if is_unread else "") + clean_title
					nbtn.text = hdr_txt + "\n" + body_txt + (("\n" + Loc.t("cat_note_read_hint")) if is_unread else "")
					Palette.style_button(nbtn, Palette.CONCRETE_DK, Palette.GOLD if is_unread else Palette.MAGENTA, Palette.PAPER_LT, 13)
					nbtn.pressed.connect(func():
						_focus_note_id = nid
						GameState.mark_note_read(nid)
						_unread_note_ids.erase(nid)
						_render_key = ""
						_last_notes_key = ""
						_refresh()
					)
					_notes_list.add_child(nbtn)
					if nid == _focus_note_id:
						restore_btn = nbtn
				else:
					var p := PanelContainer.new()
					p.custom_minimum_size = Vector2(740, 0)
					p.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.CONCRETE, 12, 3))
					var v := VBoxContainer.new()
					p.add_child(v)
					var t := Label.new()
					Palette.style_label(t, Palette.STEEL, 14, true)
					t.text = Loc.tf("cat_locked_note", [nid.to_upper()])
					v.add_child(t)
					var body := Label.new()
					body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					Palette.style_label(body, Palette.MUTED, 13)
					body.text = body_txt
					v.add_child(body)
					_notes_list.add_child(p)
			if restore_btn != null:
				call_deferred("_focus_note_if_alive", restore_btn)
		_detail_icon.texture = null
		_detail_title.text = Loc.tf("cat_notes", [notes.size(), DataRegistry.NOTES.size()])
		_detail_meta.text = Loc.tf("cat_crates_summary", [
			int(GameState.data.get("human_opened_count", 0)),
			int(GameState.data.get("coop_opened_count", 0)),
			int(GameState.data.get("auto_opened_count", 0)),
		])
		_detail_desc.text = Loc.pick("18 оборванных записок и накладных о шахте между Немировича, 156 и Красноярском.", "18 torn slips and notes tracing the duct between Nemirovicha 156 and Krasnoyarsk.")

func _show_object(obj: Dictionary, found: bool) -> void:
	_selected_id = String(obj["id"])
	var r := String(obj["rarity"])
	var rcol: Color = Palette.RARITY_COLOR.get(r, Palette.TOXIC)
	_detail_icon.texture = PixelArt.get_object_art(obj) if found else PixelArt.get_silhouette(String(obj["icon"]), r)
	_detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if found else CanvasItem.TEXTURE_FILTER_NEAREST
	if found:
		var cnt := int(GameState.data["catalog"].get(obj["id"], 0))
		var clue_tag: String = ("  " + Loc.t("desk_clue_tag")) if bool(obj.get("clue", false)) else ""
		_detail_title.text = "%s\n%s" % [DataRegistry.format_code(String(obj["code"])), Loc.pick(obj["name_ru"], obj["name_en"])]
		_detail_title.add_theme_color_override("font_color", rcol)
		_detail_meta.text = "[%s] · %s%s" % [Loc.t("class_" + r), Loc.tf("cat_found_count", [cnt]), clue_tag]
		var rx: Dictionary = DataRegistry.get_object_reaction(String(obj["id"]))
		var rx_txt: String = Loc.pick(String(rx.get("ru", "")), String(rx.get("en", "")))
		var l_note: String = Loc.t("l_archive_note") if (String(obj["id"]) == "dym_017" and bool(GameState.data.get("l_folder_reconciled", false))) else ""
		_detail_desc.text = Loc.pick(obj["desc_ru"], obj["desc_en"]) + (("\n\n" + rx_txt) if rx_txt != "" else "") + l_note
	else:
		_detail_title.text = Loc.t("cat_unknown_lot")
		_detail_title.add_theme_color_override("font_color", Palette.STEEL_LT)
		_detail_meta.text = "[%s]" % Loc.t("class_" + r)
		_detail_desc.text = Loc.t("cat_unknown")

func _focus_note_if_alive(btn: Button) -> void:
	if btn != null and is_instance_valid(btn) and btn.is_inside_tree() and btn.is_visible_in_tree():
		btn.grab_focus()

func _exit_tree() -> void:
	if _grid != null and not _grid.is_inside_tree():
		_grid.free()
	if _notes_list != null and not _notes_list.is_inside_tree():
		_notes_list.free()

class_name V2JournalView
extends Control

signal request_close

var _mode: String = "ledger" # "ledger" | "archive" | "notes"
var _panel: PanelContainer
var _tab_ledger: Button
var _tab_arch: Button
var _tab_notes: Button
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

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09, 0.90)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 18, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)

	_tab_ledger = Button.new()
	_tab_ledger.custom_minimum_size = Vector2(140, 44)
	_tab_ledger.pressed.connect(func():
		_mode = "ledger"
		_refresh()
	)
	top.add_child(_tab_ledger)

	_tab_arch = Button.new()
	_tab_arch.custom_minimum_size = Vector2(150, 44)
	_tab_arch.pressed.connect(func():
		_mode = "archive"
		_refresh()
	)
	top.add_child(_tab_arch)

	_tab_notes = Button.new()
	_tab_notes.custom_minimum_size = Vector2(140, 44)
	_tab_notes.pressed.connect(func():
		_mode = "notes"
		_refresh()
	)
	top.add_child(_tab_notes)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(110, 44)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	sc.add_child(_list)

func _refresh() -> void:
	if _tab_ledger == null:
		return
	var led: Array = V2State.profile.get("ledger", [])
	var arch: Dictionary = V2State.profile.get("archive", {})
	var notes: Dictionary = V2State.profile.get("notes", {})
	_tab_ledger.text = V2Loc.tf("j_tab_ledger", [led.size()])
	_tab_arch.text = V2Loc.tf("j_tab_archive", [arch.size()])
	_tab_notes.text = V2Loc.tf("j_tab_notes", [notes.size()])
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_tab_ledger, "tab_active" if _mode == "ledger" else "secondary", "small", _mode == "ledger")
	V2Palette.style_button(_tab_arch, "tab_active" if _mode == "archive" else "secondary", "small", _mode == "archive")
	V2Palette.style_button(_tab_notes, "tab_active" if _mode == "notes" else "secondary", "small", _mode == "notes")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _list.get_children():
		_list.remove_child(ch)
		ch.queue_free()

	if _mode == "ledger":
		if led.is_empty():
			_add_empty()
		for entry_v in led:
			var e: Dictionary = entry_v
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 10, 1))
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 12)
			row.add_child(h)
			var l := Label.new()
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.text = V2Loc.pick(String(e.get("ru", "")), String(e.get("en", "")))
			V2Palette.style_label(l, V2Palette.PAPER, "body")
			h.add_child(l)
			var d: int = int(e.get("delta", 0))
			var r := Label.new()
			r.text = ("+" if d >= 0 else "") + V2Palette.fmt_rub(d)
			V2Palette.style_label(r, V2Palette.CYAN if d >= 0 else V2Palette.CORAL, "body", true)
			h.add_child(r)
			_list.add_child(row)
	elif _mode == "archive":
		if arch.is_empty():
			_add_empty()
		for k in arch.keys():
			var a: Dictionary = arch[k]
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN if bool(a.get("evidence", false)) else V2Palette.EDGE, 12, 2))
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 14)
			row.add_child(h)
			var tex_path: String = V2Catalog.get_item_sprite(String(a.get("id", "clean_pack")))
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
			var badge := Label.new()
			badge.text = V2Loc.t("j_ev_saved" if bool(a.get("evidence", false)) else "j_quick")
			V2Palette.style_label(badge, V2Palette.CYAN if bool(a.get("evidence", false)) else V2Palette.PAPER_MUTED, "small")
			bv.add_child(badge)
			_list.add_child(row)
	else:
		if notes.is_empty():
			_add_empty()
		for nid in V2Catalog.NOTES.keys():
			if not notes.has(nid):
				continue
			var n: Dictionary = V2Catalog.NOTES[nid]
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.AMBER, 12, 1))
			var nv := VBoxContainer.new()
			nv.add_theme_constant_override("separation", 4)
			row.add_child(nv)
			var nh := Label.new()
			nh.text = V2Loc.pick(String(n["src_ru"]), String(n["src_en"]))
			V2Palette.style_label(nh, V2Palette.AMBER, "small", true)
			nv.add_child(nh)
			var nb := Label.new()
			nb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nb.text = V2Loc.pick(String(n["ru"]), String(n["en"]))
			V2Palette.style_label(nb, V2Palette.PAPER, "body")
			nv.add_child(nb)
			_list.add_child(row)

	V2Palette.reapply_fonts_recursive(self)

func _add_empty() -> void:
	var el := Label.new()
	el.text = V2Loc.t("j_empty")
	V2Palette.style_label(el, V2Palette.PAPER_MUTED, "body")
	_list.add_child(el)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 980.0)
	var ph: float = minf(vs.y - 24.0, 660.0)
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

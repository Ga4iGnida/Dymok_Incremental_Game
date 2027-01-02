class_name V2MetaView
extends Control

signal request_close
signal handover_completed(night_index: int)

var _selected_node: String = "rev_1"
var _pending_role: String = ""
var _pending_contract: String = ""
var _show_confirm: bool = false
var _seal_tex: Dictionary = {}
var _ledger_bg: Texture2D

var _bg: ColorRect
var _hdr_panel: PanelContainer
var _title_lbl: Label
var _sigs_lbl: Label
var _btn_back: Button
var _tree_panel: PanelContainer
var _tree_canvas: Control
var _node_btns: Dictionary = {} # node_id -> Button
var _right_panel: PanelContainer
var _right_body: VBoxContainer
var _footer_next: Label
var _btn_open_handover: Button

var _confirm_overlay: Control
var _confirm_panel: PanelContainer
var _btn_confirm_cancel: Button
var _btn_confirm_ok: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ledger_bg = load("res://assets/v2/meta_ledger_bg.png") as Texture2D if ResourceLoader.exists("res://assets/v2/meta_ledger_bg.png") else null
	for br in V2Catalog.META_BRANCHES:
		var p: String = "res://assets/v2/seal_" + String(br) + ".png"
		if ResourceLoader.exists(p):
			_seal_tex[br] = load(p) as Texture2D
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
	_seal_tex.clear()
	_ledger_bg = null

func is_confirm_open() -> bool:
	return _show_confirm and _confirm_overlay != null and _confirm_overlay.visible

func close_confirm() -> void:
	_show_confirm = false
	if _confirm_overlay != null:
		_confirm_overlay.visible = false

func open_handover_confirm() -> void:
	_show_confirm = true
	_refresh()
	_layout_confirm()
	call_deferred("_layout_confirm")
	if _btn_confirm_cancel != null:
		_btn_confirm_cancel.grab_focus()

func _build() -> void:
	_bg = ColorRect.new()
	_bg.color = Color(0.05, 0.04, 0.04, 0.96)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	_hdr_panel = PanelContainer.new()
	_hdr_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.AMBER, 10, 2))
	add_child(_hdr_panel)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 12)
	_hdr_panel.add_child(hh)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.clip_text = true
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	hh.add_child(_title_lbl)

	_sigs_lbl = Label.new()
	V2Palette.style_label(_sigs_lbl, V2Palette.CYAN, "body", true)
	hh.add_child(_sigs_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(108, 42)
	_btn_back.pressed.connect(func():
		close_confirm()
		request_close.emit()
	)
	hh.add_child(_btn_back)

	# Left: Tactile Shift Ledger (3x3 connected node tree)
	_tree_panel = PanelContainer.new()
	_tree_panel.clip_contents = true
	_tree_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.08, 0.06, 0.05, 1.0), Color(0.55, 0.42, 0.22, 1.0), 4, 2))
	add_child(_tree_panel)

	_tree_canvas = Control.new()
	_tree_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tree_canvas.draw.connect(_draw_ledger_tree)
	_tree_panel.add_child(_tree_canvas)

	for nid in V2Catalog.META_ORDER:
		var b := Button.new()
		b.name = "MetaNode_" + nid
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var id_c := String(nid)
		b.pressed.connect(func():
			_selected_node = id_c
			V2Audio.play("ui_click")
			_refresh()
		)
		_tree_canvas.add_child(b)
		_node_btns[id_c] = b

	# Right: Scrollable inspector + PINNED bottom handover CTA
	_right_panel = PanelContainer.new()
	_right_panel.clip_contents = true
	_right_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, Color(0.45, 0.36, 0.20, 1.0), 12, 2))
	add_child(_right_panel)

	var r_outer := VBoxContainer.new()
	r_outer.add_theme_constant_override("separation", 8)
	_right_panel.add_child(r_outer)

	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r_outer.add_child(sc)

	_right_body = VBoxContainer.new()
	_right_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_body.add_theme_constant_override("separation", 7)
	sc.add_child(_right_body)

	# Pinned footer ALWAYS visible at 1280x720@150%!
	var sep := ColorRect.new()
	sep.color = Color(0.45, 0.36, 0.20, 0.85)
	sep.custom_minimum_size = Vector2(0, 2)
	r_outer.add_child(sep)

	_footer_next = Label.new()
	_footer_next.custom_minimum_size = Vector2(200, 0)
	_footer_next.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_footer_next, V2Palette.PAPER_MUTED, "small")
	r_outer.add_child(_footer_next)

	_btn_open_handover = Button.new()
	_btn_open_handover.name = "BtnOpenHandover"
	_btn_open_handover.custom_minimum_size = Vector2(0, 46)
	_btn_open_handover.clip_text = true
	_btn_open_handover.pressed.connect(func(): open_handover_confirm())
	r_outer.add_child(_btn_open_handover)

	# Modal Handover Confirmation — z_index=25 strictly ABOVE _nav_panel (z_index=5)!
	_confirm_overlay = Control.new()
	_confirm_overlay.visible = false
	_confirm_overlay.z_index = 25
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_confirm_overlay)
	var cbg := ColorRect.new()
	cbg.color = Color(0.02, 0.03, 0.05, 0.88)
	cbg.mouse_filter = Control.MOUSE_FILTER_STOP
	cbg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.add_child(cbg)

	_confirm_panel = PanelContainer.new()
	_confirm_panel.clip_contents = true
	_confirm_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.AMBER, 16, 3))
	_confirm_overlay.add_child(_confirm_panel)

func _draw_ledger_tree() -> void:
	var sz: Vector2 = _tree_canvas.size
	if sz.x < 100.0 or sz.y < 100.0:
		return
	if _ledger_bg != null:
		_tree_canvas.draw_texture_rect(_ledger_bg, Rect2(Vector2.ZERO, sz), false)
	else:
		_tree_canvas.draw_rect(Rect2(Vector2.ZERO, sz), V2Palette.PANEL_DK)

	var col_w: float = sz.x / 3.0
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	for bi in range(3):
		var br: String = V2Catalog.META_BRANCHES[bi]
		var cx: float = col_w * (bi + 0.5)
		var br_col: Color = V2Palette.AMBER if br == "rev" else (V2Palette.CYAN if br == "brig" else V2Palette.CORAL)
		# Soft ribbon badge behind branch seal & name
		var rib := Rect2(round(col_w * bi + 12.0), 14.0, round(col_w - 24.0), 66.0)
		_tree_canvas.draw_rect(rib, Color(0.07, 0.09, 0.12, 0.72), true)
		_tree_canvas.draw_rect(rib, Color(br_col.r, br_col.g, br_col.b, 0.55), false, 1.5)
		var tex: Texture2D = _seal_tex.get(br)
		if tex != null:
			_tree_canvas.draw_texture_rect(tex, Rect2(round(cx - 20.0), 18.0, 40.0, 40.0), false)
		_tree_canvas.draw_string(fb, Vector2(rib.position.x + 2.0, 74.0), V2Loc.t("meta_branch_" + br), HORIZONTAL_ALIGNMENT_CENTER, rib.size.x - 4.0, fs, br_col)

		# Double-line stitched dependency connectors with circular pins & arrowhead
		for ti in range(2):
			var n_from: String = "%s_%d" % [br, ti + 1]
			var n_to: String = "%s_%d" % [br, ti + 2]
			if _node_btns.has(n_from) and _node_btns.has(n_to):
				var bf: Button = _node_btns[n_from]
				var bt: Button = _node_btns[n_to]
				var p1 := Vector2(round(bf.position.x + bf.size.x * 0.5), round(bf.position.y + bf.size.y))
				var p2 := Vector2(round(bt.position.x + bt.size.x * 0.5), round(bt.position.y))
				var line_col: Color = V2Palette.CYAN if V2State.has_meta_node(n_to) else (V2Palette.AMBER if V2State.has_meta_node(n_from) else V2Palette.EDGE)
				_tree_canvas.draw_line(p1, p2, Color(0.05, 0.07, 0.09, 0.9), 8.0)
				_tree_canvas.draw_line(p1, p2, line_col, 3.0)
				_tree_canvas.draw_circle(p1, 4.0, line_col)
				# Small downward arrowhead pointing to dependent tier
				_tree_canvas.draw_colored_polygon(PackedVector2Array([
					Vector2(p2.x, p2.y - 2.0),
					Vector2(p2.x - 6.0, p2.y - 11.0),
					Vector2(p2.x + 6.0, p2.y - 11.0),
				]), line_col)

func _position_tree_nodes() -> void:
	var sz: Vector2 = _tree_canvas.size
	if sz.x < 100.0 or sz.y < 100.0:
		return
	var col_w: float = sz.x / 3.0
	var bw: float = clampf(col_w - 26.0, 108.0, 224.0)
	var top_y: float = 98.0
	var avail_h: float = maxf(210.0, sz.y - top_y - 22.0)
	var bh: float = clampf((avail_h - 68.0) / 3.0, 58.0, 96.0)
	var gap_y: float = maxf(22.0, (avail_h - bh * 3.0) / 2.0)
	for bi in range(3):
		var br: String = V2Catalog.META_BRANCHES[bi]
		var cx: float = col_w * (bi + 0.5)
		for ti in range(3):
			var nid: String = "%s_%d" % [br, ti + 1]
			var b: Button = _node_btns[nid]
			b.position = Vector2(round(cx - bw * 0.5), round(top_y + ti * (bh + gap_y)))
			b.size = Vector2(round(bw), round(bh))
	_tree_canvas.queue_redraw()

func _refresh() -> void:
	if _title_lbl == null:
		return
	var m: Dictionary = V2State.get_meta_data()
	var night_i: int = int(m.get("night_index", 1))
	var sigs_avail: int = int(m.get("signatures_avail", 0))
	var sigs_tot: int = int(m.get("signatures_total", 0))

	_title_lbl.text = V2Loc.tf("meta_title", [night_i])
	_sigs_lbl.text = V2Loc.tf("meta_sigs_line", [sigs_avail, sigs_tot])
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	# Non-color-only node states: [+] Owned / [!] Cost (available) / [×] Cost (locked)
	for nid in V2Catalog.META_ORDER:
		var def: Dictionary = V2Catalog.META_NODES[nid]
		var b: Button = _node_btns[nid]
		var owned: bool = V2State.has_meta_node(nid)
		var req: String = String(def.get("req", ""))
		var req_ok: bool = (req == "" or V2State.has_meta_node(req))
		var cost: int = int(def.get("cost", 1))
		var can_buy: bool = (not owned and req_ok and sigs_avail >= cost)
		var st_tag: String = V2Loc.t("meta_st_owned") if owned else (V2Loc.tf("meta_st_avail", [cost]) if can_buy else V2Loc.tf("meta_st_locked", [cost]))
		b.text = "%s\n%s" % [V2Loc.t("meta_" + nid + "_name"), st_tag]
		var style: String = "tab_active" if nid == _selected_node else ("accent" if owned else ("primary" if can_buy else "ghost"))
		V2Palette.style_button(b, style, "small", owned or can_buy or nid == _selected_node)

	for ch in _right_body.get_children():
		_right_body.remove_child(ch)
		ch.queue_free()

	var sdef: Dictionary = V2Catalog.META_NODES[_selected_node]
	var sowned: bool = V2State.has_meta_node(_selected_node)
	var sreq: String = String(sdef.get("req", ""))
	var sreq_ok: bool = (sreq == "" or V2State.has_meta_node(sreq))
	var scost: int = int(sdef.get("cost", 1))

	var nt := Label.new()
	nt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nt.text = V2Loc.t("meta_" + _selected_node + "_name")
	V2Palette.style_label(nt, V2Palette.AMBER, "header", true)
	_right_body.add_child(nt)

	var nd := Label.new()
	nd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nd.text = V2Loc.t("meta_" + _selected_node + "_desc")
	V2Palette.style_label(nd, V2Palette.PAPER, "small")
	_right_body.add_child(nd)

	var btn_buy := Button.new()
	btn_buy.name = "BtnBuyMetaNode"
	btn_buy.custom_minimum_size = Vector2(0, 42)
	if sowned:
		btn_buy.text = V2Loc.t("meta_st_owned")
		btn_buy.disabled = true
	elif not sreq_ok:
		btn_buy.text = V2Loc.tf("meta_node_req", [V2Loc.t("meta_" + sreq + "_name")])
		btn_buy.disabled = true
	else:
		btn_buy.text = V2Loc.tf("meta_node_buy", [scost])
		btn_buy.disabled = (sigs_avail < scost)
	V2Palette.style_button(btn_buy, "primary", "small", true)
	var sid_c := String(_selected_node)
	btn_buy.pressed.connect(func(): V2State.buy_meta_node(sid_c))
	_right_body.add_child(btn_buy)

	var r_t := Label.new()
	r_t.text = V2Loc.t("meta_role_title")
	V2Palette.style_label(r_t, V2Palette.CYAN, "small", true)
	_right_body.add_child(r_t)
	var r_row := GridContainer.new()
	r_row.columns = 2
	r_row.add_theme_constant_override("h_separation", 6)
	r_row.add_theme_constant_override("v_separation", 6)
	_right_body.add_child(r_row)
	for rpair in [["", "meta_role_std"], ["rev", "meta_branch_rev"], ["brig", "meta_branch_brig"], ["link", "meta_branch_link"]]:
		var rc: String = String(rpair[0])
		var unlocked_r: bool = (rc == "" or V2State.has_meta_node(rc + "_1"))
		var rb := Button.new()
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.custom_minimum_size = Vector2(0, 34)
		rb.clip_text = true
		rb.text = V2Loc.t(String(rpair[1]))
		rb.disabled = not unlocked_r
		V2Palette.style_button(rb, "tab_active" if _pending_role == rc else "secondary", "small", _pending_role == rc)
		rb.pressed.connect(func():
			_pending_role = rc
			_refresh()
		)
		r_row.add_child(rb)

	var c_t := Label.new()
	c_t.text = V2Loc.t("meta_contract_title")
	V2Palette.style_label(c_t, V2Palette.CYAN, "small", true)
	_right_body.add_child(c_t)
	var c_grid := GridContainer.new()
	c_grid.columns = 2
	c_grid.add_theme_constant_override("h_separation", 6)
	c_grid.add_theme_constant_override("v_separation", 6)
	_right_body.add_child(c_grid)
	for cc in ["", "zero_writeoff", "hands_free", "one_line"]:
		var unlocked_c: bool = (cc == "" or V2State.has_meta_node(String(V2Catalog.CONTRACTS[cc]["node"])))
		var cb := Button.new()
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.custom_minimum_size = Vector2(0, 36)
		cb.clip_text = true
		cb.text = V2Loc.t("meta_contract_none" if cc == "" else "meta_ctr_" + cc)
		cb.disabled = not unlocked_c
		V2Palette.style_button(cb, "tab_active" if _pending_contract == cc else "secondary", "small", _pending_contract == cc)
		var cc_v := String(cc)
		cb.pressed.connect(func():
			_pending_contract = cc_v
			_refresh()
		)
		c_grid.add_child(cb)

	# Pinned Footer Handover CTA (always visible without scrolling!)
	var prev: Dictionary = V2State.get_handover_preview()
	_footer_next.text = V2Loc.t(String(prev["next_key"]))
	if bool(prev["blocked_by_active_pack"]):
		_btn_open_handover.text = V2Loc.t("meta_handover_blocked_pack")
		_btn_open_handover.disabled = true
	elif not bool(prev["eligible"]):
		_btn_open_handover.text = V2Loc.t("meta_handover_locked")
		_btn_open_handover.disabled = true
	else:
		_btn_open_handover.text = V2Loc.tf("meta_handover_btn", [int(prev["earn_now"])])
		_btn_open_handover.disabled = false
	V2Palette.style_button(_btn_open_handover, "accent", "small", true)

	_rebuild_confirm(prev, night_i)
	_confirm_overlay.visible = _show_confirm
	_tree_canvas.queue_redraw()
	V2Palette.reapply_fonts_recursive(self)
	if _show_confirm:
		call_deferred("_layout_confirm")

func _rebuild_confirm(prev: Dictionary, night_i: int) -> void:
	for ch in _confirm_panel.get_children():
		_confirm_panel.remove_child(ch)
		ch.queue_free()
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	_confirm_panel.add_child(cv)

	var ct := Label.new()
	ct.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ct.text = V2Loc.t("meta_confirm_title")
	V2Palette.style_label(ct, V2Palette.AMBER, "header", true)
	cv.add_child(ct)

	var cr := Label.new()
	cr.custom_minimum_size = Vector2(340, 0)
	cr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cr.text = V2Loc.tf("meta_confirm_reward", [
		int(prev["earn_now"]), int(prev["sigs_after"]),
		int(prev["pts_017"]), int(prev["pts_bundle"]), int(prev["pts_ending"]),
	])
	V2Palette.style_label(cr, V2Palette.CYAN, "body", true)
	cv.add_child(cr)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	cv.add_child(cols)

	var lbox := PanelContainer.new()
	lbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbox.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CORAL, 12, 1))
	var ll := Label.new()
	ll.custom_minimum_size = Vector2(220, 0)
	ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ll.text = V2Loc.tf("meta_confirm_reset", [V2Palette.fmt_rub(int(prev["cash_lost"]))])
	V2Palette.style_label(ll, V2Palette.CORAL, "small")
	lbox.add_child(ll)
	cols.add_child(lbox)

	var rbox := PanelContainer.new()
	rbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rbox.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN, 12, 1))
	var rl := Label.new()
	rl.custom_minimum_size = Vector2(220, 0)
	rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rl.text = V2Loc.tf("meta_confirm_keep", [int(prev["items_kept"]), int(prev["notes_kept"])])
	V2Palette.style_label(rl, V2Palette.CYAN, "small")
	rbox.add_child(rl)
	cols.add_child(rbox)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	cv.add_child(btns)

	_btn_confirm_cancel = Button.new()
	_btn_confirm_cancel.name = "BtnHandoverCancel"
	_btn_confirm_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_confirm_cancel.custom_minimum_size = Vector2(0, 48)
	_btn_confirm_cancel.text = V2Loc.t("meta_confirm_cancel")
	V2Palette.style_button(_btn_confirm_cancel, "secondary", "small", true)
	_btn_confirm_cancel.pressed.connect(func(): close_confirm())
	btns.add_child(_btn_confirm_cancel)

	_btn_confirm_ok = Button.new()
	_btn_confirm_ok.name = "BtnHandoverConfirm"
	_btn_confirm_ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_confirm_ok.custom_minimum_size = Vector2(0, 48)
	_btn_confirm_ok.text = V2Loc.tf("meta_confirm_ok", [night_i + 1])
	V2Palette.style_button(_btn_confirm_ok, "primary", "small", true)
	_btn_confirm_ok.pressed.connect(func():
		var res: Dictionary = V2State.perform_handover(_pending_role, _pending_contract)
		if bool(res["ok"]):
			close_confirm()
			handover_completed.emit(int(res["night_index"]))
	)
	btns.add_child(_btn_confirm_ok)

func _layout_confirm() -> void:
	if _confirm_overlay == null or _confirm_panel == null:
		return
	var vs: Vector2 = get_viewport_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		vs = size
	_confirm_overlay.position = Vector2.ZERO
	_confirm_overlay.size = vs
	var cw: float = minf(vs.x - 36.0, 780.0)
	_confirm_panel.reset_size()
	_confirm_panel.size = Vector2(cw, 0.0)
	var min_h: float = _confirm_panel.get_combined_minimum_size().y
	var ch: float = clampf(min_h + 6.0, 290.0, vs.y - 40.0)
	_confirm_panel.size = Vector2(round(cw), round(ch))
	_confirm_panel.position = Vector2(round((vs.x - cw) * 0.5), round((vs.y - ch) * 0.5))

func _layout() -> void:
	var vs: Vector2 = get_viewport_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		vs = size
	position = Vector2.ZERO
	size = vs
	if _bg != null:
		_bg.position = Vector2.ZERO
		_bg.size = vs
	var compact: bool = vs.x < 1480.0
	var pad: float = 16.0 if compact else 28.0
	var hdr_h: float = 58.0
	var nav_h: float = 78.0
	var usable_w: float = vs.x - pad * 2.0
	_hdr_panel.position = Vector2(pad, pad)
	_hdr_panel.size = Vector2(usable_w, hdr_h)
	var y: float = pad + hdr_h + 10.0
	var work_h: float = maxf(280.0, vs.y - y - nav_h - pad * 0.5)
	var rw: float = clampf(usable_w * (0.44 if compact else 0.37), 390.0, 520.0)
	var lw: float = usable_w - rw - 14.0
	_tree_panel.position = Vector2(pad, y)
	_tree_panel.size = Vector2(lw, work_h)
	_tree_canvas.position = Vector2.ZERO
	_tree_canvas.size = Vector2(lw, work_h)
	_right_panel.position = Vector2(pad + lw + 14.0, y)
	_right_panel.size = Vector2(rw, work_h)
	_position_tree_nodes()
	_layout_confirm()

func focus_initial() -> void:
	if _show_confirm and _btn_confirm_cancel != null:
		_btn_confirm_cancel.grab_focus()
	elif _btn_back != null:
		_btn_back.grab_focus()

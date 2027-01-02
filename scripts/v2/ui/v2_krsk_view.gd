class_name V2KrskView
extends Control

signal request_close
signal ending_triggered(code: String, is_replay: bool)

var _room_tex: Texture2D
var _tank_tex: Texture2D
var _stage: Control
var _cur_panel: PanelContainer
var _cur_lbl: Label
var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _btn_back: Button
var _body: VBoxContainer
var _knock_entered: Array = []
var _knock_err: bool = false
var _last_dispatch_msg: String = ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_room_tex = load("res://assets/v2/krsk_room_v2.png") as Texture2D if ResourceLoader.exists("res://assets/v2/krsk_room_v2.png") else null
	_tank_tex = load("res://assets/v2/krsk_tank_v2.png") as Texture2D if ResourceLoader.exists("res://assets/v2/krsk_tank_v2.png") else null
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
	_room_tex = null
	_tank_tex = null

func _build() -> void:
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_stage)
	add_child(_stage)

	_cur_panel = PanelContainer.new()
	_cur_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.05, 0.08, 0.11, 0.92), V2Palette.CYAN, 8, 1))
	add_child(_cur_panel)
	_cur_lbl = Label.new()
	V2Palette.style_label(_cur_lbl, V2Palette.CYAN, "small", true)
	_cur_panel.add_child(_cur_lbl)

	_panel = PanelContainer.new()
	_panel.clip_contents = true
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.06, 0.09, 0.12, 0.94), V2Palette.CYAN, 16, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.CYAN, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(108, 42)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_sub_lbl = Label.new()
	_sub_lbl.custom_minimum_size = Vector2(260, 0)
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	sc.add_child(_body)

func _draw_stage() -> void:
	var vs: Vector2 = _stage.size
	_stage.draw_rect(Rect2(Vector2.ZERO, vs), V2Palette.NIGHT_DEEP)
	if _room_tex != null:
		var tsz := Vector2(768.0, 512.0)
		var k: float = maxf(vs.x / tsz.x, vs.y / tsz.y)
		var dsz := tsz * k
		var rr := Rect2(round((vs.x - dsz.x) * 0.5), round((vs.y - dsz.y) * 0.5), round(dsz.x), round(dsz.y))
		_stage.draw_texture_rect(_room_tex, rr, false)
	if _tank_tex != null:
		# Exact clean leg & glass coordinates measured by tools/gen_v2_p5a_art.py (128x160):
		# foot_y_norm = 0.988, feet=(0.086..0.891), glass x=(0.234..0.727) y=(0.281..0.681)
		var left_w: float = vs.x - _panel.size.x - 36.0
		var tw: float = clampf(left_w * 0.36, 170.0, 290.0)
		var th: float = round(tw * (160.0 / 128.0))
		var floor_y: float = round(vs.y * 0.870)
		var cx: float = round(maxf(tw * 0.5 + 24.0, left_w * 0.44))
		var tr := Rect2(round(cx - tw * 0.5), round(floor_y - th * 0.988), tw, th)

		# Diegetic translucent fluid/vapor inside tank glass reflecting real KRSK progress
		var st: Dictionary = V2State.get_story()
		var ver: bool = bool(st.get("krsk_017_verified", false))
		var wit: String = String(st.get("witness", ""))
		var synced: bool = bool(st.get("hatch_040_synced", false))
		var gr := Rect2(
			round(tr.position.x + tw * 0.24),
			round(tr.position.y + th * 0.29),
			round(tw * 0.48),
			round(th * 0.39)
		)
		_stage.draw_rect(gr, Color(0.06, 0.11, 0.14, 0.52), true)
		var fill_frac: float = 0.82 if synced else (0.58 if wit != "" else (0.34 if ver else 0.14))
		var fh: float = round(gr.size.y * fill_frac)
		var fcol: Color = Color(0.32, 0.84, 0.76, 0.34) if synced else Color(0.28, 0.72, 0.74, 0.26)
		_stage.draw_rect(Rect2(gr.position.x, gr.end.y - fh, gr.size.x, fh), fcol, true)
		_stage.draw_line(Vector2(gr.position.x, gr.end.y - fh), Vector2(gr.end.x, gr.end.y - fh), Color(0.68, 0.96, 0.92, 0.55), 2.0)
		if synced:
			var fb_g: Font = V2Palette.get_font(true)
			_stage.draw_string(fb_g, Vector2(gr.position.x, gr.get_center().y + 5.0), "• —", HORIZONTAL_ALIGNMENT_CENTER, gr.size.x, V2Palette.size_for("small"), V2Palette.CYAN)

		# Tight soft under-leg contact shadows flush on steel grate (no black saucer!)
		_stage.draw_set_transform(Vector2(cx, floor_y + 2.0), 0.0, Vector2(1.0, 0.10))
		_stage.draw_circle(Vector2.ZERO, tw * 0.44, Color(0.02, 0.04, 0.05, 0.44))
		_stage.draw_set_transform(Vector2(tr.position.x + tw * 0.20, floor_y + 1.0), 0.0, Vector2(1.0, 0.20))
		_stage.draw_circle(Vector2.ZERO, tw * 0.12, Color(0.01, 0.02, 0.03, 0.72))
		_stage.draw_set_transform(Vector2(tr.position.x + tw * 0.78, floor_y + 1.0), 0.0, Vector2(1.0, 0.20))
		_stage.draw_circle(Vector2.ZERO, tw * 0.12, Color(0.01, 0.02, 0.03, 0.72))
		_stage.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_stage.draw_texture_rect(_tank_tex, tr, false)

		# Subtle diegetic brass plate label on grate below tank
		var plate := Rect2(round(cx - 76.0), round(floor_y + 10.0), 152.0, 22.0)
		_stage.draw_rect(plate, Color(0.07, 0.09, 0.11, 0.86), true)
		_stage.draw_rect(plate, Color(0.55, 0.44, 0.24, 0.85), false, 1.0)
		_stage.draw_string(V2Palette.get_font(true), Vector2(plate.position.x + 2.0, plate.position.y + 16.0), "КРСК · ВЗЛЁТКА" if V2Loc.lang == "ru" else "KRSK · VZLETKA", HORIZONTAL_ALIGNMENT_CENTER, plate.size.x - 4.0, 12, V2Palette.AMBER)

func _add_section(title_txt: String, border: Color) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, border, 10, 1))
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 6)
	pc.add_child(bv)
	var tl := Label.new()
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.text = title_txt
	V2Palette.style_label(tl, V2Palette.AMBER, "body", true)
	bv.add_child(tl)
	_body.add_child(pc)
	return bv

func _refresh() -> void:
	if _title_lbl == null:
		return
	var sigs: int = int(V2State.get_meta_data().get("signatures_avail", 0))
	_cur_lbl.text = V2Loc.tf("top_bar_cur", [V2Palette.fmt_rub(V2State.get_cash()), V2State.get_tokens_777(), sigs])
	_title_lbl.text = V2Loc.t("krsk_title")
	_sub_lbl.text = V2Loc.t("krsk_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()

	var st: Dictionary = V2State.get_story()
	var col: Dictionary = V2State.profile.get("collection", {})
	var ver: bool = bool(st.get("krsk_017_verified", false))
	var witness: String = String(st.get("witness", ""))

	var clue_l := Label.new()
	clue_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var parts: Array = []
	for cid in V2Catalog.CORE_CLUES:
		parts.append(("[%s]" % cid) if col.has(cid) else cid)
	clue_l.text = V2Loc.tf("krsk_clues_line", [V2State.get_core_clue_count()]) + "  ·  " + " ".join(parts)
	V2Palette.style_label(clue_l, V2Palette.CYAN, "small", true)
	_body.add_child(clue_l)

	# 1. Verify Duplicate 017
	var s1 := _add_section("017 · 33 087 ₽", V2Palette.CYAN if ver else V2Palette.AMBER)
	if ver:
		var vl := Label.new()
		vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vl.text = V2Loc.t("krsk_verify_done")
		V2Palette.style_label(vl, V2Palette.CYAN, "small")
		s1.add_child(vl)
	elif col.has("017"):
		var vb := Button.new()
		vb.name = "BtnVerify017"
		vb.custom_minimum_size = Vector2(0, 44)
		vb.text = V2Loc.t("krsk_verify_btn")
		V2Palette.style_button(vb, "primary", "small", true)
		vb.pressed.connect(func(): V2State.verify_krsk_017())
		s1.add_child(vb)
	else:
		var wl := Label.new()
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.text = V2Loc.t("krsk_verify_wait")
		V2Palette.style_label(wl, V2Palette.PAPER_MUTED, "small")
		s1.add_child(wl)

	# 2. Witness Choice (L. or T.)
	if ver:
		var s2 := _add_section(V2Loc.t("krsk_witness_title"), V2Palette.AMBER if witness == "" else V2Palette.CYAN)
		if witness == "":
			var wrow := VBoxContainer.new()
			wrow.add_theme_constant_override("separation", 6)
			for wpair in [["L", "krsk_witness_L"], ["T", "krsk_witness_T"]]:
				var wb := Button.new()
				wb.name = "BtnWitness" + String(wpair[0])
				wb.custom_minimum_size = Vector2(0, 42)
				wb.text = V2Loc.t(String(wpair[1]))
				V2Palette.style_button(wb, "secondary", "small", true)
				var wc := String(wpair[0])
				wb.pressed.connect(func(): V2State.choose_witness(wc))
				wrow.add_child(wb)
			s2.add_child(wrow)
		else:
			var wset := Label.new()
			wset.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			wset.text = V2Loc.t("krsk_witness_set_" + witness)
			V2Palette.style_label(wset, V2Palette.CYAN, "small", true)
			s2.add_child(wset)

	# 3. Readable Cross-City Dispatch (+35% / +50%)
	if ver:
		var avail: int = int(V2State.profile.get("krsk_dispatches_avail", 0))
		var s3 := _add_section(V2Loc.tf("krsk_dispatch_title", [avail]), V2Palette.EDGE_LT)
		var ddesc := Label.new()
		ddesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ddesc.text = V2Loc.t("krsk_dispatch_desc")
		V2Palette.style_label(ddesc, V2Palette.PAPER_MUTED, "small")
		s3.add_child(ddesc)
		var any_d := false
		if avail > 0:
			var non_empty: Array = []
			for cat in V2Catalog.PACK_ORDER:
				if V2State.get_stack_count(cat) > 0:
					non_empty.append(cat)
			if not non_empty.is_empty():
				any_d = true
				var dgrid := GridContainer.new()
				dgrid.columns = 2
				dgrid.add_theme_constant_override("h_separation", 6)
				dgrid.add_theme_constant_override("v_separation", 6)
				s3.add_child(dgrid)
				var d_mult: float = 1.50 if V2State.has_meta_node("link_2") else 1.35
				for cat in non_empty:
					var cnt_c: int = V2State.get_stack_count(cat)
					var ev: int = int(round(V2Catalog.get_expected_value(cat, int(V2State.get_cat_stat(cat)["lv"]), V2State.has_gear("loupe")) * d_mult))
					var db := Button.new()
					db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					db.custom_minimum_size = Vector2(0, 42)
					db.clip_text = true
					db.text = V2Loc.tf("krsk_dispatch_btn", [V2Loc.t("cat_" + cat + "_short"), cnt_c, V2Palette.fmt_rub(ev)])
					V2Palette.style_button(db, "accent", "small", true)
					var dc := String(cat)
					db.pressed.connect(func():
						var res: Dictionary = V2State.dispatch_pack_to_krsk(dc)
						if bool(res["ok"]):
							_last_dispatch_msg = "%s: +%s" % [V2Loc.t("cat_" + dc + "_short"), V2Palette.fmt_rub(int(res["payout"]))]
							_refresh()
					)
					dgrid.add_child(db)
		if not any_d:
			var el := Label.new()
			el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			el.text = V2Loc.t("krsk_dispatch_empty")
			V2Palette.style_label(el, V2Palette.PAPER_MUTED, "small")
			s3.add_child(el)
		if _last_dispatch_msg != "":
			var dm := Label.new()
			dm.text = _last_dispatch_msg
			V2Palette.style_label(dm, V2Palette.CYAN, "small", true)
			s3.add_child(dm)

	# 4. Hatch 040 Sync -> Lift 001 -> Endings A / B
	var s4 := _add_section(V2Loc.t("krsk_hatch_title"), V2Palette.CORAL if V2State.can_sync_hatch_040() else V2Palette.EDGE_LT)
	if bool(st.get("crate_001_lifted", false)):
		var ep := Label.new()
		ep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep.text = V2Loc.t("krsk_end_prompt")
		V2Palette.style_label(ep, V2Palette.AMBER, "small", true)
		s4.add_child(ep)
		for epair in [["A", "krsk_end_a_btn", "primary"], ["B", "krsk_end_b_btn", "accent"]]:
			var eb := Button.new()
			eb.name = "BtnEnding" + String(epair[0])
			eb.custom_minimum_size = Vector2(0, 46)
			eb.text = V2Loc.t(String(epair[1]))
			V2Palette.style_button(eb, String(epair[2]), "small", true)
			var ec := String(epair[0])
			eb.pressed.connect(func():
				if V2State.choose_ending(ec):
					ending_triggered.emit(ec, false)
			)
			s4.add_child(eb)
	elif bool(st.get("hatch_040_synced", false)):
		var lb := Button.new()
		lb.name = "BtnLift001"
		lb.custom_minimum_size = Vector2(0, 46)
		lb.text = V2Loc.t("krsk_lift_btn")
		V2Palette.style_button(lb, "primary", "small", true)
		lb.pressed.connect(func(): V2State.lift_crate_001())
		s4.add_child(lb)
	elif V2State.can_sync_hatch_040():
		var sym_parts: Array = []
		for b in _knock_entered:
			sym_parts.append("•" if int(b) == 0 else "—")
		var kp := Label.new()
		kp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kp.text = V2Loc.tf("krsk_hatch_prompt", [" ".join(sym_parts) if not sym_parts.is_empty() else "…"])
		V2Palette.style_label(kp, V2Palette.CYAN, "small")
		s4.add_child(kp)
		if _knock_err:
			var kel := Label.new()
			kel.text = V2Loc.t("krsk_hatch_bad")
			V2Palette.style_label(kel, V2Palette.CORAL, "small", true)
			s4.add_child(kel)
		var kr := HBoxContainer.new()
		kr.add_theme_constant_override("separation", 8)
		var bs := Button.new()
		bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bs.custom_minimum_size = Vector2(0, 44)
		bs.text = V2Loc.t("hint_S_short")
		V2Palette.style_button(bs, "secondary", "small", true)
		bs.pressed.connect(func(): _tap_hatch(0))
		kr.add_child(bs)
		var bl := Button.new()
		bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bl.custom_minimum_size = Vector2(0, 44)
		bl.text = V2Loc.t("hint_S_long")
		V2Palette.style_button(bl, "secondary", "small", true)
		bl.pressed.connect(func(): _tap_hatch(1))
		kr.add_child(bl)
		s4.add_child(kr)
	else:
		var hl := Label.new()
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.text = V2Loc.t("krsk_hatch_lock")
		V2Palette.style_label(hl, V2Palette.PAPER_MUTED, "small")
		s4.add_child(hl)

	_stage.queue_redraw()
	V2Palette.reapply_fonts_recursive(self)

func _tap_hatch(beat: int) -> void:
	_knock_err = false
	_knock_entered.append(beat)
	if _knock_entered.size() == 2:
		var ok: bool = V2State.sync_hatch_040(_knock_entered)
		_knock_err = not ok
		_knock_entered.clear()
	_refresh()

func _layout() -> void:
	var vs: Vector2 = get_viewport_rect().size
	if vs.x < 100.0 or vs.y < 100.0:
		vs = size
	position = Vector2.ZERO
	size = vs
	if _stage != null:
		_stage.position = Vector2.ZERO
		_stage.size = vs
	var compact: bool = vs.x < 1480.0
	var pad: float = 16.0 if compact else 28.0
	var nav_h: float = 82.0
	_cur_panel.position = Vector2(pad, pad)
	_cur_panel.size = Vector2(minf(vs.x * 0.52, 540.0), 42.0)
	var pw: float = clampf(vs.x * (0.48 if compact else 0.42), 420.0, 620.0)
	var ph: float = maxf(260.0, vs.y - pad * 2.0 - nav_h)
	_panel.position = Vector2(vs.x - pw - pad, pad)
	_panel.size = Vector2(pw, ph)
	_stage.queue_redraw()

func focus_initial() -> void:
	if _btn_back != null:
		_btn_back.grab_focus()

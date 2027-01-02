class_name V2DeskCanvas
extends Control

signal request_hint(text: String)
signal carrier_completed(open_mode: String)
signal batch_selected(batch_id: String)

var _room_tex: Texture2D
var _sleeve_closed: Texture2D
var _sleeve_open: Texture2D
var _tag_f_tex: Texture2D
var _crate_closed: Texture2D
var _crate_open: Texture2D
var _item_cache: Dictionary = {}
var _prop_cache: Dictionary = {}

# Computed layout geometry (single source of truth for drawing AND hitboxes!)
var _room_rect := Rect2()
var _carrier_rect := Rect2()
var _tab_rect := Rect2()
var _short_end_rect := Rect2()
var _long_end_rect := Rect2()
var _f_win_a := Rect2()
var _f_win_b := Rect2()
var _p_seal_rects: Array[Rect2] = []
var _p_photo_rect := Rect2()
var _p_latch_rect := Rect2()
var _c_row_rects: Array[Rect2] = []

# Carrier L state
var _grabbed: bool = false
var _dragging: bool = false
var _drag_pos := Vector2.ZERO
var _kb_zone: int = 0 # 0=tab, 1=short, 2=long
var _idle_t: float = 0.0
var _idle_hint_shown: bool = false

# Carrier F state
var _f_focus: int = 0 # 0=A, 1=B

# Carrier P state
var _p_focus_idx: int = 0
var _p_misses: int = 0
var _p_show_guide: bool = false

# Carrier C state
var _c_selected_row: int = 0
var _c_hover_row: int = -1
var _c_misses: int = 0
var _c_show_diff: bool = false

# Smoke & subtle feedback
var _smoke_t: float = 0.0
var _nudge_text: String = ""
var _nudge_t: float = 0.0

# Overlay panel for Cart choice / Reload +12
var _sel_panel: PanelContainer
var _batch_btns: Array[Button] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_load_assets()
	_build_sel_panel()
	resized.connect(_recompute_rects)
	V2State.state_changed.connect(_on_state_changed)
	V2State.settings_changed.connect(_on_state_changed)
	_on_state_changed()

func _load_assets() -> void:
	_room_tex = _tex("res://assets/v2/desk_room_v2.png")
	_sleeve_closed = _tex("res://assets/v2/carrier_sleeve_closed.png")
	_sleeve_open = _tex("res://assets/v2/carrier_sleeve_open.png")
	_tag_f_tex = _tex("res://assets/v2/carrier_tag_F.png")
	_crate_closed = _tex("res://assets/v2/carrier_crate_P.png")
	_crate_open = _tex("res://assets/v2/carrier_crate_P_open.png")
	for gid in ["clamp", "loupe", "copier", "stand", "feeder", "cart", "splitter", "frame"]:
		_prop_cache[gid] = _tex(String(V2Catalog.GEAR_DEFS[gid]["prop"]))

func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

func _get_item_tex(item_id: String) -> Texture2D:
	if not _item_cache.has(item_id):
		_item_cache[item_id] = _tex(V2Catalog.get_item_sprite(item_id))
	return _item_cache[item_id]

func _build_sel_panel() -> void:
	_sel_panel = PanelContainer.new()
	_sel_panel.visible = false
	_sel_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.09, 0.14, 0.18, 0.96), V2Palette.EDGE_LT, 14, 2))
	add_child(_sel_panel)

func _on_state_changed() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	if ab.is_empty():
		_grabbed = false
		_dragging = false
		_kb_zone = 0
		_c_misses = 0
		_c_show_diff = false
		_p_misses = 0
		_p_show_guide = false
	_rebuild_sel_panel()
	_recompute_rects()
	queue_redraw()

func _rebuild_sel_panel() -> void:
	for ch in _sel_panel.get_children():
		_sel_panel.remove_child(ch)
		ch.queue_free()
	_batch_btns.clear()

	var ab: Dictionary = V2State.get_active_batch()
	var tut: int = int(V2State.profile.get("tutorial_step", 0))
	if not ab.is_empty() or tut < 2:
		_sel_panel.visible = false
		return

	_sel_panel.visible = true
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_sel_panel.add_child(v)

	var choices: Array = V2State.get_cart_choices()
	if choices.is_empty():
		var rt := Label.new()
		rt.text = V2Loc.t("reload_title")
		rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		V2Palette.style_label(rt, V2Palette.AMBER, "header", true)
		v.add_child(rt)
		var rs := Label.new()
		rs.text = V2Loc.t("reload_sub")
		rs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		V2Palette.style_label(rs, V2Palette.PAPER_MUTED, "small")
		v.add_child(rs)
		var rr := HBoxContainer.new()
		rr.add_theme_constant_override("separation", 8)
		v.add_child(rr)
		for pair in [["showcase", "reload_showcase"], ["returns", "reload_returns"], ["archive", "reload_archive"]]:
			var rb := Button.new()
			rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rb.custom_minimum_size = Vector2(0, 52)
			rb.clip_text = true
			rb.text = V2Loc.t(String(pair[1]))
			var r_id := String(pair[0])
			V2Palette.style_button(rb, "primary" if r_id == "showcase" else "accent", "small", true)
			rb.pressed.connect(func(): V2State.reload_manifest_12(r_id))
			rr.add_child(rb)
			_batch_btns.append(rb)
		_place_sel_panel()
		return

	var ttl := Label.new()
	ttl.text = V2Loc.t("pick_title")
	V2Palette.style_label(ttl, V2Palette.AMBER, "header", true)
	v.add_child(ttl)

	var sub := Label.new()
	sub.text = V2Loc.t("pick_sub")
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(sub, V2Palette.PAPER_MUTED, "small")
	v.add_child(sub)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)

	for b_v in choices:
		var b: Dictionary = b_v
		var carrier: String = String(b.get("carrier", "L"))
		var it: Dictionary = V2Catalog.get_item(String(b.get("item_id", "clean_pack")))
		var is_clean: bool = bool(b.get("is_clean", false))
		var from_tray: bool = bool(b.get("from_tray", false))
		var brd_col: Color = V2Palette.CORAL if from_tray else (V2Palette.CYAN if carrier == "C" else (V2Palette.AMBER if carrier in ["F", "P"] else V2Palette.EDGE_LT))
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, brd_col, 10, 2))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		var t_lbl := Label.new()
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.text = V2Loc.tf("batch_line_fmt", [carrier, int(b.get("units", 3)), V2Palette.fmt_rub(int(b.get("base_rub", 120)))])
		V2Palette.style_label(t_lbl, brd_col, "small", true)
		cv.add_child(t_lbl)

		var n_lbl := Label.new()
		n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		n_lbl.text = V2Loc.pick(String(it["ru"]), String(it["en"]))
		V2Palette.style_label(n_lbl, V2Palette.PAPER, "small")
		cv.add_child(n_lbl)

		var d_lbl := Label.new()
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if from_tray:
			d_lbl.text = V2Loc.t("batch_tray_tag")
		elif is_clean:
			d_lbl.text = V2Loc.t("batch_clean_tag")
		else:
			d_lbl.text = V2Loc.tf("batch_bonus_fmt", [V2Palette.fmt_rub(int(b.get("bonus_rub", 80)))])
		V2Palette.style_label(d_lbl, V2Palette.CYAN if not is_clean else V2Palette.PAPER_MUTED, "small")
		cv.add_child(d_lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 44)
		btn.text = V2Loc.t("batch_take")
		btn.name = "Take_" + carrier
		V2Palette.style_button(btn, "accent" if carrier == "C" else ("primary" if not is_clean else "secondary"), "small", true)
		var bid: String = String(b.get("batch_id", ""))
		btn.pressed.connect(func():
			if V2State.select_batch(bid):
				batch_selected.emit(bid)
		)
		cv.add_child(btn)
		row.add_child(card)
		_batch_btns.append(btn)

	_place_sel_panel()

func _place_sel_panel() -> void:
	if _sel_panel == null or not _sel_panel.visible:
		return
	var pw: float = maxf(300.0, minf(size.x - 24.0, 880.0 if _batch_btns.size() >= 3 else 720.0))
	var ph: float = maxf(220.0, minf(size.y - 24.0, 320.0))
	_sel_panel.position = Vector2(maxf(8.0, round((size.x - pw) * 0.5)), maxf(8.0, round((size.y - ph) * 0.5)))
	_sel_panel.size = Vector2(pw, ph)

func get_first_batch_button() -> Button:
	return _batch_btns[0] as Button if not _batch_btns.is_empty() else null

func get_second_batch_button() -> Button:
	return _batch_btns[1] as Button if _batch_btns.size() > 1 else null

func get_sleeve_center_global() -> Vector2:
	return global_position + _carrier_rect.get_center()

func get_tab_center_global() -> Vector2:
	return global_position + _tab_rect.get_center()

func get_short_end_global() -> Vector2:
	return global_position + _short_end_rect.get_center()

func get_long_end_global() -> Vector2:
	return global_position + _long_end_rect.get_center()

func is_grabbed() -> bool:
	return _grabbed

func trigger_step_grab_tab() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	if String(ab.get("state", "")) != "OPENING" or String(ab.get("carrier", "")) != "L":
		return
	_grabbed = true
	_kb_zone = 1
	V2Audio.play("tape_grab")
	request_hint.emit(V2Loc.t("l_hint_grabbed"))
	queue_redraw()

func trigger_step_release() -> void:
	_grabbed = false
	_dragging = false
	_kb_zone = 0
	queue_redraw()

func trigger_step_end(mode: String) -> void:
	var ab: Dictionary = V2State.get_active_batch()
	if String(ab.get("state", "")) != "OPENING" or String(ab.get("carrier", "")) != "L":
		return
	if not _grabbed:
		_nudge(V2Loc.t("l_hint_center"))
		return
	_grabbed = false
	_dragging = false
	carrier_completed.emit(mode)

func toggle_show_diff() -> void:
	_c_show_diff = not _c_show_diff
	V2Audio.play("ui_click")
	queue_redraw()

func _recompute_rects() -> void:
	var tsz := Vector2(400.0, 225.0)
	# Aspect-fill scaling to eliminate empty dark bands inside the desk workspace!
	var k: float = maxf(size.x / tsz.x, size.y / tsz.y)
	var draw_sz := tsz * maxf(1.0, k)
	_room_rect = Rect2(
		round((size.x - draw_sz.x) * 0.5),
		round((size.y - draw_sz.y) * 0.5),
		round(draw_sz.x),
		round(draw_sz.y)
	)
	var cx: float = size.x * 0.5
	var mat_cy: float = _room_rect.position.y + _room_rect.size.y * 0.72
	var ab: Dictionary = V2State.get_active_batch()
	var carrier: String = String(ab.get("carrier", "L"))

	if carrier == "C":
		var cw: float = minf(size.x * 0.88, 660.0)
		var ch: float = minf(size.y * 0.68, 340.0)
		_carrier_rect = Rect2(round(cx - cw * 0.5), round(size.y * 0.22), round(cw), round(ch))
		_c_row_rects.clear()
		var rtop: float = _carrier_rect.position.y + 58.0
		var rh_row: float = maxf(46.0, (_carrier_rect.size.y - 74.0) / 4.0)
		for i in range(4):
			_c_row_rects.append(Rect2(_carrier_rect.position.x + 14.0, rtop + i * rh_row, _carrier_rect.size.x - 28.0, rh_row - 6.0))
	elif carrier == "F":
		var fw: float = minf(size.x * 0.62, 420.0)
		var fh: float = round(fw * (92.0 / 128.0))
		_carrier_rect = Rect2(round(cx - fw * 0.5), round(clampf(mat_cy - fh * 0.52, 24.0, maxf(24.0, size.y - fh - 16.0))), round(fw), round(fh))
		var sx: float = fw / 128.0
		var sy: float = fh / 92.0
		_f_win_a = Rect2(_carrier_rect.position.x + 20.0 * sx, _carrier_rect.position.y + 31.0 * sy, 41.0 * sx, 30.0 * sy)
		_f_win_b = Rect2(_carrier_rect.position.x + 67.0 * sx, _carrier_rect.position.y + 31.0 * sy, 41.0 * sx, 30.0 * sy)
	elif carrier == "P":
		var pw: float = minf(size.x * 0.62, 420.0)
		var ph: float = round(pw * (96.0 / 128.0))
		_carrier_rect = Rect2(round(cx - pw * 0.5), round(clampf(mat_cy - ph * 0.54, 18.0, maxf(18.0, size.y - ph - 20.0))), round(pw), round(ph))
		_p_seal_rects.clear()
		var opt_w: float = maxf(68.0, (_carrier_rect.size.x - 56.0) / 3.0)
		for i in range(3):
			_p_seal_rects.append(Rect2(_carrier_rect.position.x + 16.0 + i * (opt_w + 12.0), _carrier_rect.position.y + _carrier_rect.size.y * 0.38, opt_w, 48.0))
		_p_photo_rect = Rect2(_carrier_rect.position.x + 16.0, _carrier_rect.end.y - 54.0, _carrier_rect.size.x * 0.44, 42.0)
		_p_latch_rect = Rect2(_carrier_rect.end.x - 16.0 - _carrier_rect.size.x * 0.44, _carrier_rect.end.y - 54.0, _carrier_rect.size.x * 0.44, 42.0)
	else:
		var sw: float = minf(size.x * 0.56, 360.0)
		var sh: float = round(sw * (84.0 / 128.0))
		_carrier_rect = Rect2(round(cx - sw * 0.5), round(clampf(mat_cy - sh * 0.5, 24.0, maxf(24.0, size.y - sh - 16.0))), round(sw), round(sh))
		var strip_y: float = _carrier_rect.position.y + sh * (35.0 / 84.0)
		var hit_s: float = maxf(54.0, sh * 0.30)
		_tab_rect = Rect2(round(_carrier_rect.position.x - hit_s * 0.12), round(strip_y - hit_s * 0.5), round(hit_s), round(hit_s))
		var is_tut: bool = String(ab.get("item_id", "")) == "005"
		if is_tut:
			_short_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.88), round(strip_y - hit_s * 0.5), round(hit_s), round(hit_s))
			_long_end_rect = Rect2()
		else:
			_short_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.88), round(strip_y + hit_s * 0.18), round(hit_s), round(hit_s))
			_long_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.88), round(strip_y - hit_s * 1.18), round(hit_s), round(hit_s))
	_place_sel_panel()

func _nudge(msg: String) -> void:
	_nudge_text = msg
	_nudge_t = 2.6
	V2Audio.play("soft_nudge")
	request_hint.emit(msg)
	queue_redraw()

func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	if not bool(V2State.settings.get("reduced_motion", false)):
		_smoke_t += dt
	if _nudge_t > 0.0:
		_nudge_t = maxf(0.0, _nudge_t - dt)
		if _nudge_t == 0.0:
			_nudge_text = ""
	var ab: Dictionary = V2State.get_active_batch()
	if not V2State.is_paused() and String(ab.get("item_id", "")) == "005" and String(ab.get("state", "")) == "OPENING":
		_idle_t += dt
		if _idle_t >= 4.0 and not _idle_hint_shown:
			_idle_hint_shown = true
			request_hint.emit(V2Loc.t("l_hint_idle"))
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if handle_key(event as InputEventKey):
			accept_event()
		return
	var ab: Dictionary = V2State.get_active_batch()
	if ab.is_empty() or String(ab.get("state", "")) != "OPENING" or V2State.is_paused():
		return
	match String(ab.get("carrier", "L")):
		"L": _handle_mouse_L(event, ab)
		"F": _handle_mouse_F(event, ab)
		"P": _handle_mouse_P(event, ab)
		"C": _handle_mouse_C(event, ab)

func _handle_mouse_L(event: InputEvent, ab: Dictionary) -> void:
	var is_tut: bool = String(ab.get("item_id", "")) == "005"
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		var p: Vector2 = mb.position
		if mb.pressed:
			if _tab_rect.has_point(p):
				_grabbed = true
				_dragging = true
				_drag_pos = p
				_kb_zone = 1
				V2Audio.play("tape_grab")
				request_hint.emit(V2Loc.t("l_hint_grabbed"))
				accept_event()
			elif _grabbed and _short_end_rect.has_point(p):
				_grabbed = false
				_dragging = false
				carrier_completed.emit("tutorial" if is_tut else "short")
				accept_event()
			elif _grabbed and _long_end_rect.size.x > 0 and _long_end_rect.has_point(p):
				_grabbed = false
				_dragging = false
				carrier_completed.emit("long")
				accept_event()
			elif _carrier_rect.has_point(p):
				_nudge(V2Loc.t("l_hint_center"))
				accept_event()
		elif _dragging:
			_dragging = false
			if _short_end_rect.has_point(p):
				_grabbed = false
				carrier_completed.emit("tutorial" if is_tut else "short")
			elif _long_end_rect.size.x > 0 and _long_end_rect.has_point(p):
				_grabbed = false
				carrier_completed.emit("long")
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_drag_pos = (event as InputEventMouseMotion).position
		accept_event()

func _handle_mouse_F(event: InputEvent, ab: Dictionary) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
		var p: Vector2 = (event as InputEventMouseButton).position
		var bid: String = String(ab.get("batch_id", ""))
		if _f_win_a.has_point(p):
			_f_focus = 0
			_trigger_f_peel(bid, "A")
			accept_event()
		elif _f_win_b.has_point(p):
			_f_focus = 1
			_trigger_f_peel(bid, "B")
			accept_event()

func _trigger_f_peel(bid: String, field: String) -> void:
	if V2State.peel_tag_field(bid, field):
		var ab: Dictionary = V2State.get_active_batch()
		var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "")))
		var target: String = String(it.get("target_field", "A"))
		request_hint.emit(V2Loc.t("f_hint_found" if field == target else "f_hint_miss"))

func _handle_mouse_P(event: InputEvent, ab: Dictionary) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
		var p: Vector2 = (event as InputEventMouseButton).position
		var bid: String = String(ab.get("batch_id", ""))
		if not bool(ab.get("p_seal_matched", false)):
			for i in range(_p_seal_rects.size()):
				if _p_seal_rects[i].has_point(p):
					_p_focus_idx = i
					_try_p_seal(bid, i)
					accept_event()
					return
		if _p_photo_rect.has_point(p):
			V2State.photograph_seal(bid)
			accept_event()
			return
		if bool(ab.get("p_seal_matched", false)) and _p_latch_rect.has_point(p):
			var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "")))
			var needs_photo: bool = bool(it.get("recrimped", false))
			var mode: String = "p_photo" if (not needs_photo or bool(ab.get("p_photographed", false))) else "p_forced"
			carrier_completed.emit(mode)
			accept_event()

func _try_p_seal(bid: String, idx: int) -> void:
	if V2State.match_seal_half(bid, idx):
		var ab: Dictionary = V2State.get_active_batch()
		var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "")))
		if bool(it.get("recrimped", false)) and not bool(ab.get("p_photographed", false)):
			request_hint.emit(V2Loc.t("p_hint_recrimped"))
	else:
		_p_misses += 1
		if _p_misses >= 2:
			_p_show_guide = true
		_nudge(V2Loc.t("p_hint_wrong"))

func _handle_mouse_C(event: InputEvent, ab: Dictionary) -> void:
	if event is InputEventMouseMotion:
		var mp: Vector2 = (event as InputEventMouseMotion).position
		_c_hover_row = -1
		for i in range(_c_row_rects.size()):
			if _c_row_rects[i].has_point(mp):
				_c_hover_row = i
				break
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
		var p: Vector2 = (event as InputEventMouseButton).position
		for i in range(_c_row_rects.size()):
			if _c_row_rects[i].has_point(p):
				_c_selected_row = i
				_try_submit_receipt_row(ab, i)
				accept_event()
				return

func _try_submit_receipt_row(ab: Dictionary, row_idx: int) -> void:
	var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "017")))
	var dup_idx: int = int(it.get("dup_idx", 2))
	if row_idx == dup_idx:
		carrier_completed.emit("match")
	else:
		_c_misses += 1
		if _c_misses >= 2:
			_c_show_diff = true
			_nudge(V2Loc.t("c_hint_guide"))
		else:
			_nudge(V2Loc.t("c_hint_wrong"))

func handle_key(event: InputEventKey) -> bool:
	if not event.pressed or event.echo or V2State.is_paused():
		return false
	var ab: Dictionary = V2State.get_active_batch()
	if String(ab.get("state", "")) != "OPENING":
		return false
	var k: int = event.keycode
	if k == KEY_E or k == KEY_R:
		return false
	var bid: String = String(ab.get("batch_id", ""))
	var carrier: String = String(ab.get("carrier", "L"))
	if carrier == "L":
		var is_tut: bool = String(ab.get("item_id", "")) == "005"
		if k == KEY_ESCAPE and _grabbed:
			trigger_step_release()
			return true
		if k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			if not _grabbed:
				_kb_zone = 0
			elif is_tut:
				_kb_zone = 1
			else:
				_kb_zone = 2 if _kb_zone == 1 else 1
			queue_redraw()
			return true
		if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			if not _grabbed:
				trigger_step_grab_tab()
			elif _kb_zone == 2 and not is_tut:
				trigger_step_end("long")
			else:
				trigger_step_end("tutorial" if is_tut else "short")
			return true
	elif carrier == "F":
		if k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			_f_focus = 1 - _f_focus
			queue_redraw()
			return true
		if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_trigger_f_peel(bid, "A" if _f_focus == 0 else "B")
			return true
	elif carrier == "P":
		if k == KEY_P:
			V2State.photograph_seal(bid)
			return true
		if not bool(ab.get("p_seal_matched", false)):
			if k in [KEY_LEFT, KEY_UP]:
				_p_focus_idx = posmod(_p_focus_idx - 1, 3)
				queue_redraw()
				return true
			if k in [KEY_RIGHT, KEY_DOWN]:
				_p_focus_idx = posmod(_p_focus_idx + 1, 3)
				queue_redraw()
				return true
			if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_try_p_seal(bid, _p_focus_idx)
				return true
		elif k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "")))
			var needs_photo: bool = bool(it.get("recrimped", false))
			carrier_completed.emit("p_photo" if (not needs_photo or bool(ab.get("p_photographed", false))) else "p_forced")
			return true
	elif carrier == "C":
		if k == KEY_UP:
			_c_selected_row = posmod(_c_selected_row - 1, 4)
			queue_redraw()
			return true
		if k == KEY_DOWN:
			_c_selected_row = posmod(_c_selected_row + 1, 4)
			queue_redraw()
			return true
		if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_try_submit_receipt_row(ab, _c_selected_row)
			return true
	return false

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), V2Palette.NIGHT)
	if _room_tex != null:
		draw_texture_rect(_room_tex, _room_rect, false)
	_draw_exterior_smoke()
	_draw_desk_props()
	var ab: Dictionary = V2State.get_active_batch()
	if ab.is_empty():
		return
	var st: String = String(ab.get("state", ""))
	if st == "OPENING":
		match String(ab.get("carrier", "L")):
			"L": _draw_carrier_L(ab)
			"F": _draw_carrier_F(ab)
			"P": _draw_carrier_P(ab)
			"C": _draw_carrier_C(ab)
	elif st == "EVALUATING":
		_draw_evaluating(ab)

func _draw_exterior_smoke() -> void:
	if bool(V2State.settings.get("reduced_motion", false)):
		return
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var sx := _room_rect.size.x / 400.0
	var sy := _room_rect.size.y / 225.0
	var vx: float = rx + (312.0 + fmod(_smoke_t * 8.0, 18.0)) * sx
	var vy: float = ry + (20.0 - fmod(_smoke_t * 6.0, 10.0)) * sy
	draw_rect(Rect2(vx, vy, 12.0 * sx, 3.0 * sy), Color(V2Palette.SMOKE.r, V2Palette.SMOKE.g, V2Palette.SMOKE.b, 0.28))

func _draw_desk_props() -> void:
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var sx := _room_rect.size.x / 400.0
	var sy := _room_rect.size.y / 225.0
	var placements := {
		"clamp": Rect2(rx + 64 * sx, ry + 146 * sy, 34 * sx, 34 * sy),
		"loupe": Rect2(rx + 286 * sx, ry + 132 * sy, 32 * sx, 32 * sy),
		"copier": Rect2(rx + 56 * sx, ry + 180 * sy, 34 * sx, 32 * sy),
		"stand": Rect2(rx + 252 * sx, ry + 122 * sy, 32 * sx, 30 * sy),
		"feeder": Rect2(rx + 322 * sx, ry + 150 * sy, 52 * sx, 36 * sy),
		"cart": Rect2(rx + 18 * sx, ry + 178 * sy, 40 * sx, 32 * sy),
		"splitter": Rect2(rx + 292 * sx, ry + 162 * sy, 30 * sx, 30 * sy),
		"frame": Rect2(rx + 96 * sx, ry + 120 * sy, 30 * sx, 28 * sy),
	}
	for gid in placements.keys():
		if V2State.has_gear(gid) and _prop_cache.get(gid) != null:
			draw_texture_rect(_prop_cache[gid], placements[gid], false)
	# Subtle count badges for Exception Tray & Empty Cartons on the room's physical props
	var f: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var tray_n: int = V2State.get_exception_tray().size()
	if tray_n > 0:
		var tr_pos := Vector2(rx + 332 * sx, ry + 142 * sy)
		draw_rect(Rect2(tr_pos - Vector2(4, 18), Vector2(44, 24)), V2Palette.CORAL_DK, true)
		draw_string(f, tr_pos, "!%d" % tray_n, HORIZONTAL_ALIGNMENT_CENTER, 36, fs, V2Palette.WHITE)
	var cart_n: int = V2State.get_empty_cartons().size()
	if cart_n > 0:
		var sh_pos := Vector2(rx + 344 * sx, ry + 196 * sy)
		draw_rect(Rect2(sh_pos - Vector2(4, 18), Vector2(44, 24)), V2Palette.PANEL_DK, true)
		draw_string(f, sh_pos, "×%d" % cart_n, HORIZONTAL_ALIGNMENT_CENTER, 36, fs, V2Palette.CYAN)

func _draw_carrier_L(ab: Dictionary) -> void:
	var is_tut: bool = String(ab.get("item_id", "")) == "005"
	if _sleeve_closed != null:
		draw_texture_rect(_sleeve_closed, _carrier_rect, false)
	if _grabbed:
		var dest: Vector2 = _drag_pos if _dragging else (_long_end_rect.get_center() if (_kb_zone == 2 and _long_end_rect.size.x > 0) else _short_end_rect.get_center())
		draw_line(_tab_rect.get_center(), dest, V2Palette.CYAN, 4.0)
	var pulse: bool = (not bool(V2State.settings.get("reduced_motion", false))) and (int(Time.get_ticks_msec() / 420) % 2 == 0)
	var tab_col: Color = V2Palette.AMBER if (_grabbed or pulse) else V2Palette.CYAN
	draw_rect(_tab_rect, tab_col, false, 3.0)
	if _grabbed or is_tut or V2State.has_gear("loupe"):
		var f: Font = V2Palette.get_font(true)
		var fs: int = V2Palette.size_for("small")
		var s_col: Color = V2Palette.AMBER if (_grabbed and _kb_zone == 1) else V2Palette.PAPER
		draw_rect(_short_end_rect, Color(V2Palette.NIGHT.r, V2Palette.NIGHT.g, V2Palette.NIGHT.b, 0.78), true)
		draw_rect(_short_end_rect, s_col, false, 3.0)
		draw_string(f, _short_end_rect.position + Vector2(4, _short_end_rect.size.y * 0.5 + fs * 0.32), ">>" if is_tut else "120", HORIZONTAL_ALIGNMENT_CENTER, _short_end_rect.size.x - 8, fs, s_col)
		if _long_end_rect.size.x > 0:
			var l_col: Color = V2Palette.PAPER if (_grabbed and _kb_zone == 2) else V2Palette.CYAN
			draw_rect(_long_end_rect, Color(V2Palette.CYAN_DK.r, V2Palette.CYAN_DK.g, V2Palette.CYAN_DK.b, 0.90), true)
			draw_rect(_long_end_rect, l_col, false, 3.0)
			draw_string(f, _long_end_rect.position + Vector2(2, _long_end_rect.size.y * 0.5 + fs * 0.32), "+%d" % int(ab.get("bonus_rub", 80)), HORIZONTAL_ALIGNMENT_CENTER, _long_end_rect.size.x - 4, fs, V2Palette.WHITE)

func _draw_carrier_F(ab: Dictionary) -> void:
	if _tag_f_tex != null:
		draw_texture_rect(_tag_f_tex, _carrier_rect, false)
	var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "006")))
	var target: String = String(it.get("target_field", "A"))
	var has_loupe: bool = V2State.has_gear("loupe")
	var f: Font = V2Palette.get_font(false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var specs := [
		["A", _f_win_a, bool(ab.get("f_peeled_a", false)), V2Loc.pick(String(it.get("field_a_ru", "")), String(it.get("field_a_en", "")))],
		["B", _f_win_b, bool(ab.get("f_peeled_b", false)), V2Loc.pick(String(it.get("field_b_ru", "")), String(it.get("field_b_en", "")))],
	]
	for idx in range(2):
		var sp: Array = specs[idx]
		var fid: String = String(sp[0])
		var r: Rect2 = sp[1]
		var peeled: bool = bool(sp[2])
		var txt: String = String(sp[3])
		var focused: bool = (_f_focus == idx)
		var glint: bool = (has_loupe and fid == target and not peeled)
		if peeled:
			draw_rect(r, V2Palette.PAPER, true)
			draw_rect(r, V2Palette.CORAL_DK if fid == target else V2Palette.EDGE, false, 3.0)
			draw_string(fb, Vector2(r.position.x + 6, r.position.y + r.size.y * 0.5 + fs * 0.3), txt, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 12, fs, V2Palette.INK)
		else:
			draw_rect(r, V2Palette.CYAN_DK if glint else Color("#6C7E88"), true)
			draw_rect(r, V2Palette.AMBER if focused else (V2Palette.CYAN if glint else V2Palette.INK), false, 3.0)
			draw_string(f, Vector2(r.position.x + 4, r.position.y + r.size.y * 0.5 + fs * 0.3), "[%s]" % fid, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 8, fs, V2Palette.WHITE)

func _draw_carrier_P(ab: Dictionary) -> void:
	if _crate_closed != null:
		draw_texture_rect(_crate_closed, _carrier_rect, false)
	var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "012")))
	var f: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var matched: bool = bool(ab.get("p_seal_matched", false))
	var photographed: bool = bool(ab.get("p_photographed", false))
	var recrimped: bool = bool(it.get("recrimped", false))
	var left_code: String = String(it.get("seal_left", "СК-07"))
	var opts: Array = it.get("seal_options", ["14", "07", "29"])
	var correct_idx: int = int(it.get("seal_correct_idx", 1))

	# Top seal code banner
	var hdr_r := Rect2(_carrier_rect.position.x + 24, _carrier_rect.position.y + 18, _carrier_rect.size.x - 48, 36)
	draw_rect(hdr_r, V2Palette.NIGHT_DEEP, true)
	draw_rect(hdr_r, V2Palette.CYAN if matched else V2Palette.AMBER, false, 2.0)
	var title_txt: String = "%s — %s ✓" % [left_code, String(opts[correct_idx])] if matched else V2Loc.tf("p_seal_title", [left_code])
	draw_string(f, Vector2(hdr_r.position.x + 8, hdr_r.position.y + 24), title_txt, HORIZONTAL_ALIGNMENT_CENTER, hdr_r.size.x - 16, fs, V2Palette.CYAN if matched else V2Palette.AMBER)

	# 3 seal half buttons
	for i in range(_p_seal_rects.size()):
		var sr: Rect2 = _p_seal_rects[i]
		var is_hint: bool = (not matched and i == correct_idx and (_p_show_guide or V2State.has_gear("loupe")))
		var bg: Color = V2Palette.CYAN_DK if (matched and i == correct_idx) else (V2Palette.PANEL if i != _p_focus_idx else Color(0.18, 0.30, 0.34))
		var brd: Color = V2Palette.CORAL if is_hint else (V2Palette.AMBER if i == _p_focus_idx else V2Palette.EDGE_LT)
		draw_rect(sr, bg, true)
		draw_rect(sr, brd, false, 3.0 if (i == _p_focus_idx or is_hint) else 2.0)
		draw_string(f, Vector2(sr.position.x + 4, sr.position.y + sr.size.y * 0.5 + fs * 0.32), String(opts[i]), HORIZONTAL_ALIGNMENT_CENTER, sr.size.x - 8, fs, V2Palette.WHITE)

	# Bottom left: Photo Seal button (highlighted if recrimped!)
	var pbg: Color = V2Palette.CYAN_DK if photographed else (V2Palette.CORAL_DK if recrimped else V2Palette.PANEL_DK)
	draw_rect(_p_photo_rect, pbg, true)
	draw_rect(_p_photo_rect, V2Palette.CYAN if photographed else V2Palette.AMBER, false, 2.0)
	draw_string(f, Vector2(_p_photo_rect.position.x + 4, _p_photo_rect.position.y + 27), V2Loc.t("p_photo_done" if photographed else "p_photo_btn"), HORIZONTAL_ALIGNMENT_CENTER, _p_photo_rect.size.x - 8, fs, V2Palette.WHITE)

	# Bottom right: Latches button (active once seal matched!)
	draw_rect(_p_latch_rect, V2Palette.AMBER if matched else V2Palette.NIGHT_DEEP, true)
	draw_rect(_p_latch_rect, V2Palette.PAPER if matched else V2Palette.EDGE, false, 2.0)
	draw_string(f, Vector2(_p_latch_rect.position.x + 4, _p_latch_rect.position.y + 27), V2Loc.t("p_open_btn"), HORIZONTAL_ALIGNMENT_CENTER, _p_latch_rect.size.x - 8, fs, V2Palette.INK if matched else V2Palette.EDGE)

func _draw_carrier_C(ab: Dictionary) -> void:
	var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "017")))
	var dup_idx: int = int(it.get("dup_idx", 2))
	var left_rows: Array = it.get("left_en" if V2Loc.lang == "en" else "left_ru", [])
	var right_rows: Array = it.get("right_en" if V2Loc.lang == "en" else "right_ru", [])
	draw_rect(_carrier_rect, V2Palette.NIGHT_DEEP, true)
	draw_rect(_carrier_rect, V2Palette.CYAN, false, 2.0)
	var f: Font = V2Palette.get_font(false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var mid_x: float = _carrier_rect.position.x + _carrier_rect.size.x * 0.5
	draw_string(fb, Vector2(_carrier_rect.position.x + 16, _carrier_rect.position.y + 32), V2Loc.pick(String(it.get("hdr_l_ru", "НСК")), String(it.get("hdr_l_en", "NSK"))), HORIZONTAL_ALIGNMENT_LEFT, _carrier_rect.size.x * 0.45, fs, V2Palette.AMBER)
	draw_string(fb, Vector2(mid_x + 10, _carrier_rect.position.y + 32), V2Loc.pick(String(it.get("hdr_r_ru", "Копия")), String(it.get("hdr_r_en", "Copy"))), HORIZONTAL_ALIGNMENT_LEFT, _carrier_rect.size.x * 0.45, fs, V2Palette.CORAL)
	draw_line(Vector2(mid_x, _carrier_rect.position.y + 44), Vector2(mid_x, _carrier_rect.end.y - 10), V2Palette.EDGE, 2.0)

	for i in range(_c_row_rects.size()):
		var rr: Rect2 = _c_row_rects[i]
		var is_dup: bool = (i == dup_idx)
		var is_sel: bool = (i == _c_selected_row)
		var is_hov: bool = (i == _c_hover_row)
		var bg: Color = V2Palette.PANEL
		var brd: Color = V2Palette.EDGE
		if (_c_show_diff or V2State.has_gear("loupe")) and is_dup:
			bg = Color(0.28, 0.14, 0.14, 0.96)
			brd = V2Palette.CORAL
		elif is_sel:
			bg = Color(0.14, 0.28, 0.30, 0.96)
			brd = V2Palette.AMBER
		elif is_hov:
			bg = Color(0.12, 0.22, 0.26, 0.96)
			brd = V2Palette.CYAN
		draw_rect(rr, bg, true)
		draw_rect(rr, brd, false, 2.0)
		var half_w: float = rr.size.x * 0.5 - 12.0
		var ty: float = rr.position.y + rr.size.y * 0.5 + fs * 0.32
		if i < left_rows.size():
			draw_string(f, Vector2(rr.position.x + 8, ty), String(left_rows[i]), HORIZONTAL_ALIGNMENT_LEFT, half_w, fs, V2Palette.PAPER)
		if i < right_rows.size():
			draw_string(f, Vector2(mid_x + 8, ty), String(right_rows[i]), HORIZONTAL_ALIGNMENT_LEFT, half_w, fs, V2Palette.CORAL if ((_c_show_diff or V2State.has_gear("loupe")) and is_dup) else V2Palette.PAPER)

func _draw_evaluating(ab: Dictionary) -> void:
	var item_id: String = String(ab.get("item_id", "005"))
	var carrier: String = String(ab.get("carrier", "L"))
	var cx: float = size.x * 0.5
	var mat_cy: float = _room_rect.position.y + _room_rect.size.y * 0.72
	var sw: float = minf(size.x * 0.52, 340.0)
	var sh: float = round(sw * (84.0 / 128.0))
	var base_r := Rect2(round(cx - sw * 0.5), round(mat_cy - sh * 0.48), round(sw), round(sh))
	if carrier == "P" and _crate_open != null:
		draw_texture_rect(_crate_open, base_r, false)
	elif carrier == "L" and _sleeve_open != null:
		draw_texture_rect(_sleeve_open, base_r, false)
	var item_tex: Texture2D = _get_item_tex(item_id)
	if item_tex != null:
		var isz: float = minf(size.x * 0.44, 210.0)
		var ir := Rect2(round(cx - isz * 0.5), round(base_r.position.y - isz * 0.24), round(isz), round(isz))
		draw_texture_rect(item_tex, ir, false)

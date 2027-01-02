class_name V2DeskCanvas
extends Control

signal request_hint(text: String)
signal carrier_completed(open_mode: String)
signal batch_selected(batch_id: String)

var _room_tex: Texture2D
var _sleeve_closed: Texture2D
var _sleeve_open: Texture2D
var _item_005: Texture2D
var _item_clean: Texture2D
var _receipt_bg: Texture2D
var _item_017: Texture2D
var _prop_clamp: Texture2D
var _prop_loupe: Texture2D
var _prop_feeder: Texture2D

# Dynamic room & carrier rects (single source of truth for drawing AND hitboxes!)
var _room_rect: Rect2 = Rect2(0, 0, 800, 450)
var _carrier_rect: Rect2 = Rect2()
var _tab_rect: Rect2 = Rect2()
var _short_end_rect: Rect2 = Rect2()
var _long_end_rect: Rect2 = Rect2()
var _c_row_rects: Array[Rect2] = []

# Interactive Carrier L state
var _grabbed: bool = false
var _dragging: bool = false
var _drag_pos: Vector2 = Vector2.ZERO
var _kb_zone: int = 0 # 0=tab, 1=short/end, 2=long
var _idle_t: float = 0.0
var _idle_hint_shown: bool = false
var _nudge_t: float = 0.0
var _nudge_text: String = ""
var _last_batch_id: String = ""

# Interactive Carrier C (Receipt 017) state
var _c_selected_row: int = 0
var _c_misses: int = 0
var _c_show_diff: bool = false
var _c_hover_row: int = -1

# Incoming Two-Batch cards (AVAILABLE state)
var _sel_panel: PanelContainer
var _batch_cards: Array[Control] = []
var _smoke_t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_load_tex()
	_build_batch_selector()
	resized.connect(_recompute_rects)
	V2State.state_changed.connect(_on_state_changed)
	V2State.settings_changed.connect(_on_state_changed)
	_on_state_changed()

func _load_tex() -> void:
	_room_tex = _lt("res://assets/v2/desk_room_v2.png")
	_sleeve_closed = _lt("res://assets/v2/carrier_sleeve_closed.png")
	_sleeve_open = _lt("res://assets/v2/carrier_sleeve_open.png")
	_item_005 = _lt("res://assets/v2/item_005_foil.png")
	_item_clean = _lt("res://assets/v2/item_clean_bundle.png")
	_receipt_bg = _lt("res://assets/v2/carrier_receipt_017.png")
	_item_017 = _lt("res://assets/v2/item_017_receipt_pair.png")
	_prop_clamp = _lt("res://assets/v2/prop_clamp.png")
	_prop_loupe = _lt("res://assets/v2/prop_loupe.png")
	_prop_feeder = _lt("res://assets/v2/prop_feeder.png")

func _lt(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

func _build_batch_selector() -> void:
	_sel_panel = PanelContainer.new()
	_sel_panel.visible = false
	_sel_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(Color(0.06, 0.09, 0.12, 0.94), V2Palette.EDGE, 16, 2))
	add_child(_sel_panel)

func _on_state_changed() -> void:
	var ab: Dictionary = V2State.get_active_batch()
	var bid: String = String(ab.get("batch_id", ""))
	if bid != _last_batch_id:
		_last_batch_id = bid
		_grabbed = false
		_dragging = false
		_kb_zone = 0
		_idle_t = 0.0
		_idle_hint_shown = false
		_nudge_t = 0.0
		_nudge_text = ""
		_c_selected_row = 0
		_c_misses = 0
		_c_show_diff = V2State.has_gear("loupe")
	_recompute_rects()
	_rebuild_batch_selector()
	queue_redraw()

func _rebuild_batch_selector() -> void:
	for ch in _sel_panel.get_children():
		_sel_panel.remove_child(ch)
		ch.queue_free()
	_batch_cards.clear()
	var ab: Dictionary = V2State.get_active_batch()
	var avail: Array = V2State.get_available_batches()
	var show_sel: bool = ab.is_empty() and not avail.is_empty()
	_sel_panel.visible = show_sel
	if not show_sel:
		return

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_sel_panel.add_child(v)

	var hdr := Label.new()
	hdr.text = V2Loc.t("pick_title")
	V2Palette.style_label(hdr, V2Palette.AMBER, "header", true)
	v.add_child(hdr)

	var sub := Label.new()
	sub.text = V2Loc.t("pick_sub")
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(sub, V2Palette.PAPER_MUTED, "small")
	v.add_child(sub)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)

	for b_var in avail:
		var b: Dictionary = b_var
		var is_c: bool = String(b.get("carrier", "L")) == "C"
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.CYAN if is_c else V2Palette.AMBER, 12, 2))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 8)
		card.add_child(cv)

		var t_lbl := Label.new()
		t_lbl.text = V2Loc.t("batch_b_title" if is_c else "batch_a_title")
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		V2Palette.style_label(t_lbl, V2Palette.CYAN if is_c else V2Palette.AMBER, "body", true)
		cv.add_child(t_lbl)

		var d_lbl := Label.new()
		d_lbl.text = V2Loc.tf("batch_b_desc" if is_c else "batch_a_desc", [
			V2Palette.fmt_rub(int(b.get("base_rub", 120))),
			V2Palette.fmt_rub(int(b.get("bonus_rub", 80))),
		])
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		V2Palette.style_label(d_lbl, V2Palette.PAPER, "small")
		cv.add_child(d_lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 48)
		btn.text = V2Loc.t("batch_take")
		btn.name = "Take_" + String(b.get("carrier", "L"))
		V2Palette.style_button(btn, "accent" if is_c else "primary", "small", true)
		var bid: String = String(b.get("batch_id", ""))
		btn.pressed.connect(func():
			if V2State.select_batch(bid):
				batch_selected.emit(bid)
		)
		cv.add_child(btn)
		row.add_child(card)
		_batch_cards.append(btn)

	var pw: float = maxf(300.0, minf(size.x - 24.0, 740.0))
	var ph: float = maxf(220.0, minf(size.y - 24.0, 340.0))
	_sel_panel.position = Vector2(maxf(8.0, round((size.x - pw) * 0.5)), maxf(8.0, round((size.y - ph) * 0.5)))
	_sel_panel.size = Vector2(pw, ph)

func get_first_batch_button() -> Button:
	return _batch_cards[0] as Button if not _batch_cards.is_empty() else null

func get_second_batch_button() -> Button:
	return _batch_cards[1] as Button if _batch_cards.size() > 1 else null

func get_sleeve_center_global() -> Vector2:
	return global_position + _carrier_rect.get_center()

func get_tab_center_global() -> Vector2:
	return global_position + _tab_rect.get_center()

func get_short_end_global() -> Vector2:
	return global_position + _short_end_rect.get_center()

func get_long_end_global() -> Vector2:
	return global_position + _long_end_rect.get_center()

func get_receipt_row_global(idx: int) -> Vector2:
	if idx >= 0 and idx < _c_row_rects.size():
		return global_position + _c_row_rects[idx].get_center()
	return global_position + _carrier_rect.get_center()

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
	# Crisp nearest integer scale if >= 2x fits cleanly, otherwise proportional nearest
	var k: float = minf(size.x / tsz.x, size.y / tsz.y)
	var ki: float = maxf(1.0, floor(k))
	var draw_sz := tsz * (ki if (tsz.x * ki >= size.x * 0.72 and tsz.y * ki >= size.y * 0.72) else maxf(1.0, k))
	_room_rect = Rect2(
		round((size.x - draw_sz.x) * 0.5),
		round((size.y - draw_sz.y) * 0.5),
		round(draw_sz.x),
		round(draw_sz.y)
	)
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var rw := _room_rect.size.x
	var rh := _room_rect.size.y

	var ab: Dictionary = V2State.get_active_batch()
	var is_c: bool = String(ab.get("carrier", "L")) == "C"
	if is_c:
		var cw: float = minf(rw * 0.78, 620.0)
		var ch: float = minf(rh * 0.72, 340.0)
		_carrier_rect = Rect2(round(rx + (rw - cw) * 0.5), round(ry + rh * 0.22), round(cw), round(ch))
		_c_row_rects.clear()
		var rtop: float = _carrier_rect.position.y + 62.0
		var rh_row: float = maxf(48.0, (_carrier_rect.size.y - 80.0) / 4.0)
		for i in range(4):
			_c_row_rects.append(Rect2(_carrier_rect.position.x + 16.0, rtop + i * rh_row, _carrier_rect.size.x - 32.0, rh_row - 6.0))
	else:
		# Carrier L sleeve sits squarely inside the dark-teal PVC cutting mat
		var sw: float = minf(rw * 0.38, 340.0)
		var sh: float = round(sw * (84.0 / 128.0))
		_carrier_rect = Rect2(round(rx + (rw - sw) * 0.5), round(ry + rh * 0.72 - sh * 0.5), round(sw), round(sh))
		var strip_y: float = _carrier_rect.position.y + sh * (35.0 / 84.0)
		var hit_s: float = maxf(54.0, sh * 0.30)
		_tab_rect = Rect2(round(_carrier_rect.position.x - hit_s * 0.12), round(strip_y - hit_s * 0.5), round(hit_s), round(hit_s))
		var is_tut: bool = String(ab.get("kind", "")) == "item_005"
		if is_tut:
			_short_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.88), round(strip_y - hit_s * 0.5), round(hit_s), round(hit_s))
			_long_end_rect = Rect2()
		else:
			_short_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.88), round(strip_y + hit_s * 0.18), round(hit_s), round(hit_s))
			_long_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.88), round(strip_y - hit_s * 1.18), round(hit_s), round(hit_s))

	if _sel_panel != null and _sel_panel.visible:
		var pw: float = minf(size.x - 32.0, 740.0)
		var ph: float = minf(size.y - 32.0, 320.0)
		_sel_panel.position = Vector2(round((size.x - pw) * 0.5), round((size.y - ph) * 0.5))
		_sel_panel.size = Vector2(pw, ph)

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
	if not V2State.is_paused() and String(ab.get("kind", "")) == "item_005" and String(ab.get("state", "")) == "OPENING":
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
	var carrier: String = String(ab.get("carrier", "L"))
	if carrier == "L":
		_handle_mouse_L(event, ab)
	elif carrier == "C":
		_handle_mouse_C(event)

func _handle_mouse_L(event: InputEvent, ab: Dictionary) -> void:
	var is_tut: bool = String(ab.get("kind", "")) == "item_005"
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
				# Clicking center NEVER opens or awards anything!
				_nudge(V2Loc.t("l_hint_center"))
				accept_event()
		else:
			if _dragging:
				_dragging = false
				if _short_end_rect.has_point(p):
					_grabbed = false
					carrier_completed.emit("tutorial" if is_tut else "short")
				elif _long_end_rect.size.x > 0 and _long_end_rect.has_point(p):
					_grabbed = false
					carrier_completed.emit("long")
				# Otherwise keep _grabbed=true so click-tab -> click-end also works smoothly!
				accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_drag_pos = (event as InputEventMouseMotion).position
		accept_event()

func _handle_mouse_C(event: InputEvent) -> void:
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
				_try_submit_receipt_row(i)
				accept_event()
				return

func _try_submit_receipt_row(row_idx: int) -> void:
	# Row index 2 is 03:17 · №017 · 33 087 ₽ (the duplicate on both strips!)
	if row_idx == 2:
		carrier_completed.emit("match")
	else:
		_c_misses += 1
		if _c_misses >= 2:
			_c_show_diff = true
			_nudge(V2Loc.t("c_hint_guide"))
		else:
			_nudge(V2Loc.t("c_hint_wrong"))

func handle_key(event: InputEventKey) -> bool:
	# Strictly ignore echo/hold & NEVER use E/R to open or claim!
	if not event.pressed or event.echo or V2State.is_paused():
		return false
	var ab: Dictionary = V2State.get_active_batch()
	if String(ab.get("state", "")) != "OPENING":
		return false
	var k: int = event.keycode
	if k == KEY_E or k == KEY_R:
		return false
	var carrier: String = String(ab.get("carrier", "L"))
	if carrier == "L":
		var is_tut: bool = String(ab.get("kind", "")) == "item_005"
		if k == KEY_ESCAPE and _grabbed:
			trigger_step_release()
			return true
		if k == KEY_LEFT or k == KEY_RIGHT or k == KEY_UP or k == KEY_DOWN:
			if not _grabbed:
				_kb_zone = 0
			elif is_tut:
				_kb_zone = 1
			else:
				_kb_zone = 2 if _kb_zone == 1 else 1
			queue_redraw()
			return true
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			if not _grabbed:
				trigger_step_grab_tab()
			elif _kb_zone == 2 and not is_tut:
				trigger_step_end("long")
			else:
				trigger_step_end("tutorial" if is_tut else "short")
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
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			_try_submit_receipt_row(_c_selected_row)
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
	var carrier: String = String(ab.get("carrier", "L"))
	if st == "OPENING":
		if carrier == "L":
			_draw_carrier_L(ab)
		elif carrier == "C":
			_draw_carrier_C()
	elif st == "EVALUATING":
		_draw_evaluating(ab)

func _draw_exterior_smoke() -> void:
	# §10: Distant smoke wisps strictly OUTSIDE window & upper-right vent — NEVER over mat or UI!
	if bool(V2State.settings.get("reduced_motion", false)):
		return
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var sx := _room_rect.size.x / 400.0
	var sy := _room_rect.size.y / 225.0
	for i in range(3):
		var cy: float = fmod(_smoke_t * 10.0 + float(i) * 14.0, 42.0)
		var px: float = rx + (108.0 + float(i) * 44.0 + sin(_smoke_t * 1.1 + i) * 6.0) * sx
		var py: float = ry + (56.0 - cy * 0.65) * sy
		if py > ry + 16.0 * sy and py < ry + 72.0 * sy:
			draw_rect(Rect2(px, py, 16.0 * sx, 4.0 * sy), Color(V2Palette.SMOKE.r, V2Palette.SMOKE.g, V2Palette.SMOKE.b, 0.30))
	# Upper-right vent puff (strictly y < 44 in room space)
	var vx: float = rx + (312.0 + fmod(_smoke_t * 8.0, 18.0)) * sx
	var vy: float = ry + (22.0 - fmod(_smoke_t * 6.0, 10.0)) * sy
	draw_rect(Rect2(vx, vy, 12.0 * sx, 3.0 * sy), Color(V2Palette.SMOKE.r, V2Palette.SMOKE.g, V2Palette.SMOKE.b, 0.28))

func _draw_desk_props() -> void:
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var sx := _room_rect.size.x / 400.0
	var sy := _room_rect.size.y / 225.0
	if V2State.has_gear("clamp") and _prop_clamp != null:
		draw_texture_rect(_prop_clamp, Rect2(rx + 68.0 * sx, ry + 150.0 * sy, 36.0 * sx, 36.0 * sy), false)
	if V2State.has_gear("loupe") and _prop_loupe != null:
		draw_texture_rect(_prop_loupe, Rect2(rx + 292.0 * sx, ry + 128.0 * sy, 36.0 * sx, 36.0 * sy), false)
	if V2State.has_gear("feeder") and _prop_feeder != null:
		draw_texture_rect(_prop_feeder, Rect2(rx + 324.0 * sx, ry + 168.0 * sy, 52.0 * sx, 38.0 * sy), false)

func _draw_carrier_L(ab: Dictionary) -> void:
	var is_tut: bool = String(ab.get("kind", "")) == "item_005"
	if _sleeve_closed != null:
		draw_texture_rect(_sleeve_closed, _carrier_rect, false)
	# Subtle tension rip line while dragging / grabbed
	if _grabbed:
		var dest: Vector2 = _drag_pos if _dragging else (_long_end_rect.get_center() if (_kb_zone == 2 and _long_end_rect.size.x > 0) else _short_end_rect.get_center())
		draw_line(_tab_rect.get_center(), dest, V2Palette.CYAN, 4.0)
	# Pull-tab highlight (clear interactive cue, min 48x48)
	var pulse: bool = (not bool(V2State.settings.get("reduced_motion", false))) and (int(Time.get_ticks_msec() / 420) % 2 == 0)
	var tab_col: Color = V2Palette.AMBER if (_grabbed or (not _grabbed and pulse)) else V2Palette.CYAN
	draw_rect(_tab_rect, tab_col, false, 3.0)
	# Seam end targets (shown clearly when grabbed or in tutorial/loupe preview!)
	var show_ends: bool = _grabbed or is_tut or V2State.has_gear("loupe")
	if show_ends:
		var s_col: Color = V2Palette.AMBER if (_grabbed and _kb_zone == 1) else V2Palette.PAPER
		draw_rect(_short_end_rect, Color(V2Palette.NIGHT.r, V2Palette.NIGHT.g, V2Palette.NIGHT.b, 0.72), true)
		draw_rect(_short_end_rect, s_col, false, 3.0)
		var f: Font = V2Palette.get_font(true)
		var fs: int = V2Palette.size_for("small")
		draw_string(f, _short_end_rect.position + Vector2(6, _short_end_rect.size.y * 0.5 + fs * 0.32), "120" if not is_tut else ">>", HORIZONTAL_ALIGNMENT_CENTER, _short_end_rect.size.x - 12, fs, s_col)
		if _long_end_rect.size.x > 0:
			var l_col: Color = V2Palette.CYAN if (_grabbed and _kb_zone == 2) else V2Palette.CYAN
			draw_rect(_long_end_rect, Color(V2Palette.CYAN_DK.r, V2Palette.CYAN_DK.g, V2Palette.CYAN_DK.b, 0.85), true)
			draw_rect(_long_end_rect, V2Palette.PAPER if (_grabbed and _kb_zone == 2) else l_col, false, 3.0)
			draw_string(f, _long_end_rect.position + Vector2(4, _long_end_rect.size.y * 0.5 + fs * 0.32), "+80" if not V2State.has_gear("loupe") else "+120", HORIZONTAL_ALIGNMENT_CENTER, _long_end_rect.size.x - 8, fs, V2Palette.WHITE)

func _draw_carrier_C() -> void:
	# Clean dark backing card with dual receipt columns drawn in selected UI font (100% crisp!)
	draw_rect(_carrier_rect, V2Palette.NIGHT_DEEP, true)
	draw_rect(_carrier_rect, V2Palette.CYAN, false, 2.0)
	var f: Font = V2Palette.get_font(false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var mid_x: float = _carrier_rect.position.x + _carrier_rect.size.x * 0.5
	draw_string(fb, Vector2(_carrier_rect.position.x + 18, _carrier_rect.position.y + 34), V2Loc.t("c_hdr_left"), HORIZONTAL_ALIGNMENT_LEFT, _carrier_rect.size.x * 0.45, fs, V2Palette.AMBER)
	draw_string(fb, Vector2(mid_x + 10, _carrier_rect.position.y + 34), V2Loc.t("c_hdr_right"), HORIZONTAL_ALIGNMENT_LEFT, _carrier_rect.size.x * 0.45, fs, V2Palette.CORAL)
	draw_line(Vector2(mid_x, _carrier_rect.position.y + 48), Vector2(mid_x, _carrier_rect.end.y - 12), V2Palette.EDGE, 2.0)

	var left_rows := [V2Loc.t("c_row_1"), V2Loc.t("c_row_2"), V2Loc.t("c_row_3"), V2Loc.t("c_row_4")]
	var right_rows := [V2Loc.t("c_row_r1"), V2Loc.t("c_row_r2"), V2Loc.t("c_row_3"), V2Loc.t("c_row_r4")]
	for i in range(_c_row_rects.size()):
		var rr: Rect2 = _c_row_rects[i]
		var is_dup: bool = (i == 2)
		var is_sel: bool = (i == _c_selected_row)
		var is_hov: bool = (i == _c_hover_row)
		var bg: Color = V2Palette.PANEL
		var brd: Color = V2Palette.EDGE
		if _c_show_diff and is_dup:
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
		draw_string(f, Vector2(rr.position.x + 8, ty), left_rows[i], HORIZONTAL_ALIGNMENT_LEFT, half_w, fs, V2Palette.PAPER)
		draw_string(f, Vector2(mid_x + 8, ty), right_rows[i], HORIZONTAL_ALIGNMENT_LEFT, half_w, fs, V2Palette.CORAL if (_c_show_diff and is_dup) else V2Palette.PAPER)

func _draw_evaluating(ab: Dictionary) -> void:
	var kind: String = String(ab.get("kind", "item_005"))
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var rw := _room_rect.size.x
	var rh := _room_rect.size.y
	var sw: float = minf(rw * 0.38, 340.0)
	var sh: float = round(sw * (84.0 / 128.0))
	var base_r := Rect2(round(rx + (rw - sw) * 0.5), round(ry + rh * 0.72 - sh * 0.5), round(sw), round(sh))
	if kind != "receipt_017" and _sleeve_open != null:
		draw_texture_rect(_sleeve_open, base_r, false)
	var item_tex: Texture2D = _item_005 if kind == "item_005" else (_item_017 if kind == "receipt_017" else _item_clean)
	if item_tex != null:
		var isz: float = minf(rw * 0.30, 224.0)
		var ir := Rect2(round(rx + (rw - isz) * 0.5), round(base_r.position.y - isz * 0.30), round(isz), round(isz))
		draw_texture_rect(item_tex, ir, false)

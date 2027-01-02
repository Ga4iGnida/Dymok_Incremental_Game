class_name V2DeskCanvas
extends Control

signal request_hint(text: String)

var _room_tex: Texture2D
var _sleeve_closed: Texture2D
var _sleeve_open: Texture2D
var _tag_f_tex: Texture2D
var _crate_closed: Texture2D
var _crate_open: Texture2D
var _case_k_closed: Texture2D
var _case_k_open: Texture2D
var _link_s_closed: Texture2D
var _link_s_open: Texture2D
var _auto_tex: Texture2D
var _stack_cache: Dictionary = {}
var _item_cache: Dictionary = {}
var _prop_cache: Dictionary = {}

# Single source of truth rects (drawing + hitboxes!)
var _room_rect := Rect2()
var _stack_rects: Dictionary = {} # cat -> Rect2
var _auto_rect := Rect2()
var _carrier_rect := Rect2()
var _tab_rect := Rect2()
var _short_end_rect := Rect2()
var _long_end_rect := Rect2()
var _f_zone_rects: Array[Rect2] = []
var _p_seal_rects: Array[Rect2] = []
var _p_photo_rect := Rect2()
var _c_row_rects: Array[Rect2] = []
var _k_latch_rects: Array[Rect2] = []
var _k_rot_rect := Rect2()
var _k_mark_rects: Array[Rect2] = []
var _s_beat_rects: Array[Rect2] = []
var _s_reset_rect := Rect2()
var _s_owner_rects: Array[Rect2] = []

# Carrier L input
var _grabbed: bool = false
var _dragging: bool = false
var _drag_pos := Vector2.ZERO
var _kb_zone: int = 0 # 0=tab, 1=lower(rough), 2=upper(precise)

# Carrier F / P / C focus
var _f_focus: int = 0
var _p_focus_idx: int = 0
var _c_selected_row: int = 0
var _c_hover_row: int = -1

# Floating feedback & exterior smoke
var _smoke_t: float = 0.0
var _pop_text: String = ""
var _pop_col: Color = V2Palette.CYAN
var _pop_t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_load_assets()
	resized.connect(_recompute_rects)
	V2State.state_changed.connect(_on_state_changed)
	V2State.settings_changed.connect(_on_settings_changed)
	V2State.result_pop.connect(_on_result_pop)
	_on_state_changed()

func _on_settings_changed() -> void:
	_pop_text = ""
	_pop_t = 0.0
	_on_state_changed()

func _exit_tree() -> void:
	if V2State.state_changed.is_connected(_on_state_changed):
		V2State.state_changed.disconnect(_on_state_changed)
	if V2State.settings_changed.is_connected(_on_settings_changed):
		V2State.settings_changed.disconnect(_on_settings_changed)
	if V2State.result_pop.is_connected(_on_result_pop):
		V2State.result_pop.disconnect(_on_result_pop)
	_room_tex = null
	_sleeve_closed = null
	_sleeve_open = null
	_tag_f_tex = null
	_crate_closed = null
	_crate_open = null
	_case_k_closed = null
	_case_k_open = null
	_link_s_closed = null
	_link_s_open = null
	_auto_tex = null
	_stack_cache.clear()
	_item_cache.clear()
	_prop_cache.clear()

func _load_assets() -> void:
	_room_tex = _tex("res://assets/v2/desk_room_v2.png")
	_sleeve_closed = _tex("res://assets/v2/carrier_sleeve_closed.png")
	_sleeve_open = _tex("res://assets/v2/carrier_sleeve_open.png")
	_tag_f_tex = _tex("res://assets/v2/carrier_tag_F.png")
	_crate_closed = _tex("res://assets/v2/carrier_crate_P.png")
	_crate_open = _tex("res://assets/v2/carrier_crate_P_open.png")
	_case_k_closed = _tex("res://assets/v2/carrier_case_K.png")
	_case_k_open = _tex("res://assets/v2/carrier_case_K_open.png")
	_link_s_closed = _tex("res://assets/v2/carrier_link_S.png")
	_link_s_open = _tex("res://assets/v2/carrier_link_S_open.png")
	_auto_tex = _tex("res://assets/v2/prop_auto_opener.png")
	for cat in V2Catalog.PACK_ORDER:
		_stack_cache[cat] = _tex(String(V2Catalog.PACK_DEFS[cat]["stack_sprite"]))
	for gid in V2Catalog.GEAR_ORDER:
		_prop_cache[gid] = _tex(String(V2Catalog.GEAR_DEFS[gid]["prop"]))

func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

func _get_item_tex(item_id: String) -> Texture2D:
	if not _item_cache.has(item_id):
		_item_cache[item_id] = _tex(V2Catalog.get_item_sprite(item_id))
	return _item_cache[item_id]

func _on_result_pop(payout: int, net: int, is_loss: bool) -> void:
	var ps: String = V2Palette.fmt_rub(payout)
	var ns: String = V2Palette.fmt_rub(net)
	_pop_text = V2Loc.tf("pop_loss" if is_loss else "pop_profit", [ps, ns])
	_pop_col = V2Palette.CORAL if is_loss else V2Palette.CYAN
	_pop_t = 2.4
	queue_redraw()

func _on_state_changed() -> void:
	if V2State.get_active_pack().is_empty():
		_grabbed = false
		_dragging = false
		_kb_zone = 0
	_recompute_rects()
	queue_redraw()

func get_stack_global(cat: String) -> Vector2:
	if _stack_rects.has(cat):
		return global_position + (_stack_rects[cat] as Rect2).get_center()
	return global_position + size * 0.25

func get_sleeve_center_global() -> Vector2:
	return global_position + _carrier_rect.get_center()

func get_tab_center_global() -> Vector2:
	return global_position + _tab_rect.get_center()

func get_upper_seam_global() -> Vector2:
	return global_position + (_long_end_rect.get_center() if _long_end_rect.size.x > 0 else _short_end_rect.get_center())

func get_lower_seam_global() -> Vector2:
	return global_position + _short_end_rect.get_center()

func is_grabbed() -> bool:
	return _grabbed

func _recompute_rects() -> void:
	# Aligned directly to P2B-desk-art-original.png (768x512 nearest downsample)
	var tsz := Vector2(768.0, 512.0)
	var k: float = maxf(size.x / tsz.x, size.y / tsz.y)
	var draw_sz := tsz * k
	_room_rect = Rect2(round((size.x - draw_sz.x) * 0.5), round((size.y - draw_sz.y) * 0.5), round(draw_sz.x), round(draw_sz.y))
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var rw := _room_rect.size.x
	var rh := _room_rect.size.y

	# Left 2x2 wooden tray compartments (normalized coords from original art)
	_stack_rects.clear()
	_stack_rects["L"] = Rect2(rx + rw * 0.025, ry + rh * 0.605, rw * 0.093, rh * 0.100)
	_stack_rects["F"] = Rect2(rx + rw * 0.124, ry + rh * 0.605, rw * 0.090, rh * 0.100)
	_stack_rects["P"] = Rect2(rx + rw * 0.008, ry + rh * 0.715, rw * 0.096, rh * 0.110)
	_stack_rects["C"] = Rect2(rx + rw * 0.112, ry + rh * 0.715, rw * 0.092, rh * 0.110)
	# Lower overflow shelf for P3 tiers (K & S) without crowding the 2x2 tray
	_stack_rects["K"] = Rect2(rx + rw * 0.008, ry + rh * 0.835, rw * 0.096, rh * 0.105)
	_stack_rects["S"] = Rect2(rx + rw * 0.112, ry + rh * 0.835, rw * 0.092, rh * 0.105)

	# Right oak workspace bay -> Auto-Opener machine (shredder_mk2 harmonized)
	var aw: float = clampf(rw * 0.145, 96.0, 172.0)
	var ah: float = round(aw * (136.0 / 112.0))
	_auto_rect = Rect2(minf(size.x - aw - 8.0, rx + rw * 0.822), clampf(ry + rh * 0.575, 24.0, maxf(24.0, size.y - ah - 28.0)), aw, ah)

	# Center dark-teal cutting mat (clear of HUD & labels)
	var cx: float = clampf(rx + rw * 0.510, size.x * 0.36, size.x * 0.64)
	var mat_cy: float = clampf(ry + rh * 0.728, size.y * 0.44, size.y * 0.72)
	var ap: Dictionary = V2State.get_active_pack()
	var cat: String = String(ap.get("cat", "L"))

	if cat == "C":
		var cw: float = minf(size.x * 0.68, 560.0)
		var ch: float = minf(size.y * 0.64, 310.0)
		_carrier_rect = Rect2(round(cx - cw * 0.5), round(clampf(mat_cy - ch * 0.54, 24.0, maxf(24.0, size.y - ch - 12.0))), round(cw), round(ch))
		_c_row_rects.clear()
		var rtop: float = _carrier_rect.position.y + 52.0
		var rh_row: float = maxf(44.0, (_carrier_rect.size.y - 66.0) / 4.0)
		for i in range(4):
			_c_row_rects.append(Rect2(_carrier_rect.position.x + 12.0, rtop + i * rh_row, _carrier_rect.size.x - 24.0, rh_row - 6.0))
	elif cat == "F":
		var fw: float = minf(size.x * 0.54, 420.0)
		var fh: float = round(fw * (104.0 / 168.0))
		_carrier_rect = Rect2(round(cx - fw * 0.5), round(clampf(mat_cy - fh * 0.50, 24.0, maxf(24.0, size.y - fh - 16.0))), round(fw), round(fh))
		_f_zone_rects.clear()
		var fsx: float = fw / 168.0
		var fsy: float = fh / 104.0
		for zx in [22.0, 66.0, 110.0]:
			_f_zone_rects.append(Rect2(_carrier_rect.position.x + zx * fsx, _carrier_rect.position.y + 36.0 * fsy, 36.0 * fsx, 34.0 * fsy))
	elif cat == "P":
		var pw: float = minf(size.x * 0.54, 390.0)
		var ph: float = round(pw * (112.0 / 160.0))
		_carrier_rect = Rect2(round(cx - pw * 0.5), round(clampf(mat_cy - ph * 0.52, 20.0, maxf(20.0, size.y - ph - 18.0))), round(pw), round(ph))
		_p_seal_rects.clear()
		var opt_w: float = maxf(64.0, (_carrier_rect.size.x - 48.0) / 3.0)
		for i in range(3):
			_p_seal_rects.append(Rect2(_carrier_rect.position.x + 12.0 + i * (opt_w + 12.0), _carrier_rect.position.y + 88.0, opt_w, 48.0))
		_p_photo_rect = Rect2(_carrier_rect.position.x + 28.0, _carrier_rect.position.y + 150.0, _carrier_rect.size.x - 56.0, 42.0)
	elif cat == "K":
		var kw: float = minf(size.x * 0.56, 400.0)
		var kh: float = round(kw * (112.0 / 160.0))
		_carrier_rect = Rect2(round(cx - kw * 0.5), round(clampf(mat_cy - kh * 0.54, 20.0, maxf(20.0, size.y - kh - 24.0))), round(kw), round(kh))
		_k_latch_rects.clear()
		_k_latch_rects.append(Rect2(_carrier_rect.position.x + kw * 0.12, _carrier_rect.position.y + kh * 0.60, kw * 0.24, 42.0))
		_k_latch_rects.append(Rect2(_carrier_rect.position.x + kw * 0.64, _carrier_rect.position.y + kh * 0.60, kw * 0.24, 42.0))
		_k_rot_rect = Rect2(_carrier_rect.position.x + kw * 0.26, _carrier_rect.position.y + kh * 0.18, kw * 0.48, 46.0)
		_k_mark_rects.clear()
		var mk_w: float = (kw - 44.0) * 0.5
		_k_mark_rects.append(Rect2(_carrier_rect.position.x + 14.0, _carrier_rect.position.y + kh * 0.56, mk_w, 48.0))
		_k_mark_rects.append(Rect2(_carrier_rect.position.x + 30.0 + mk_w, _carrier_rect.position.y + kh * 0.56, mk_w, 48.0))
	elif cat == "S":
		var sw_s: float = minf(size.x * 0.62, 460.0)
		var sh_s: float = minf(size.y * 0.56, 268.0)
		_carrier_rect = Rect2(round(cx - sw_s * 0.5), round(clampf(mat_cy - sh_s * 0.54, 20.0, maxf(20.0, size.y - sh_s - 18.0))), round(sw_s), round(sh_s))
		_s_beat_rects.clear()
		var bw_s: float = (sw_s - 52.0) / 3.0
		_s_beat_rects.append(Rect2(_carrier_rect.position.x + 16.0, _carrier_rect.position.y + 114.0, bw_s, 46.0))
		_s_beat_rects.append(Rect2(_carrier_rect.position.x + 26.0 + bw_s, _carrier_rect.position.y + 114.0, bw_s, 46.0))
		_s_reset_rect = Rect2(_carrier_rect.position.x + 36.0 + bw_s * 2.0, _carrier_rect.position.y + 114.0, bw_s, 46.0)
		_s_owner_rects.clear()
		var ow_s: float = (sw_s - 44.0) * 0.5
		_s_owner_rects.append(Rect2(_carrier_rect.position.x + 14.0, _carrier_rect.position.y + 186.0, ow_s, 50.0))
		_s_owner_rects.append(Rect2(_carrier_rect.position.x + 30.0 + ow_s, _carrier_rect.position.y + 186.0, ow_s, 50.0))
	else:
		var sw: float = minf(size.x * 0.48, 360.0)
		var sh: float = round(sw * (104.0 / 160.0))
		_carrier_rect = Rect2(round(cx - sw * 0.5), round(clampf(mat_cy - sh * 0.50, 24.0, maxf(24.0, size.y - sh - 16.0))), round(sw), round(sh))
		var strip_y: float = _carrier_rect.position.y + sh * (41.0 / 104.0)
		var hit_s: float = maxf(52.0, sh * 0.28)
		_tab_rect = Rect2(round(_carrier_rect.position.x - hit_s * 0.08), round(strip_y - hit_s * 0.5), round(hit_s), round(hit_s))
		var is_tut: bool = bool(ap.get("is_tutorial", false)) or bool(ap.get("is_rescue", false))
		if is_tut:
			_short_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.92), round(strip_y - hit_s * 0.5), round(hit_s), round(hit_s))
			_long_end_rect = Rect2()
		else:
			_short_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.92), round(strip_y + hit_s * 0.16), round(hit_s), round(hit_s))
			_long_end_rect = Rect2(round(_carrier_rect.end.x - hit_s * 0.92), round(strip_y - hit_s * 1.16), round(hit_s), round(hit_s))

func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	if not bool(V2State.settings.get("reduced_motion", false)):
		_smoke_t += dt
	if _pop_t > 0.0:
		_pop_t = maxf(0.0, _pop_t - dt)
		if _pop_t == 0.0:
			_pop_text = ""
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if handle_key(event as InputEventKey):
			accept_event()
		return
	if V2State.is_paused():
		return
	var ap: Dictionary = V2State.get_active_pack()
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
		var p: Vector2 = (event as InputEventMouseButton).position
		# Click physical Auto-Opener on desk to toggle
		if V2State.has_gear("auto_opener") and _auto_rect.has_point(p):
			V2State.toggle_auto()
			accept_event()
			return
		# Click physical Stack on left wooden tray to pull top pack onto mat
		if ap.is_empty():
			for cat in V2Catalog.PACK_ORDER:
				if V2State.get_stack_count(cat) > 0 and (_stack_rects[cat] as Rect2).has_point(p):
					V2State.pull_pack_from_stack(cat)
					accept_event()
					return
			return

	if ap.is_empty() or String(ap.get("state", "")) != "OPENING":
		return
	match String(ap.get("cat", "L")):
		"L": _handle_mouse_L(event, ap)
		"F": _handle_mouse_F(event, ap)
		"P": _handle_mouse_P(event, ap)
		"C": _handle_mouse_C(event, ap)
		"K": _handle_mouse_K(event, ap)
		"S": _handle_mouse_S(event, ap)

func _handle_mouse_L(event: InputEvent, ap: Dictionary) -> void:
	var pid: String = String(ap.get("pack_id", ""))
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		var p: Vector2 = mb.position
		if mb.pressed:
			if _tab_rect.has_point(p):
				_grabbed = true; _dragging = true; _drag_pos = p; _kb_zone = 2
				V2Audio.play("tape_grab")
				request_hint.emit(V2Loc.t("hint_L_grab"))
				accept_event()
			elif _grabbed and _long_end_rect.size.x > 0 and _long_end_rect.has_point(p):
				_grabbed = false; _dragging = false
				V2State.open_L_pack(pid, "precise")
				accept_event()
			elif _grabbed and _short_end_rect.has_point(p):
				_grabbed = false; _dragging = false
				V2State.open_L_pack(pid, "rough" if _long_end_rect.size.x > 0 else "precise")
				accept_event()
			elif _carrier_rect.has_point(p):
				V2Audio.play("soft_nudge")
				request_hint.emit(V2Loc.t("hint_L_center"))
				accept_event()
		elif _dragging:
			_dragging = false
			if _long_end_rect.size.x > 0 and _long_end_rect.has_point(p):
				_grabbed = false
				V2State.open_L_pack(pid, "precise")
			elif _short_end_rect.has_point(p):
				_grabbed = false
				V2State.open_L_pack(pid, "rough" if _long_end_rect.size.x > 0 else "precise")
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_drag_pos = (event as InputEventMouseMotion).position
		accept_event()

func _handle_mouse_F(event: InputEvent, ap: Dictionary) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
		var p: Vector2 = (event as InputEventMouseButton).position
		var pid: String = String(ap.get("pack_id", ""))
		for i in range(_f_zone_rects.size()):
			if _f_zone_rects[i].has_point(p):
				_f_focus = i
				_scratch_zone_feedback(pid, i)
				accept_event()
				return

func _scratch_zone_feedback(pid: String, idx: int) -> void:
	if V2State.scratch_F_zone(pid, idx):
		var ap: Dictionary = V2State.get_active_pack()
		var zt: String = String((ap.get("f_zones", ["target", "neutral", "trap"]) as Array)[idx])
		if zt == "trap":
			request_hint.emit(V2Loc.t("hint_F_trap"))
		elif zt == "target":
			request_hint.emit(V2Loc.t("hint_F_target"))
		else:
			request_hint.emit(V2Loc.t("hint_F_neutral"))

func _handle_mouse_P(event: InputEvent, ap: Dictionary) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
		var p: Vector2 = (event as InputEventMouseButton).position
		var pid: String = String(ap.get("pack_id", ""))
		if _p_photo_rect.has_point(p):
			V2State.photograph_P_seal(pid)
			accept_event()
			return
		for i in range(_p_seal_rects.size()):
			if _p_seal_rects[i].has_point(p):
				_p_focus_idx = i
				V2State.resolve_P_seal(pid, i) # 1-shot final action!
				accept_event()
				return

func _handle_mouse_C(event: InputEvent, ap: Dictionary) -> void:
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
				V2State.resolve_C_row(String(ap.get("pack_id", "")), i) # 1-shot final action!
				accept_event()
				return

func _handle_mouse_K(event: InputEvent, ap: Dictionary) -> void:
	if not (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed):
		return
	var p: Vector2 = (event as InputEventMouseButton).position
	var pid: String = String(ap.get("pack_id", ""))
	var latches: Array = ap.get("k_latches", [false, false])
	if not (bool(latches[0]) and bool(latches[1])):
		for i in range(2):
			if i < _k_latch_rects.size() and _k_latch_rects[i].has_point(p):
				V2State.toggle_K_latch(pid, i)
				accept_event()
				return
		return
	if int(ap.get("k_rot", 1)) != int(ap.get("k_target_rot", 0)):
		if _k_rot_rect.has_point(p):
			V2State.rotate_K_insert(pid)
			accept_event()
			return
		return
	for i in range(2):
		if i < _k_mark_rects.size() and _k_mark_rects[i].has_point(p):
			V2State.resolve_K_mark(pid, i)
			accept_event()
			return

func _handle_mouse_S(event: InputEvent, ap: Dictionary) -> void:
	if not (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed):
		return
	var p: Vector2 = (event as InputEventMouseButton).position
	var pid: String = String(ap.get("pack_id", ""))
	for i in range(2):
		if i < _s_beat_rects.size() and _s_beat_rects[i].has_point(p):
			V2State.tap_S_knock(pid, i)
			accept_event()
			return
	if _s_reset_rect.has_point(p):
		V2State.reset_S_knock(pid)
		accept_event()
		return
	var entered: Array = ap.get("s_entered", [])
	if entered.size() == 2:
		for i in range(2):
			if i < _s_owner_rects.size() and _s_owner_rects[i].has_point(p):
				V2State.resolve_S_link(pid, i)
				accept_event()
				return

func handle_key(event: InputEventKey) -> bool:
	if not event.pressed or event.echo or V2State.is_paused():
		return false
	var k: int = event.keycode
	if k == KEY_E or k == KEY_R:
		return false
	var ap: Dictionary = V2State.get_active_pack()
	if ap.is_empty():
		return false
	if String(ap.get("state", "")) != "OPENING":
		return false
	var pid: String = String(ap.get("pack_id", ""))
	match String(ap.get("cat", "L")):
		"L":
			var is_tut: bool = bool(ap.get("is_tutorial", false)) or bool(ap.get("is_rescue", false))
			if k == KEY_ESCAPE and _grabbed:
				_grabbed = false; _dragging = false; _kb_zone = 0
				queue_redraw(); return true
			if k in [KEY_UP, KEY_DOWN]:
				if _grabbed and not is_tut:
					_kb_zone = 2 if k == KEY_UP else 1
					queue_redraw()
				return true
			if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				if not _grabbed:
					_grabbed = true; _kb_zone = 2
					V2Audio.play("tape_grab")
					request_hint.emit(V2Loc.t("hint_L_grab"))
					queue_redraw()
				else:
					_grabbed = false; _dragging = false
					var mode: String = "precise" if (is_tut or _kb_zone == 2) else "rough"
					V2State.open_L_pack(pid, mode)
				return true
		"F":
			if k in [KEY_LEFT, KEY_UP]:
				_f_focus = posmod(_f_focus - 1, 3); queue_redraw(); return true
			if k in [KEY_RIGHT, KEY_DOWN]:
				_f_focus = posmod(_f_focus + 1, 3); queue_redraw(); return true
			if k == KEY_SPACE:
				_scratch_zone_feedback(pid, _f_focus); return true
			if k in [KEY_ENTER, KEY_KP_ENTER]:
				return V2State.finish_F_inspection(pid)
		"P":
			if k == KEY_P:
				return V2State.photograph_P_seal(pid)
			if k in [KEY_LEFT, KEY_UP]:
				_p_focus_idx = posmod(_p_focus_idx - 1, 3); queue_redraw(); return true
			if k in [KEY_RIGHT, KEY_DOWN]:
				_p_focus_idx = posmod(_p_focus_idx + 1, 3); queue_redraw(); return true
			if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				return V2State.resolve_P_seal(pid, _p_focus_idx)
		"C":
			if k == KEY_UP:
				_c_selected_row = posmod(_c_selected_row - 1, 4); queue_redraw(); return true
			if k == KEY_DOWN:
				_c_selected_row = posmod(_c_selected_row + 1, 4); queue_redraw(); return true
			if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				return V2State.resolve_C_row(pid, _c_selected_row)
		"K":
			var latches: Array = ap.get("k_latches", [false, false])
			if not bool(latches[0]) and k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_1]:
				return V2State.toggle_K_latch(pid, 0)
			if not bool(latches[1]) and k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_2]:
				return V2State.toggle_K_latch(pid, 1)
			if int(ap.get("k_rot", 1)) != 0 and k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				return V2State.rotate_K_insert(pid)
			if k == KEY_1:
				return V2State.resolve_K_mark(pid, 0)
			if k == KEY_2:
				return V2State.resolve_K_mark(pid, 1)
		"S":
			if k == KEY_1:
				return V2State.tap_S_knock(pid, 0)
			if k == KEY_2:
				return V2State.tap_S_knock(pid, 1)
			if k == KEY_BACKSPACE:
				return V2State.reset_S_knock(pid)
	return false

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), V2Palette.NIGHT)
	if _room_tex != null:
		draw_texture_rect(_room_tex, _room_rect, false)
	_draw_exterior_smoke()
	_draw_physical_stacks()
	_draw_auto_bay()
	_draw_desk_props()

	var ap: Dictionary = V2State.get_active_pack()
	if not ap.is_empty():
		if String(ap.get("state", "")) == "OPENING":
			match String(ap.get("cat", "L")):
				"L": _draw_carrier_L(ap)
				"F": _draw_carrier_F(ap)
				"P": _draw_carrier_P(ap)
				"C": _draw_carrier_C(ap)
				"K": _draw_carrier_K(ap)
				"S": _draw_carrier_S(ap)
		else:
			_draw_evaluating(ap)

	# Floating profit/loss pop right above mat (auto-sized so 150% never clips!)
	if _pop_t > 0.0 and _pop_text != "":
		var fb: Font = V2Palette.get_font(true)
		var fs: int = V2Palette.size_for("body")
		var py: float = 28.0 + (1.0 - minf(1.0, _pop_t)) * 18.0
		var tw: float = fb.get_string_size(_pop_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 36.0
		var bw: float = clampf(tw, 240.0, size.x - 20.0)
		var bh: float = float(fs) + 18.0
		var box_r := Rect2(round(size.x * 0.5 - bw * 0.5), py - 24.0, bw, bh)
		draw_rect(box_r, Color(0.06, 0.09, 0.12, 0.94), true)
		draw_rect(box_r, _pop_col, false, 2.0)
		draw_string(fb, Vector2(box_r.position.x + 8.0, box_r.position.y + bh * 0.5 + fs * 0.34), _pop_text, HORIZONTAL_ALIGNMENT_CENTER, box_r.size.x - 16.0, fs, _pop_col)

func _draw_exterior_smoke() -> void:
	if bool(V2State.settings.get("reduced_motion", false)):
		return
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var rw := _room_rect.size.x
	var rh := _room_rect.size.y
	var vx: float = rx + rw * (0.690 + fmod(_smoke_t * 0.015, 0.055))
	var vy: float = ry + rh * (0.125 - fmod(_smoke_t * 0.012, 0.045))
	draw_rect(Rect2(vx, vy, 22.0, 5.0), Color(V2Palette.SMOKE.r, V2Palette.SMOKE.g, V2Palette.SMOKE.b, 0.24))

func _draw_physical_stacks() -> void:
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	for cat in V2Catalog.PACK_ORDER:
		var cnt: int = V2State.get_stack_count(cat)
		if cnt <= 0:
			continue
		var r: Rect2 = _stack_rects[cat]
		var tex: Texture2D = _stack_cache.get(cat)
		var layers: int = mini(5, 1 + int(cnt / 3))
		for li in range(layers):
			var lr := Rect2(r.position.x, r.position.y - li * 4.0, r.size.x, r.size.y)
			if tex != null:
				draw_texture_rect(tex, lr, false)
		var pill := Rect2(r.end.x - 36.0, r.end.y - 20.0, 38.0, 22.0)
		draw_rect(pill, V2Palette.NIGHT_DEEP, true)
		draw_rect(pill, V2Palette.AMBER, false, 1.5)
		draw_string(fb, Vector2(pill.position.x + 2.0, pill.position.y + 16.0), "×%d" % cnt, HORIZONTAL_ALIGNMENT_CENTER, pill.size.x - 4.0, fs, V2Palette.AMBER)

func _draw_auto_bay() -> void:
	if not V2State.has_gear("auto_opener"):
		return
	if _auto_tex != null:
		draw_texture_rect(_auto_tex, _auto_rect, false)
	var aa: Dictionary = V2State.get_auto_active()
	var qn: int = V2State.get_auto_queue().size()
	var on: bool = bool(V2State.profile.get("auto_enabled", true))
	var pct: float = 0.0
	if not aa.is_empty():
		pct = clampf(float(aa.get("progress", 0.0)) / maxf(0.5, float(aa.get("duration", 4.0))), 0.0, 1.0)
	var bar_bg := Rect2(_auto_rect.position.x + 6.0, _auto_rect.end.y + 4.0, _auto_rect.size.x - 12.0, 10.0)
	draw_rect(bar_bg, V2Palette.NIGHT_DEEP, true)
	draw_rect(Rect2(bar_bg.position, Vector2(bar_bg.size.x * pct, bar_bg.size.y)), V2Palette.CYAN if on else V2Palette.EDGE, true)
	draw_rect(bar_bg, V2Palette.EDGE_LT, false, 1.0)
	var f: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var q_txt: String = V2Loc.tf("auto_queue_lbl", [qn]) if on else "OFF"
	var q_w: float = maxf(_auto_rect.size.x + 8.0, f.get_string_size(q_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 18.0)
	var q_h: float = float(fs) + 10.0
	var q_x: float = clampf(_auto_rect.get_center().x - q_w * 0.5, 4.0, maxf(4.0, size.x - q_w - 4.0))
	var q_rect := Rect2(round(q_x), bar_bg.end.y + 3.0, round(q_w), round(q_h))
	draw_rect(q_rect, Color(0.05, 0.08, 0.11, 0.92), true)
	draw_rect(q_rect, V2Palette.EDGE, false, 1.0)
	draw_string(f, Vector2(q_rect.position.x + 4.0, q_rect.position.y + q_h * 0.5 + fs * 0.33), q_txt, HORIZONTAL_ALIGNMENT_CENTER, q_rect.size.x - 8.0, fs, V2Palette.CYAN if on else V2Palette.CORAL)

func _draw_desk_props() -> void:
	var rx := _room_rect.position.x
	var ry := _room_rect.position.y
	var rw := _room_rect.size.x
	var rh := _room_rect.size.y
	var spots := {
		"clamp": Rect2(rx + rw * 0.255, ry + rh * 0.560, 44.0, 44.0),
		"loupe": Rect2(rx + rw * 0.720, ry + rh * 0.560, 44.0, 44.0),
	}
	for gid in spots.keys():
		if V2State.has_gear(gid) and _prop_cache.get(gid) != null:
			draw_texture_rect(_prop_cache[gid], spots[gid], false)

func _draw_carrier_L(ap: Dictionary) -> void:
	var is_tut: bool = bool(ap.get("is_tutorial", false)) or bool(ap.get("is_rescue", false))
	if _sleeve_closed != null:
		draw_texture_rect(_sleeve_closed, _carrier_rect, false)
	if _grabbed:
		var dest: Vector2 = _drag_pos if _dragging else (_long_end_rect.get_center() if (_kb_zone == 2 and _long_end_rect.size.x > 0) else _short_end_rect.get_center())
		draw_line(_tab_rect.get_center(), dest, V2Palette.CYAN, 4.0)
	var tab_col: Color = V2Palette.AMBER if _grabbed else V2Palette.CYAN
	draw_rect(_tab_rect, tab_col, false, 3.0)
	var f: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	if _grabbed or is_tut:
		draw_rect(_short_end_rect, Color(V2Palette.NIGHT.r, V2Palette.NIGHT.g, V2Palette.NIGHT.b, 0.85), true)
		draw_rect(_short_end_rect, V2Palette.CORAL if not is_tut else V2Palette.AMBER, false, 3.0)
		draw_string(f, _short_end_rect.position + Vector2(2, _short_end_rect.size.y * 0.5 + fs * 0.32), ">>" if is_tut else "FAST", HORIZONTAL_ALIGNMENT_CENTER, _short_end_rect.size.x - 4, fs, V2Palette.WHITE)
		if _long_end_rect.size.x > 0:
			draw_rect(_long_end_rect, V2Palette.CYAN_DK, true)
			draw_rect(_long_end_rect, V2Palette.PAPER if (_grabbed and _kb_zone == 2) else V2Palette.CYAN, false, 3.0)
			draw_string(f, _long_end_rect.position + Vector2(2, _long_end_rect.size.y * 0.5 + fs * 0.32), "+20%", HORIZONTAL_ALIGNMENT_CENTER, _long_end_rect.size.x - 4, fs, V2Palette.WHITE)

func _draw_carrier_F(ap: Dictionary) -> void:
	if _tag_f_tex != null:
		draw_texture_rect(_tag_f_tex, _carrier_rect, false)
	var sc: Array = ap.get("f_scratched", [false, false, false])
	var ztypes: Array = ap.get("f_zones", ["target", "neutral", "trap"])
	var has_loupe: bool = V2State.has_gear("loupe")
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	for i in range(_f_zone_rects.size()):
		var r: Rect2 = _f_zone_rects[i]
		var zt: String = String(ztypes[i])
		if bool(sc[i]):
			var bg: Color = V2Palette.CYAN_DK if zt == "target" else (V2Palette.CORAL_DK if zt == "trap" else V2Palette.PAPER_MUTED)
			var lbl: String = "★" if zt == "target" else ("!" if zt == "trap" else "·")
			draw_rect(r, bg, true)
			draw_rect(r, V2Palette.INK, false, 2.0)
			draw_string(fb, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + fs * 0.35), lbl, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, V2Palette.WHITE if zt != "neutral" else V2Palette.INK)
		else:
			var glint: bool = (has_loupe and zt == "target")
			draw_rect(r, V2Palette.CYAN_DK if glint else Color("#788C96"), true)
			draw_rect(r, V2Palette.AMBER if i == _f_focus else (V2Palette.CYAN if glint else V2Palette.INK), false, 3.0)
			draw_string(fb, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + fs * 0.32), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, V2Palette.WHITE)

func _draw_carrier_P(ap: Dictionary) -> void:
	if _crate_closed != null:
		draw_texture_rect(_crate_closed, _carrier_rect, false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var opts: Array = ap.get("p_seal_options", ["11", "22", "33"])
	var correct_idx: int = int(ap.get("p_seal_correct_idx", 0))
	var recrimp: bool = bool(ap.get("p_recrimped", false))
	var photo: bool = bool(ap.get("p_photographed", false))

	var hdr := Rect2(_carrier_rect.position.x + 22, _carrier_rect.position.y + 44, _carrier_rect.size.x - 44, 34)
	draw_rect(hdr, V2Palette.NIGHT_DEEP, true)
	draw_rect(hdr, V2Palette.CORAL if recrimp else V2Palette.AMBER, false, 2.0)
	draw_string(fb, Vector2(hdr.position.x + 6, hdr.position.y + 23), "%s — ?" % String(ap.get("p_seal_left", "ПР-00")), HORIZONTAL_ALIGNMENT_CENTER, hdr.size.x - 12, fs, V2Palette.AMBER)

	for i in range(_p_seal_rects.size()):
		var sr: Rect2 = _p_seal_rects[i]
		var hint: bool = (V2State.has_gear("loupe") and i == correct_idx)
		draw_rect(sr, V2Palette.PANEL if i != _p_focus_idx else V2Palette.CYAN_DK, true)
		draw_rect(sr, V2Palette.CYAN if hint else (V2Palette.AMBER if i == _p_focus_idx else V2Palette.EDGE_LT), false, 3.0)
		draw_string(fb, Vector2(sr.position.x, sr.position.y + 30), String(opts[i]), HORIZONTAL_ALIGNMENT_CENTER, sr.size.x, fs, V2Palette.WHITE)

	draw_rect(_p_photo_rect, V2Palette.CYAN_DK if photo else (V2Palette.CORAL_DK if recrimp else V2Palette.PANEL_DK), true)
	draw_rect(_p_photo_rect, V2Palette.CYAN if photo else V2Palette.AMBER, false, 2.0)
	draw_string(fb, Vector2(_p_photo_rect.position.x + 4, _p_photo_rect.position.y + 26), V2Loc.t("hint_P_done" if photo else "hint_P_photo_btn"), HORIZONTAL_ALIGNMENT_CENTER, _p_photo_rect.size.x - 8, fs, V2Palette.WHITE)

func _draw_carrier_C(ap: Dictionary) -> void:
	draw_rect(_carrier_rect, V2Palette.NIGHT_DEEP, true)
	draw_rect(_carrier_rect, V2Palette.CYAN, false, 2.0)
	var f: Font = V2Palette.get_font(false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var mid_x: float = _carrier_rect.position.x + _carrier_rect.size.x * 0.5
	var dup_idx: int = int(ap.get("c_dup_idx", 0))
	var lr: Array = ap.get("c_left_en" if V2Loc.lang == "en" else "c_left_ru", [])
	var rr: Array = ap.get("c_right_en" if V2Loc.lang == "en" else "c_right_ru", [])
	draw_string(fb, Vector2(_carrier_rect.position.x + 14, _carrier_rect.position.y + 30), "НСК" if V2Loc.lang == "ru" else "NSK", HORIZONTAL_ALIGNMENT_LEFT, 160, fs, V2Palette.AMBER)
	draw_string(fb, Vector2(mid_x + 10, _carrier_rect.position.y + 30), "Копия" if V2Loc.lang == "ru" else "Copy", HORIZONTAL_ALIGNMENT_LEFT, 160, fs, V2Palette.CORAL)
	for i in range(_c_row_rects.size()):
		var r: Rect2 = _c_row_rects[i]
		var hint: bool = (V2State.has_gear("loupe") and i == dup_idx)
		var bg: Color = Color(0.14, 0.28, 0.30, 0.96) if i == _c_selected_row else (V2Palette.PANEL if i != _c_hover_row else Color(0.14, 0.22, 0.26))
		draw_rect(r, bg, true)
		draw_rect(r, V2Palette.CYAN if hint else (V2Palette.AMBER if i == _c_selected_row else V2Palette.EDGE), false, 2.0)
		var half_w: float = r.size.x * 0.5 - 10.0
		var ty: float = r.position.y + r.size.y * 0.5 + fs * 0.32
		if i < lr.size():
			draw_string(f, Vector2(r.position.x + 6, ty), String(lr[i]), HORIZONTAL_ALIGNMENT_LEFT, half_w, fs, V2Palette.PAPER)
		if i < rr.size():
			draw_string(f, Vector2(mid_x + 6, ty), String(rr[i]), HORIZONTAL_ALIGNMENT_LEFT, half_w, fs, V2Palette.PAPER)

func _draw_carrier_K(ap: Dictionary) -> void:
	var latches: Array = ap.get("k_latches", [false, false])
	var open_ok: bool = bool(latches[0]) and bool(latches[1])
	var tex: Texture2D = _case_k_open if open_ok else _case_k_closed
	if tex != null:
		draw_texture_rect(tex, _carrier_rect, false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	if not open_ok:
		for i in range(2):
			var lr: Rect2 = _k_latch_rects[i]
			var is_open: bool = bool(latches[i])
			draw_rect(lr, V2Palette.CYAN_DK if is_open else V2Palette.NIGHT_DEEP, true)
			draw_rect(lr, V2Palette.CYAN if is_open else V2Palette.AMBER, false, 2.5)
			draw_string(fb, Vector2(lr.position.x, lr.position.y + lr.size.y * 0.5 + fs * 0.34), "OK" if is_open else "L%d" % (i + 1), HORIZONTAL_ALIGNMENT_CENTER, lr.size.x, fs, V2Palette.WHITE)
		return
	var rot: int = int(ap.get("k_rot", 1))
	var aligned: bool = (rot == 0)
	draw_rect(_k_rot_rect, V2Palette.CYAN_DK if aligned else V2Palette.PANEL, true)
	draw_rect(_k_rot_rect, V2Palette.CYAN if aligned else V2Palette.AMBER, false, 2.5)
	var rot_txt: String = V2Loc.t("hint_K_aligned") if aligned else V2Loc.tf("hint_K_rotate", [rot * 90])
	draw_string(fb, Vector2(_k_rot_rect.position.x + 4, _k_rot_rect.position.y + _k_rot_rect.size.y * 0.5 + fs * 0.34), rot_txt, HORIZONTAL_ALIGNMENT_CENTER, _k_rot_rect.size.x - 8, fs, V2Palette.WHITE)
	if aligned:
		var opts: Array = ap.get("k_mark_options", ["№10", "№20"])
		var correct_idx: int = int(ap.get("k_mark_correct", 0))
		for i in range(2):
			var mr: Rect2 = _k_mark_rects[i]
			var hint: bool = (V2State.has_gear("loupe") and i == correct_idx)
			draw_rect(mr, V2Palette.NIGHT_DEEP, true)
			draw_rect(mr, V2Palette.CYAN if hint else V2Palette.AMBER, false, 2.5)
			draw_string(fb, Vector2(mr.position.x, mr.position.y + mr.size.y * 0.5 + fs * 0.34), String(opts[i]), HORIZONTAL_ALIGNMENT_CENTER, mr.size.x, fs, V2Palette.AMBER)

func _draw_carrier_S(ap: Dictionary) -> void:
	if _link_s_closed != null:
		draw_texture_rect(_link_s_closed, _carrier_rect, false)
	var fb: Font = V2Palette.get_font(true)
	var fs: int = V2Palette.size_for("small")
	var pad_box := Rect2(_carrier_rect.position.x + 12, _carrier_rect.position.y + 28, _carrier_rect.size.x - 24, 72)
	draw_rect(pad_box, Color(0.05, 0.08, 0.11, 0.92), true)
	draw_rect(pad_box, V2Palette.CYAN, false, 2.0)
	var tag_line: String = "%s   ↔   %s" % [String(ap.get("s_nsk_tag", "")), String(ap.get("s_krsk_tag", ""))]
	draw_string(fb, Vector2(pad_box.position.x + 6, pad_box.position.y + 26), tag_line, HORIZONTAL_ALIGNMENT_CENTER, pad_box.size.x - 12, fs, V2Palette.AMBER)
	var target: Array = ap.get("s_target_pattern", [0, 1])
	var entered: Array = ap.get("s_entered", [])
	var t_sym: String = "%s %s" % ["•" if int(target[0]) == 0 else "—", "•" if int(target[1]) == 0 else "—"]
	var e_arr: Array = []
	for b in entered:
		e_arr.append("•" if int(b) == 0 else "—")
	var e_sym: String = " ".join(e_arr) if not e_arr.is_empty() else "…"
	draw_string(fb, Vector2(pad_box.position.x + 6, pad_box.position.y + 56), "%s   →   %s" % [t_sym, e_sym], HORIZONTAL_ALIGNMENT_CENTER, pad_box.size.x - 12, fs, V2Palette.CYAN)

	var labels := [V2Loc.t("hint_S_short"), V2Loc.t("hint_S_long")]
	for i in range(2):
		var br: Rect2 = _s_beat_rects[i]
		draw_rect(br, V2Palette.PANEL, true)
		draw_rect(br, V2Palette.EDGE_LT, false, 2.0)
		draw_string(fb, Vector2(br.position.x + 2, br.position.y + br.size.y * 0.5 + fs * 0.34), labels[i], HORIZONTAL_ALIGNMENT_CENTER, br.size.x - 4, fs, V2Palette.WHITE)
	draw_rect(_s_reset_rect, V2Palette.NIGHT_DEEP, true)
	draw_rect(_s_reset_rect, V2Palette.EDGE, false, 2.0)
	draw_string(fb, Vector2(_s_reset_rect.position.x + 2, _s_reset_rect.position.y + _s_reset_rect.size.y * 0.5 + fs * 0.34), V2Loc.t("hint_S_reset"), HORIZONTAL_ALIGNMENT_CENTER, _s_reset_rect.size.x - 4, fs, V2Palette.PAPER_MUTED)

	var ready: bool = (entered.size() == 2)
	var ow_labels := [V2Loc.t("hint_S_owner_nsk"), V2Loc.t("hint_S_owner_krsk")]
	for i in range(2):
		var or_r: Rect2 = _s_owner_rects[i]
		var hint: bool = (ready and V2State.has_gear("loupe") and i == int(ap.get("s_owner_correct", 0)))
		draw_rect(or_r, V2Palette.CYAN_DK if ready else V2Palette.NIGHT_DEEP, true)
		draw_rect(or_r, V2Palette.CYAN if hint else (V2Palette.AMBER if ready else V2Palette.EDGE), false, 2.5)
		draw_string(fb, Vector2(or_r.position.x, or_r.position.y + or_r.size.y * 0.5 + fs * 0.34), ow_labels[i], HORIZONTAL_ALIGNMENT_CENTER, or_r.size.x, fs, V2Palette.WHITE if ready else V2Palette.PAPER_MUTED)

func _draw_evaluating(ap: Dictionary) -> void:
	var cat: String = String(ap.get("cat", "L"))
	var cx: float = size.x * 0.5
	var mat_cy: float = _room_rect.position.y + _room_rect.size.y * 0.72
	var sw: float = minf(size.x * 0.44, 300.0)
	var sh: float = round(sw * (84.0 / 128.0))
	var base_r := Rect2(round(cx - sw * 0.5), round(mat_cy - sh * 0.48), round(sw), round(sh))
	if cat == "P" and _crate_open != null:
		draw_texture_rect(_crate_open, base_r, false)
	elif cat == "K" and _case_k_open != null:
		draw_texture_rect(_case_k_open, base_r, false)
	elif cat == "S" and _link_s_open != null:
		draw_texture_rect(_link_s_open, base_r, false)
	elif cat == "L" and _sleeve_open != null:
		draw_texture_rect(_sleeve_open, base_r, false)
	var item_tex: Texture2D = _get_item_tex(String(ap.get("item_id", "clean_pack")))
	if item_tex != null:
		var isz: float = minf(size.x * 0.38, 196.0)
		draw_texture_rect(item_tex, Rect2(round(cx - isz * 0.5), round(base_r.position.y - isz * 0.25), round(isz), round(isz)), false)

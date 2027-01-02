extends SceneTree

var _scene: Node
var _gs: Node
var _au: Node
var _errors: Array[String] = []
var _out_dir := "res://ci-screens"

func _init() -> void:
	call_deferred("_run")

func _require(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: " + msg)
	else:
		_errors.append(msg)
		printerr("FAIL: " + msg)

func _capture(name: String) -> void:
	await process_frame
	await process_frame
	await process_frame
	var img: Image = root.get_texture().get_image()
	var err: Error = img.save_png(_out_dir + "/" + name + ".png")
	if err != OK:
		_errors.append("save_png failed: " + name)

func _send_key(keycode: int, pressed: bool = true) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	root.push_input(ev)

func _press_key(keycode: int) -> void:
	_send_key(keycode, true)
	await process_frame
	_send_key(keycode, false)
	await process_frame

func _click_pos(pos: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = pos
	down.global_position = pos
	down.pressed = true
	root.push_input(down)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = pos
	up.global_position = pos
	up.pressed = false
	root.push_input(up)
	await process_frame

func _click_btn(btn: Button) -> void:
	if btn == null or not btn.is_visible_in_tree():
		_require(false, "Expected visible button for real click")
		return
	await _click_pos(btn.get_global_rect().get_center())

func _drag(from_p: Vector2, to_p: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = from_p
	down.global_position = from_p
	down.pressed = true
	root.push_input(down)
	await process_frame
	for i in range(1, 7):
		var cur := from_p.lerp(to_p, float(i) / 6.0)
		var mv := InputEventMouseMotion.new()
		mv.position = cur
		mv.global_position = cur
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(mv)
		await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = to_p
	up.global_position = to_p
	up.pressed = false
	root.push_input(up)
	await process_frame

func _check_no_overlap(a: Control, b: Control, label: String) -> void:
	if a == null or b == null or not a.is_visible_in_tree() or not b.is_visible_in_tree():
		return
	var ra: Rect2 = a.get_global_rect()
	var rb: Rect2 = b.get_global_rect()
	_require(not ra.intersects(rb), "No overlap: %s (%s vs %s)" % [label, str(ra), str(rb)])

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out_dir))
	_gs = root.get_node("V2State")
	_au = root.get_node("V2Audio")
	_au.set_muted(true)
	_gs.update_setting("muted", true)
	_gs.update_setting("first_run_done", false)
	_gs.update_setting("font_mode", "pixel")
	_gs.update_setting("ui_scale", 1.0)
	_gs.update_setting("lang", "ru")
	_gs.reset_night()

	# 1. Boot at 1600x934 -> First-Run font picker
	root.size = Vector2i(1600, 934)
	_scene = load("res://scenes/v2_main.tscn").instantiate()
	root.add_child(_scene)
	await _capture("v2-01-firstrun-ru-1600")
	_require(_scene._first_run.visible, "First-run font picker shown on clean V2 profile")

	# Apply pixel font & enter Desk
	await _click_btn(_scene._first_run._btn_start)
	await _capture("v2-02-desk-005-pixel-ru-1600")
	_require(_scene._desk_shell.visible and _gs.get_cash() == 0, "Desk visible at 0 ₽ with 005")
	_check_no_overlap(_scene._desk_canvas, _scene._right_card, "Desk vs RightCard 1600x934")
	_check_no_overlap(_scene._hdr_panel, _scene._goal_panel, "Header vs Goal 1600x934")
	_require(not _scene._nav_gear.visible, "Gear tab hidden before Clamp tutorial step")

	# Switch live to Smooth font to capture identical 005 comparison shot
	_gs.update_setting("font_mode", "smooth")
	await _capture("v2-03-desk-005-smooth-ru-1600")
	_gs.update_setting("font_mode", "pixel")
	await process_frame

	# 2. ANTI-CHEESE: 100 real mouse clicks in center of sleeve 005 -> cash MUST stay 0!
	var center_p: Vector2 = _scene._desk_canvas.get_sleeve_center_global()
	for _ci in range(100):
		var d := InputEventMouseButton.new()
		d.button_index = MOUSE_BUTTON_LEFT
		d.position = center_p
		d.global_position = center_p
		d.pressed = true
		root.push_input(d)
		var u := InputEventMouseButton.new()
		u.button_index = MOUSE_BUTTON_LEFT
		u.position = center_p
		u.global_position = center_p
		u.pressed = false
		root.push_input(u)
	await process_frame
	_require(_gs.get_cash() == 0 and String(_gs.get_active_batch().get("state", "")) == "OPENING", "ANTI-CHEESE: 100 center clicks on 005 never open or pay")

	# 3. ANTI-CHEESE: hold KEY_E (30 frames) + press KEY_R -> cash MUST stay 0!
	_send_key(KEY_E, true)
	for _ei in range(30):
		await process_frame
	_send_key(KEY_E, false)
	await _press_key(KEY_R)
	_require(_gs.get_cash() == 0 and String(_gs.get_active_batch().get("state", "")) == "OPENING", "ANTI-CHEESE: holding E and pressing R never open or pay")

	# 4. Real mouse drag pull-tab -> seam end reveals 005!
	await _drag(_scene._desk_canvas.get_tab_center_global(), _scene._desk_canvas.get_short_end_global())
	await _capture("v2-04-desk-005-revealed-ru-1600")
	_require(String(_gs.get_active_batch().get("state", "")) == "EVALUATING", "Real mouse drag opens 005 -> EVALUATING")

	# Post 005 once (+40 ₽) + immediate double Enter -> MUST stay 40 ₽!
	await _click_btn(_scene._rc_primary)
	await _press_key(KEY_ENTER)
	await _press_key(KEY_ENTER)
	_require(_gs.get_cash() == 40, "Posting 005 + double Enter yields EXACTLY 40 ₽")
	_require(_scene._nav_gear.visible, "Gear tab revealed after posting 005")

	# Buy Clamp (40 ₽) directly via right-card primary button
	await _capture("v2-05-buy-clamp-ru-1600")
	await _click_btn(_scene._rc_primary)
	await _capture("v2-06-batch-choice-ru-1600")
	_require(_gs.has_gear("clamp") and _gs.get_cash() == 0 and _gs.get_available_batches().size() == 2, "Clamp bought (0 ₽) and two batches visible")

	# 5. Real KEYBOARD-ONLY Carrier L (3-unit batch)
	await _click_btn(_scene._desk_canvas.get_first_batch_button())
	await process_frame
	_scene._desk_canvas.grab_focus()
	await process_frame
	await _press_key(KEY_ENTER) # grab tab
	await _press_key(KEY_UP)    # select long seam (+80 ₽)
	await _press_key(KEY_ENTER) # rip long seam -> EVALUATING
	_require(String(_gs.get_active_batch().get("state", "")) == "EVALUATING" and String(_gs.get_active_batch().get("open_mode", "")) == "long", "Real KB-only path opened L long seam")
	await _click_btn(_scene._rc_primary) # Save evidence (+200 ₽)
	_require(_gs.get_cash() == 200, "L long seam + save evidence pays 200 ₽")

	# 6. Select training Carrier C (Receipt 017) & capture dual-column receipt UI
	await _click_btn(_scene._desk_canvas.get_second_batch_button())
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _capture("v2-07-receipt-017-ru-1600")
	await _press_key(KEY_DOWN) # row 1 (wrong)
	await _press_key(KEY_ENTER)
	_require(String(_gs.get_active_batch().get("state", "")) == "OPENING", "Wrong row on 017 does NOT open or award")
	await _press_key(KEY_DOWN) # row 2 (03:17 · №017 · 33 087 ₽)
	await _press_key(KEY_ENTER)
	_require(String(_gs.get_active_batch().get("state", "")) == "EVALUATING", "Correct row 2 on 017 opens -> EVALUATING")
	await _click_btn(_scene._rc_primary) # +200 ₽ -> 400 ₽
	_require(_gs.get_cash() == 400, "Matched 017 pays 200 ₽ (total 400 ₽)")

	# 7. Buy Feeder (240 ₽) & capture live Shift-mate on Desk
	_gs.buy_gear("feeder")
	_gs.step_shiftmate(0.1)
	_gs.step_shiftmate(2.6)
	await _capture("v2-08-shiftmate-active-ru-1600")
	_require(bool(_gs.get_shiftmate().get("running", false)), "Shift-mate visibly running on Desk")

	# 8. Compact 1280x720 @ 150% in RU & EN (assert zero overlap & bounds <= 1280!)
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "ru")
	_scene._layout()
	await process_frame
	await _capture("v2-09-compact-150-ru-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_card, "Desk vs RightCard 1280@150 RU")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause button inside 1280px at 150% RU")
	_require(_scene._hdr_cash.size.x >= 40.0 and _scene._hdr_cash.get_global_rect().end.x <= _scene._hdr_pause.get_global_rect().position.x, "Cash counter visible & unclipped at 150% RU")

	_gs.update_setting("lang", "en")
	_scene._layout()
	await process_frame
	await _capture("v2-10-compact-150-en-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_card, "Desk vs RightCard 1280@150 EN")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause button inside 1280px at 150% EN")
	_require(_scene._hdr_cash.size.x >= 40.0 and _scene._hdr_cash.get_global_rect().end.x <= _scene._hdr_pause.get_global_rect().position.x, "Cash counter visible & unclipped at 150% EN")

	# 9. Pause + Settings view capture & persistence reload check
	root.size = Vector2i(1600, 934)
	_gs.update_setting("ui_scale", 1.0)
	_gs.update_setting("lang", "ru")
	_scene._settings_return = "desk"
	_scene._show_screen("settings")
	await _capture("v2-11-pause-settings-ru-1600")

	var cash_saved: int = _gs.get_cash()
	_scene.queue_free()
	await process_frame
	var reloaded: Dictionary = root.get_node("V2Save").load_profile()
	_require(String(reloaded["status"]) == "ok" and int(reloaded["data"]["cash_rub"]) == cash_saved, "V2 profile persisted across reload (%d ₽)" % cash_saved)

	print("V2 VISUAL SMOKE: %d failures" % _errors.size())
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _errors.is_empty() else 1)

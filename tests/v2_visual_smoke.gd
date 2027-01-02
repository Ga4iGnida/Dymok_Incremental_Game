extends SceneTree

# Real-scene V2 P2 visual smoke + REAL InputEvent verification (1600x934 & 1280x720@150%).
const OUT_DIR := "res://ci-screens"

var _errors: Array[String] = []
var _scene: Control
var _gs: Node

func _init() -> void:
	call_deferred("_run")

func _require(cond: bool, msg: String) -> void:
	if not cond:
		_errors.append(msg)
		printerr("FAIL: " + msg)
	else:
		print("PASS: " + msg)

func _capture(name: String) -> void:
	for _i in range(4):
		await process_frame
	RenderingServer.force_draw()
	var img: Image = root.get_texture().get_image()
	if img == null or img.get_width() < 64:
		_require(false, "Empty screenshot for " + name)
		return
	var err: Error = img.save_png(OUT_DIR + "/" + name + ".png")
	_require(err == OK, "Saved " + name + ".png (%dx%d)" % [img.get_width(), img.get_height()])

func _click_at(pos: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = pos; m.global_position = pos
	root.push_input(m)
	await process_frame
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = pos; d.global_position = pos
	root.push_input(d)
	await process_frame
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = pos; u.global_position = pos
	root.push_input(u)
	await process_frame

func _drag(from_p: Vector2, to_p: Vector2) -> void:
	var m0 := InputEventMouseMotion.new()
	m0.position = from_p; m0.global_position = from_p
	root.push_input(m0)
	await process_frame
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = from_p; d.global_position = from_p
	root.push_input(d)
	await process_frame
	for s in range(1, 9):
		var p: Vector2 = from_p.lerp(to_p, float(s) / 8.0)
		var mm := InputEventMouseMotion.new()
		mm.position = p; mm.global_position = p; mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(mm)
		await process_frame
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = to_p; u.global_position = to_p
	root.push_input(u)
	await process_frame

func _click_btn(btn: Control) -> void:
	if btn == null or not btn.is_visible_in_tree():
		_require(false, "Expected visible button for real click")
		return
	await _click_at(btn.get_global_rect().get_center())

func _send_key(kc: int, down: bool) -> void:
	var ke := InputEventKey.new()
	ke.keycode = kc; ke.physical_keycode = kc; ke.pressed = down; ke.echo = false
	root.push_input(ke)

func _press_key(kc: int) -> void:
	_send_key(kc, true)
	await process_frame
	_send_key(kc, false)
	await process_frame

func _check_no_overlap(a: Control, b: Control, label: String) -> void:
	if a == null or b == null or not a.visible or not b.visible:
		return
	var ra: Rect2 = a.get_global_rect().grow(-1.0)
	var rb: Rect2 = b.get_global_rect().grow(-1.0)
	_require(not ra.intersects(rb), "No overlap: %s" % label)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_gs = root.get_node("V2State")
	root.get_node("V2Audio").set_muted(true)
	_gs.reset_night()
	_gs.settings["first_run_done"] = false
	_gs.settings["lang"] = "ru"
	_gs.settings["font_mode"] = "pixel"
	_gs.settings["ui_scale"] = 1.0
	_gs._apply_settings_runtime()

	root.size = Vector2i(1600, 934)
	var packed := load("res://scenes/v2_main.tscn") as PackedScene
	_scene = packed.instantiate()
	root.add_child(_scene)
	await process_frame
	await process_frame

	# 1. First-run & Title
	await _capture("v2-p2-01-firstrun-ru-1600")
	await _click_btn(_scene._first_run._btn_start)
	await _capture("v2-p2-02-desk-005-ru-1600")

	# 2. Anti-cheese: 100 center clicks + hold E + R -> 0 ₽!
	var cp: Vector2 = _scene._desk_canvas.get_sleeve_center_global()
	for _i in range(100):
		var d := InputEventMouseButton.new()
		d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = cp; d.global_position = cp
		root.push_input(d)
		var u := InputEventMouseButton.new()
		u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = cp; u.global_position = cp
		root.push_input(u)
	await process_frame
	_send_key(KEY_E, true)
	for _ei in range(20):
		await process_frame
	_send_key(KEY_E, false)
	await _press_key(KEY_R)
	_require(_gs.get_cash() == 0, "ANTI-CHEESE: 100 center clicks + hold E + R yield 0 ₽")

	# 3. Open 005 via real mouse drag -> post once (+40 ₽) + double Enter -> 40 ₽
	await _drag(_scene._desk_canvas.get_tab_center_global(), _scene._desk_canvas.get_short_end_global())
	await _capture("v2-p2-03-desk-005-revealed-ru-1600")
	await _click_btn(_scene._rc_primary)
	await _press_key(KEY_ENTER)
	await _press_key(KEY_ENTER)
	_require(_gs.get_cash() == 40, "005 posted + double Enter yields EXACTLY 40 ₽")

	# Buy Clamp -> Cart choices
	await _click_btn(_scene._rc_primary)
	await _capture("v2-p2-04-cart-choice-ru-1600")
	_require(_gs.has_gear("clamp") and _gs.get_cart_choices().size() == 2, "Clamp bought and cart shows 2 varied batches")

	# 4. Clear first clean L batch, then capture Carrier F (006)
	await _click_btn(_scene._desk_canvas.get_first_batch_button())
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_ENTER)
	await _press_key(KEY_ENTER)
	await _click_btn(_scene._rc_primary) # +120 ₽

	# Now Carrier F (006) is first choice!
	await _click_btn(_scene._desk_canvas.get_first_batch_button())
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_ENTER) # peel Field A (target!)
	await _capture("v2-p2-05-carrier-F-ru-1600")
	_require(bool(_gs.get_active_batch().get("f_peeled_a", false)), "Carrier F field A peeled via keyboard")
	await _click_btn(_scene._rc_primary) # finish inspection
	await _click_btn(_scene._rc_primary) # post +200 ₽

	# 5. Clear clean L #2, then capture Carrier P (012)
	await _click_btn(_scene._desk_canvas.get_first_batch_button())
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_ENTER)
	await _press_key(KEY_ENTER)
	await _click_btn(_scene._rc_primary) # +120 ₽, closes Showcase order (+160 ₽)

	await _click_btn(_scene._desk_canvas.get_first_batch_button())
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_RIGHT) # focus option 1 ("07")
	await _press_key(KEY_ENTER) # match seal
	await _press_key(KEY_P)     # photograph re-crimped seal
	await _capture("v2-p2-06-carrier-P-ru-1600")
	_require(bool(_gs.get_active_batch().get("p_seal_matched", false)) and bool(_gs.get_active_batch().get("p_photographed", false)), "Carrier P seal matched & photographed via keyboard")
	await _press_key(KEY_ENTER) # unlock latches
	await _click_btn(_scene._rc_primary) # post +200 ₽

	# 6. Capture unique Carrier C (017)
	await _click_btn(_scene._desk_canvas.get_first_batch_button())
	await process_frame
	await _capture("v2-p2-07-carrier-C-017-ru-1600")
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_DOWN)
	await _press_key(KEY_DOWN)
	await _press_key(KEY_ENTER)
	await _click_btn(_scene._rc_primary)

	# 7. Capture 3-Shelf Gear, Orders, Line & Shredder, Journal Notes, Compact Settings
	_scene._show_screen("gear")
	await _capture("v2-p2-08-gear-3shelves-ru-1600")

	_scene._show_screen("orders")
	await _capture("v2-p2-09-orders-ru-1600")

	_gs.buy_gear("feeder")
	_gs.step_shiftmate(0.1)
	_gs.step_shiftmate(2.5)
	_scene._show_screen("line")
	await _capture("v2-p2-10-line-shredder-ru-1600")

	_scene._settings_return = "desk"
	_scene._show_screen("settings")
	await _capture("v2-p2-11-settings-modal-ru-1600")

	_gs.update_setting("font_mode", "smooth")
	await _capture("v2-p2-12-settings-smooth-ru-1600")
	_gs.update_setting("font_mode", "pixel")

	# 8. Compact 1280x720 @ 150% RU & EN (overlap + visible cash + pause <= 1280)
	_scene._show_screen("desk")
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "ru")
	_scene._layout()
	await process_frame
	await _capture("v2-p2-13-compact-150-ru-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_card, "Desk vs RightCard 1280@150 RU")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% RU")
	_require(_scene._hdr_cash.size.x >= 40.0 and _scene._hdr_cash.get_global_rect().end.x <= _scene._hdr_pause.get_global_rect().position.x, "Cash visible & unclipped at 150% RU")

	_gs.update_setting("lang", "en")
	_scene._layout()
	await process_frame
	await _capture("v2-p2-14-compact-150-en-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_card, "Desk vs RightCard 1280@150 EN")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% EN")
	_require(_scene._hdr_cash.size.x >= 40.0 and _scene._hdr_cash.get_global_rect().end.x <= _scene._hdr_pause.get_global_rect().position.x, "Cash visible & unclipped at 150% EN")

	var cash_saved: int = _gs.get_cash()
	_scene.queue_free()
	await process_frame
	var reloaded: Dictionary = root.get_node("V2Save").load_profile()
	_require(String(reloaded["status"]) == "ok" and int(reloaded["data"]["cash_rub"]) == cash_saved, "V2 P2 profile persisted across reload (%d ₽)" % cash_saved)

	print("V2 VISUAL SMOKE: %d failures" % _errors.size())
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _errors.is_empty() else 1)

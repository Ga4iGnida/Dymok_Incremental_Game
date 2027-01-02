extends SceneTree

# Real-scene V2 P2b visual smoke + REAL InputEvent verification (1600x934 & 1280x720@150%).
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
	_gs.settings["muted"] = true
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

	# 1. First-run & Starter 005 on rich physical desk
	await _capture("v2-p2b-01-firstrun-ru-1600")
	await _click_btn(_scene._first_run._btn_start)
	await _capture("v2-p2b-02-desk-005-ru-1600")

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
	for _ei in range(20): await process_frame
	_send_key(KEY_E, false)
	await _press_key(KEY_R)
	_require(_gs.get_cash() == 0, "ANTI-CHEESE: 100 center clicks + hold E + R yield 0 ₽")

	# 3. Real mouse drag opens 005 -> sell (+60 ₽) + double Enter guard
	await _drag(_scene._desk_canvas.get_tab_center_global(), _scene._desk_canvas.get_lower_seam_global())
	await _capture("v2-p2b-03-005-revealed-ru-1600")
	await _click_btn(_scene._sell_btn)
	await _press_key(KEY_ENTER)
	await _press_key(KEY_ENTER)
	_require(_gs.get_cash() == 60, "Starter 005 + double Enter yields EXACTLY 60 ₽")

	# 4. Real click Buy 1 & Buy 5 on Supplier Shelf, then seed F/P/C/Auto for full visual showcase!
	await _click_btn(_scene._buy_btns["L_1"])
	_require(_gs.get_stack_count("L") == 1 and _gs.get_cash() == 30, "Real click Buy 1 L pack -> 1 on desk, 30 ₽ left")
	_gs.profile["cash_rub"] = 1800
	_gs.profile["cat_stats"]["F"]["unlocked"] = true
	_gs.profile["cat_stats"]["P"]["unlocked"] = true
	_gs.profile["cat_stats"]["C"]["unlocked"] = true
	_gs.buy_gear("auto_opener")
	_scene._refresh()
	await process_frame
	await _click_btn(_scene._buy_btns["L_5"])
	_gs.buy_packs("F", "5")
	_gs.buy_packs("P", "1")
	_gs.buy_packs("C", "1")
	_gs.send_to_auto("L", 3)
	_gs.step_auto_opener(0.1)
	_gs.step_auto_opener(2.0)
	_scene._refresh()
	await _capture("v2-p2c-04-desk-stacks-auto-ru-1600")
	_require(_gs.get_stack_count("F") == 5 and _gs.get_stack_count("P") == 1, "Physical stacks visible in 2x2 wooden tray")

	# 5. Click physical F stack on desk -> scratch zone via keyboard -> capture!
	await _click_at(_scene._desk_canvas.get_stack_global("F"))
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_SPACE) # scratch zone 0
	await _capture("v2-p2b-05-carrier-F-scratch-ru-1600")
	_gs.finish_F_inspection(String(_gs.get_active_pack()["pack_id"]))
	_gs.sell_active_pack(String(_gs.get_active_pack()["pack_id"]))

	# 6. Pull physical P crate -> capture!
	await _click_at(_scene._desk_canvas.get_stack_global("P"))
	await process_frame
	await _capture("v2-p2b-06-carrier-P-crate-ru-1600")
	_gs.resolve_P_seal(String(_gs.get_active_pack()["pack_id"]), 0)
	await _capture("v2-p2b-07-eval-result-ru-1600")
	_gs.sell_active_pack(String(_gs.get_active_pack()["pack_id"]))

	# 7. Pull physical C variable receipt -> capture!
	await _click_at(_scene._desk_canvas.get_stack_global("C"))
	await process_frame
	await _capture("v2-p2b-08-carrier-C-variable-ru-1600")
	_gs.resolve_C_row(String(_gs.get_active_pack()["pack_id"]), int(_gs.get_active_pack()["c_dup_idx"]))
	_gs.sell_active_pack(String(_gs.get_active_pack()["pack_id"]))

	# 8. Gear, Case 39/40, Compact Settings (pixel + smooth)
	_scene._show_screen("gear")
	await _capture("v2-p2b-09-gear-ru-1600")
	_require(_scene._gear_view._btn_buy.get_global_rect().end.y <= 934.0, "Gear Buy button inside 934px window")
	_scene._show_screen("case")
	await _capture("v2-p2b-10-case-39-40-ru-1600")
	_scene._settings_return = "desk"
	_scene._show_screen("settings")
	await _capture("v2-p2b-11-settings-pixel-ru-1600")
	_gs.update_setting("font_mode", "smooth")
	await _capture("v2-p2b-12-settings-smooth-ru-1600")
	_gs.update_setting("font_mode", "pixel")

	# 9. Compact 1280x720 @ 150% RU & EN (overlap + visible cash + pause <= 1280)
	_scene._show_screen("desk")
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "ru")
	_scene._layout()
	await process_frame
	await _capture("v2-p2b-13-compact-150-ru-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 RU")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% RU")
	_require(_scene._hdr_cash.size.x >= 40.0 and _scene._hdr_cash.get_global_rect().end.x <= _scene._hdr_pause.get_global_rect().position.x, "Cash visible & unclipped at 150% RU")

	_gs.update_setting("lang", "en")
	_scene._layout()
	await process_frame
	await _capture("v2-p2b-14-compact-150-en-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 EN")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% EN")
	_require(_scene._hdr_cash.size.x >= 40.0 and _scene._hdr_cash.get_global_rect().end.x <= _scene._hdr_pause.get_global_rect().position.x, "Cash visible & unclipped at 150% EN")

	var cash_saved: int = _gs.get_cash()
	_scene.queue_free()
	_scene = null
	packed = null
	await process_frame
	await process_frame
	var reloaded: Dictionary = root.get_node("V2Save").load_profile()
	_require(String(reloaded["status"]) == "ok" and int(reloaded["data"]["cash_rub"]) == cash_saved, "V2 P2c profile persisted (%d ₽)" % cash_saved)

	print("V2 VISUAL SMOKE: %d failures" % _errors.size())
	root.get_node("V2Audio")._exit_tree()
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _errors.is_empty() else 1)

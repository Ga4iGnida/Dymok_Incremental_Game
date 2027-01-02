extends SceneTree

# Real-scene V2 P3 visual smoke + REAL InputEvent verification (1600x934 & 1280x720@150%).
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

	# 1. First-run & Starter 005
	await _capture("v2-p3-01-firstrun-ru-1600")
	await _click_btn(_scene._first_run._btn_start)
	await _capture("v2-p3-02-desk-005-ru-1600")

	# 2. Anti-cheese + open 005
	var cp: Vector2 = _scene._desk_canvas.get_sleeve_center_global()
	for _i in range(40):
		var d := InputEventMouseButton.new()
		d.button_index = MOUSE_BUTTON_LEFT; d.pressed = true; d.position = cp; d.global_position = cp
		root.push_input(d)
		var u := InputEventMouseButton.new()
		u.button_index = MOUSE_BUTTON_LEFT; u.pressed = false; u.position = cp; u.global_position = cp
		root.push_input(u)
	await process_frame
	await _press_key(KEY_R)
	_require(_gs.get_cash() == 0, "ANTI-CHEESE: center clicks + R yield 0 ₽")

	await _drag(_scene._desk_canvas.get_tab_center_global(), _scene._desk_canvas.get_lower_seam_global())
	await _click_btn(_scene._sell_btn)
	_require(_gs.get_cash() == 60, "Starter 005 sold -> 60 ₽")

	# 3. Full Supplier Shelf with Auto-Opener, stacks, K/S unlocked, pre-click price hover!
	_gs.profile["cash_rub"] = 6000
	for cat_u in ["F", "P", "C", "K", "S"]:
		_gs.profile["cat_stats"][cat_u]["unlocked"] = true
	_gs.profile["story"]["krsk_unlocked"] = true
	_gs.profile["story"]["krsk_017_verified"] = true
	_gs.profile["collection"]["017"] = {"id": "017", "cat": "C", "source": "pack_C", "ru": "017 · Квитанция «Красный 45»", "en": "017 · Krasny 45 Receipt", "note_ru": "Дубль №017 на 33 087 ₽.", "note_en": "Duplicate #017 for 33 087 ₽."}
	_gs.profile["tokens_777"] = 3
	_gs.buy_gear("auto_opener")
	_gs.buy_packs("L", "5")
	_gs.buy_packs("F", "2")
	_gs.buy_packs("P", "2")
	_gs.buy_packs("C", "2")
	_gs.buy_packs("K", "2")
	_gs.buy_packs("S", "2")
	_gs.send_to_auto("L", 3)
	_gs.step_auto_opener(0.1)
	_gs.step_auto_opener(2.0)
	_scene._refresh()
	await process_frame
	# Focus Buy 5 button to show exact pre-click cost readout
	(_scene._buy_btns["L_5"] as Button).grab_focus()
	await _capture("v2-p3-03-desk-stacks-auto-ru-1600")
	_require((_scene._cost_prev_lbls["L"] as Label).text.contains("150"), "Pre-click Buy 5 cost readout visible (150 ₽)")

	# 4. Carrier F
	await _click_at(_scene._desk_canvas.get_stack_global("F"))
	await process_frame
	_scene._desk_canvas.grab_focus()
	await _press_key(KEY_SPACE)
	await _capture("v2-p3-04-carrier-F-ru-1600")
	_gs.finish_F_inspection(String(_gs.get_active_pack()["pack_id"]))
	_gs.sell_active_pack(String(_gs.get_active_pack()["pack_id"]))

	# 5. Carrier K (equipment case)
	await _click_at(_scene._desk_canvas.get_stack_global("K"))
	await process_frame
	await _capture("v2-p3-05-carrier-K-ru-1600")
	var kid: String = String(_gs.get_active_pack()["pack_id"])
	_gs.toggle_K_latch(kid, 0)
	_gs.toggle_K_latch(kid, 1)
	while int(_gs.get_active_pack()["k_rot"]) != 0:
		_gs.rotate_K_insert(kid)
	_gs.resolve_K_mark(kid, int(_gs.get_active_pack()["k_mark_correct"]))
	_gs.sell_active_pack(kid)

	# 6. Carrier S (NSK-KRSK linked parcel)
	await _click_at(_scene._desk_canvas.get_stack_global("S"))
	await process_frame
	await _capture("v2-p3-06-carrier-S-ru-1600")
	var sid_pk: String = String(_gs.get_active_pack()["pack_id"])
	var sp_pat: Array = _gs.get_active_pack()["s_target_pattern"]
	_gs.tap_S_knock(sid_pk, int(sp_pat[0]))
	_gs.tap_S_knock(sid_pk, int(sp_pat[1]))
	_gs.resolve_S_link(sid_pk, int(_gs.get_active_pack()["s_owner_correct"]))
	_gs.sell_active_pack(sid_pk)

	# 7. KRSK Station view
	_scene._show_screen("krsk")
	await _capture("v2-p3-07-krsk-station-ru-1600")

	# 8. 777 Cabinet view (after 1 real spin)
	_gs.spin_777()
	_scene._show_screen("slot777")
	await _capture("v2-p3-08-slot777-ru-1600")

	# 9. Case 39/40 story progress + Endings A & B
	_gs.choose_witness("L")
	for cid in ["012", "014", "023", "035", "037"]:
		var it: Dictionary = V2Catalog.get_item(cid)
		_gs.profile["collection"][cid] = {"id": cid, "cat": String(it["cat"]), "source": "fixture_qa", "ru": String(it["ru"]), "en": String(it["en"]), "note_ru": String(it["note_ru"]), "note_en": String(it["note_en"])}
	_gs.sync_hatch_040([0, 1])
	_gs.lift_crate_001()
	_gs.choose_ending("A")
	_gs.profile["story"]["endings_unlocked"]["B"] = true
	_scene._show_screen("case")
	await _capture("v2-p3-09-case-story-ru-1600")

	_scene._open_ending("A", false)
	await _capture("v2-p3-10-ending-a-ru-1600")

	_gs.update_setting("lang", "en")
	_scene._open_ending("B", false)
	await _capture("v2-p3-11-ending-b-en-1600")
	_gs.update_setting("lang", "ru")

	# 10. Smooth typography Settings
	_scene._settings_return = "desk"
	_scene._show_screen("settings")
	_gs.update_setting("font_mode", "smooth")
	await _capture("v2-p3-12-settings-smooth-ru-1600")
	_gs.update_setting("font_mode", "pixel")

	# 11. Compact 1280x720 @ 150% RU & EN (all 6 nav buttons + unclipped queue pill!)
	_scene._show_screen("desk")
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "ru")
	_scene._layout()
	await process_frame
	await _capture("v2-p3-13-compact-150-ru-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 RU")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% RU")
	_require(_scene._nav_settings.get_global_rect().end.x <= 1280.0, "All 6 nav buttons fit inside 1280px RU")

	_gs.update_setting("lang", "en")
	_scene._layout()
	await process_frame
	await _capture("v2-p3-14-compact-150-en-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 EN")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% EN")
	_require(_scene._nav_settings.get_global_rect().end.x <= 1280.0, "All 6 nav buttons fit inside 1280px EN")

	var cash_saved: int = _gs.get_cash()
	_scene.queue_free()
	_scene = null
	packed = null
	await process_frame
	await process_frame
	var reloaded: Dictionary = root.get_node("V2Save").load_profile()
	_require(String(reloaded["status"]) == "ok" and int(reloaded["data"]["cash_rub"]) == cash_saved, "V2 P3 profile persisted (%d ₽)" % cash_saved)

	print("V2 VISUAL SMOKE: %d failures" % _errors.size())
	root.get_node("V2Audio")._exit_tree()
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _errors.is_empty() else 1)

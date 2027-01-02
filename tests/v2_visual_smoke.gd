extends SceneTree

# Real-scene V2 P4 visual smoke (1600x934 & 1280x720@150%, RU/EN, grounded KRSK/777, 3-step endings,
# Book of Signatures tree + handover confirm + Night #2 Brigadier, 40 finds & 18 notes tabs).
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

func _click_btn(btn: Control) -> void:
	if btn == null or not btn.is_visible_in_tree():
		_require(false, "Expected visible button for real click")
		return
	await _click_at(btn.get_global_rect().get_center())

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
	_gs.settings["first_run_done"] = true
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

	# Seed a rich late-Night #1 fixture for visual verification (NOT economy test!)
	_gs.open_L_pack("pk_005_starter", "precise")
	_gs.sell_active_pack("pk_005_starter")
	_gs.profile["cash_rub"] = 4800
	for cat_u in ["F", "P", "C", "K", "S"]:
		_gs.profile["cat_stats"][cat_u]["unlocked"] = true
	_gs.profile["story"]["krsk_unlocked"] = true
	_gs.profile["story"]["krsk_017_verified"] = true
	_gs.profile["story"]["witness"] = "L"
	_gs.profile["tokens_777"] = 4
	_gs.buy_gear("auto_opener")
	for cid in ["002", "006", "010", "012", "014", "017", "023", "035", "037"]:
		var it: Dictionary = V2Catalog.get_item(cid)
		_gs.profile["collection"][cid] = {"id": cid, "cat": String(it["cat"]), "source": "fixture_qa", "ru": String(it["ru"]), "en": String(it["en"]), "note_ru": String(it["note_ru"]), "note_en": String(it["note_en"])}
	_gs.buy_packs("L", "5")
	_gs.buy_packs("F", "2")
	_gs.buy_packs("P", "2")
	_gs.buy_packs("C", "1")
	_gs.buy_packs("K", "1")
	_gs.buy_packs("S", "1")
	_gs.send_to_auto("L", 3)
	_gs.step_auto_opener(0.1)
	_gs.step_auto_opener(2.0)
	_gs.sync_hatch_040([0, 1])
	_gs.lift_crate_001()
	_gs.choose_ending("A")
	_gs._sync_notes()

	_scene._show_screen("desk")
	await _capture("v2-p4-01-desk-stacks-ru-1600")

	# Grounded KRSK tank + readable category dispatch buttons + top currency bar
	_scene._show_screen("krsk")
	await _capture("v2-p4-02-krsk-grounded-ru-1600")

	# Grounded 777 cabinet + top currency bar
	_gs.spin_777()
	_scene._show_screen("slot777")
	await _capture("v2-p4-03-slot777-grounded-ru-1600")

	# Multi-step Endings A (step 1 & 3) and B EN (step 3)
	_scene._ending_view.show_ending("A", false, 1)
	_scene._show_screen("ending")
	await _capture("v2-p4-04-ending-a-step1-ru-1600")
	_scene._ending_view.show_ending("A", false, 3)
	await _capture("v2-p4-05-ending-a-step3-ru-1600")
	_gs.update_setting("lang", "en")
	_scene._ending_view.show_ending("B", false, 3)
	await _capture("v2-p4-06-ending-b-step3-en-1600")
	_gs.update_setting("lang", "ru")

	# Book of Signatures tree (before buy) + handover confirm drawer
	_scene._show_screen("meta")
	await _capture("v2-p4-07-meta-tree-before-ru-1600")
	_scene._meta_view.open_handover_confirm()
	await _capture("v2-p4-08-meta-handover-confirm-ru-1600")

	# Perform real handover -> Night #2 -> unlock brig_1, brig_2, brig_3 to showcase connected tree & contract
	_gs.perform_handover("", "")
	_gs.profile["meta"]["signatures_avail"] = 6
	_gs.buy_meta_node("brig_1")
	_gs.buy_meta_node("brig_2")
	_gs.buy_meta_node("brig_3")
	_scene._meta_view._pending_role = "brig"
	_scene._meta_view._pending_contract = "hands_free"
	_scene._meta_view._show_confirm = false
	_scene._meta_view._refresh()
	await _capture("v2-p4-09-meta-tree-after-contracts-ru-1600")

	# New Night #2 as Brigadier (sell starter 005 first so handover is cleanly allowed!)
	_gs.profile["active_pack"] = {}
	_gs.profile["story"]["krsk_017_verified"] = true
	_gs.profile["meta"]["night_id"] = "night_qa_2"
	_gs.perform_handover("brig", "hands_free")
	_scene._show_screen("desk")
	await _capture("v2-p4-10-new-night-brig-ru-1600")

	# Case 39/40: 40 Finds tab + 18 Notes tab
	_scene._case_view.set_tab("items")
	_scene._show_screen("case")
	await _capture("v2-p4-11-case-40-items-ru-1600")
	_scene._case_view.set_tab("notes")
	await _capture("v2-p4-12-case-18-notes-ru-1600")

	# Compact 1280x720 @ 150% RU & EN (all 7 nav buttons <= 1280px!)
	_gs.profile["story"]["krsk_unlocked"] = true
	_gs.profile["tokens_777"] = 2
	_gs.send_to_auto("L", 2)
	_scene._show_screen("desk")
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "ru")
	_scene._layout()
	await process_frame
	await _capture("v2-p4-13-compact-150-ru-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 RU")
	_require(_scene._hdr_pause.get_global_rect().end.x <= 1280.0, "Pause inside 1280px at 150% RU")
	_require(_scene._nav_settings.get_global_rect().end.x <= 1280.0, "All 7 nav buttons fit inside 1280px RU")

	_gs.update_setting("lang", "en")
	_scene._layout()
	await process_frame
	await _capture("v2-p4-14-compact-150-en-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 EN")
	_require(_scene._nav_settings.get_global_rect().end.x <= 1280.0, "All 7 nav buttons fit inside 1280px EN")

	_gs.update_setting("lang", "ru")
	_scene._show_screen("meta")
	await _capture("v2-p4-15-meta-compact-150-ru-1280")

	_scene.queue_free()
	_scene = null
	packed = null
	await process_frame
	await process_frame
	var reloaded: Dictionary = root.get_node("V2Save").load_profile()
	_require(String(reloaded["status"]) == "ok", "V2 P4 profile persisted cleanly")

	print("V2 VISUAL SMOKE: %d failures" % _errors.size())
	root.get_node("V2Audio")._exit_tree()
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _errors.is_empty() else 1)

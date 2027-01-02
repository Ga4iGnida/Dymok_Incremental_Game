extends SceneTree

# Real-scene V2 P5a visual smoke: verifies handover modal fit/layering, pinned compact CTA,
# tactile shift ledger, clean foot-grounded 777 & KRSK machines, reel emblems, framed endings,
# Gear & Settings modals above nav bar, and RU/EN at 1600x934 & 1280x720@150%.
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

	# 1. First-run typography selector
	await _capture("v2-p5a-01-firstrun-ru-1600")

	# 2. Desk starter 005
	_scene._show_screen("desk")
	await _capture("v2-p5a-02-desk-005-ru-1600")

	# Seed late-Night #1 fixture for visual showcase (economy verified separately in v2_audit_checks.gd)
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
	_gs.buy_packs("L", "3")
	_gs.buy_packs("F", "2")
	_gs.buy_packs("P", "2")
	_gs.sync_hatch_040([0, 1])
	_gs.lift_crate_001()
	_gs.choose_ending("A")
	_gs._sync_notes()

	# 3. KRSK grounded tank + live glass state + contact shadow
	_scene._show_screen("krsk")
	await _capture("v2-p5a-03-krsk-polished-ru-1600")

	# 4. 777 grounded cabinet + per-foot shadows + pixel reel emblems
	_gs.spin_777()
	_scene._show_screen("slot777")
	await _capture("v2-p5a-04-slot777-polished-ru-1600")

	# 5 & 6. Framed Endings A RU & B EN
	_scene._ending_view.show_ending("A", false, 3)
	_scene._show_screen("ending")
	await _capture("v2-p5a-05-ending-a-ru-1600")
	_gs.update_setting("lang", "en")
	_scene._ending_view.show_ending("B", false, 3)
	await _capture("v2-p5a-06-ending-b-en-1600")
	_gs.update_setting("lang", "ru")

	# 7. Book of Signatures tactile ledger (with owned, available & locked states!)
	_gs.profile["meta"]["signatures_avail"] = 2
	_gs.buy_meta_node("brig_1")
	_scene._show_screen("meta")
	await _capture("v2-p5a-07-meta-ledger-ru-1600")

	# 8. Handover confirmation modal 1600x934 RU (z_index strictly above nav bar & tight height!)
	_scene._meta_view.open_handover_confirm()
	await _capture("v2-p5a-08-meta-confirm-ru-1600")
	_require(_scene._meta_view._confirm_overlay.z_index > _scene._nav_panel.z_index, "Handover modal z_index strictly above nav bar")
	var cr1600: Rect2 = _scene._meta_view._confirm_panel.get_global_rect()
	_require(cr1600.position.y >= 12.0 and cr1600.end.y <= 922.0, "Handover modal fits vertically at 1600x934 (y=%.0f..%.0f)" % [cr1600.position.y, cr1600.end.y])

	# 9. Handover confirmation modal 1280x720@150% EN
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "en")
	_scene._meta_view._layout()
	await _capture("v2-p5a-09-meta-confirm-150-en-1280")
	var cr1280: Rect2 = _scene._meta_view._confirm_panel.get_global_rect()
	_require(cr1280.position.y >= 8.0 and cr1280.end.y <= 712.0, "Handover modal fits vertically at 1280x720@150%% EN (y=%.0f..%.0f)" % [cr1280.position.y, cr1280.end.y])

	# 10. Book of Signatures compact 1280x720@150% RU — pinned handover CTA visible without scroll!
	_scene._meta_view.close_confirm()
	_gs.update_setting("lang", "ru")
	_scene._meta_view._layout()
	await _capture("v2-p5a-10-meta-compact-150-ru-1280")
	var cta_r: Rect2 = _scene._meta_view._btn_open_handover.get_global_rect()
	_require(cta_r.end.y <= 720.0 and cta_r.position.y >= 0.0, "Pinned handover CTA visible without scroll at 1280@150%% RU (y=%.0f..%.0f)" % [cta_r.position.y, cta_r.end.y])

	# 11 & 12. Gear & Settings modals cleanly above nav bar (1600x934)
	root.size = Vector2i(1600, 934)
	_gs.update_setting("ui_scale", 1.0)
	_scene._show_screen("gear")
	await _capture("v2-p5a-11-gear-ru-1600")
	_require(_scene._gear_view.z_index > _scene._nav_panel.z_index, "Gear modal above nav bar")
	_gs.update_setting("font_mode", "smooth")
	_gs.update_setting("lang", "en")
	_scene._show_screen("settings")
	await _capture("v2-p5a-12-settings-smooth-en-1600")
	_require(_scene._settings_view.z_index > _scene._nav_panel.z_index, "Settings modal above nav bar")
	_gs.update_setting("font_mode", "pixel")

	# 13 & 14. Desk compact 1280x720@150% RU & EN
	_scene._show_screen("desk")
	root.size = Vector2i(1280, 720)
	_gs.update_setting("ui_scale", 1.5)
	_gs.update_setting("lang", "ru")
	_scene._layout()
	await _capture("v2-p5a-13-desk-150-ru-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 RU")
	_require(_scene._nav_settings.get_global_rect().end.x <= 1280.0, "All 7 nav buttons fit inside 1280px RU")

	_gs.update_setting("lang", "en")
	_scene._layout()
	await _capture("v2-p5a-14-desk-150-en-1280")
	_check_no_overlap(_scene._desk_canvas, _scene._right_panel, "Desk vs RightPanel 1280@150 EN")
	_require(_scene._nav_settings.get_global_rect().end.x <= 1280.0, "All 7 nav buttons fit inside 1280px EN")

	_scene.queue_free()
	_scene = null
	packed = null
	await process_frame
	await process_frame
	var reloaded: Dictionary = root.get_node("V2Save").load_profile()
	_require(String(reloaded["status"]) == "ok", "V2 P5a profile persisted cleanly")

	print("V2 VISUAL SMOKE: %d failures" % _errors.size())
	root.get_node("V2Audio")._exit_tree()
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _errors.is_empty() else 1)

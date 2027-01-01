extends SceneTree

# Real project scene and rendering, CI only. No user save or desktop is touched:
# the workflow runs on a disposable GitHub runner.
var _errors: Array[String] = []
var _scene: Node
var _gs: Node
var _out := "res://ci-screens"

func _init() -> void:
	call_deferred("_run")

func _require(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("FAIL: ", message)

func _capture(name: String) -> void:
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	_require(img != null and not img.is_empty(), "Rendered " + name)
	if img != null and not img.is_empty():
		_require(img.get_width() >= 1280 and img.get_height() >= 720, "Readable capture resolution: " + name)
		_require(img.save_png(_out.path_join(name + ".png")) == OK, "Save screenshot: " + name)

func _tab(name: String, shot: String) -> void:
	_scene._hud._tab_btns[name].pressed.emit()
	await _capture(shot)
	_require(_scene._cur_tab == name, "Navigate: " + name)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	_gs = root.get_node("GameState")
	_gs.wipe_all()
	_gs.data["muted"] = true
	root.get_node("AudioSynth").muted = true
	root.size = Vector2i(2560, 1440)
	_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(_scene)
	await _capture("01-title-ru")
	_scene._title_btn.pressed.emit()
	await _capture("02-desk-ru")
	_require(_gs.in_game and _scene._hud.visible, "Start real game")
	await _tab("777", "03-777-locked-ru")
	await _tab("krsk", "04-krsk-locked-ru")
	await _tab("tree", "05-tree-ru")
	await _tab("catalog", "06-catalog-ru")
	await _tab("settings", "07-settings-ru")
	_gs.set_paused(true)
	await _capture("08-pause-ru")
	_require(_scene._pause_layer.visible, "Pause overlay visible")
	_gs.set_paused(false)

	# Progressed fixture uses actual save import, exercising the live view reset.
	var fixture := {"muted": true, "lang": "ru", "tugriki": 25000000.0,
		"lifetime_tugriki": 42000000.0, "ash": 50000.0, "mist": 200.0,
		"vault_unlocked": true, "selected_tier": 5, "opened_count": 1500,
		"shift": 80, "total_playtime": 6100.0, "shred_queue": 25,
		"shred_heat": 70.0, "krsk_pressure": 87.0,
		"notes": ["n01", "n02", "n03", "n04", "n09", "n13"],
		"catalog": {"dym_002": 4, "dym_003": 2}, "tree": {}}
	for def in DataRegistry.TREE_NODES:
		fixture["tree"][def["id"]] = int(def["max_lv"])
	_require(_gs.import_save(JSON.stringify(fixture)), "Progressed save imported")
	_require(_gs.is_slot_unlocked() and _gs.is_krsk_unlocked(), "Progressed stations available")
	_require(_scene._desk.mask.tier == 5, "Imported parcel tier matches live mask")
	await _tab("desk", "09-desk-late-ru")
	await _tab("777", "10-777-ru")
	await _tab("krsk", "11-krsk-ru")
	await _tab("tree", "12-tree-late-ru")
	await _tab("catalog", "13-catalog-late-ru")
	_scene._catalog.open_with_mode("notes")
	await _capture("14-notes-ru")
	await _tab("desk", "15-final-desk-ru")
	_scene._desk._vault_btn.pressed.emit()
	await _capture("16-ending-ru")
	_require(_scene._ending.visible and _gs.modal_pause, "Ending modal pauses")
	_scene._ending._btn_a.pressed.emit()
	await _capture("17-ending-a-ru")
	_require(_gs.has_ending("a"), "Ending A recorded via button")
	_scene._ending._btn_keep.pressed.emit()
	_scene._desk._vault_btn.pressed.emit()
	_scene._ending._btn_b.pressed.emit()
	await _capture("18-ending-b-ru")
	_require(_gs.has_ending("b"), "Ending B recorded via button")
	_scene._ending._btn_pres.pressed.emit()
	_require(int(_gs.data["prestige"]) == 1 and _scene._desk.mask.tier == 0, "Prestige resets live scene")

	# Smaller desktop, second language, same real UI.
	root.size = Vector2i(1600, 900)
	fixture["lang"] = "en"
	_require(_gs.import_save(JSON.stringify(fixture)), "English save imported")
	await _tab("desk", "19-desk-en")
	await _tab("777", "20-777-en")
	await _tab("krsk", "21-krsk-en")
	await _tab("tree", "22-tree-en")
	await _tab("catalog", "23-catalog-en")
	await _tab("settings", "24-settings-en")
	_scene.queue_free()
	await process_frame
	await process_frame
	print("VISUAL SMOKE: %d failures" % _errors.size())
	quit(0 if _errors.is_empty() else 1)

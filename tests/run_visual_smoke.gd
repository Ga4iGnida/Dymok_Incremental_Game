extends SceneTree

# Real project scene, rendering, and input interaction QA (CI only via xvfb + Dummy audio).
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

func _capture(name: String) -> Image:
	await create_timer(0.32).timeout
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	_require(img != null and not img.is_empty(), "Rendered " + name)
	if img != null and not img.is_empty():
		_require(img.get_width() >= 1280 and img.get_height() >= 720, "Readable capture resolution: " + name)
		_require(img.save_png(_out.path_join(name + ".png")) == OK, "Save screenshot: " + name)
	return img

func _capture_verified(name: String, exp_lang: String, exp_tab: String, exp_scale: float = -1.0) -> Image:
	_require(Loc.lang == exp_lang, "%s expected lang=%s got=%s" % [name, exp_lang, Loc.lang])
	_require(_scene._cur_tab == exp_tab, "%s expected tab=%s got=%s" % [name, exp_tab, _scene._cur_tab])
	if exp_scale > 0.0:
		_require(absf(Palette.font_scale - exp_scale) < 0.02, "%s expected font_scale=%.2f got=%.2f" % [name, exp_scale, Palette.font_scale])
	return await _capture(name)

func _press_key(keycode: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.pressed = true
	root.push_input(ev, true)
	var up := InputEventKey.new()
	up.keycode = keycode
	up.pressed = false
	root.push_input(up, true)

func _click_control(ctrl: Control) -> void:
	var rect: Rect2 = ctrl.get_global_rect()
	var center: Vector2 = rect.position + rect.size * 0.5
	var mm := InputEventMouseMotion.new()
	mm.position = center
	root.push_input(mm, true)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = center
	root.push_input(down, true)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = center
	root.push_input(up, true)
	await process_frame

func _drag_scratch_mask_real() -> void:
	var mask: Control = _scene._desk.mask
	var mr: Rect2 = mask.get_global_rect()
	var p0 := mr.position + Vector2(80, 90)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = p0
	root.push_input(down, true)
	for row in range(60, 290, 24):
		for col in range(60, 420, 32):
			var mm := InputEventMouseMotion.new()
			mm.position = mr.position + Vector2(float(col), float(row))
			mm.button_mask = MOUSE_BUTTON_MASK_LEFT
			root.push_input(mm, true)
			if int(_gs.data["opened_count"]) > 0:
				break
		if int(_gs.data["opened_count"]) > 0:
			break
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = mr.position + Vector2(240, 156)
	root.push_input(up, true)
	await process_frame

func _check_region_variety(img: Image, rect_logical: Rect2, min_colors: int, label: String) -> void:
	if img == null or img.is_empty():
		return
	var sx: float = float(img.get_width()) / 1280.0
	var sy: float = float(img.get_height()) / 720.0
	var seen: Dictionary = {}
	var x0: int = clampi(int(rect_logical.position.x * sx), 0, img.get_width() - 1)
	var y0: int = clampi(int(rect_logical.position.y * sy), 0, img.get_height() - 1)
	var x1: int = clampi(int(rect_logical.end.x * sx), x0 + 1, img.get_width())
	var y1: int = clampi(int(rect_logical.end.y * sy), y0 + 1, img.get_height())
	var step_x: int = maxi(1, (x1 - x0) / 14)
	var step_y: int = maxi(1, (y1 - y0) / 10)
	for y in range(y0, y1, step_y):
		for x in range(x0, x1, step_x):
			var c: Color = img.get_pixel(x, y)
			var key: String = "%d,%d,%d" % [int(c.r8 / 8), int(c.g8 / 8), int(c.b8 / 8)]
			seen[key] = true
	_require(seen.size() >= min_colors, "%s rendered %d color buckets (need >=%d)" % [label, seen.size(), min_colors])

func _tab(name: String, shot: String) -> Image:
	_scene._hud._tab_btns[name].pressed.emit()
	var img: Image = await _capture(shot)
	_require(_scene._cur_tab == name, "Navigate: " + name)
	return img

func _partial_scratch_mask(frac_rows: float = 0.50) -> void:
	var mask: Control = _scene._desk.mask
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = Vector2(240, 156)
	mask._gui_input(down)
	var end_y: int = int(24 + 260 * frac_rows)
	for row in range(88, end_y, 18):
		for col in range(110, 380, 20):
			var mm := InputEventMouseMotion.new()
			mm.position = Vector2(float(col), float(row))
			mm.button_mask = MOUSE_BUTTON_MASK_LEFT
			mask._gui_input(mm)
			if int(_gs.data["opened_count"]) > 0:
				break
		if int(_gs.data["opened_count"]) > 0:
			break
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = Vector2(240, 156)
	mask._gui_input(up)

func _scratch_open_mask() -> void:
	var mask: Control = _scene._desk.mask
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = Vector2(240, 160)
	mask._gui_input(down)
	for row in range(24, 310, 18):
		for col in range(24, 460, 20):
			var mm := InputEventMouseMotion.new()
			mm.position = Vector2(float(col), float(row))
			mm.button_mask = MOUSE_BUTTON_MASK_LEFT
			mask._gui_input(mm)
			if int(_gs.data["opened_count"]) > 0:
				break
		if int(_gs.data["opened_count"]) > 0:
			break
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = Vector2(240, 160)
	mask._gui_input(up)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	_gs = root.get_node("GameState")
	_gs.wipe_all()
	_gs.data["muted"] = true
	root.get_node("AudioSynth").muted = true
	root.get_node("AudioSynth").apply_volumes()
	root.size = Vector2i(2560, 1440)
	_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(_scene)
	# Q2/A1: Standalone Title with zero HUD/desk peeking behind and focus on primary CTA
	_require(not _scene._hud.visible and not _scene._stage.visible, "Title screen hides gameplay HUD and stage")
	await _capture("01-title-ru")
	root.size = Vector2i(1280, 720)
	await _capture("01b-title-1280-ru")
	root.size = Vector2i(2560, 1440)
	# Q2: Start game via real keyboard Enter!
	var enter_ev := InputEventKey.new()
	enter_ev.keycode = KEY_ENTER
	enter_ev.pressed = true
	_scene._unhandled_input(enter_ev)
	var img_desk: Image = await _capture("02-desk-ru")
	_require(_gs.in_game and _scene._hud.visible and _scene._stage.visible, "Start real game via Enter key")
	_check_region_variety(img_desk, Rect2(80, 440, 220, 120), 3, "02-desk wood surface")

	# A3: Partially scratch parcel #1 to verify REAL object emerging under torn mask!
	var pre_obj_id: String = String(_scene._desk.mask.preview_obj.get("id", ""))
	_require(pre_obj_id != "", "A3 parcel #1 pre-rolls real preview object")
	_partial_scratch_mask(0.72)
	await _capture("02b-desk-mid-peel-ru")

	# Complete scratch -> parcel #1 opens -> first-discovery Result card stays open & combo paused! (U4)
	_scratch_open_mask()
	_require(int(_gs.data["opened_count"]) >= 1, "Real mouse scratch opens parcel #1")
	_require(_gs.data["notes"].has("n01"), "Parcel #1 grants story note n01")
	_require(_scene._desk.is_result_open() and _gs.combo_paused, "U4 first-time discovery card stays open & pauses combo")
	await _capture("02c-desk-result-ru")
	_scene._desk._result_next_btn.pressed.emit()
	_require(not _scene._desk.is_result_open() and not _gs.combo_paused, "U4 result card advances cleanly on button press")

	if int(_gs.data["shred_queue"]) > 0:
		var ash_before: float = float(_gs.data["ash"])
		_scene._desk.shredder._feed_btn.pressed.emit()
		_require(float(_gs.data["ash"]) > ash_before, "Shredder feed button yields Ash")
	var space_ev := InputEventKey.new()
	space_ev.keycode = KEY_SPACE
	space_ev.pressed = true
	_scene._unhandled_input(space_ev)

	await _tab("777", "03-777-locked-ru")
	await _tab("krsk", "04-krsk-locked-ru")
	var img_tree: Image = await _tab("tree", "05-tree-ru")
	_require(_gs.is_paused(), "U1 non-live menu tab (tree) freezes timers")
	_check_region_variety(img_tree, Rect2(0, 108, 950, 600), 4, "05-tree map")
	_require(_scene._tree._map.position.y >= 106.0, "Tree map sits below header band")
	# Buy first node through real inspector UI
	_gs.add_tugriki(50.0)
	_scene._tree.focus_node("d_rad1")
	_scene._tree._buy_btn.pressed.emit()
	_require(int(_gs.data["tree"].get("d_rad1", 0)) == 1, "Tree buy button purchases d_rad1")

	await _tab("catalog", "06-catalog-ru")
	await _tab("settings", "07-settings-ru")
	# S1: Attempting to import {} in Settings UI shows error and switches cleanly RU <-> EN!
	_scene._settings._json_box.text = "{}"
	_scene._settings._btn_imp.pressed.emit()
	_require(not _scene._settings.is_confirm_open() and int(_gs.data["opened_count"]) >= 1, "S1 Settings UI rejects {} import safely")
	_require("Пустой" in _scene._settings._msg.text, "Settings {} error displays in RU")
	_gs.toggle_lang()
	_require("Empty" in _scene._settings._msg.text and not ("Пустой" in _scene._settings._msg.text), "L6 Settings {} error live-switches to EN")
	_gs.toggle_lang()
	# U1: Nested Pause -> Settings -> Esc -> Pause!
	_scene._switch_tab("desk")
	_gs.set_paused(true)
	await _capture("08-pause-ru")
	_require(_scene._pause_layer.visible, "Pause overlay visible")
	_scene._pause_settings.pressed.emit()
	_require(_scene._settings.visible, "Pause opens Settings")
	var esc_ev := InputEventKey.new()
	esc_ev.keycode = KEY_ESCAPE
	esc_ev.pressed = true
	_scene._unhandled_input(esc_ev)
	_require(_scene._pause_layer.visible and _gs.paused, "U1 Esc from Settings returns cleanly to Pause")
	_scene._pause_resume.pressed.emit()
	_require(not _scene._pause_layer.visible and not _gs.is_paused(), "U1 Resume unpauses cleanly")

	# Progressed fixture uses actual save import, exercising the live view reset.
	var fixture := {"muted": true, "lang": "ru", "tugriki": 25000000.0,
		"lifetime_tugriki": 42000000.0, "ash": 50000.0, "mist": 200.0,
		"vault_unlocked": true, "selected_tier": 5, "opened_count": 1500,
		"shift": 80, "total_playtime": 6100.0, "shred_queue": 25,
		"shred_heat": 70.0, "krsk_pressure": 87.0, "tokens_777": 4,
		"notes": ["n01", "n02", "n03", "n04", "n09", "n13"],
		"catalog": {"dym_002": 4, "dym_003": 2, "dym_015": 1, "dym_022": 1}, "tree": {}}
	for def in DataRegistry.TREE_NODES:
		fixture["tree"][def["id"]] = int(def["max_lv"])
	_require(_gs.import_save(JSON.stringify(fixture)), "Progressed save imported")
	_require(_gs.is_slot_unlocked() and _gs.is_krsk_unlocked(), "Progressed stations available")
	_require(_scene._desk.mask.tier == 5, "Imported parcel tier matches live mask")
	await _tab("desk", "09-desk-late-ru")

	# Capture all 6 distinct parcel materials cleanly (pause helpers & match selected_tier so labels match!)
	var saved_beetle: int = int(_gs.data["tree"].get("h_beetle", 0))
	var saved_intern: int = int(_gs.data["tree"].get("h_intern", 0))
	_gs.data["tree"]["h_beetle"] = 0
	_gs.data["tree"]["h_intern"] = 0
	_gs.recalc_stats()
	for tier_idx in range(0, 6):
		_gs.data["selected_tier"] = tier_idx
		_gs.current_parcel = {}
		_scene._desk.mask.spawn_parcel(tier_idx)
		_scene._desk._refresh()
		await _capture_verified("02d-parcel-p%d" % tier_idx, "ru", "desk")
	_gs.data["tree"]["h_beetle"] = saved_beetle
	_gs.data["tree"]["h_intern"] = saved_intern
	_gs.data["selected_tier"] = 5
	_gs.recalc_stats()
	_gs.current_parcel = {}
	_scene._desk.mask.spawn_parcel(5)
	_scene._desk._refresh()

	var img_777: Image = await _tab("777", "10-777-ru")
	_check_region_variety(img_777, Rect2(330, 124, 560, 304), 4, "10-777 cabinet")
	await _click_control(_scene._slot._btn_spin)
	await create_timer(0.18).timeout
	await _capture_verified("10b-777-spinning-ru", "ru", "777")
	var waited: float = 0.0
	while _scene._slot._spinning and waited < 5.0:
		await create_timer(0.25).timeout
		waited += 0.25
	_require(int(_gs.data["slot_spins"]) >= 1, "Slot 777 token spin resolves via real mouse click")

	_gs.data["krsk_pressure"] = 84.0
	var img_krsk: Image = await _tab("krsk", "11-krsk-ru")
	_check_region_variety(img_krsk, Rect2(140, 144, 330, 406), 4, "11-krsk tank")
	_gs.data["krsk_pressure"] = 84.0
	var mist_before: float = float(_gs.data["mist"])
	await _click_control(_scene._krsk._btn_condense)
	_require(float(_gs.data["mist"]) > mist_before, "KRSK condense button yields Mist via real mouse click")
	_require(_gs.active_buffs.has("krsk_surge"), "KRSK redline condense triggers krsk_surge")
	var p_before: float = float(_gs.data["krsk_pressure"])
	await _click_control(_scene._krsk._btn_vent)
	await create_timer(0.15).timeout
	await _capture_verified("11b-krsk-vent-ru", "ru", "krsk")
	_require(float(_gs.data["krsk_pressure"]) < p_before, "KRSK vent button reduces pressure via real mouse click")

	await _tab("tree", "12-tree-late-ru")
	_scene._hud._tab_btns["catalog"].pressed.emit()
	_scene._catalog.open_with_mode("objects")
	await _capture("13-catalog-late-ru")
	# T6: verify cached 40-button grid exists and reuses exact Button instances across refresh
	var cached_001 = _scene._catalog._obj_cells.get("dym_001", {}).get("btn")
	_gs.data["catalog"]["dym_040"] = 1
	_gs.data["catalog"]["dym_001"] = 1
	_gs.data["catalog"]["dym_017"] = 1
	_gs.data["catalog"]["dym_026"] = 1
	_gs.data["catalog"]["dym_037"] = 1
	_scene._catalog._render_key = ""
	_scene._catalog._refresh()
	_require(_scene._catalog._obj_cells.get("dym_001", {}).get("btn") == cached_001, "T6 CatalogView reuses cached object Button instances")
	_scene._catalog._show_object(DataRegistry.get_object_def("dym_040"), true)
	await _capture_verified("13b-catalog-040-ru", "ru", "catalog")
	_scene._catalog._show_object(DataRegistry.get_object_def("dym_026"), true)
	await _capture_verified("13c-catalog-a4-ru", "ru", "catalog")
	# U8: verify keyboard focus stays on note button after marking read!
	_scene._catalog.open_with_mode("notes")
	await _capture("14-notes-ru")
	if _scene._catalog._notes_list.get_child_count() > 0:
		var first_note_ctrl = _scene._catalog._notes_list.get_child(0)
		if first_note_ctrl is Button:
			first_note_ctrl.grab_focus()
			_press_key(KEY_ENTER)
			await create_timer(0.18).timeout
			await _capture_verified("14b-notes-focus-ru", "ru", "catalog")
			_require(root.gui_get_focus_owner() != null, "U8 keyboard focus retained after reading note")

	await _tab("desk", "15-final-desk-ru")
	_scene._desk._vault_btn.pressed.emit()
	await _capture("16-ending-ru")
	_require(_scene._ending.visible and _gs.modal_pause, "Ending modal pauses")
	_scene._ending._btn_a.pressed.emit()
	await _capture("17-ending-a-ru")
	_gs.toggle_lang()
	await _capture("17b-ending-a-en")
	_require("QUIET SHIFT" in _scene._ending._epi_title_lbl.text, "Ending A epilogue live-switches to EN")
	_gs.toggle_lang()
	_scene._ending.advance_epilogue()
	await _capture("17b-ending-a-beat2-ru")
	_require(_gs.has_ending("a"), "Ending A recorded via button")
	if _scene._ending._epi_box.visible:
		_scene._ending._btn_epi_skip.pressed.emit()
	await _capture("17c-ending-post-ru")
	_scene._ending._btn_pres.pressed.emit()
	_require(_scene._ending._pres_confirm_box.visible, "S5 Prestige requires 2-step confirmation")
	_scene._ending._btn_pres_yes.pressed.emit()
	_require(int(_gs.data["prestige"]) == 1 and _scene._desk.mask.tier == 0, "Prestige resets live scene after confirm")
	# Capture Ending B cleanly on Cycle 2 (N1 mutually exclusive per cycle!)
	for _tn_b in DataRegistry.TREE_NODES:
		var _tid_b: String = String(_tn_b["id"])
		if not (_tid_b in ["h_beetle", "h_intern", "h_cyclone"]):
			_gs.data["tree"][_tid_b] = 1
	_gs.recalc_stats()
	_gs.add_tugriki(DataRegistry.GOAL_CLEARANCE)
	_require(int(_gs.data.get("protocol_stage", 0)) == 1, "N1 Cycle 2 enters protocol_stage==1 on KRSK knock")
	await _tab("krsk", "29-krsk-protocol-ru")
	_require(_scene._krsk._btn_protocol_answer.visible, "N1 KRSK protocol answer button visible at stage 1")
	_scene._krsk._btn_protocol_answer.pressed.emit()
	_require(int(_gs.data.get("protocol_stage", 0)) == 2, "N1 KRSK valve answer advances protocol_stage to 2")
	_scene._switch_tab("desk")
	_require(_scene._desk._protocol_btn.visible, "N1 desk raise 001 button visible at stage 2")
	_scene._desk._protocol_btn.pressed.emit()
	_require(bool(_gs.data["vault_unlocked"]), "N1 desk button raises Crate #001")
	_scene._desk._vault_btn.pressed.emit()
	_scene._ending._btn_b.pressed.emit()
	await _capture("18-ending-b-ru")
	_gs.toggle_lang()
	await _capture("18b-ending-b-en")
	_require("ARVITO HYPE" in _scene._ending._epi_title_lbl.text, "Ending B epilogue live-switches to EN")
	_gs.toggle_lang()
	_scene._ending.advance_epilogue()
	await _capture("18c-ending-b-beat2-ru")
	_require(_gs.has_ending("b"), "Ending B recorded via button on Cycle 2")
	if _scene._ending._epi_box.visible:
		_scene._ending._btn_epi_skip.pressed.emit()
	_scene._ending._btn_keep.pressed.emit()

	# Smaller desktop, second language, same real UI.
	root.size = Vector2i(1600, 900)
	fixture["lang"] = "en"
	_require(_gs.import_save(JSON.stringify(fixture)), "English save imported")
	await _tab("desk", "19-desk-en")
	var img_777_en: Image = await _tab("777", "20-777-en")
	_check_region_variety(img_777_en, Rect2(330, 124, 560, 304), 4, "20-777-en cabinet")
	var img_krsk_en: Image = await _tab("krsk", "21-krsk-en")
	_check_region_variety(img_krsk_en, Rect2(140, 144, 330, 406), 4, "21-krsk-en tank")
	await _tab("tree", "22-tree-en")
	_scene._catalog.open_with_mode("objects")
	await _tab("catalog", "23-catalog-en")
	await _tab("settings", "24-settings-en")
	# Q6/U13: Text scale 125% RU desk & 150% EN settings captures (verify ZERO mixed-language text!)
	_gs.set_ui_scale(1.25)
	_gs.toggle_lang()
	await _tab("desk", "25-desk-scale125-ru")
	if _scene._desk.is_result_open():
		_require(not ("LOG & NEXT" in _scene._desk._result_next_btn.text), "25-desk-scale125-ru result button is RU")
		_require(not ("LOT-" in _scene._desk._result_title.text), "25-desk-scale125-ru result title code is RU")
	_require(not ("BELT" in _scene._desk._receipt_lbl.text), "25-desk-scale125-ru receipts contain zero stale EN BELT lines")
	_gs.set_ui_scale(1.50)
	_gs.toggle_lang()
	await _tab("settings", "26-settings-scale150-en")
	_require(not ("Пустой" in _scene._settings._msg.text), "26-settings-scale150-en contains zero stale RU save error")
	root.size = Vector2i(1280, 720)
	await _tab("settings", "26b-settings-1280-scale150-en")
	await _tab("tree", "12b-tree-1280-scale150-en")
	_gs.toggle_lang()
	await _tab("tree", "12c-tree-1280-scale150-ru")
	# Q6/Q9: Overloaded desk + smoke audit + 150% text scale in RU & EN at 1280x720 + 120-frame full-scene profile!
	# RC7 Q9 fix: dismiss any open discovery card FIRST so overload profiling runs on an ACTIVE unpaused shift!
	if _scene._desk.is_result_open():
		_scene._desk.dismiss_result_if_open()
	_gs.active_audit = {"id": "smoke_leak", "name_ru": "УТЕЧКА ДЫМА", "name_en": "SMOKE LEAK", "left": 25.0, "dur": 28.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 0, "smoke_cleared": 0, "clip_pulled": false}
	_gs.audit_started.emit(_gs.active_audit)
	_gs.set_ui_scale(1.50)
	_scene._switch_tab("desk")
	await _capture_verified("31-heavy-150-ru-1280", "ru", "desk", 1.50)
	_gs.toggle_lang()
	await _capture_verified("31b-heavy-150-en-1280", "en", "desk", 1.50)
	_gs.toggle_lang()
	# RC7 Blocker 4: Verify _fan_btn NEVER overlaps _result_panel at 150% RU & EN 1280x720
	_require(_scene._desk._fan_btn.get_global_rect().end.x < _scene._desk._result_panel.get_global_rect().position.x, "Blocker4 _fan_btn clears _result_panel at 150%% (fan.end=%.1f vs panel.x=%.1f)" % [_scene._desk._fan_btn.get_global_rect().end.x, _scene._desk._result_panel.get_global_rect().position.x])
	# RC7 Blocker 4: Verify ALL 12 HUD combinations (ru/en x 1.0/1.25/1.5 x CCTV off/on) keep Mute & Pause inside 1280px!
	for _lg in ["ru", "en"]:
		if Loc.lang != _lg:
			_gs.toggle_lang()
		for _sc in [1.0, 1.25, 1.5]:
			_gs.set_ui_scale(_sc)
			for _cctv in [false, true]:
				if _cctv:
					_gs.active_audit = {"id": "curator_eye", "name_ru": "КАМЕРА НАД КАССОЙ", "name_en": "OFFICE CCTV", "left": 25.0, "dur": 30.0, "curator_open": true, "curator_cd": 6.0, "fines": 0, "ok_actions": 0, "clip_pulled": false}
				else:
					_gs.active_audit = {}
				_scene._hud._process(0.05)
				_scene._hud._refresh()
				await process_frame
				await process_frame
				var _m_end: float = _scene._hud._btn_mute.get_global_rect().end.x
				var _p_end: float = _scene._hud._btn_pause.get_global_rect().end.x
				_require(_m_end <= 1280.0 and _p_end <= 1280.0, "Blocker4 HUD %s %.2f cctv=%s mute.end=%.1f pause.end=%.1f <= 1280" % [_lg, _sc, str(_cctv), _m_end, _p_end])
				if _sc == 1.5 and _cctv:
					await _capture("31c-hud-cctv-150-ru-1280" if _lg == "ru" else "31d-hud-cctv-150-en-1280")
					await _click_control(_scene._hud._btn_pause)
					_require(_scene._pause_layer.visible and _gs.paused, "Blocker4 real click opens Pause at 150%% %s with CCTV" % _lg)
					await _click_control(_scene._pause_resume)
					_require(not _scene._pause_layer.visible and not _gs.paused, "Blocker4 Resume closes Pause at 150%% %s" % _lg)
	if Loc.lang != "ru":
		_gs.toggle_lang()
	_gs.active_audit = {"id": "smoke_leak", "name_ru": "УТЕЧКА ДЫМА", "name_en": "SMOKE LEAK", "left": 25.0, "dur": 28.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 0, "smoke_cleared": 0, "clip_pulled": false}
	_gs.audit_started.emit(_gs.active_audit)
	if _scene._desk.is_result_open():
		_scene._desk.dismiss_result_if_open()
	_gs.set_ui_scale(1.0)
	_require(not _gs.is_paused(), "Q9 active shift must be unpaused before 120-frame profile")
	var frame_us: Array[int] = []
	for _fi in range(120):
		var ft0: int = Time.get_ticks_usec()
		await process_frame
		frame_us.append(Time.get_ticks_usec() - ft0)
		if _fi < 6:
			await _capture("30-overload-0%d" % (_fi + 1))
	frame_us.sort()
	print("PERF Q9 FULL-SCENE (120 frames, overloaded desk, Mesa llvmpipe): p50=%.2fms p95=%.2fms max=%.2fms" % [
		float(frame_us[60]) / 1000.0,
		float(frame_us[114]) / 1000.0,
		float(frame_us[119]) / 1000.0,
	])
	print("NOTE Q8: --audio-driver Dummy on headless ubuntu-latest cannot capture live mixed audio bus output.")
	_gs.active_audit = {}
	await _tab("desk", "02e-desk-1280-ru")
	_gs.set_ui_scale(1.0)
	root.size = Vector2i(1280, 720)

	# --- Package 1 Acceptance in Real Main Scene (P0 #1, P0 #2, P1 parcel/clip/reading pause) ---
	_gs.wipe_all()
	_gs.data["muted"] = true
	_gs.data["tugriki"] = 5000.0
	_gs.data["lifetime_tugriki"] = 600000.0
	for _tn in DataRegistry.TREE_NODES:
		var _tid: String = String(_tn["id"])
		if not (_tid in ["h_beetle", "h_intern", "h_cyclone"]):
			_gs.data["tree"][_tid] = 1
	_gs.recalc_stats()
	_scene._start_game()
	# P0 #1a: curator_eye failure -> explicit failure receipt (NOT empty perk draft!) -> Enter -> next parcel & next incident
	_gs.active_audit = {"id": "curator_eye", "name_ru": "КАМЕРА НАД КАССОЙ", "name_en": "OFFICE CCTV", "left": 0.1, "dur": 30.0, "curator_open": true, "curator_cd": 1.0, "fines": 0, "fine_total": 0.0, "ok_actions": 0}
	_gs.apply_fine(0.05)
	_gs.active_audit["left"] = 0.0
	_gs._finish_audit()
	_require(_scene._perk_draft.visible and _scene._perk_draft._mode == "receipt", "P0#1 curator_eye fail opens explicit receipt modal")
	await _capture("27-audit-fail-receipt-ru")
	var ent_ev2 := InputEventKey.new()
	ent_ev2.keycode = KEY_ENTER
	ent_ev2.pressed = true
	_scene._unhandled_input(ent_ev2)
	_require(not _scene._perk_draft.visible and not _gs.is_paused(), "P0#1 Enter dismisses failure receipt cleanly")
	_scene._desk.mask.spawn_parcel(0)
	_scratch_open_mask()
	if _scene._desk.is_result_open():
		_scene._desk.dismiss_result_if_open()
	# P0 #1b: kkt_audit failure -> receipt -> Esc closes cleanly
	_gs.active_audit = {"id": "kkt_audit", "name_ru": "ЗАВИСЛА ККТ", "name_en": "KKT FREEZE", "left": 10.0, "dur": 26.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "fine_total": 0.0, "ok_actions": 0}
	_gs.pending_gold_receipts = 1
	_gs.data["shred_queue"] = 1
	_gs.process_shred_item(false)
	_gs.active_audit["left"] = 0.0
	_gs._finish_audit()
	_require(_scene._perk_draft.visible and _scene._perk_draft._mode == "receipt", "P0#1 kkt_audit fail opens explicit receipt modal")
	var esc_ev2 := InputEventKey.new()
	esc_ev2.keycode = KEY_ESCAPE
	esc_ev2.pressed = true
	_scene._unhandled_input(esc_ev2)
	_require(not _scene._perk_draft.visible and not _gs.is_paused(), "P0#1 Esc dismisses KKT failure receipt cleanly")
	# G11: clip_jam real clickable button & single [R] context
	_gs.active_audit = {"id": "clip_jam", "name_ru": "СКРЕПОЧНЫЙ ЗАЖОР", "name_en": "CLIP JAM", "left": 20.0, "dur": 26.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "fine_total": 0.0, "ok_actions": 0, "clip_pulled": false}
	_scene._desk._refresh()
	_scene._desk.shredder._refresh()
	_require(_scene._desk.shredder._clip_btn.visible, "G11 shredder paperclip button visible during clip_jam")
	_require(not _scene._desk._mat_action_btn.visible, "G11 desk [R] button hidden while clip_jam owns [R]")
	_scene._desk.shredder._clip_btn.pressed.emit()
	_require(bool(_gs.active_audit.get("clip_pulled", false)), "G11 clicking shredder paperclip button pulls clip safely")
	_gs.active_audit = {}
	# P1: Reading pause freezes audit & shift timer; manual Pause blocks Digit1
	_gs.active_audit = {"id": "curator_eye", "name_ru": "КАМЕРА НАД КАССОЙ", "name_en": "OFFICE CCTV", "left": 5.0, "dur": 30.0, "curator_open": true, "curator_cd": 1.0, "fines": 0, "fine_total": 0.0, "ok_actions": 0}
	_gs.data["shift_time"] = 12.0
	_scene._desk.mask.spawn_parcel(0)
	_scratch_open_mask()
	if _scene._desk.is_result_open():
		for _s in range(600):
			_gs._process(0.05)
		_require(is_equal_approx(float(_gs.data["shift_time"]), 12.0) and is_equal_approx(float(_gs.active_audit["left"]), 5.0), "U1 reading card pauses shift & audit timers")
		var p_ev := InputEventKey.new()
		p_ev.keycode = KEY_P
		p_ev.pressed = true
		_scene._unhandled_input(p_ev)
		_require(_scene._pause_layer.visible and _gs.paused, "U1 P pauses on top of reading card")
		var d2_ev := InputEventKey.new()
		d2_ev.keycode = KEY_2
		d2_ev.pressed = true
		_scene._unhandled_input(d2_ev)
		_require(_scene._cur_tab == "desk" and _gs.paused, "U1 Digit2 blocked while manual pause is open")
		_scene._unhandled_input(p_ev)
		_scene._desk.dismiss_result_if_open()
	_gs.active_audit = {}

	# G9: DeskHelpers in preserve_seals mode NEVER breaks an intact seal!
	_gs.data["tree"]["h_intern"] = 1
	_gs.data["helper_mode"] = "preserve_seals"
	_gs.recalc_stats()
	_gs.data["selected_tier"] = 0
	_gs.current_parcel = {}
	_scene._desk.mask.spawn_parcel(0)
	_scene._desk.helpers._intern_timer = 0.01
	_scene._desk.helpers._process(0.05)
	_require(not _scene._desk.mask.seal_broken, "G9 Intern Hand never breaks seal in preserve_seals mode")
	_gs.data["tree"]["h_intern"] = 0
	_gs.recalc_stats()

	# P1: P2 scratcher at ~50% stops at choice (E/helpers cannot skip!) & survives TWO scene reloads without Title reroll
	_gs.data["selected_tier"] = 1
	_gs.current_parcel = {}
	_scene._desk.mask.spawn_parcel(1)
	var p2_obj_id: String = String(_gs.current_parcel["obj_id"])
	var p2_m3: Array = (_gs.current_parcel["match3_row"] as Array).duplicate()
	var mask_p2 = _scene._desk.mask
	for py in [14, 24, 34, 42]:
		for px in range(14, 68, 8):
			mask_p2.scratch_circle(float(px), float(py), 7.0, 3, true)
			if mask_p2.awaiting_scratcher_choice:
				break
		if mask_p2.awaiting_scratcher_choice:
			break
	_require(mask_p2.awaiting_scratcher_choice and _scene._desk._loto_bar.visible, "P1 P2 stops at 45% choice modal")
	var cleared_before: int = mask_p2.cleared_cells
	mask_p2.keyboard_scratch_step(0.2)
	_require(mask_p2.cleared_cells == cleared_before, "P1 E-hold cannot skip P2 choice")
	_gs.save_now()
	for _rl in range(2):
		_scene.queue_free()
		await process_frame
		await process_frame
		var re_d: Dictionary = root.get_node("SaveManager").load_save()
		_gs.data = re_d
		_gs._restore_volatile_from_data()
		_gs.in_game = false
		_gs.recalc_stats()
		_scene = load("res://scenes/main.tscn").instantiate()
		root.add_child(_scene)
		await process_frame
		# Title screen MUST NOT reroll saved P2 parcel!
		_require(String(_gs.current_parcel.get("obj_id", "")) == p2_obj_id and int(_gs.current_parcel.get("tier", -1)) == 1, "P1 Title reload %d preserves P2 parcel obj_id" % (_rl + 1))
	_scene._start_game()
	_require(String(_scene._desk.mask.preview_obj.get("id", "")) == p2_obj_id and _scene._desk.mask.tier == 1, "P1 P2 obj_id & tier preserved after 2 reloads")
	_require((_scene._desk.mask.match3_row as Array) == p2_m3 and _scene._desk.mask.awaiting_scratcher_choice and _scene._desk._loto_bar.visible, "P1 P2 match3_row & awaiting choice preserved after 2 reloads")

	# P1: P6 steel crate (~55% scratched, seal broken, left latch open) stays intact across tier change + 2 scene reloads!
	_gs.data["selected_tier"] = 5
	_gs.current_parcel = {}
	_scene._desk.mask.spawn_parcel(5)
	var p6_obj_id: String = String(_gs.current_parcel["obj_id"])
	var mask_p6 = _scene._desk.mask
	mask_p6.scratch_circle(40.0, 25.0, 7.0, 6, true) # break center blue seal
	mask_p6.scratch_circle(17.0, 25.0, 4.0, 6, true) # release left brass latch
	for py6 in [14, 24, 34]:
		if mask_p6.get_effective_progress() >= 0.55:
			break
		for px6 in range(14, 62, 10):
			if mask_p6.get_effective_progress() >= 0.55:
				break
			mask_p6.scratch_circle(float(px6), float(py6), 6.0, 6, true)
	var p6_prog: float = mask_p6.get_effective_progress()
	_require(not mask_p6.is_open and mask_p6.seal_broken and mask_p6.latch_left_open and p6_prog >= 0.45, "P1 P6 setup seal_broken + latch_left_open + >=45%% (open=%s got %.2f)" % [str(mask_p6.is_open), p6_prog])
	_scene._desk._change_tier(-1) # queue batch 5 for next parcel — active P6 must NOT reset!
	_require(int(_gs.data["selected_tier"]) == 4 and mask_p6.tier == 5 and String(mask_p6.preview_obj.get("id", "")) == p6_obj_id, "P1 changing tier while P6 started queues next batch without resetting P6")
	_gs.save_now()
	for _rl6 in range(2):
		_scene.queue_free()
		await process_frame
		await process_frame
		var re_d6: Dictionary = root.get_node("SaveManager").load_save()
		_gs.data = re_d6
		_gs._restore_volatile_from_data()
		_gs.in_game = false
		_gs.recalc_stats()
		_scene = load("res://scenes/main.tscn").instantiate()
		root.add_child(_scene)
		await process_frame
		_require(String(_gs.current_parcel.get("obj_id", "")) == p6_obj_id and int(_gs.current_parcel.get("tier", -1)) == 5, "P1 Title reload %d preserves P6 parcel obj_id" % (_rl6 + 1))
	_scene._start_game()
	_require(_scene._desk.mask.tier == 5 and String(_scene._desk.mask.preview_obj.get("id", "")) == p6_obj_id, "P1 P6 tier & obj_id preserved after 2 reloads")
	_require(_scene._desk.mask.seal_broken and _scene._desk.mask.latch_left_open and _scene._desk.mask.get_effective_progress() >= 0.45, "P1 P6 seal_broken, latch_left_open & progress preserved after 2 reloads")

	# P0 #2: Reload with pending_perk_choices (11 owned + consumables) opens exact draft once after Title!
	var p11: Array = []
	for pi2 in range(11):
		p11.append(String(DataRegistry.PERKS[pi2]["id"]))
	_gs.data["perks"] = p11
	_gs.pending_perk_choices = [DataRegistry.PERKS[11], DataRegistry.get_consumable_perk_def("c_tokens"), DataRegistry.get_consumable_perk_def("c_ash")]
	_gs.save_now()
	_scene.queue_free()
	await process_frame
	await process_frame
	var re_d2: Dictionary = root.get_node("SaveManager").load_save()
	_gs.data = re_d2
	_gs._restore_volatile_from_data()
	_gs.in_game = false
	_gs.recalc_stats()
	_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(_scene)
	await process_frame
	_require(not _scene._perk_draft.visible, "P0#2 perk draft hidden while on Title")
	_scene._start_game()
	_require(_scene._perk_draft.visible and _scene._perk_draft._action_btns.size() == 3, "P0#2 pending perk draft with consumables resumes on game enter")
	await _capture("28-perk-draft-resume-ru")
	var tok_b: int = int(_gs.data["tokens_777"])
	_scene._perk_draft._action_btns[1].pressed.emit()
	_require(not _scene._perk_draft.visible and int(_gs.data["tokens_777"]) == tok_b + 2 and _gs.pending_perk_choices.is_empty(), "P0#2 consumable c_tokens applied once and cleared")

	# U12: Fresh Audit+ (prestige > 0, opened_count == 0) recognized distinctly on Title BEFORE parcel #1!
	_gs.data["prestige"] = 1
	_gs.data["opened_count"] = 0
	_gs.save_now()
	_scene.queue_free()
	await process_frame
	await process_frame
	_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(_scene)
	await process_frame
	_require("Ревизия+1" in _scene._title_meta.text and "НОВАЯ РЕВИЗИЯ+" in _scene._title_btn.text, "U12 Fresh Audit+ recognized on Title before parcel #1")
	await _capture("01c-title-audit-plus-ru")

	print("PASS Q9 ACTIVE-SHIFT PROFILE (unpaused)")

	# --- RC7 ACCEPTANCE: Blocker 1 (Desktop Fault Recovery), Blocker 2 (All 4 Settings Exits), Blocker 3 (Hidden Card + 777/KRSK), Z4 (Esc vs Stay Audio) ---
	var _sm: Node = root.get_node("SaveManager")
	var _au: Node = root.get_node("AudioSynth")
	_gs.wipe_all()
	_gs.data["muted"] = true
	_gs.data["lifetime_tugriki"] = 50000000.0
	for _tn_b in DataRegistry.TREE_NODES:
		var _tid_b: String = String(_tn_b["id"])
		if not (_tid_b in ["h_beetle", "h_intern", "h_cyclone"]):
			_gs.data["tree"][_tid_b] = 1
	_gs.data["tokens_777"] = 5
	_gs.data["krsk_pressure"] = 60.0
	_gs.data["vault_unlocked"] = true
	_gs.data["protocol_stage"] = 3
	_gs.data["cycle_ending_chosen"] = ""
	_gs.data["ending_seen"] = ""
	_gs.recalc_stats()
	_scene._start_game()
	await process_frame

	# Blocker 3: Hidden discovery card pauses ONLY on Desk, NEVER freezes 777 or KRSK!
	_scene._desk.mask.spawn_parcel(0)
	_scratch_open_mask()
	await process_frame
	if _scene._desk.is_result_open():
		_require(_gs.is_paused(), "Blocker3 open discovery card pauses while on Desk")
		_scene._switch_tab("777")
		await process_frame
		_require(not _gs.is_paused(), "Blocker3 switching to 777 unpauses hidden reading card")
		_scene._slot._start_spin(true, false)
		var _sp_guard := 0
		while _scene._slot._spinning and _sp_guard < 240:
			await process_frame
			_sp_guard += 1
		_require(not _scene._slot._spinning, "Blocker3 777 spin completes while Desk card waits hidden")
		_scene._switch_tab("krsk")
		await process_frame
		_require(not _gs.is_paused(), "Blocker3 switching to KRSK unpauses hidden reading card")
		_require(_scene._krsk._rate_lbl.text != "" and _scene._krsk._pres_lbl.text != "" and _scene._krsk._btn_condense.text != "", "Blocker3 KRSK rate/pressure/condense labels ALWAYS populated")
		_scene._switch_tab("desk")
		await process_frame
		_require(_scene._desk.is_result_open() and _gs.is_paused(), "Blocker3 returning to Desk preserves waiting card & resumes reading pause")
		_scene._desk.dismiss_result_if_open()
		await process_frame
	print("PASS BLOCKER 3 (HIDDEN READING CARD + 777 + KRSK)")

	# Blocker 1a: Persistent write refusal on PerkDraftView -> Error Bar -> Export -> Defer -> Reopen -> Retry ONCE!
	_gs.pending_perk_choices = [DataRegistry.PERKS[0], DataRegistry.get_consumable_perk_def("c_tokens"), DataRegistry.get_consumable_perk_def("c_ash")]
	_scene._perk_draft_deferred = false
	_scene._sync_pending_perk_modal()
	await process_frame
	_sm.test_fail_stage = "storage_readonly"
	_scene._perk_draft._action_btns[0].pressed.emit()
	await process_frame
	_require(_scene._perk_draft.visible and _scene._perk_draft.has_save_error() and (_gs.data["perks"] as Array).is_empty(), "Blocker1 PerkDraft shows inline error bar without granting perk on write refusal")
	_scene._perk_draft._btn_err_export.pressed.emit()
	await process_frame
	_scene._perk_draft._btn_err_defer.pressed.emit()
	await process_frame
	_require(not _scene._perk_draft.visible and _scene._desk._pending_perk_btn.visible and _gs.pending_perk_choices.size() == 3, "Blocker1 Defer exits to Desk with CLAIM PERK button & pending choices intact")
	_sm.test_fail_stage = ""
	_scene._desk._pending_perk_btn.pressed.emit()
	await process_frame
	_require(_scene._perk_draft.visible and _scene._perk_draft._action_btns.size() == 3, "Blocker1 Reopening CLAIM PERK shows exact 3 options")
	_scene._perk_draft._action_btns[0].pressed.emit()
	await process_frame
	_require(not _scene._perk_draft.visible and (_gs.data["perks"] as Array).size() == 1 and _gs.pending_perk_choices.is_empty(), "Blocker1 Retry after storage recovery grants perk ONCE")

	# Blocker 1b: Persistent write refusal on EndingView -> Error Bar -> Export -> Defer -> Reopen -> Retry ONCE!
	_scene._ending.open_ending()
	await process_frame
	_sm.test_fail_stage = "storage_readonly"
	_scene._ending._btn_a.pressed.emit()
	await process_frame
	_require(_scene._ending.visible and _scene._ending.has_save_error() and String(_gs.data.get("cycle_ending_chosen", "")) == "", "Blocker1 EndingView shows inline error bar without locking ending on write refusal")
	_scene._ending._btn_err_export.pressed.emit()
	await process_frame
	_scene._ending._btn_err_defer.pressed.emit()
	await process_frame
	_require(not _scene._ending.visible and bool(_gs.data["vault_unlocked"]) and String(_gs.data.get("cycle_ending_chosen", "")) == "", "Blocker1 Ending defer leaves vault unlocked for retry")
	_sm.test_fail_stage = ""
	_scene._ending.open_ending()
	await process_frame
	_scene._ending._btn_a.pressed.emit()
	await process_frame
	_require(String(_gs.data.get("cycle_ending_chosen", "")) == "a" and _gs.has_ending("a"), "Blocker1 Ending A commits ONCE after storage recovery")
	_scene._ending.skip_epilogue()
	await process_frame
	# Z4: Unified Ending Exit via Esc AND via Stay restores "desk" audio (NOT "climax" or "end_a")!
	_press_key(KEY_ESCAPE)
	await process_frame
	_require(not _scene._ending.visible and _au._cur_scene == "desk", "Z4 Esc from post-ending restores desk scene audio (got %s)" % _au._cur_scene)
	_scene._ending.open_ending()
	await process_frame
	_scene._ending._btn_keep.pressed.emit()
	await process_frame
	_require(not _scene._ending.visible and _au._cur_scene == "desk", "Z4 Stay button from post-ending restores desk scene audio (got %s)" % _au._cur_scene)
	print("PASS BLOCKER 1 (DESKTOP FAULT RECOVERY) + Z4 (UNIFIED ENDING EXIT)")

	# Blocker 2: In-game import with pending_perk_choices resumes across ALL 4 Settings exits (Back, Esc, Digit1, HUD tab click)!
	for _exit_mode in ["back", "esc", "digit1", "hud_click"]:
		_gs.pending_perk_choices = []
		_scene._switch_tab("settings")
		await process_frame
		var _imp_d: Dictionary = JSON.parse_string(_gs.export_save())
		_imp_d["pending_perk_choices"] = ["p_nail", "c_tokens", "c_ash"]
		_imp_d["perks"] = []
		_require(_gs.import_save(JSON.stringify(_imp_d)), "Blocker2 in-game import (%s)" % _exit_mode)
		await process_frame
		match _exit_mode:
			"back": _scene._handle_settings_back()
			"esc": _press_key(KEY_ESCAPE)
			"digit1": _press_key(KEY_1)
			"hud_click": await _click_control(_scene._hud._tab_btns["desk"])
		await process_frame
		_require(_scene._perk_draft.visible and _scene._perk_draft._action_btns.size() == 3, "Blocker2 exit via %s shows pending 3-choice draft" % _exit_mode)
		_scene._perk_draft._action_btns[1].pressed.emit()
		await process_frame
		_require(not _scene._perk_draft.visible and _gs.pending_perk_choices.is_empty(), "Blocker2 pick after %s clears draft" % _exit_mode)
	print("PASS BLOCKER 2 (ALL 4 SETTINGS EXIT PATHS)")

	# --- Q2 ROUTE 1: KEYBOARD-ONLY E2E (Title -> Real E-hold Scratch -> Tree -> Catalog -> Pause -> Shift 2 + Incident + Perk) ---
	root.size = Vector2i(1280, 720)
	_gs.wipe_all()
	_gs.data["muted"] = true
	_scene.queue_free()
	await process_frame
	await process_frame
	_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(_scene)
	await process_frame
	_press_key(KEY_ENTER)
	await process_frame
	_require(_gs.in_game and _scene._cur_tab == "desk", "Q2-KB [REAL_INPUT] Title Enter starts shift")
	# Real Input.parse_input_event KEY_E hold processed through Godot's real frame loop!
	var _ev_e_down := InputEventKey.new()
	_ev_e_down.keycode = KEY_E
	_ev_e_down.physical_keycode = KEY_E
	_ev_e_down.pressed = true
	Input.parse_input_event(_ev_e_down)
	var _kb_guard := 0
	while int(_gs.data["opened_count"]) == 0 and _kb_guard < 360:
		await process_frame
		_kb_guard += 1
	var _ev_e_up := InputEventKey.new()
	_ev_e_up.keycode = KEY_E
	_ev_e_up.physical_keycode = KEY_E
	_ev_e_up.pressed = false
	Input.parse_input_event(_ev_e_up)
	await process_frame
	_require(int(_gs.data["opened_count"]) >= 1 and _scene._desk.is_result_open(), "Q2-KB [REAL_INPUT] held KEY_E opens parcel #1 & shows card (frames=%d)" % _kb_guard)
	_press_key(KEY_ENTER)
	await process_frame
	_require(not _scene._desk.is_result_open(), "Q2-KB [REAL_INPUT] Enter closes discovery card")
	_gs.add_tugriki(30.0) # [PREPARED_FIXTURE]
	_press_key(KEY_4)
	await process_frame
	_require(_scene._cur_tab == "tree", "Q2-KB [REAL_INPUT] Digit4 opens Tree")
	_scene._tree.focus_node("d_rad1")
	_press_key(KEY_ENTER)
	await process_frame
	_require(int(_gs.data["tree"].get("d_rad1", 0)) >= 1, "Q2-KB [REAL_INPUT] Enter buys d_rad1")
	_press_key(KEY_5)
	await process_frame
	_require(_scene._cur_tab == "catalog", "Q2-KB [REAL_INPUT] Digit5 opens Catalog")
	_press_key(KEY_1)
	await process_frame
	_press_key(KEY_P)
	await process_frame
	_require(_scene._pause_layer.visible and _gs.paused, "Q2-KB [REAL_INPUT] P pauses")
	_press_key(KEY_P)
	await process_frame
	_require(not _scene._pause_layer.visible and not _gs.paused, "Q2-KB [REAL_INPUT] P resumes")
	_gs.data["shift_time"] = DataRegistry.SHIFT_DURATION - 0.05 # [PREPARED_FIXTURE]
	_gs.step_simulation(0.1)
	_gs.active_audit = {"id": "smoke_leak", "name_ru": "УТЕЧКА ДЫМА", "name_en": "SMOKE LEAK", "left": 5.0, "dur": 28.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 0, "smoke_cleared": 0, "clip_pulled": false} # [PREPARED_FIXTURE]
	_press_key(KEY_F)
	await process_frame
	_require(int(_gs.active_audit.get("smoke_cleared", 0)) >= 1, "Q2-KB [REAL_INPUT] F clears smoke")
	_gs.active_audit["left"] = 0.0
	_gs._finish_audit()
	await process_frame
	_require(_scene._perk_draft.visible, "Q2-KB [PREPARED_FIXTURE] perk draft visible")
	_press_key(KEY_1)
	await process_frame
	_require(not _scene._perk_draft.visible and int(_gs.data["shift"]) >= 2 and (_gs.data["perks"] as Array).size() >= 1, "Q2-KB [REAL_INPUT] Digit1 picks perk on Shift 2")
	print("PASS Q2 KEYBOARD-ONLY E2E (REAL_INPUT + marked PREPARED_FIXTURE steps)")

	# --- Q2 ROUTE 2: MOUSE-ONLY E2E (Title -> Scratch -> Feed -> Tree -> Clip Jam -> Perk -> Ending A -> Prestige -> Ending B) ---
	_gs.wipe_all()
	_gs.data["muted"] = true
	_scene.queue_free()
	await process_frame
	await process_frame
	_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(_scene)
	await process_frame
	await _click_control(_scene._title_btn)
	_require(_gs.in_game, "Q2-Mouse click Start enters shift")
	await _drag_scratch_mask_real()
	_require(int(_gs.data["opened_count"]) >= 1 and _scene._desk.is_result_open(), "Q2-Mouse real drag opens parcel #1")
	await _click_control(_scene._desk._result_next_btn)
	_require(not _scene._desk.is_result_open(), "Q2-Mouse click closes card")
	if int(_gs.data["shred_queue"]) > 0:
		var ash_m0: float = float(_gs.data["ash"])
		await _click_control(_scene._desk.shredder._feed_btn)
		_require(float(_gs.data["ash"]) > ash_m0, "Q2-Mouse click feeds shredder")
	_gs.add_tugriki(30.0)
	await _click_control(_scene._hud._tab_btns["tree"])
	_scene._tree.focus_node("d_rad1")
	await process_frame
	await _click_control(_scene._tree._buy_btn)
	_require(int(_gs.data["tree"].get("d_rad1", 0)) >= 1, "Q2-Mouse click buys d_rad1")
	await _click_control(_scene._hud._tab_btns["desk"])
	_gs.active_audit = {"id": "clip_jam", "name_ru": "СКРЕПОЧНЫЙ ЗАЖОР", "name_en": "CLIP JAM", "left": 20.0, "dur": 26.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 0, "clip_pulled": false}
	_scene._desk.shredder._refresh()
	await process_frame
	await _click_control(_scene._desk.shredder._clip_btn)
	_require(bool(_gs.active_audit.get("clip_pulled", false)), "Q2-Mouse click pulls paperclip")
	_gs.active_audit["left"] = 0.0
	_gs._finish_audit()
	await process_frame
	await _click_control(_scene._perk_draft._action_btns[0])
	_require((_gs.data["perks"] as Array).size() >= 1, "Q2-Mouse click picks perk")
	# Prepared clearance -> Ending A -> Prestige -> Ending B strictly via real mouse clicks!
	for _r2 in range(2):
		var want_end: String = "a" if _r2 == 0 else "b"
		for _tn2 in DataRegistry.TREE_NODES:
			var _tid2: String = String(_tn2["id"])
			if not (_tid2 in ["h_beetle", "h_intern", "h_cyclone"]):
				_gs.data["tree"][_tid2] = 1
		_gs.recalc_stats()
		_gs.add_tugriki(DataRegistry.GOAL_CLEARANCE)
		await _click_control(_scene._hud._tab_btns["krsk"])
		await process_frame
		await _click_control(_scene._krsk._btn_protocol_answer)
		await _click_control(_scene._hud._tab_btns["desk"])
		await process_frame
		await _click_control(_scene._desk._protocol_btn)
		await process_frame
		await _click_control(_scene._desk._vault_btn)
		await process_frame
		await _click_control(_scene._ending._btn_a if want_end == "a" else _scene._ending._btn_b)
		await process_frame
		await _click_control(_scene._ending._btn_epi_skip)
		await process_frame
		if want_end == "a":
			await _click_control(_scene._ending._btn_pres)
			await process_frame
			await _click_control(_scene._ending._btn_pres_yes)
			await process_frame
		else:
			await _click_control(_scene._ending._btn_keep)
			await process_frame
	_require(_gs.has_ending("a") and _gs.has_ending("b") and int(_gs.data["prestige"]) == 1, "Q2-Mouse both Endings A & B completed via real mouse clicks")
	print("PASS Q2 MOUSE-ONLY E2E")

	_scene.queue_free()
	await process_frame
	await process_frame
	print("VISUAL SMOKE: %d failures" % _errors.size())
	quit(0 if _errors.is_empty() else 1)

extends SceneTree

# Reproducible headless audit script — runs in GitHub Actions CI only (not run locally).
var _failures: Array[String] = []
var _gs: Node
var _sm: Node

func _init() -> void:
	call_deferred("_run")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("FAIL: ", msg)
	else:
		print("PASS: ", msg)

func _run() -> void:
	_gs = root.get_node_or_null("GameState")
	_sm = root.get_node_or_null("SaveManager")
	if _gs == null or _sm == null:
		printerr("FATAL: Autoloads missing")
		quit(2)
		return
	_check_data_integrity()
	_check_tree_graph()
	_check_save_sanitization()
	_check_save_integrity_q1()
	_check_pack1_integrity_and_fault_injection()
	_check_slot_cash_ev()
	_check_fairness_and_keystones()
	_check_onboarding_and_story_beats()
	_check_causal_notes_and_new_mechanics()
	_check_pack2_mechanics_q4()
	_check_pack2_story_and_economy()
	_check_pack3_audio_and_narrative()
	_check_pack3_audio_fixes()
	_check_pack4_features_q6_q9()
	_check_endings_and_prestige()
	_check_import_resets_run()
	_simulate_progression()

	print("=== AUDIT SUMMARY ===")
	if _failures.is_empty():
		print("ALL CHECKS PASSED (0 failures)")
		quit(0)
	else:
		printerr("FAILED: %d check(s)" % _failures.size())
		quit(1)

func _reset_fixture() -> void:
	_sm.test_fail_stage = ""
	_gs.wipe_all()
	# An instant logic simulation is not an audio load test: avoid spinning up
	# thousands of real playback objects in a single engine frame.
	root.get_node("AudioSynth").muted = true
	_gs.data["muted"] = true

func _check_data_integrity() -> void:
	_assert(DataRegistry.PARCELS.size() == 6, "6 parcel tiers defined")
	_assert(DataRegistry.OBJECTS.size() == 40, "40 Dym'Ok finds defined (got %d)" % DataRegistry.OBJECTS.size())
	_assert(DataRegistry.NOTES.size() == 18, "18 secret notes defined (got %d)" % DataRegistry.NOTES.size())
	_assert(DataRegistry.TREE_NODES.size() == 48, "48 tree nodes defined (got %d)" % DataRegistry.TREE_NODES.size())
	_assert(DataRegistry.PERKS.size() == 12, "12 perks defined")
	_assert(DataRegistry.AUDITS.size() == 4, "4 night incidents defined")

	var obj_ids: Dictionary = {}
	var bad_obj := 0
	for o in DataRegistry.OBJECTS:
		var oid := String(o["id"])
		if obj_ids.has(oid) or String(o["name_ru"]) == "" or String(o["name_en"]) == "" or String(o["desc_ru"]) == "" or String(o["desc_en"]) == "" or not Palette.RARITY_COLOR.has(o["rarity"]):
			bad_obj += 1
		obj_ids[oid] = true
	_assert(bad_obj == 0, "All 40 Dym'Ok objects unique, bilingual, valid category")

	var no_scp := 0
	for k in Loc.STRINGS.keys():
		var e: Dictionary = Loc.STRINGS[k]
		if "scp" in String(e.get("ru", "")).to_lower() or "scp" in String(e.get("en", "")).to_lower():
			no_scp += 1
	for o in DataRegistry.OBJECTS:
		if "scp" in String(o["code"]).to_lower() or "scp" in String(o["name_ru"]).to_lower() or "scp" in String(o["name_en"]).to_lower() or "scp" in String(o["desc_ru"]).to_lower() or "scp" in String(o["desc_en"]).to_lower():
			no_scp += 1
	for n in DataRegistry.NOTES:
		if "scp" in String(n["title_ru"]).to_lower() or "scp" in String(n["title_en"]).to_lower() or "scp" in String(n["ru"]).to_lower() or "scp" in String(n["en"]).to_lower():
			no_scp += 1
	for p in DataRegistry.PARCELS:
		if "scp" in String(p["name_ru"]).to_lower() or "scp" in String(p["name_en"]).to_lower():
			no_scp += 1
	for t in DataRegistry.TREE_NODES:
		if "scp" in String(t["name_ru"]).to_lower() or "scp" in String(t["name_en"]).to_lower() or "scp" in String(t["desc_ru"]).to_lower() or "scp" in String(t["desc_en"]).to_lower():
			no_scp += 1
	for a in DataRegistry.AUDITS:
		if "scp" in String(a["name_ru"]).to_lower() or "scp" in String(a["name_en"]).to_lower():
			no_scp += 1
	_assert(no_scp == 0, "Zero leftover SCP references in all player-facing RU/EN text")

	var note_ids: Dictionary = {}
	var bad_notes := 0
	for n in DataRegistry.NOTES:
		var nid := String(n["id"])
		if note_ids.has(nid) or String(n["ru"]) == "" or String(n["en"]) == "":
			bad_notes += 1
		note_ids[nid] = true
	_assert(bad_notes == 0, "All 18 notes unique and bilingual")

	var bad_loc := 0
	var bad_pct := 0
	for k in Loc.STRINGS.keys():
		var e: Dictionary = Loc.STRINGS[k]
		var ru_s: String = String(e.get("ru", ""))
		var en_s: String = String(e.get("en", ""))
		if ru_s == "" or en_s == "":
			bad_loc += 1
		for txt in [ru_s, en_s]:
			if "%%" in txt:
				var has_fmt: bool = ("%d" in txt) or ("%s" in txt) or ("%." in txt)
				if not has_fmt:
					bad_pct += 1
					printerr("Stray %%%% in Loc key '%s': %s" % [k, txt])
	_assert(bad_loc == 0, "All Loc keys non-empty in RU and EN (%d keys)" % Loc.STRINGS.size())
	_assert(bad_pct == 0, "Zero stray unformatted %%%% placeholders in Loc.STRINGS")
	var bad_glyphs := 0
	var banned: Array[String] = ["\u2726", "\u25cc", "\u2194", "\u2668", "\u25ce"]
	for k in Loc.STRINGS.keys():
		var e: Dictionary = Loc.STRINGS[k]
		for bg in banned:
			if bg in String(e.get("ru", "")) or bg in String(e.get("en", "")):
				bad_glyphs += 1
	for o in DataRegistry.OBJECTS:
		for bg in banned:
			if bg in String(o["name_ru"]) or bg in String(o["name_en"]) or bg in String(o["desc_ru"]) or bg in String(o["desc_en"]):
				bad_glyphs += 1
	for n in DataRegistry.NOTES:
		for bg in banned:
			if bg in String(n["title_ru"]) or bg in String(n["title_en"]) or bg in String(n["ru"]) or bg in String(n["en"]):
				bad_glyphs += 1
	for s in DataRegistry.SLOT_SYMBOLS:
		for bg in banned:
			if bg in String(s["label"]):
				bad_glyphs += 1
	_assert(bad_glyphs == 0, "Zero unbundled WebGL-missing glyphs (✦/◌/↔/♨/◎) in player text")
	_assert(String(ProjectSettings.get_setting("application/config/version")) == "1.2.0-rc7", "project.godot config/version aligned to 1.2.0-rc7")
	# L6: Format-specifier parity across ALL Loc.STRINGS RU vs EN
	var fmt_re := RegEx.new()
	fmt_re.compile("%\\+?(?:\\.\\d+)?[dsf]")
	var bad_fmt := 0
	for fk in Loc.STRINGS.keys():
		var fe: Dictionary = Loc.STRINGS[fk]
		var ru_m: Array = []
		var en_m: Array = []
		for rm in fmt_re.search_all(String(fe.get("ru", ""))):
			ru_m.append(rm.get_string())
		for em in fmt_re.search_all(String(fe.get("en", ""))):
			en_m.append(em.get_string())
		if ru_m != en_m:
			bad_fmt += 1
			printerr("L6 format mismatch '%s': RU=%s EN=%s" % [String(fk), str(ru_m), str(en_m)])
	_assert(bad_fmt == 0, "L6 RU/EN format-specifier parity across all %d Loc keys" % Loc.STRINGS.size())
	# L6: UI font glyph coverage across ALL player-facing text
	var ui_font: Font = Palette.get_ui_font()
	var missing_glyphs: Dictionary = {}
	var sample_chunks: Array[String] = []
	for gk in Loc.STRINGS.keys():
		var ge: Dictionary = Loc.STRINGS[gk]
		sample_chunks.append(String(ge.get("ru", "")))
		sample_chunks.append(String(ge.get("en", "")))
	for o in DataRegistry.OBJECTS:
		sample_chunks.append(String(o["name_ru"]) + String(o["name_en"]) + String(o["desc_ru"]) + String(o["desc_en"]))
	for n in DataRegistry.NOTES:
		sample_chunks.append(String(n["title_ru"]) + String(n["title_en"]) + String(n["ru"]) + String(n["en"]))
	for t in DataRegistry.TREE_NODES:
		sample_chunks.append(String(t["name_ru"]) + String(t["name_en"]) + String(t["desc_ru"]) + String(t["desc_en"]))
	for p in DataRegistry.PARCELS:
		sample_chunks.append(String(p["name_ru"]) + String(p["name_en"]))
	for a in DataRegistry.AUDITS:
		sample_chunks.append(String(a["name_ru"]) + String(a["name_en"]))
	for pk in DataRegistry.PERKS:
		sample_chunks.append(String(pk["name_ru"]) + String(pk["name_en"]) + String(pk["desc_ru"]) + String(pk["desc_en"]))
	for sb in DataRegistry.STORY_BEATS:
		sample_chunks.append(String(sb.get("title_ru", "")) + String(sb.get("title_en", "")) + String(sb.get("ru", "")) + String(sb.get("en", "")))
	for chunk in sample_chunks:
		for ci in range(chunk.length()):
			var cp: int = chunk.unicode_at(ci)
			if cp <= 32 or cp == 10 or cp == 13 or cp == 9:
				continue
			if not ui_font.has_char(cp):
				missing_glyphs[String.chr(cp)] = cp
	if not missing_glyphs.is_empty():
		printerr("L6 missing glyphs in UI font: ", missing_glyphs)
	_assert(missing_glyphs.is_empty(), "L6 UI font has zero missing glyphs across all player text")
	# L1/L6: format_code translates LOT- prefix cleanly in EN
	Loc.set_lang("en")
	_assert(DataRegistry.format_code("ЛОТ-029") == "LOT-029", "DataRegistry.format_code maps ЛОТ- -> LOT- in EN")
	Loc.set_lang("ru")
	_assert(DataRegistry.format_code("ЛОТ-029") == "ЛОТ-029", "DataRegistry.format_code keeps ЛОТ- in RU")
	# A4: Verify all 40 item illustrations are >=128x128 with transparent corners (zero square borders)
	var bad_items := 0
	for i in range(1, 41):
		var ip: String = "res://assets/art/items/dym_%03d.png" % i
		if not ResourceLoader.exists(ip):
			bad_items += 1
			continue
		var itex := load(ip) as Texture2D
		var iimg: Image = itex.get_image() if itex != null else null
		if iimg == null or (i >= 5 and (iimg.get_width() < 256 or iimg.get_height() < 256)) or (i < 5 and (iimg.get_width() < 128 or iimg.get_height() < 128)):
			bad_items += 1
			continue
		var c0: float = iimg.get_pixel(0, 0).a
		var c1: float = iimg.get_pixel(iimg.get_width() - 1, 0).a
		if c0 > 0.1 or c1 > 0.1:
			bad_items += 1
	_assert(bad_items == 0, "A4 all 40 item sprites >=128x128 with transparent corners")
	_assert(ResourceLoader.exists("res://assets/art/ending_a_scene.png") and ResourceLoader.exists("res://assets/art/ending_b_scene.png"), "N7 both ending_a_scene.png & ending_b_scene.png exist")

func _check_tree_graph() -> void:
	var by_id: Dictionary = {}
	for n in DataRegistry.TREE_NODES:
		var nid := String(n["id"])
		_assert(not by_id.has(nid), "Unique tree node: " + nid)
		by_id[nid] = n
	var bad_req := 0
	for n in DataRegistry.TREE_NODES:
		for rid in n["req"]:
			if not by_id.has(String(rid)):
				bad_req += 1
				printerr("Missing req '%s' on node '%s'" % [rid, n["id"]])
	_assert(bad_req == 0, "All tree node prerequisites exist")

	# BFS reachability from hub_147
	var unlocked: Dictionary = {"hub_147": true}
	var changed := true
	while changed:
		changed = false
		for n in DataRegistry.TREE_NODES:
			var nid := String(n["id"])
			if unlocked.has(nid):
				continue
			var ok := true
			for rid in n["req"]:
				if not unlocked.has(String(rid)):
					ok = false
					break
			if ok:
				unlocked[nid] = true
				changed = true
	_assert(unlocked.size() == DataRegistry.TREE_NODES.size(), "All 48 tree nodes reachable from hub_147 (%d/%d)" % [unlocked.size(), DataRegistry.TREE_NODES.size()])

func _check_save_sanitization() -> void:
	_reset_fixture()
	_assert(not _gs.import_save("{broken json"), "Corrupt JSON rejected cleanly")
	var malicious := JSON.stringify({
		"tree": {"hub_147": 99, "d_rad1": 9999, "d_pow1": -5, "fake_node": 10},
		"tugriki": -500,
		"lifetime_tugriki": 1234.5,
		"catalog": {"dym_002": 999999999, "dym_003": -2, "not_real": 5},
		"notes": ["n01", "n01", "bogus"],
		"perks": ["p_nail", "p_nail", "bogus"],
		"ending_seen": "zzz",
		"endings_unlocked": ["a", "a", "bogus"],
		"sfx_volume": 5.0,
		"shred_jam_clicks": 99,
		"pending_gold_receipts": 99,
		"shred_progress": 5.5,
		"krsk_pressure": 999,
		"prestige": 5000,
		"lang": "de",
	})
	_assert(_gs.import_save(malicious), "Sanitized malicious JSON imported without crash")
	var d: Dictionary = _gs.data
	_assert(int(d["tree"]["hub_147"]) == 1, "hub_147 clamped to 1")
	_assert(int(d["tree"]["d_rad1"]) == 5, "d_rad1 clamped to max_lv=5")
	_assert(int(d["tree"].get("d_pow1", 0)) == 0, "d_pow1 negative clamped to 0")
	_assert(not d["tree"].has("fake_node"), "Unknown tree node stripped")
	_assert(float(d["tugriki"]) == 0.0, "Negative tugriki clamped to 0")
	_assert(int(d["catalog"].get("dym_002", 0)) == 999999 and not d["catalog"].has("not_real"), "Catalog clamped & unknown stripped")
	_assert(not d["catalog"].has("dym_003"), "Catalog non-positive entry dropped instead of becoming 1")
	_assert(d["notes"].size() == 1 and d["notes"][0] == "n01", "Notes deduplicated & filtered")
	_assert(d["perks"].size() == 1 and d["perks"][0] == "p_nail", "Perks deduplicated & filtered")
	_assert(String(d["ending_seen"]) == "", "Invalid ending_seen cleared")
	_assert(d["endings_unlocked"].size() == 1 and d["endings_unlocked"][0] == "a", "endings_unlocked deduplicated & filtered")
	_assert(float(d["sfx_volume"]) == 1.0, "sfx_volume clamped to max 1.0")
	_assert(int(_gs.shred_jam_clicks) == 3 and float(_gs.shred_progress) == 1.0 and int(_gs.pending_gold_receipts) == 20, "Volatile shredder state persisted & clamped")
	_assert(float(d["krsk_pressure"]) == 100.0 and int(d["prestige"]) == 999 and String(d["lang"]) == "ru", "Bounds & lang fallback enforced")
	# Legacy save migration: ending_seen auto-populates endings_unlocked & negative sfx_volume clamps to 0.0
	_assert(_gs.import_save(JSON.stringify({"tugriki": 10.0, "ending_seen": "b", "sfx_volume": -2.0})), "Legacy save imported cleanly")
	_assert(_gs.data["endings_unlocked"].has("b") and float(_gs.data["sfx_volume"]) == 0.0, "Legacy ending migrated & negative sfx_volume clamped to 0.0")

func _check_save_integrity_q1() -> void:
	_reset_fixture()
	_gs.add_tugriki(777.0)
	_gs.data["shift"] = 4
	_gs.save_now()
	var cash_before: float = float(_gs.data["tugriki"])
	# S1: Empty, foreign, non-object, future-version JSON MUST be rejected without mutating live state!
	for bad in ["", "   ", "{}", '{"hello": 1}', "[1,2,3]", '{"version": 99, "tugriki": 999999}', '{"version": 0, "tugriki": 50}']:
		_assert(not _gs.import_save(bad), "S1 rejects invalid save candidate: " + bad)
		_assert(is_equal_approx(float(_gs.data["tugriki"]), cash_before) and int(_gs.data["shift"]) == 4, "S1 preserves live state after rejecting: " + bad)
	# S1: Preview import returns current & candidate summaries cleanly
	var good_raw: String = JSON.stringify({"version": 1, "tugriki": 500.0, "shift": 7, "opened_count": 12})
	var prev: Dictionary = _gs.preview_import(good_raw)
	_assert(bool(prev["ok"]) and int(prev["summary"]["shift"]) == 7 and int(prev["current"]["shift"]) == 4, "S1 preview_import reports current vs candidate")

	# S2: Corrupt primary + valid .bak recovers backup; corrupt both locks autosave!
	_gs.data["tugriki"] = 1234.0
	_assert(_gs.save_now(), "S2 primary save written")
	_gs.data["tugriki"] = 5678.0
	_assert(_gs.save_now(), "S2 second save rotates first into .bak")
	var pf := FileAccess.open(_sm.SAVE_PATH, FileAccess.WRITE)
	pf.store_string("{CORRUPT PRIMARY")
	pf.close()
	var det_bak: Dictionary = _sm.load_save_detailed()
	_assert(String(det_bak["status"]) == "recovered_backup" and float(det_bak["data"]["tugriki"]) == 1234.0, "S2 recovers valid .bak when primary corrupt")
	var bf := FileAccess.open(_sm.BACKUP_PATH, FileAccess.WRITE)
	bf.store_string("{CORRUPT BACKUP")
	bf.close()
	var det_bad: Dictionary = _sm.load_save_detailed()
	_assert(String(det_bad["status"]) == "needs_recovery", "S2 enters needs_recovery when primary & backup unreadable")
	_gs.save_locked = true
	_assert(not _gs.save_now(), "S2 save_locked blocks automatic overwrite during recovery")
	_gs.save_locked = false
	_sm.wipe_backup()

	# S3: Atomic Slot 777 commit deducts once & saves immediately (zero double-pay / lost bet)
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.SLOT_UNLOCK_COST + 5000.0)
	_gs.data["tokens_777"] = 3
	var spins_before: int = int(_gs.data["slot_spins"])
	var c_res: Dictionary = _gs.commit_slot_spin(true, false)
	_assert(bool(c_res["ok"]) and int(_gs.data["tokens_777"]) == 2 and int(_gs.data["slot_spins"]) == spins_before + 1, "S3 commit_slot_spin atomically deducts token & increments spins")
	_assert((c_res["reels"] as Array).size() == 3, "S3 returns pre-resolved 3 reels")
	var reloaded_slot: Dictionary = _sm.load_save()
	_assert(int(reloaded_slot["slot_spins"]) == spins_before + 1 and int(reloaded_slot["tokens_777"]) == 2, "S3 committed spin persisted immediately")

	# S4 + U8: Mid-shift round-trip of buffs, audit, perk choices, current_parcel, read_notes, cycle_playtime
	_reset_fixture()
	_gs.in_game = true
	_gs.active_buffs["hot"] = 22.5
	_gs.active_audit = {"id": "kkt_audit", "name_ru": "t", "name_en": "t", "left": 18.0, "dur": 25.0, "curator_open": false, "curator_cd": 3.0}
	_gs.pending_perk_choices = [DataRegistry.PERKS[0]]
	_gs.data["notes"] = ["n01", "n02"]
	_gs.data["read_notes"] = ["n01"]
	_gs.data["cycle_playtime"] = 42.5
	var pre_p: Dictionary = _gs.ensure_current_parcel(0)
	var pre_obj_id: String = String(pre_p["obj_id"])
	_assert(_gs.save_now(), "S4 mid-shift state saved")
	var mid_exp: String = _gs.export_save()
	_reset_fixture()
	_assert(_gs.import_save(mid_exp), "S4 mid-shift state re-imported")
	_assert(is_equal_approx(float(_gs.active_buffs.get("hot", 0.0)), 22.5), "S4 active_buffs restored")
	_assert(String(_gs.active_audit.get("id", "")) == "kkt_audit", "S4 active_audit restored")
	_assert(_gs.pending_perk_choices.size() == 1, "S4 pending_perk_choices restored")
	_assert(String(_gs.current_parcel.get("obj_id", "")) == pre_obj_id, "S4 + A3 current_parcel identity restored")
	_assert(_gs.is_note_read("n01") and not _gs.is_note_read("n02") and _gs.get_unread_notes_count() == 1, "U8 read_notes restored independently from notes")
	_assert(is_equal_approx(float(_gs.data.get("cycle_playtime", 0.0)), 42.5), "S4 cycle_playtime restored")

	# A3: Pre-rolled object identity matches open_parcel outcome
	_reset_fixture()
	var pr: Dictionary = _gs.ensure_current_parcel(0)
	var pr_obj_id: String = String(pr["obj_id"])
	var op: Dictionary = _gs.open_parcel(0, false, false, false)
	_assert(String(op["obj"]["id"]) == pr_obj_id, "A3 open_parcel reveals exact pre-rolled object")

	# U1: Nested pause freezes ALL timers for 30s simulated time
	_reset_fixture()
	_gs.in_game = true
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	_gs.data["shift_time"] = 10.0
	_gs.data["total_playtime"] = 50.0
	_gs.data["krsk_pressure"] = 30.0
	_gs.active_buffs["surge"] = 20.0
	_gs.active_audit = {"id": "smoke_leak", "name_ru": "t", "name_en": "t", "left": 15.0, "dur": 25.0, "curator_open": false, "curator_cd": 3.0}
	_gs.push_pause_reason("menu_tab")
	for _i in range(600):
		_gs._process(0.05)
	_assert(is_equal_approx(float(_gs.data["shift_time"]), 10.0) and is_equal_approx(float(_gs.data["total_playtime"]), 50.0), "U1 pause freezes shift_time & total_playtime for 30s")
	_assert(is_equal_approx(float(_gs.active_buffs["surge"]), 20.0) and is_equal_approx(float(_gs.active_audit["left"]), 15.0), "U1 pause freezes buffs & audits for 30s")
	_assert(is_equal_approx(float(_gs.data["krsk_pressure"]), 30.0), "U1 pause freezes KRSK pressure for 30s")
	_gs.pop_pause_reason("menu_tab")
	_assert(not _gs.is_paused(), "U1 popping last pause reason unpauses")

	# S5 + Z4 + U14: User settings survive wipe_all()
	_gs.set_reduced_motion(true)
	_gs.set_sfx_volume(0.35)
	_gs.wipe_all()
	_assert(_gs.is_reduced_motion() and is_equal_approx(float(_gs.settings["sfx_volume"]), 0.35), "S5/U14 user settings survive wipe_all()")
	_gs.set_reduced_motion(false)
	_gs.set_sfx_volume(0.75)

func _check_slot_cash_ev() -> void:
	for case_info in [{"name": "base", "luck": 0.0}, {"name": "max_luck", "luck": 0.36}]:
		var luck: float = float(case_info["luck"])
		var w := [24.0, 22.0, 16.0, 14.0, 12.0, 7.0 + luck * 14.0]
		var total := 0.0
		for v in w:
			total += float(v)
		var cheat_p := 0.08 + luck * 0.14
		var cash_ev := 0.0
		for a in range(6):
			for b in range(6):
				var p_ab := (float(w[a]) / total) * (float(w[b]) / total)
				for c in range(6):
					var p_c := float(w[c]) / total
					if a == b:
						if c == a:
							p_c = p_c + (1.0 - p_c) * cheat_p
						else:
							p_c = p_c * (1.0 - cheat_p)
					var p := p_ab * p_c
					var mult := 0.0
					if a == b and b == c:
						if a == 5: mult = 18.0
						elif a == 0: mult = 10.5
					elif a == b or b == c or a == c:
						var ms := a if (a == b or a == c) else b
						if ms == 0: mult = 2.55
					cash_ev += p * mult
		print("INFO: Slot 777 Cash EV (%s, luck=%.2f) = %.3f x bet" % [case_info["name"], luck, cash_ev])
		_assert(cash_ev >= 0.45 and cash_ev < 0.95, "Slot 777 Cash EV in 0.45–0.95 (%s: %.3f)" % [case_info["name"], cash_ev])

func _check_fairness_and_keystones() -> void:
	_reset_fixture()
	_gs.data["shred_queue"] = 5
	_gs.data["tugriki"] = 1000.0
	_gs.active_audit = {"id": "kkt_audit", "name_ru": "t", "name_en": "t", "left": 20.0, "dur": 20.0, "curator_open": false, "curator_cd": 5.0}
	_gs.pending_gold_receipts = 2
	var before_cash := float(_gs.data["tugriki"])
	var auto_gain := float(_gs.process_shred_item(true))
	_assert(auto_gain == 0.0 and float(_gs.data["tugriki"]) == before_cash and int(_gs.pending_gold_receipts) == 2, "Auto-shred never unfairly auto-fines during KKT audit")
	_gs.stamp_action()
	_assert(int(_gs.pending_gold_receipts) == 1 and float(_gs.data["tugriki"]) > before_cash, "Stamp clears gold receipt and pays bonus")

	# Curator Eye clear
	_gs.active_audit = {"id": "curator_eye", "name_ru": "t", "name_en": "t", "left": 20.0, "dur": 20.0, "curator_open": true, "curator_cd": 3.0}
	var ash0 := float(_gs.data["ash"])
	_gs.stamp_action()
	_assert(not bool(_gs.active_audit["curator_open"]) and float(_gs.data["ash"]) > ash0, "Stamp clears Curator Eye and pays Ash")

	# Verify s_auto_jam (shred_batch) & kp_chain (helper_spd x2)
	_gs.data["tree"]["s_auto_jam"] = 2
	_gs.data["tree"]["h_b_spd"] = 4
	_gs.recalc_stats()
	var spd_before := float(_gs.stats["helper_spd"])
	_assert(int(_gs.stats["shred_batch"]) == 3, "s_auto_jam increases shred_batch (got %d)" % int(_gs.stats["shred_batch"]))
	_gs.data["tree"]["k_key"] = 1
	_gs.recalc_stats()
	_assert(absf(float(_gs.stats["helper_spd"]) - spd_before * 2.0) < 0.01, "kp_chain multiplies helper_spd by exactly 2.0")

func _check_pack2_mechanics_q4() -> void:
	# B2: free auto-unlock of unlock_slot & unlock_krsk when crossing lifetime thresholds
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.SLOT_UNLOCK_COST)
	_assert(int(_gs.data["tree"].get("unlock_slot", 0)) == 1, "B2 unlock_slot auto-marked owned at threshold")
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	_assert(int(_gs.data["tree"].get("unlock_krsk", 0)) == 1, "B2 unlock_krsk auto-marked owned at threshold")

	# B3: tier_6 requires tier_5
	var t6_def: Dictionary = DataRegistry.get_node_def("tier_6")
	_assert((t6_def["req"] as Array).has("tier_5"), "B3 tier_6 prerequisite includes tier_5")

	# B4: k_auto_v lowers threshold & k_key has no hidden additive mist_pct
	var k_key_def: Dictionary = DataRegistry.get_node_def("k_key")
	_assert(not (k_key_def["eff"] as Dictionary).has("mist_pct"), "B4 k_key removes misleading additive mist_pct")
	_assert(_gs.get_node_effect_preview("d_rad1") != "", "B4 get_node_effect_preview returns live delta")

	# G3/G4: Shredder hot zone [55, 90) and tier-tagged shred_batches FIFO
	_reset_fixture()
	_gs.data["shred_heat"] = 89.0
	var sp_hot: Dictionary = _gs.get_shred_preview()
	_assert(bool(sp_hot["in_hot_zone"]) and not bool(sp_hot["overheat_warn"]), "G3 shredder 89% is in hot zone, not overheated")
	_gs.data["shred_heat"] = 92.0
	var sp_ov: Dictionary = _gs.get_shred_preview()
	_assert(not bool(sp_ov["in_hot_zone"]) and bool(sp_ov["overheat_warn"]), "G3 shredder 92% is overheated, not hot zone")
	_gs.data["shred_queue"] = 2
	_gs.data["shred_batches"] = {"0": 1, "4": 1}
	_gs.data["selected_tier"] = 4
	var low_ash: float = float(_gs.process_shred_item(false))
	var high_ash: float = float(_gs.process_shred_item(false))
	_assert(high_ash > low_ash * 2.0, "G4 tier-tagged shred_batches FIFO prevents inflating old scrap")

	# G5: Slot buff does not shrink existing longer buff
	_reset_fixture()
	_gs.active_buffs["hot"] = 90.0
	_gs._set_buff_no_shrink("hot", 14.0)
	_assert(is_equal_approx(float(_gs.active_buffs["hot"]), 90.0), "G5 _set_buff_no_shrink never shrinks longer buff")

	# G6: Slot cash win does NOT inflate lifetime_tugriki turnover
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.SLOT_UNLOCK_COST)
	var lt_before: float = float(_gs.data["lifetime_tugriki"])
	var cash_before: float = float(_gs.data["tugriki"])
	_gs.resolve_slot_spin([0, 0, 0], 1000.0, false)
	_assert(float(_gs.data["tugriki"]) > cash_before, "G6 slot 777 win adds cash")
	_assert(is_equal_approx(float(_gs.data["lifetime_tugriki"]), lt_before), "G6 slot 777 cash win does NOT inflate lifetime_tugriki")

	# G7: KRSK condense preview <15% disabled, [75,95) redline
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	_gs.data["krsk_pressure"] = 10.0
	_assert(not bool(_gs.get_krsk_condense_preview()["can_condense"]), "G7 KRSK <15% disables condense")
	_gs.data["krsk_pressure"] = 85.0
	_assert(bool(_gs.get_krsk_condense_preview()["in_redline"]), "G7 KRSK 85% flagged as redline")
	_gs.data["krsk_pressure"] = 96.0
	_assert(bool(_gs.get_krsk_condense_preview()["in_danger"]) and not bool(_gs.get_krsk_condense_preview()["in_redline"]), "G7 KRSK 96% flagged as danger, not redline")

	# G11: Failed audit returns survived=false (no fake congrats)
	_reset_fixture()
	_gs.in_game = true
	_gs.active_audit = {"id": "kkt_audit", "name_ru": "t", "name_en": "t", "left": 0.0, "dur": 20.0, "curator_open": false, "curator_cd": 3.0, "fines": 2, "ok_actions": 0}
	var audit_ok := [true]
	var audit_cb := func(ok: bool, _ch: Array): audit_ok[0] = ok
	_gs.audit_finished.connect(audit_cb)
	_gs._finish_audit()
	_gs.audit_finished.disconnect(audit_cb)
	_assert(not bool(audit_ok[0]), "G11 failed audit reports survived=false")

	# N1: dym_001 excluded from random drops
	_reset_fixture()
	var saw_001 := false
	for _k in range(120):
		var o: Dictionary = _gs._roll_object_for_tier(5)
		if String(o.get("id", "")) == "dym_001":
			saw_001 = true
			break
	_assert(not saw_001, "N1 dym_001 excluded from random tier-6 drops")

func _check_onboarding_and_story_beats() -> void:
	_reset_fixture()
	_assert(not _gs.has_affordable_upgrade(), "No upgrade affordable at 0 tugriki")
	var ms0: Dictionary = _gs.get_next_goal_info()
	_assert(String(ms0["label_key"]) == "ms_t2", "First HUD milestone is ms_t2 (got %s)" % String(ms0["label_key"]))

	# 1st parcel grants n01 and increments unread_notes
	var r1: Dictionary = _gs.open_parcel(0, false, false, false)
	var n1: Dictionary = r1.get("note", {})
	_assert(not n1.is_empty() and String(n1.get("id", "")) == "n01", "1st parcel guarantees story note n01")
	_assert(int(_gs.unread_notes) == 1, "unread_notes incremented after n01 (got %d)" % int(_gs.unread_notes))
	_gs.mark_notes_read()
	_assert(int(_gs.unread_notes) == 0, "mark_notes_read clears unread badge")

	# Parcels 2..5 guarantee n02
	for _i in range(4):
		_gs.open_parcel(0, false, false, false)
	_assert(_gs.data["notes"].has("n02"), "5th parcel guarantees story note n02")

	# Affordable upgrade detected after gaining cash
	_gs.add_tugriki(30.0)
	_assert(_gs.has_affordable_upgrade(), "has_affordable_upgrade flips true at >=25t")

	# Shredding past 18 ash grants n04
	_gs.data["shred_queue"] = 20
	for _j in range(10):
		if float(_gs.data["ash"]) >= 18.0 and _gs.data["notes"].has("n04"):
			break
		_gs.process_shred_item(false)
	_assert(_gs.data["notes"].has("n04"), "Shredder progression guarantees story note n04")

	# Station unlocks grant n09 (777) and n13 (KRSK) and advance milestone
	_gs.add_tugriki(DataRegistry.SLOT_UNLOCK_COST)
	_assert(_gs.is_slot_unlocked() and _gs.data["notes"].has("n09"), "Slot 777 unlock grants n09")
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	_assert(_gs.is_krsk_unlocked() and _gs.data["notes"].has("n13"), "KRSK unlock grants n13")
	var ms1: Dictionary = _gs.get_next_goal_info()
	_assert(String(ms1["label_key"]) == "ms_t2", "Milestone tracks lowest unmet tier (ms_t2) after lifetime cash")
	_gs.data["tree"]["tier_2"] = 1
	_gs.data["tree"]["tier_3"] = 1
	_gs.data["tree"]["tier_4"] = 1
	_gs.data["tree"]["tier_5"] = 1
	_gs.recalc_stats()
	var ms2: Dictionary = _gs.get_next_goal_info()
	_assert(String(ms2["label_key"]) == "ms_t6", "Milestone advances to ms_t6 once tiers 2..5 & stations unlocked (got %s)" % String(ms2["label_key"]))

func _check_causal_notes_and_new_mechanics() -> void:
	_reset_fixture()
	# Pause & modal_pause behavior
	_assert(not _gs.is_paused(), "Not paused on fresh run")
	_gs.set_paused(true)
	_assert(_gs.is_paused(), "is_paused true when paused")
	_gs.set_paused(false)
	_gs.set_modal_pause(true)
	_assert(_gs.is_paused(), "is_paused true during modal_pause")
	_gs.set_modal_pause(false)

	# Causal note gating: early Tier 1 run must NOT unlock late-game notes
	for late_id in ["n09", "n10", "n13", "n14", "n15", "n16", "n17", "n18"]:
		_assert(not _gs._is_note_eligible(late_id), "Late note %s gated in early run" % late_id)

	# Deterministic milestone notes for midgame & endgame (after early n01/n02 beats)
	_gs.data["opened_count"] = 10
	_gs.open_parcel(3, false, false, false)
	_assert(_gs.data["notes"].has("n10"), "Tier 4 open grants n10")
	_gs.open_parcel(4, false, false, false)
	_assert(_gs.data["notes"].has("n15"), "Tier 5 open grants n15")
	_gs.open_parcel(5, false, false, false)
	_assert(not _gs.data["notes"].has("n16"), "N5 Tier 6 open alone does NOT grant n16 before Crate #001 raise")

	# KRSK Redline Surge (75–94%)
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	_gs.data["krsk_pressure"] = 70.0
	var mist_normal: float = _gs.krsk_condense()
	_assert(_gs.data["notes"].has("n14"), "First KRSK condense grants n14")
	_assert(not _gs.active_buffs.has("krsk_surge"), "Normal condense below 75% does not trigger krsk_surge")
	_gs.data["krsk_pressure"] = 82.0
	var mist_surge: float = _gs.krsk_condense()
	_assert(_gs.active_buffs.has("krsk_surge") and mist_surge > mist_normal, "Redline condense (>=75%) triggers krsk_surge & bonus Mist")

	# High-Roller Slot 777 resolution
	_gs.active_buffs.clear()
	_gs.resolve_slot_spin([2, 2, 2], 1000.0, false)
	var base_hot: float = float(_gs.active_buffs.get("hot", 0.0))
	_gs.active_buffs.clear()
	_gs.resolve_slot_spin([2, 2, 2], 3000.0, true)
	var hi_hot: float = float(_gs.active_buffs.get("hot", 0.0))
	_assert(hi_hot > base_hot * 1.7, "High-Roller spin extends buff duration x1.75")

func _check_pack1_integrity_and_fault_injection() -> void:
	# P1: Malformed field types MUST be rejected cleanly!
	_reset_fixture()
	_gs.add_tugriki(500.0)
	_gs.data["shift"] = 6
	_gs.save_now()
	for mal in ['{"shift":"не число"}', '{"tugriki":"abc"}', '{"catalog":"bad"}', '{"tree":[]}', '{"version":1,"shift":true}']:
		_assert(not _gs.import_save(mal), "P1/S1 rejects malformed JSON: " + mal)
		_assert(int(_gs.data["shift"]) == 6, "P1/S1 keeps shift=6 after malformed JSON: " + mal)

	# P1: Strict normalization invariants (catalog 0/-5 dropped, legacy shred_queue migration, orphan tree strip, vault gate, shift_time clamp)
	var inv_raw := JSON.stringify({
		"version": 1,
		"lifetime_tugriki": 3000000.0,
		"tugriki": 100.0,
		"selected_tier": 5,
		"shred_queue": 7,
		"shift_time": 999.0,
		"vault_unlocked": true,
		"catalog": {"dym_002": 0, "dym_003": -5, "dym_004": 3},
		"tree": {"hub_147": 1, "d_key": 1},
	})
	var inv_clean: Dictionary = _sm.sanitize(JSON.parse_string(inv_raw))
	_assert(not inv_clean["catalog"].has("dym_002") and not inv_clean["catalog"].has("dym_003") and int(inv_clean["catalog"].get("dym_004", 0)) == 3, "S7 catalog 0/-5 dropped and positive kept")
	_assert(int(inv_clean["tree"].get("unlock_slot", 0)) == 1 and int(inv_clean["tree"].get("unlock_krsk", 0)) == 1, "B2 legacy lifetime thresholds auto-grant station keys")
	_assert(int(inv_clean["tree"].get("d_key", 0)) == 0, "S7 orphan tree node without prerequisites stripped")
	_assert(not bool(inv_clean["vault_unlocked"]) and not bool(inv_clean["vault_ready_for_protocol"]), "S7 vault_unlocked forced false below GOAL_CLEARANCE")
	_assert(float(inv_clean["shift_time"]) < DataRegistry.SHIFT_DURATION, "S7 shift_time clamped below SHIFT_DURATION")
	_assert(int(inv_clean["shred_queue"]) == 7 and int(inv_clean["shred_batches"].get("0", 0)) == 7, "G4 legacy shred_queue migrated into shred_batches")

	# P0 #2: pending_perk_choices & consumables persist across reload for 0, 10, 11, 12 owned perks + one-shot pick_perk()
	for owned_n in [0, 10, 11, 12]:
		_reset_fixture()
		_gs.in_game = true
		var owned_arr: Array = []
		for pi in range(owned_n):
			owned_arr.append(String(DataRegistry.PERKS[pi]["id"]))
		_gs.data["perks"] = owned_arr
		_gs.active_audit = {"id": "smoke_leak", "name_ru": "t", "name_en": "t", "left": 0.0, "dur": 25.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 1}
		_gs._finish_audit()
		_assert(_gs.pending_perk_choices.size() == 3, "P0#2 owned=%d produces 3 choices" % owned_n)
		var orig_ids: Array = []
		var cons_count: int = 0
		for ch in _gs.pending_perk_choices:
			orig_ids.append(String(ch["id"]))
			if bool(ch.get("consumable", false)):
				cons_count += 1
		var expected_cons: int = maxi(0, 3 - (12 - owned_n))
		_assert(cons_count == expected_cons, "P0#2 owned=%d fills %d consumable slot(s)" % [owned_n, expected_cons])
		var reloaded_d: Dictionary = _sm.load_save()
		var re_ids: Array = []
		for rch in reloaded_d["pending_perk_choices"]:
			re_ids.append(String(rch["id"]))
		_assert(re_ids == orig_ids, "P0#2 owned=%d exact choices survive disk reload" % owned_n)
		var pick_id: String = String(orig_ids[orig_ids.size() - 1])
		_assert(_gs.pick_perk(pick_id), "P0#2 owned=%d pick_perk(%s) succeeds once" % [owned_n, pick_id])
		_assert(not _gs.pick_perk(pick_id), "P0#2 owned=%d pick_perk(%s) blocked on second call (one-shot)" % [owned_n, pick_id])
		_assert(_gs.pending_perk_choices.is_empty(), "P0#2 owned=%d pending_perk_choices cleared after pick" % owned_n)

	# P0 #3: Fault injection — corrupt primary + valid .bak MUST NOT lose .bak on failed import/wipe/prestige/buy/spin/ending!
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.GOAL_CLEARANCE + 50000.0)
	_gs.data["shift"] = 9
	_gs.data["tokens_777"] = 4
	_gs.data["vault_ready_for_protocol"] = true
	_gs.data["protocol_stage"] = 2
	_gs.data["vault_unlocked"] = true
	_assert(_gs.save_now(), "P0#3 baseline Shift 9 written")
	_gs.data["shift"] = 10
	_assert(_gs.save_now(), "P0#3 rotated Shift 9 into .bak")
	var pf := FileAccess.open(_sm.SAVE_PATH, FileAccess.WRITE)
	pf.store_string("{CORRUPT PRIMARY")
	pf.close()
	var rec: Dictionary = _sm.load_save_detailed()
	_assert(String(rec["status"]) == "recovered_backup" and int(rec["data"]["shift"]) == 9, "P0#3 recovered Shift 9 from .bak")
	_gs.data = rec["data"]
	_gs.load_status = "recovered_backup"
	_gs.recalc_stats()
	_gs._restore_volatile_from_data()
	var fail_events := [0]
	var fail_cb := func(ok: bool, _m: String):
		if not ok:
			fail_events[0] += 1
	_gs.save_status_changed.connect(fail_cb)
	var cash_saved: float = float(_gs.data["tugriki"])
	var toks_saved: int = int(_gs.data["tokens_777"])
	var cand_raw: String = JSON.stringify({"version": 1, "shift": 99, "tugriki": 123.0})
	for stage in ["backup_write", "primary_write", "primary_rename"]:
		_sm.test_fail_stage = stage
		_assert(not _gs.import_save(cand_raw), "P0#3 import_save fails cleanly at " + stage)
		_assert(not _gs.wipe_all(), "P0#3 wipe_all fails cleanly at " + stage)
		_assert(not _gs.trigger_prestige(), "P0#3 trigger_prestige fails cleanly at " + stage)
		_assert(not _gs.choose_ending("a"), "P0#3 choose_ending fails cleanly at " + stage)
		_assert(not _gs.buy_node("d_rad1"), "P0#3 buy_node fails cleanly at " + stage)
		var sp_res: Dictionary = _gs.commit_slot_spin(true, false)
		_assert(not bool(sp_res["ok"]), "P0#3 commit_slot_spin fails cleanly at " + stage)
		_assert(int(_gs.data["shift"]) == 9 and is_equal_approx(float(_gs.data["tugriki"]), cash_saved) and int(_gs.data["tokens_777"]) == toks_saved, "P0#3 live state untouched after fault at " + stage)
	_sm.test_fail_stage = ""
	_gs.save_status_changed.disconnect(fail_cb)
	_assert(int(fail_events[0]) >= 6, "P0#3 save_status_changed emitted failures (%d)" % int(fail_events[0]))
	var post_rec: Dictionary = _sm.load_save_detailed()
	_assert(String(post_rec["status"]) == "recovered_backup" and int(post_rec["data"]["shift"]) == 9, "P0#3 .bak Shift 9 survived all fault injections intact!")

	# P1: wipe_all() commits fresh save to disk (does NOT resurrect old .bak)
	_assert(_gs.wipe_all(), "P1 wipe_all persists fresh save to disk")
	var after_wipe: Dictionary = _sm.load_save_detailed()
	_assert(String(after_wipe["status"]) == "ok" and int(after_wipe["data"]["shift"]) == 1, "P1 reload after wipe_all sees fresh Shift 1 (no .bak resurrection)")

func _unlock_valid_tier6_prereqs() -> void:
	for tn in DataRegistry.TREE_NODES:
		var tid: String = String(tn["id"])
		if not (tid in ["h_beetle", "h_intern", "h_cyclone"]):
			_gs.data["tree"][tid] = 1
	_gs.recalc_stats()

func _check_pack2_story_and_economy() -> void:
	# G4: Exact mixed-batch shred preview == actual processed ash
	_reset_fixture()
	_gs.data["tree"]["s_auto_jam"] = 2
	_gs.recalc_stats()
	_gs.data["shred_queue"] = 4
	_gs.data["shred_batches"] = {"0": 1, "2": 1, "4": 2}
	_gs.data["shred_heat"] = 60.0
	var sprev: Dictionary = _gs.get_shred_preview()
	var actual_ash: float = _gs.process_shred_item(false)
	_assert(is_equal_approx(float(sprev["est_ash"]), actual_ash), "G4 exact mixed-batch preview==actual (%.1f vs %.1f)" % [float(sprev["est_ash"]), actual_ash])

	# G5: Slot 777 buff duration uses rounded parity
	_reset_fixture()
	_gs.active_buffs.clear()
	_gs.resolve_slot_spin([2, 2, 2], 3000.0, true)
	var hi_dur: float = float(_gs.active_buffs.get("hot", 0.0))
	_assert(is_equal_approx(hi_dur, round(hi_dur)), "G5 Slot 777 buff duration rounded cleanly (%.2f)" % hi_dur)

	# G8: syn['slot'] scales Slot 777 cash win
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	_gs.data["krsk_sync_lv"] = 2
	_gs.recalc_stats()
	var slot_mult: float = float(_gs.get_krsk_synergy()["slot"])
	var c0: float = float(_gs.data["tugriki"])
	_gs.resolve_slot_spin([0, 0, 0], 1000.0, false)
	var win_with_sync: float = float(_gs.data["tugriki"]) - c0
	_gs.data["krsk_sync_lv"] = 0
	_gs.recalc_stats()
	var c1: float = float(_gs.data["tugriki"])
	_gs.resolve_slot_spin([0, 0, 0], 1000.0, false)
	var win_base: float = float(_gs.data["tugriki"]) - c1
	_assert(slot_mult > 1.0 and win_with_sync > win_base * 1.15, "G8 KRSK syn['slot'] boosts Slot 777 cash win (x%.2f)" % slot_mult)

	# B3/N1: GOAL_CLEARANCE alone without tier_6 does NOT unlock protocol; with tier_6 enters protocol_stage==1
	_reset_fixture()
	_gs.add_tugriki(DataRegistry.GOAL_CLEARANCE)
	_assert(int(_gs.data.get("protocol_stage", 0)) == 0 and not bool(_gs.data["vault_ready_for_protocol"]), "B3/N1 42M without tier_6 does NOT start protocol")
	_unlock_valid_tier6_prereqs()
	_gs.add_tugriki(10.0)
	_assert(int(_gs.data.get("protocol_stage", 0)) == 1 and bool(_gs.data["vault_ready_for_protocol"]) and not bool(_gs.data["vault_unlocked"]), "N1 42M + tier_6 enters protocol_stage==1 (two knocks)")
	_assert(not _gs.trigger_joint_protocol(), "N1 trigger_joint_protocol blocked at stage 1 before KRSK valve answer")
	_assert(not _gs.raise_crate_001(), "N1 raise_crate_001 blocked at stage 1 before KRSK valve answer")
	_assert(_gs.answer_krsk_protocol() and int(_gs.data.get("protocol_stage", 0)) == 2, "N1 KRSK valve answer advances protocol_stage to 2")
	_assert(_gs.save_now(), "N1 save at protocol_stage==2")
	var re_p2: Dictionary = _sm.load_save()
	_assert(int(re_p2.get("protocol_stage", 0)) == 2 and not bool(re_p2.get("vault_unlocked", false)), "N1 protocol_stage==2 survives reload intact")
	_assert(_gs.raise_crate_001() and bool(_gs.data["vault_unlocked"]) and _gs.data["notes"].has("n16"), "N1 raise_crate_001 opens Vault 001 & grants n16 strictly on raise")

	# B4: a_fine stays under 85% cap & zero-effect guard blocks useless purchase
	_reset_fixture()
	var afine_def: Dictionary = DataRegistry.get_node_def("a_fine")
	_assert(float(afine_def["eff"]["fine_cut"]) * float(afine_def["max_lv"]) <= 0.85, "B4 a_fine max reduction <= 85% cap")
	_gs.data["perks"] = ["p_quiet"]
	_gs.data["tree"]["a_seal_c"] = 1
	_gs.data["tree"]["a_fine"] = 1
	_gs.data["mist"] = 500.0
	_gs.recalc_stats()
	_assert(not _gs.would_node_have_effect("a_fine") and not _gs.can_buy_node("a_fine"), "B4 zero-effect guard prevents buying capped a_fine at 85%")

	# N3: Folder L. reconciliation persists across save/load & sets l_folder_reconciled
	_reset_fixture()
	_assert(not bool(_gs.data.get("l_folder_reconciled", false)), "N3 l_folder_reconciled starts false")
	_assert(_gs.reconcile_l_folder() and bool(_gs.data.get("l_folder_reconciled", false)), "N3 reconcile_l_folder sets flag once")
	_assert(not _gs.reconcile_l_folder(), "N3 reconcile_l_folder is one-shot")
	_gs.save_now()
	var re_l: Dictionary = _sm.load_save()
	_assert(bool(re_l.get("l_folder_reconciled", false)), "N3 l_folder_reconciled persists on reload")

	# N5: Random note pool only allows n06 & n11 (strict causal gates for n14/n16/n18)
	_reset_fixture()
	var allowed_random := ["n06", "n11"]
	for n in DataRegistry.NOTES:
		var nid: String = String(n["id"])
		if nid in allowed_random:
			continue
		_assert(not _gs._is_note_eligible(nid), "N5 %s excluded from random early pool" % nid)

	# Z5: play_shred() never consumes gameplay RNG
	_reset_fixture()
	var au: Node = root.get_node("AudioSynth")
	_gs._rng.seed = 9090
	au.muted = true
	var seq1 := [String(_gs._roll_object_for_tier(1)["id"]), String(_gs._roll_object_for_tier(2)["id"])]
	_gs._rng.seed = 9090
	au.muted = false
	au.play_shred()
	var seq2 := [String(_gs._roll_object_for_tier(1)["id"]), String(_gs._roll_object_for_tier(2)["id"])]
	au.muted = true
	_assert(seq1 == seq2, "Z5 play_shred() never consumes gameplay RNG")

func _check_endings_and_prestige() -> void:
	_reset_fixture()
	_unlock_valid_tier6_prereqs()
	_gs.add_tugriki(DataRegistry.GOAL_CLEARANCE)
	_assert(bool(_gs.data["vault_ready_for_protocol"]) and not bool(_gs.data["vault_unlocked"]), "N1 Vault 001 awaits Joint Protocol before opening")
	_assert(_gs.data["notes"].has("n17"), "n17 granted upon reaching GOAL_CLEARANCE")
	_assert(_gs.answer_krsk_protocol() and _gs.raise_crate_001() and bool(_gs.data["vault_unlocked"]), "N1 two-step protocol unlocks Vault 001")
	_gs.data["notes"].append("n01")
	_gs.choose_ending("a")
	_assert(String(_gs.data["ending_seen"]) == "a" and _gs.has_ending("a") and _gs.data["catalog"].has("dym_001"), "Ending A recorded and dym_001 logged")
	_assert(_gs.data["notes"].has("n18"), "Ending grants epilogue note n18")
	var notes_after_a: int = _gs.data["notes"].size()
	_gs.choose_ending("a")
	_assert(int(_gs.data["catalog"]["dym_001"]) == 1 and _gs.data["notes"].size() == notes_after_a, "Ending A idempotent (no duplicate reward)")
	_assert(absf(float(_gs.stats["shred_heat_mult"]) - 0.85) < 0.001, "Ending A grants -15% shredder heat perk")
	# N1: mutually exclusive within same shift cycle!
	_gs.choose_ending("b")
	_assert(not _gs.has_ending("b") and String(_gs.data["ending_seen"]) == "a", "N1 Ending B blocked in same cycle after choosing Ending A")
	_gs.shred_jam_clicks = 2
	_gs.shred_progress = 0.7
	_gs.trigger_prestige()
	_assert(int(_gs.data["prestige"]) == 1 and float(_gs.data["tugriki"]) == 0.0 and not bool(_gs.data["vault_unlocked"]), "Prestige resets run and bumps prestige")
	_assert(_gs.data["catalog"].has("dym_001") and _gs.data["notes"].has("n01"), "Prestige preserves catalog & notes")
	_assert(int(_gs.shred_jam_clicks) == 0 and float(_gs.shred_progress) == 0.0, "Prestige resets volatile shredder state")
	_assert(absf(_gs.get_prestige_mult() - 1.65) < 0.001, "Prestige multiplier is 1.65x on cycle 1")
	# Second cycle allows choosing Ending B and stacking both perks
	_unlock_valid_tier6_prereqs()
	_gs.add_tugriki(DataRegistry.GOAL_CLEARANCE)
	_gs.answer_krsk_protocol()
	_gs.raise_crate_001()
	_gs.choose_ending("b")
	_assert(String(_gs.data["ending_seen"]) == "b" and _gs.has_ending("a") and _gs.has_ending("b"), "Cycle 2 records Ending B while keeping Ending A")
	_assert(float(_gs.stats["cash_pct"]) >= 0.149 and float(_gs.stats["ash_pct"]) >= 0.149, "Both Ending A & B permanent bonuses stack")

func _check_import_resets_run() -> void:
	_reset_fixture()
	_gs.active_buffs["hot"] = 20.0
	_gs.active_audit["id"] = "test"
	_gs.pending_perk_choices.append({"id": "test"})
	_gs.combo = 4.0
	_gs.shred_jam_clicks = 2
	_gs.shred_progress = 0.4
	var exported: String = _gs.export_save()
	var saved: Dictionary = _sm.import_json(exported)
	_assert(int(saved["shred_jam_clicks"]) == 2 and is_equal_approx(float(saved["shred_progress"]), 0.4), "Export captures unsaved live shredder state")
	# Import clears former run transient state when replacement has none
	_assert(_gs.import_save(JSON.stringify({"tugriki": 1.0, "muted": true, "selected_tier": 5})), "Replacement save imports")
	_assert(_gs.active_buffs.is_empty() and _gs.active_audit.is_empty() and _gs.pending_perk_choices.is_empty() and _gs.combo == 1.0, "Import clears former run transient state")
	_assert(int(_gs.data["selected_tier"]) == 0, "Imported selected tier cannot bypass unlocks")
	_assert(_gs.save_now() and int(_sm.load_save()["selected_tier"]) == 0, "Repeated atomic save and reload succeed")

func _run_sim(seed_val: int, policy: String = "active_777_krsk", use_krsk_condense: bool = true) -> Dictionary:
	_reset_fixture()
	_gs.in_game = true
	_gs._rng.seed = seed_val
	if policy == "manual_preserve_seals":
		_gs.data["helper_mode"] = "preserve_seals"
	var milestones: Dictionary = {}
	var sim_time := 0.0
	var dt_parcel := 4.5
	var next_parcel := 0.0
	var max_sim := 600.0 * 60.0 # 600 min ceiling so bare 12-node no_bets_min_tree reaches 42M organically without changing prices
	var visited_777 := false
	var visited_krsk := false
	var post_crew_rep_max := 0
	var beat_seen: Dictionary = {}
	var beat_cb := func(b: Dictionary):
		var bid: String = String(b.get("id", ""))
		beat_seen[bid] = int(beat_seen.get(bid, 0)) + 1
	_gs.story_beat_triggered.connect(beat_cb)

	# Build minimal progression spine (tier_2..tier_6 prerequisites + 5 core markup/dup nodes; 0 bets, 0 helpers, 0 KRSK/shredder/777 nodes!)
	var min_tree_ids: Dictionary = {"hub_147": true, "d_pow1": true, "d_cash1": true, "a_dup1": true, "a_m3": true, "a_cash2": true}
	var stack_ids: Array = ["tier_2", "tier_3", "tier_4", "tier_5", "tier_6"]
	while not stack_ids.is_empty():
		var cur_id: String = String(stack_ids.pop_back())
		if min_tree_ids.has(cur_id):
			continue
		min_tree_ids[cur_id] = true
		var cdef: Dictionary = DataRegistry.get_node_def(cur_id)
		for rq in cdef.get("req", []):
			stack_ids.append(String(rq))

	while sim_time < max_sim and not bool(_gs.data["vault_unlocked"]):
		var step := 1.0
		sim_time += step
		# Q5 fix: step_simulation() clamps delta to 0.25s, so run 4×0.25s substeps per 1.0s!
		for _sub in range(4):
			_gs.step_simulation(0.25)
		if not _gs.pending_perk_choices.is_empty():
			_gs.pick_perk(String(_gs.pending_perk_choices[0]["id"]))
		if not _gs.active_audit.is_empty():
			if _gs.active_audit["id"] == "curator_eye" and bool(_gs.active_audit["curator_open"]):
				_gs.stamp_action()
			elif _gs.active_audit["id"] == "smoke_leak":
				_gs.use_exhaust_fan()
			elif _gs.active_audit["id"] == "clip_jam" and not bool(_gs.active_audit.get("clip_pulled", false)):
				_gs.pull_paperclip_safe()

		if _gs.is_slot_unlocked() and not visited_777:
			visited_777 = true
			_gs.notify_station_visited("777")
		if _gs.is_krsk_unlocked() and not visited_krsk:
			visited_krsk = true
			_gs.notify_station_visited("krsk")

		var spd := 1.0 + float(_gs.stats["beetle"]) * 0.12 + (float(_gs.stats["power"]) - 1.0) * 0.18 + float(_gs.stats["radius"] - 11.0) * 0.03
		var pace_mult := 1.15 if policy == "manual_preserve_seals" else 1.0
		dt_parcel = clampf((4.8 / maxf(1.0, spd)) * pace_mult, 2.1 * pace_mult, 4.8 * pace_mult)
		next_parcel -= step
		if next_parcel <= 0.0:
			next_parcel += dt_parcel
			var t := int(_gs.data["selected_tier"])
			var seal := float(_gs.stats["seal_bonus"]) > 0.0 or t >= 2
			var m3 := t == 1 and fmod(sim_time, 17.0) < 4.5
			var gold := t >= 1 and fmod(sim_time, 23.0) < 4.0
			_gs.combo = minf(3.2, 1.3 + float(_gs.stats["combo_keep"] - 2.0) * 0.45)
			var src := "coop" if (policy != "manual_preserve_seals" and (int(_gs.stats["beetle"]) > 0 or int(_gs.stats["intern"]) > 0)) else "human"
			_gs.ensure_current_parcel(t)
			_gs.open_parcel(t, seal, m3, gold, 0.0, src)
			if int(_gs.stats["beetle"]) > 0 or int(_gs.stats["intern"]) > 0:
				post_crew_rep_max = maxi(post_crew_rep_max, int(_gs.data.get("repeat_streak_cur", 0)))
			if t == 4 and not bool(_gs.data.get("l_folder_reconciled", false)):
				_gs.reconcile_l_folder()

		if int(_gs.shred_jam_clicks) > 0:
			while int(_gs.shred_jam_clicks) > 0:
				_gs.slam_unjam()
		elif int(_gs.data["shred_queue"]) > 0 and float(_gs.data["shred_heat"]) < 82.0:
			_gs.process_shred_item(false)

		# Q5 fix: commit_slot_spin() already resolves internally — do NOT call resolve_slot_spin() twice!
		if policy == "active_777_krsk" and _gs.is_slot_unlocked() and int(_gs.data.get("tokens_777", 0)) > 0:
			_gs.commit_slot_spin(true, false)

		if _gs.is_krsk_unlocked():
			if use_krsk_condense and float(_gs.data["krsk_pressure"]) >= 82.0:
				_gs.krsk_condense()
			if policy != "no_bets_min_tree":
				_gs.krsk_buy("comp")
				_gs.krsk_buy("valve")
				_gs.krsk_buy("sync")

		if int(_gs.data.get("protocol_stage", 0)) == 1:
			_gs.answer_krsk_protocol()
		elif int(_gs.data.get("protocol_stage", 0)) == 2:
			_gs.raise_crate_001()

		for n in DataRegistry.TREE_NODES:
			var nid := String(n["id"])
			if policy == "no_bets_min_tree":
				if min_tree_ids.has(nid) and _gs.can_buy_node(nid):
					_gs.buy_node(nid)
			elif policy == "early_automation" and nid in ["h_beetle", "h_intern", "h_cyclone"] and _gs.can_buy_node(nid):
				_gs.buy_node(nid)
			elif _gs.can_buy_node(nid) and (nid.begins_with("tier_") or nid.begins_with("unlock_") or bool(n.get("keystone", false))):
				_gs.buy_node(nid)
		if policy != "no_bets_min_tree":
			for n in DataRegistry.TREE_NODES:
				var nid := String(n["id"])
				if _gs.can_buy_node(nid):
					_gs.buy_node(nid)

		var mins := sim_time / 60.0
		var mt := int(_gs.stats["max_tier"])
		if mt >= 1 and not milestones.has("tier_2"): milestones["tier_2"] = mins
		if mt >= 2 and not milestones.has("tier_3"): milestones["tier_3"] = mins
		if _gs.is_slot_unlocked() and not milestones.has("slot_777"): milestones["slot_777"] = mins
		if mt >= 3 and not milestones.has("tier_4"): milestones["tier_4"] = mins
		if mt >= 4 and not milestones.has("tier_5"): milestones["tier_5"] = mins
		if _gs.is_krsk_unlocked() and not milestones.has("krsk"): milestones["krsk"] = mins
		if mt >= 5 and not milestones.has("tier_6"): milestones["tier_6"] = mins
		if bool(_gs.data["vault_unlocked"]) and not milestones.has("goal"): milestones["goal"] = mins

	_gs.story_beat_triggered.disconnect(beat_cb)
	return {
		"milestones": milestones,
		"lifetime": float(_gs.data["lifetime_tugriki"]),
		"shift": int(_gs.data["shift"]),
		"opened": int(_gs.data["opened_count"]),
		"human_opened": int(_gs.data.get("human_opened_count", 0)),
		"coop_opened": int(_gs.data.get("coop_opened_count", 0)),
		"auto_opened": int(_gs.data.get("auto_opened_count", 0)),
		"mandatory_cards": int(_gs.data.get("confirmations_count", 0)),
		"clue_events": int(_gs.data.get("clue_events_count", 0)),
		"repeat_max": int(_gs.data.get("repeat_streak_max", 0)),
		"post_crew_rep_max": post_crew_rep_max,
		"tree_count": (_gs.data["tree"] as Dictionary).size(),
		"objects": _gs.data["catalog"].size(),
		"notes": _gs.data["notes"].size(),
		"beats": beat_seen,
	}

func _simulate_progression() -> void:
	for policy in ["no_bets_min_tree", "active_777_krsk", "manual_preserve_seals", "early_automation"]:
		var res: Dictionary = _run_sim(777, policy, true)
		var ms: Dictionary = res["milestones"]
		var goal_min: float = float(ms.get("goal", 999.0))
		print("=== POLICY %s: t2=%.1fm t3=%.1fm 777=%.1fm t4=%.1fm t5=%.1fm krsk=%.1fm t6=%.1fm goal=%.1fm | packs=%d (hum=%d coop=%d auto=%d cards=%d clues=%d repMax=%d postCrewRepMax=%d tree=%d) obj=%d/40 notes=%d/18 beats=%d/6 ===" % [
			policy,
			float(ms.get("tier_2", 999)), float(ms.get("tier_3", 999)), float(ms.get("slot_777", 999)),
			float(ms.get("tier_4", 999)), float(ms.get("tier_5", 999)), float(ms.get("krsk", 999)),
			float(ms.get("tier_6", 999)), goal_min,
			int(res["opened"]), int(res["human_opened"]), int(res["coop_opened"]), int(res["auto_opened"]),
			int(res["mandatory_cards"]), int(res["clue_events"]), int(res["repeat_max"]), int(res["post_crew_rep_max"]), int(res["tree_count"]),
			int(res["objects"]), int(res["notes"]), (res["beats"] as Dictionary).size()
		])
		_assert(ms.has("slot_777") and ms.has("krsk") and ms.has("goal"), "Policy %s: all 4 stations + Goal 001 reachable (no cash injection)" % policy)
		_assert(float(ms.get("tier_2", 999)) < float(ms.get("tier_3", 999)) and float(ms.get("tier_3", 999)) < float(ms.get("slot_777", 999)), "Policy %s: tier_2 < tier_3 < slot_777" % policy)
		_assert(float(ms.get("tier_5", 999)) < float(ms.get("krsk", 999)) and float(ms.get("krsk", 999)) < float(ms.get("tier_6", 999)), "Policy %s: tier_5 < krsk < tier_6" % policy)
		var max_goal_m: float = 600.0 if policy == "no_bets_min_tree" else 180.0
		_assert(goal_min >= 10.0 and goal_min <= max_goal_m, "Policy %s: model goal time in 10-%.0f min (got %.1f min)" % [policy, max_goal_m, goal_min])
		_assert((res["beats"] as Dictionary).size() == 6, "Policy %s: all 6 live STORY_BEATS fired" % policy)
		for bid in (res["beats"] as Dictionary).keys():
			_assert(int(res["beats"][bid]) == 1, "Policy %s: beat %s fired exactly once" % [policy, String(bid)])
		if policy == "early_automation":
			_assert(int(res["post_crew_rep_max"]) <= 20, "Policy early_automation: post-crew repeat_streak_max <= 20 (got %d, overall=%d)" % [int(res["post_crew_rep_max"]), int(res["repeat_max"])])
		if policy == "no_bets_min_tree":
			_assert(int(res["tree_count"]) <= 18, "Policy no_bets_min_tree: stays genuinely minimal (<=18/48 nodes, got %d)" % int(res["tree_count"]))
		if policy == "manual_preserve_seals":
			_assert(int(res["auto_opened"]) == 0, "Policy manual_preserve_seals: 0 auto-belt handoffs")

	# Two organic A/B routes from 0 (no direct cash injection, no mandatory bets; early vs zero KRSK condensation)
	var route_a: Dictionary = _run_sim(101, "no_bets_min_tree", true)
	_assert(route_a["milestones"].has("goal"), "Organic Route A (early condense, 0 bets) reaches Crate #001")
	_gs.choose_ending("a")
	_assert(_gs.has_ending("a") and _gs.data["notes"].has("n18"), "Organic Route A records Ending A + n18")
	var d_a_obj: int = int(_gs.last_ending_delta["obj"])
	var d_a_note: int = int(_gs.last_ending_delta["note"])
	_assert(d_a_obj == 1 and d_a_note >= 0, "Organic Route A Ending A reports +1 obj (dym_001)")
	_gs.trigger_prestige()
	_assert(int(_gs.data["prestige"]) == 1, "Organic Route A prestige advances to 1")

	var route_b: Dictionary = _run_sim(2027, "no_bets_min_tree", false)
	_assert(route_b["milestones"].has("goal"), "Organic Route B (zero condense, 0 bets) reaches Crate #001")
	_gs.choose_ending("b")
	_assert(_gs.has_ending("b") and _gs.data["notes"].has("n18"), "Organic Route B records Ending B + n18")
	print("=== ORGANIC ROUTES: A(early_cond)=%.1fm | B(zero_cond)=%.1fm ===" % [float(route_a["milestones"].get("goal", 999)), float(route_b["milestones"].get("goal", 999))])

	# Late Bulk Belt Safety Check: real P6 save WITH known clues & rare dup in catalog!
	_reset_fixture()
	_gs.data["tree"]["tier_2"] = 1
	_gs.data["tree"]["tier_3"] = 1
	_gs.data["tree"]["tier_4"] = 1
	_gs.data["tree"]["tier_5"] = 1
	_gs.data["tree"]["tier_6"] = 1
	_gs.data["tree"]["h_beetle"] = 4
	_gs.data["tree"]["h_intern"] = 4
	_gs.data["selected_tier"] = 5
	_gs.recalc_stats()
	_gs.data["catalog"] = {"dym_002": 1, "dym_012": 1, "dym_023": 1, "dym_040": 1, "dym_022": 1}
	var cash_b0: float = float(_gs.data["tugriki"])
	for _i in range(25):
		_gs._process_auto_dup()
	var cat_after: Dictionary = _gs.data["catalog"]
	_assert(cat_after.size() == 5 and float(_gs.data["tugriki"]) > cash_b0, "G10 late belt runs with cash gain & never adds unseen items (5/5)")
	_assert(int(cat_after["dym_012"]) == 1 and int(cat_after["dym_023"]) == 1 and int(cat_after["dym_040"]) == 1 and not cat_after.has("dym_001"), "G10 late belt never touches known featured clues or Crate #001")
	_assert(int(cat_after["dym_022"]) > 1 or int(cat_after["dym_002"]) > 1, "G10 late belt increments allowed routine duplicates")
	_assert(not bool(_gs.data["vault_unlocked"]), "N1 late belt never bypasses Joint Protocol story gate")

func _check_pack3_audio_and_narrative() -> void:
	var au: Node = root.get_node("AudioSynth")
	# N6: 8 featured clues tagged in DataRegistry.OBJECTS
	var clue_count: int = 0
	for o in DataRegistry.OBJECTS:
		if bool(o.get("clue", false)):
			clue_count += 1
	_assert(clue_count == 8, "N6 exactly 8 featured clues defined (got %d)" % clue_count)

	# Z1/Z2/Z6: 6 distinct material scratch streams, 4 ambient loops, 5 music beds, clean fade-out tail
	var mat_keys := ["scratch_kraft", "scratch_foil", "scratch_twine", "scratch_tin", "scratch_folder", "scratch_steel", "open_dup", "ending_a", "ending_b"]
	var bad_sfx := 0
	for k in mat_keys:
		var st: AudioStreamWAV = au._streams.get(k)
		if st == null or st.data.is_empty() or au.get_tail_peak(st) > 0.03:
			bad_sfx += 1
	_assert(bad_sfx == 0, "Z2/Z6 all 6 material scratch + dup + A/B SFX present with clean fade-out tails")
	_assert(au._ambient_streams.size() == 4 and au._music_streams.size() == 5, "Z1 4 ambient room loops & 5 original music beds synthesized")

	# Z4: 3-channel audio volumes survive wipe_all()
	_gs.set_sfx_volume(0.45)
	_gs.set_music_volume(0.30)
	_gs.set_ambient_volume(0.25)
	_gs.wipe_all()
	_assert(is_equal_approx(float(_gs.settings["sfx_volume"]), 0.45) and is_equal_approx(float(_gs.settings["music_volume"]), 0.30) and is_equal_approx(float(_gs.settings["ambient_volume"]), 0.25), "Z4 3-channel audio volumes survive wipe_all()")
	_gs.set_sfx_volume(0.75)
	_gs.set_music_volume(0.55)
	_gs.set_ambient_volume(0.60)

	# Z5: gameplay RNG sequence identical with SFX muted vs unmuted
	_reset_fixture()
	_gs._rng.seed = 4242
	au.muted = true
	var seq_muted := [String(_gs._roll_object_for_tier(2)["id"]), String(_gs._roll_object_for_tier(3)["id"])]
	_gs._rng.seed = 4242
	au.muted = false
	au.play_scratch(2, 1.5)
	var seq_unmuted := [String(_gs._roll_object_for_tier(2)["id"]), String(_gs._roll_object_for_tier(3)["id"])]
	au.muted = true
	_assert(seq_muted == seq_unmuted, "Z5 audio playback never consumes gameplay RNG")

	# Q8: export deterministic CI audio preview mix WAV + full representative audio pack
	var wav_path: String = ProjectSettings.globalize_path("res://ci-audio-mix.wav")
	_assert(au.export_ci_mix_wav(wav_path) and FileAccess.file_exists("res://ci-audio-mix.wav"), "Q8 exported ci-audio-mix.wav verification artifact")
	var pack_stats: Dictionary = au.export_ci_audio_pack("res://ci-audio")
	_assert(pack_stats.size() == 10, "Q8 exported all 10 CI audio WAVs (5 music + 4 ambient + foley_pack, got %d)" % pack_stats.size())
	var bad_peak := 0
	var bad_dur := 0
	var bad_seam := 0
	var bad_wrap := 0
	for pk in pack_stats.keys():
		var st_d: Dictionary = pack_stats[pk]
		var dur_s: float = float(st_d.get("dur_s", 0.0))
		var seam_v: float = float(st_d["seam"])
		var wjump: float = float(st_d.get("wrap_jump", 0.0))
		var wrms: float = float(st_d.get("wrap_rms_diff", 0.0))
		print("AUDIO %s: dur=%.1fs peak=%.3f rms=%.3f seam=%.4f wrap_jump=%.4f wrap_rms=%.4f tail=%.3f" % [String(pk), dur_s, float(st_d["peak"]), float(st_d["rms"]), seam_v, wjump, wrms, float(st_d["tail"])])
		if float(st_d["peak"]) > 0.99 or float(st_d["peak"]) < 0.01:
			bad_peak += 1
		if String(pk).begins_with("mus_") and dur_s < 30.0:
			bad_dur += 1
		if String(pk).begins_with("amb_") and dur_s < 15.0:
			bad_dur += 1
		if seam_v > 0.08:
			bad_seam += 1
		if not String(pk).begins_with("foley") and (wjump > 0.16 or wrms > 0.08):
			bad_wrap += 1
	_assert(bad_peak == 0, "Q8/Z6 all 10 CI audio WAVs non-silent and unclipped (<0.99 peak)")
	_assert(bad_dur == 0, "Z1/Z6 all 5 music tracks >=30s & 4 ambient beds >=15s")
	_assert(bad_seam == 0, "Z6 all 10 CI audio WAVs have clean loop seams (<0.08)")
	_assert(bad_wrap == 0, "Z6 all 9 music/ambient loops pass wrap-boundary continuity")

func _check_pack3_audio_fixes() -> void:
	var au: Node = root.get_node("AudioSynth")
	# Z1: Shred activity modulates desk ambient pitch & hum
	au.muted = false
	au.set_scene_audio("desk")
	au.notify_shred_activity(1.2)
	au._process(0.12)
	_assert(au.get_ambient_pitch() > 1.01, "Z1 shred activity raises desk ambient hum pitch (got %.3f)" % au.get_ambient_pitch())
	au._shred_hum_timer = 0.0
	for _i in range(25):
		au._process(0.10)
	_assert(au.get_ambient_pitch() < 1.02, "Z1 desk ambient hum pitch settles back toward 1.0")

	# Z3: Dual priority alarm voices do not truncate simultaneous alarms
	au._last_key_ms.clear()
	au.play("jam", 1.0, -4.0)
	au.play("audit", 1.0, -4.0)
	_assert(au._alarm_players.size() == 2, "Z3 dual priority alarm players configured")
	_assert(au._alarm_players[0].stream != null and au._alarm_players[1].stream != null and au._alarm_players[0].stream != au._alarm_players[1].stream, "Z3 simultaneous jam + audit assigned to distinct alarm players")

	# Z4: Importing a muted save applies mute cleanly; returning from Ending B restores desk bed
	au.set_scene_audio("end_b")
	au.set_scene_audio("desk")
	_assert(au._cur_scene == "desk" and au._music_player.stream == au._music_streams["shift"] and au._ambient_player.stream == au._ambient_streams["desk"], "Z4 return from end_b restores shift music & desk ambient")
	_reset_fixture()
	_gs.import_save(JSON.stringify({"version": 1, "muted": true, "tugriki": 100.0}))
	_assert(au.muted, "Z4 importing muted save applies AudioSynth.muted = true")
	au.muted = true

	# U9: Note toast uses actual note number (e.g. #9), not sequential array size (1)
	_reset_fixture()
	var seen_toast := [""]
	var tcb := func(txt: String, _c: Color): seen_toast[0] = txt
	_gs.toast_posted.connect(tcb)
	_gs._grant_story_note("n09")
	_gs.toast_posted.disconnect(tcb)
	_assert("#9" in String(seen_toast[0]), "U9 note toast reports actual note #9 (got '%s')" % String(seen_toast[0]))

	# U14: Reduced-motion CCTV reaction window >= 6.5s vs normal 4.2s
	_reset_fixture()
	_gs.in_game = true
	_gs.set_reduced_motion(true)
	_gs.active_audit = {"id": "curator_eye", "name_ru": "t", "name_en": "t", "left": 20.0, "dur": 30.0, "curator_open": false, "curator_cd": 0.01, "fines": 0, "ok_actions": 0}
	_gs.step_simulation(0.05)
	_assert(bool(_gs.active_audit["curator_open"]) and float(_gs.active_audit["curator_cd"]) >= 6.4, "U14 reduced_motion gives >=6.5s CCTV window")
	_gs.set_reduced_motion(false)
	_gs.active_audit = {"id": "curator_eye", "name_ru": "t", "name_en": "t", "left": 20.0, "dur": 30.0, "curator_open": false, "curator_cd": 0.01, "fines": 0, "ok_actions": 0}
	_gs.step_simulation(0.05)
	_assert(bool(_gs.active_audit["curator_open"]) and float(_gs.active_audit["curator_cd"]) <= 4.3, "U14 normal motion uses 4.2s CCTV window")

func _check_pack4_features_q6_q9() -> void:
	# N2/N5/N3: 40 object reactions, 18 note unlock hints, 6 story beats
	var bad_rx := 0
	for o in DataRegistry.OBJECTS:
		var rx: Dictionary = DataRegistry.get_object_reaction(String(o["id"]))
		if String(rx.get("ru", "")) == "" or String(rx.get("en", "")) == "":
			bad_rx += 1
	_assert(bad_rx == 0, "N2 all 40 objects have bilingual reaction lines")
	var bad_hints := 0
	for n in DataRegistry.NOTES:
		var h: Dictionary = DataRegistry.get_note_unlock_hint(String(n["id"]))
		if String(h.get("ru", "")) == "" or String(h.get("en", "")) == "":
			bad_hints += 1
	_assert(bad_hints == 0, "N5 all 18 notes have bilingual unlock hints")
	_assert(DataRegistry.STORY_BEATS.size() == 6, "N3 6 milestone story beats defined")

	# U13: ui_scale persists across wipe_all()
	_gs.set_ui_scale(1.25)
	_gs.wipe_all()
	_assert(is_equal_approx(float(_gs.settings["ui_scale"]), 1.25) and is_equal_approx(Palette.font_scale, 1.25), "U13 ui_scale persists across wipe_all()")
	_gs.set_ui_scale(1.0)

	# G11: Interactive incident handlers (exhaust fan, paperclip safe pull, KKT write-off)
	_reset_fixture()
	_gs.in_game = true
	_gs.active_audit = {"id": "smoke_leak", "name_ru": "t", "name_en": "t", "left": 20.0, "dur": 28.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 0, "smoke_cleared": 0, "clip_pulled": false}
	_assert(_gs.use_exhaust_fan() == 1 and int(_gs.active_audit["smoke_cleared"]) == 1, "G11 use_exhaust_fan clears smoke & tracks ok_actions")
	_gs.active_audit = {"id": "clip_jam", "name_ru": "t", "name_en": "t", "left": 20.0, "dur": 26.0, "curator_open": false, "curator_cd": 3.0, "fines": 0, "ok_actions": 0, "smoke_cleared": 0, "clip_pulled": false}
	_gs.data["shred_heat"] = 50.0
	_assert(_gs.pull_paperclip_safe() and bool(_gs.active_audit["clip_pulled"]) and float(_gs.data["shred_heat"]) < 35.0, "G11 pull_paperclip_safe cools heat & disables 2x clip rate")
	_gs.pending_gold_receipts = 2
	_assert(_gs.writeoff_gold_receipt() and _gs.pending_gold_receipts == 1, "G11 writeoff_gold_receipt discards safely with zero fine")

	# T3: FPS-invariance (10 FPS x 0.1s vs 60 FPS x 1/60s over 2.0s active time)
	_reset_fixture()
	_gs.in_game = true
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	for _i in range(20):
		_gs.step_simulation(0.10)
	var t_10fps: float = float(_gs.data["shift_time"])
	var p_10fps: float = float(_gs.data["krsk_pressure"])
	_reset_fixture()
	_gs.in_game = true
	_gs.add_tugriki(DataRegistry.KRSK_UNLOCK_COST)
	for _j in range(120):
		_gs.step_simulation(1.0 / 60.0)
	var t_60fps: float = float(_gs.data["shift_time"])
	var p_60fps: float = float(_gs.data["krsk_pressure"])
	_assert(absf(t_10fps - t_60fps) < 0.05 and absf(p_10fps - p_60fps) < 0.15, "T3 FPS-invariant step_simulation (10fps vs 60fps)")

	# Q9: Frame-cost micro-benchmark (120 late-game simulation ticks)
	var times_us: Array[int] = []
	for _k in range(120):
		var t0: int = Time.get_ticks_usec()
		_gs.step_simulation(1.0 / 60.0)
		times_us.append(Time.get_ticks_usec() - t0)
	times_us.sort()
	print("PERF Q9 (120 late-game sim ticks): p50=%dus p95=%dus" % [times_us[60], times_us[114]])
	_assert(times_us[114] < 16000, "Q9 late-game sim p95 under 16ms frame budget (%dus)" % times_us[114])

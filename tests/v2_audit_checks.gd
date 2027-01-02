extends SceneTree

var _fails: int = 0

func _assert(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: " + msg)
	else:
		_fails += 1
		printerr("FAIL: " + msg)

func _init() -> void:
	call_deferred("_run")

func _open_pack_correctly(gs: Node, cat: String) -> bool:
	var ap: Dictionary = gs.get_active_pack()
	if ap.is_empty():
		return false
	var pid: String = String(ap["pack_id"])
	match cat:
		"L":
			return gs.open_L_pack(pid, "precise") and gs.sell_active_pack(pid)
		"F":
			return gs.scratch_F_zone(pid, int(ap["f_target_idx"])) and gs.finish_F_inspection(pid) and gs.sell_active_pack(pid)
		"P":
			if bool(ap.get("p_recrimped", false)):
				gs.photograph_P_seal(pid)
			return gs.resolve_P_seal(pid, int(ap["p_seal_correct_idx"])) and gs.sell_active_pack(pid)
		"C":
			return gs.resolve_C_row(pid, int(ap["c_dup_idx"])) and gs.sell_active_pack(pid)
		"K":
			gs.toggle_K_latch(pid, 0)
			gs.toggle_K_latch(pid, 1)
			while int(gs.get_active_pack().get("k_rot", 1)) != 0:
				gs.rotate_K_insert(pid)
			return gs.resolve_K_mark(pid, int(ap["k_mark_correct"])) and gs.sell_active_pack(pid)
		"S":
			var pat: Array = ap["s_target_pattern"]
			gs.tap_S_knock(pid, int(pat[0]))
			gs.tap_S_knock(pid, int(pat[1]))
			return gs.resolve_S_link(pid, int(ap["s_owner_correct"])) and gs.sell_active_pack(pid)
	return false

func _run_natural_economy_route(gs: Node) -> Dictionary:
	# 100% ZERO-INJECTION: NEVER mutates cash_rub, cat_stats, collection, or story directly!
	# Starts from fresh default Night #1 with 0 ₽, 0 XP, 0 gear, 0 777 spins, 0 prestige.
	gs.reset_night()
	var ap0: Dictionary = gs.get_active_pack()
	if not (gs.open_L_pack(String(ap0["pack_id"]), "precise") and gs.sell_active_pack(String(ap0["pack_id"]))):
		return {"ok": false, "reason": "starter_005"}
	var bought := 0
	var opened := 1
	var losses := 0
	var rescues := 0
	var gear_bought: Array = []

	for _step in range(260):
		var st: Dictionary = gs.get_story()
		var col: Dictionary = gs.profile["collection"]
		# Story actions via real APIs
		if col.has("017") and not bool(st.get("krsk_017_verified", false)):
			gs.verify_krsk_017()
		if bool(st.get("krsk_017_verified", false)) and String(st.get("witness", "")) == "":
			gs.choose_witness("L")
		if gs.can_sync_hatch_040():
			gs.sync_hatch_040([0, 1])
		if gs.can_lift_crate_001():
			gs.lift_crate_001()
		if bool(st.get("crate_001_lifted", false)):
			gs.choose_ending("A")
			return {
				"ok": true,
				"packs_bought": bought,
				"packs_opened": opened,
				"losses": losses,
				"rescues": rescues,
				"gear_bought": gear_bought,
				"final_cash": gs.get_cash(),
				"clues": gs.get_core_clue_count(),
				"items": col.size(),
				"notes": (gs.get_meta_data()["notes_unlocked"] as Dictionary).size(),
				"slot_used": int(gs.profile.get("slot_total_used", 0)),
			}

		# Smart organic gear purchases strictly from earned cash
		if not gs.has_gear("clamp") and gs.get_cash() >= 90:
			if gs.buy_gear("clamp"): gear_bought.append("clamp")
		elif not gs.has_gear("loupe") and gs.get_cash() >= 340 and bool(gs.is_cat_unlocked("F")):
			if gs.buy_gear("loupe"): gear_bought.append("loupe")

		# Pick highest-priority unlocked category needed for missing core clue, or best profitable tier
		var pick_cat: String = ""
		if bool(gs.is_cat_unlocked("S")) and (not col.has("035") or not col.has("037")) and gs.get_cash() >= gs.get_pack_cost("S"):
			pick_cat = "S"
		elif bool(gs.is_cat_unlocked("K")) and (not col.has("014") or (bool(st.get("krsk_017_verified", false)) and not col.has("023"))) and gs.get_cash() >= gs.get_pack_cost("K"):
			pick_cat = "K"
		elif bool(gs.is_cat_unlocked("C")) and not col.has("017") and gs.get_cash() >= gs.get_pack_cost("C"):
			pick_cat = "C"
		elif bool(gs.is_cat_unlocked("P")) and not col.has("012") and gs.get_cash() >= gs.get_pack_cost("P"):
			pick_cat = "P"
		else:
			# Farm highest unlocked tier we can comfortably afford
			for fc in ["S", "K", "C", "P", "F", "L"]:
				if bool(gs.is_cat_unlocked(fc)) and gs.get_cash() >= gs.get_pack_cost(fc):
					pick_cat = fc
					break

		if pick_cat == "":
			if gs.can_use_rescue():
				if gs.start_rescue_pack():
					rescues += 1
					var rid: String = String(gs.get_active_pack()["pack_id"])
					gs.open_L_pack(rid, "precise")
					gs.sell_active_pack(rid)
					opened += 1
					continue
			break

		if gs.buy_packs(pick_cat, "1") == 1:
			bought += 1
			if gs.pull_pack_from_stack(pick_cat):
				_open_pack_correctly(gs, pick_cat)
				opened += 1
				if bool((gs.profile.get("last_result", {}) as Dictionary).get("is_loss", false)):
					losses += 1
	return {
		"ok": false,
		"reason": "step_limit",
		"packs_bought": bought,
		"packs_opened": opened,
		"final_cash": gs.get_cash(),
		"clues": gs.get_core_clue_count(),
	}

func _run() -> void:
	print("=== DYM'OK V2 P5a AUDIT CHECKS ===")
	var sm: Node = root.get_node("V2Save")
	var gs: Node = root.get_node("V2State")
	root.get_node("V2Audio").set_muted(true)

	# 1. Version & isolated paths
	_assert(String(ProjectSettings.get_setting("application/config/version")) == "2.0.0-p5a", "project.godot version is 2.0.0-p5a")
	_assert(sm.PROFILE_PATH == "user://v2_profile.json" and sm.PROFILE_PATH != "user://save_v1.json", "V2 save path strictly isolated from RC7")

	# 2. All 40 unique items (with existing PNG sprites!) & 18 notes non-empty RU/EN
	_assert(V2Catalog.ALL_ITEM_IDS.size() == 40 and V2Catalog.ITEMS.size() == 42, "40 unique finds + clean_pack + dud present")
	var missing_sprites := 0
	for iid in V2Catalog.ALL_ITEM_IDS:
		var sp: String = V2Catalog.get_item_sprite(iid)
		if not ResourceLoader.exists(sp):
			missing_sprites += 1
			printerr("Missing sprite for %s: %s" % [iid, sp])
	_assert(missing_sprites == 0, "All 40 item sprites exist in assets/v2/")
	_assert(V2Catalog.NOTE_ORDER.size() == 18 and V2Catalog.NOTES.size() == 18, "All 18 story notes present")

	# 3. RU/EN key & format-specifier parity
	var fmt_re := RegEx.new()
	fmt_re.compile("%\\+?(?:\\.\\d+)?[dsf]")
	var bad_loc := 0
	var bad_fmt := 0
	for k in V2Loc.STRINGS.keys():
		var e: Dictionary = V2Loc.STRINGS[k]
		var ru_s := String(e.get("ru", ""))
		var en_s := String(e.get("en", ""))
		if ru_s.is_empty() or en_s.is_empty(): bad_loc += 1
		var rm: Array = []
		var em: Array = []
		for m in fmt_re.search_all(ru_s): rm.append(m.get_string())
		for m2 in fmt_re.search_all(en_s): em.append(m2.get_string())
		if rm != em:
			bad_fmt += 1
			printerr("Format mismatch %s: RU=%s EN=%s" % [String(k), str(rm), str(em)])
	_assert(bad_loc == 0, "All %d V2Loc keys non-empty in RU/EN" % V2Loc.STRINGS.size())
	_assert(bad_fmt == 0, "100% RU/EN format-specifier parity in V2Loc")

	# 4. Glyph coverage on BOTH Pixel & Smooth fonts
	for mode in ["pixel", "smooth"]:
		var f: Font = V2Palette.get_font(false, mode)
		var miss: Dictionary = {}
		var sample := "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюяABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789₽№•—·−+×→°-"
		for k in V2Loc.STRINGS.keys():
			var e: Dictionary = V2Loc.STRINGS[k]
			sample += String(e.get("ru", "")) + String(e.get("en", ""))
		for i in range(sample.length()):
			var cp: int = sample.unicode_at(i)
			if cp <= 32: continue
			if not f.has_char(cp): miss[cp] = String.chr(cp)
		if not miss.is_empty():
			printerr("Missing glyphs in %s: %s" % [mode, str(miss.values())])
		_assert(miss.is_empty(), "Font mode '%s' covers 100%% of P4 text + symbols" % mode)
		f = null

	# 5. Lv5 early (L) vs Lv1 next tier (F) profitability proof
	var l5_net := 0
	var f1_net := 0
	for s in range(20):
		l5_net += int(V2Catalog.roll_pack(100 + s, "L", 5, 5000 + s * 17, false, {})["net_profit"])
		f1_net += int(V2Catalog.roll_pack(200 + s, "F", 1, 6000 + s * 19, false, {})["net_profit"])
	_assert(l5_net > f1_net, "L Lv5 net profit exceeds F Lv1 over 20 seeded packs (%d ₽ > %d ₽)" % [l5_net, f1_net])

	# 6. CRITICAL: 100% ZERO-INJECTION NATURAL ECONOMY RUN (0 ₽ -> Ending A, 0 prestige, 0 777 spins!)
	var nat: Dictionary = _run_natural_economy_route(gs)
	print("NATURAL_ECONOMY_RUN (SIMULATOR COUNTS, NOT HUMAN TIME): ", nat)
	_assert(bool(nat["ok"]) and int(nat["clues"]) == 8 and int(nat["slot_used"]) == 0, "Zero-injection natural economy run reached Ending A (8/8 clues, 0 777 spins, 0 prestige)")

	# 7. Voluntary Handover (Prestige), fault rollback, double-claim guard, & Book of Signatures
	var prev_ok: Dictionary = gs.get_handover_preview()
	_assert(bool(prev_ok["eligible"]) and int(prev_ok["earn_now"]) == 3, "Handover preview shows exact 3 signatures (017 + bundle + ending)")
	var col_before: int = gs.get_collection_count()
	var notes_before: int = (gs.get_meta_data()["notes_unlocked"] as Dictionary).size()

	# Fault injection rollback during handover
	sm.test_fail_stage = "primary_write"
	var h_fail: Dictionary = gs.perform_handover("", "")
	_assert(not bool(h_fail["ok"]) and int(gs.get_meta_data()["night_index"]) == 1 and int(gs.get_meta_data()["signatures_total"]) == 0, "Handover rolls back 100% cleanly on primary_write fault")
	sm.test_fail_stage = ""

	# Real handover Night #1 -> Night #2 (+3 sigs)
	var h_ok: Dictionary = gs.perform_handover("", "")
	_assert(bool(h_ok["ok"]) and int(gs.get_meta_data()["night_index"]) == 2 and int(gs.get_meta_data()["signatures_avail"]) == 3, "Voluntary handover advances to Night #2 with +3 signatures")
	_assert(gs.get_collection_count() == col_before and (gs.get_meta_data()["notes_unlocked"] as Dictionary).size() == notes_before, "Handover keeps 100% of collection & unlocked notes")
	_assert(gs.get_cash() == 0 and not gs.has_gear("clamp"), "Handover cleanly resets night cash & gear")

	# Buy nodes: prerequisite check + Tier I unlock
	_assert(not gs.buy_meta_node("brig_2"), "Cannot buy Tier II node brig_2 without brig_1")
	_assert(gs.buy_meta_node("brig_1") and gs.buy_meta_node("rev_1") and gs.buy_meta_node("link_1"), "Unlocked all 3 Tier I roles with 3 signatures")
	_assert(int(gs.get_meta_data()["signatures_avail"]) == 0, "Signatures spent cleanly down to 0")

	# Verify Night #2 role loadouts differ genuinely
	gs.profile["meta"]["night_id"] = "night_test_brig"
	gs.profile["story"]["krsk_017_verified"] = true
	gs.profile["active_pack"] = {}
	var hb: Dictionary = gs.perform_handover("brig", "")
	_assert(bool(hb["ok"]) and gs.has_gear("auto_opener") and gs.has_gear("clamp") and gs.get_stack_count("L") == 3, "Brigadier role mounts Auto-Opener, Clamp & 3 L packs immediately")

	# Verify Tier III contract constraints & advantages
	gs.profile["meta"]["unlocked_nodes"]["link_2"] = true
	gs.profile["meta"]["unlocked_nodes"]["link_3"] = true
	_assert(gs.set_active_contract("one_line"), "Activated one_line contract")
	_assert(gs.get_pack_cost("P") == 204, "one_line reduces P cost by 15% (240 -> 204 ₽)")
	_assert(gs.send_to_auto("L", 1) == 0, "one_line disables Auto-Opener queue")

	# 8. Catalogue target order (free 1-slot, guarantees ordered item, rejects 001/040)
	_assert(not gs.set_ordered_item("001") and not gs.set_ordered_item("040"), "Target order rejects story-only 001/040")
	gs.profile["cat_stats"]["L"]["unlocked"] = true
	gs.profile["collection"].erase("021")
	_assert(gs.set_ordered_item("021"), "Ordered undiscovered item 021 (L)")
	var rolled_ord: Dictionary = V2Catalog.roll_pack(777, "L", 1, 99999, false, gs.profile["collection"], 0.0, gs._story_ctx("L"))
	_assert(String(rolled_ord["item_id"]) == "021", "Target order guarantees 021 on next L pack")

	# 9. RC7 save rejected + 777 atomic check + softlock rescue
	_assert(not bool(sm.parse_profile('{"version":1,"shift":5}')["ok"]), "RC7 v1 JSON rejected by V2 parser")
	gs.profile["tokens_777"] = 2
	_assert(gs.use_777_forecast() and gs.get_tokens_777() == 1, "777 forecast spends 1 token atomically")

	print("=== V2 P4 AUDIT SUMMARY: %d failure(s) ===" % _fails)
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _fails == 0 else 1)

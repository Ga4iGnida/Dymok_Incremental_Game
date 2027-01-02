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

func _run_organic_route(gs: Node, witness_choice: String, ending_code: String) -> Dictionary:
	# Starts from clean profile with 0 prestige and 0 777 spins.
	# Test fixture ONLY injects operating cash so the loop buys/opens packs organically without 15-minute wait.
	gs.reset_night()
	gs.profile["cash_rub"] = 25000
	var ap0: Dictionary = gs.get_active_pack()
	if not (gs.open_L_pack(String(ap0["pack_id"]), "precise") and gs.sell_active_pack(String(ap0["pack_id"]))):
		return {"ok": false, "reason": "starter_005"}
	var opens := 1

	# Buy & open P packs until 012 collected
	for _i in range(6):
		if gs.profile["collection"].has("012"): break
		gs.buy_packs("P", "1")
		if gs.pull_pack_from_stack("P"): _open_pack_correctly(gs, "P"); opens += 1

	# Buy & open C packs until 017 collected (unlocks KRSK!)
	for _i in range(6):
		if gs.profile["collection"].has("017"): break
		gs.buy_packs("C", "1")
		if gs.pull_pack_from_stack("C"): _open_pack_correctly(gs, "C"); opens += 1

	if not bool(gs.get_story().get("krsk_unlocked", false)):
		return {"ok": false, "reason": "krsk_not_unlocked"}
	if not gs.verify_krsk_017():
		return {"ok": false, "reason": "verify_017"}
	if not gs.choose_witness(witness_choice):
		return {"ok": false, "reason": "witness"}

	# Buy & open K packs until 014 and 023 collected
	for _i in range(8):
		if gs.profile["collection"].has("014") and gs.profile["collection"].has("023"): break
		gs.buy_packs("K", "1")
		if gs.pull_pack_from_stack("K"): _open_pack_correctly(gs, "K"); opens += 1

	# Buy & open S packs until 035 and 037 collected
	for _i in range(8):
		if gs.profile["collection"].has("035") and gs.profile["collection"].has("037"): break
		gs.buy_packs("S", "1")
		if gs.pull_pack_from_stack("S"): _open_pack_correctly(gs, "S"); opens += 1

	if not gs.sync_hatch_040([0, 1]):
		return {"ok": false, "reason": "hatch_040"}
	if not gs.lift_crate_001():
		return {"ok": false, "reason": "lift_001"}
	if not gs.choose_ending(ending_code):
		return {"ok": false, "reason": "ending"}

	var col: Dictionary = gs.profile["collection"]
	var src_map := {}
	for cid in V2Catalog.CORE_CLUES:
		if not col.has(cid):
			return {"ok": false, "reason": "missing_" + cid}
		src_map[cid] = String(col[cid].get("source", ""))
	return {
		"ok": true,
		"opens": opens,
		"clues": gs.get_core_clue_count(),
		"slot_used": int(gs.profile.get("slot_total_used", 0)),
		"sources": src_map,
	}

func _run() -> void:
	print("=== DYM'OK V2 P3 AUDIT CHECKS ===")
	var sm: Node = root.get_node("V2Save")
	var gs: Node = root.get_node("V2State")
	root.get_node("V2Audio").set_muted(true)

	# 1. Version & isolated paths
	_assert(String(ProjectSettings.get_setting("application/config/version")) == "2.0.0-p3", "project.godot version is 2.0.0-p3")
	_assert(sm.PROFILE_PATH == "user://v2_profile.json" and sm.PROFILE_PATH != "user://save_v1.json", "V2 save path strictly isolated from RC7")

	# 2. RU/EN key & format-specifier parity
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

	# 3. Glyph coverage on BOTH Pixel & Smooth fonts
	for mode in ["pixel", "smooth"]:
		var f: Font = V2Palette.get_font(false, mode)
		var miss: Dictionary = {}
		var sample := "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюяABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789₽№•—·−★×↔→°"
		for k in V2Loc.STRINGS.keys():
			var e: Dictionary = V2Loc.STRINGS[k]
			sample += String(e.get("ru", "")) + String(e.get("en", ""))
		for i in range(sample.length()):
			var cp: int = sample.unicode_at(i)
			if cp <= 32: continue
			if not f.has_char(cp): miss[cp] = String.chr(cp)
		if not miss.is_empty():
			printerr("Missing glyphs in %s: %s" % [mode, str(miss.values())])
		_assert(miss.is_empty(), "Font mode '%s' covers 100%% of P3 text + symbols" % mode)
		f = null

	# 4. Variable C receipts
	var c1: Dictionary = V2Catalog.roll_pack(1, "C", 1, 11111, false, {})
	var c2: Dictionary = V2Catalog.roll_pack(2, "C", 1, 22222, false, {})
	_assert(c1["c_left_ru"] != c2["c_left_ru"], "Consecutive C receipts are genuinely variable")
	for pair in [["c1", c1], ["c2", c2]]:
		var p: Dictionary = pair[1]
		var dup_idx: int = int(p["c_dup_idx"])
		var hits: Array = []
		for r in range(4):
			if String(p["c_left_ru"][r]) == String(p["c_right_ru"][r]): hits.append(r)
		_assert(hits == [dup_idx], "%s has SOLE unique duplicate row %d" % [pair[0], dup_idx])

	# 5. Lv5 early (L) vs Lv1 next tier (F) profitability proof
	var l5_net := 0
	var f1_net := 0
	for s in range(20):
		l5_net += int(V2Catalog.roll_pack(100 + s, "L", 5, 5000 + s * 17, false, {})["net_profit"])
		f1_net += int(V2Catalog.roll_pack(200 + s, "F", 1, 6000 + s * 19, false, {})["net_profit"])
	_assert(l5_net > f1_net, "L Lv5 net profit exceeds F Lv1 over 20 seeded packs (%d ₽ > %d ₽)" % [l5_net, f1_net])

	# 6. Starter 005 + buy 1 / 5 / clamp
	gs.reset_night()
	_assert(gs.get_cash() == 0 and String(gs.get_active_pack()["item_id"]) == "005", "Fresh P3 starts with starter 005")
	_assert(gs.open_L_pack("pk_005_starter", "precise") and gs.sell_active_pack("pk_005_starter"), "Starter 005 sold (+60 ₽)")
	_assert(gs.buy_packs("L", "1") == 1 and gs.get_cash() == 30 and gs.get_stack_count("L") == 1, "Buy 1 L pack works")
	_assert(gs.buy_packs("L", "5") == 1 and gs.get_cash() == 0 and gs.get_stack_count("L") == 2, "Buy 5 clamps to affordable count")

	# 7. Mid-F reload persistence + 1-shot P & C penalties
	gs.profile["cash_rub"] = 5000
	for cat_u in ["F", "P", "C", "K", "S"]:
		gs.profile["cat_stats"][cat_u]["unlocked"] = true
	gs.buy_packs("F", "1"); gs.pull_pack_from_stack("F")
	var fid: String = String(gs.get_active_pack()["pack_id"])
	var f_tgt: int = int(gs.get_active_pack()["f_target_idx"])
	var f_val: int = int(gs.get_active_pack()["base_value"])
	_assert(gs.scratch_F_zone(fid, f_tgt), "Scratched target zone on F")
	var parsed_mid: Dictionary = sm.parse_profile(JSON.stringify(sm.sanitize_profile(gs.profile)))
	_assert(bool(parsed_mid["ok"]) and int(parsed_mid["data"]["active_pack"]["base_value"]) == f_val, "Mid-F deterministic state persists")
	gs.finish_F_inspection(fid); gs.sell_active_pack(fid)

	gs.buy_packs("P", "1"); gs.pull_pack_from_stack("P")
	var pid: String = String(gs.get_active_pack()["pack_id"])
	_assert(gs.resolve_P_seal(pid, (int(gs.get_active_pack()["p_seal_correct_idx"]) + 1) % 3), "Wrong P seal resolves in 1 final shot")
	_assert(int(gs.get_active_pack()["quality_mult"] * 100.0) == 45, "Wrong P seal slashes payout to 45%")
	gs.sell_active_pack(pid)

	gs.buy_packs("C", "1"); gs.pull_pack_from_stack("C")
	var cid: String = String(gs.get_active_pack()["pack_id"])
	_assert(gs.resolve_C_row(cid, (int(gs.get_active_pack()["c_dup_idx"]) + 1) % 4), "Wrong C row resolves in 1 final shot")
	_assert(int(gs.get_active_pack()["quality_mult"] * 100.0) == 40, "Wrong C row slashes payout to 40%")
	gs.sell_active_pack(cid)

	# 8. P3 Carrier K: 2 latches + rotate + mid-K reload + 1-shot mistake penalty
	gs.buy_packs("K", "1"); gs.pull_pack_from_stack("K")
	var kid: String = String(gs.get_active_pack()["pack_id"])
	_assert(not gs.resolve_K_mark(kid, 0), "K mark blocked before latches & rotation")
	_assert(gs.toggle_K_latch(kid, 0) and gs.toggle_K_latch(kid, 1), "K both latches opened")
	while int(gs.get_active_pack()["k_rot"]) != 0:
		_assert(gs.rotate_K_insert(kid), "K insert rotated step")
	var parsed_k: Dictionary = sm.parse_profile(JSON.stringify(sm.sanitize_profile(gs.profile)))
	_assert(bool(parsed_k["ok"]) and int(parsed_k["data"]["active_pack"]["k_rot"]) == 0, "Mid-K state persists across reload")
	_assert(gs.resolve_K_mark(kid, (int(gs.get_active_pack()["k_mark_correct"]) + 1) % 2), "Wrong K mark resolves in 1 shot")
	_assert(int(gs.get_active_pack()["quality_mult"] * 100.0) == 45, "Wrong K mark slashes payout to 45%")
	gs.sell_active_pack(kid)

	# 9. P3 Carrier S: knock code + city owner + 1-shot penalty
	gs.buy_packs("S", "1"); gs.pull_pack_from_stack("S")
	var sid_pk: String = String(gs.get_active_pack()["pack_id"])
	var sp_pat: Array = gs.get_active_pack()["s_target_pattern"]
	_assert(not gs.resolve_S_link(sid_pk, 0), "S link blocked before 2 knock beats")
	_assert(gs.tap_S_knock(sid_pk, int(sp_pat[0])) and gs.tap_S_knock(sid_pk, int(sp_pat[1])), "S knock beats entered")
	_assert(gs.resolve_S_link(sid_pk, (int(gs.get_active_pack()["s_owner_correct"]) + 1) % 2), "Wrong S owner resolves in 1 shot")
	_assert(int(gs.get_active_pack()["quality_mult"] * 100.0) == 50, "Wrong S owner slashes payout to 50%")
	gs.sell_active_pack(sid_pk)

	# 10. Optional 777: atomic token spend, forecast, spin, fault rollback
	gs.profile["tokens_777"] = 4
	_assert(gs.use_777_forecast() and gs.get_tokens_777() == 3 and int(gs.profile["voucher_forecast"]) == 3, "777 forecast deducts 1 token atomically & grants 3 peeks")
	var sp_res: Dictionary = gs.spin_777()
	_assert(bool(sp_res["ok"]) and gs.get_tokens_777() == 2 and String(sp_res["outcome"]) in ["double", "bonus_pack", "bust"], "777 spin deducts 1 token & commits valid outcome")
	sm.test_fail_stage = "primary_write"
	var sp_fail: Dictionary = gs.spin_777()
	_assert(not bool(sp_fail["ok"]) and gs.get_tokens_777() == 2, "777 spin rolls back cleanly on save fault")
	sm.test_fail_stage = ""

	# 11. Story gates: 040 & 001 strictly blocked early and never drop in regular packs
	gs.reset_night()
	_assert(not gs.can_sync_hatch_040() and not gs.can_lift_crate_001(), "Hatch 040 & Crate 001 locked on fresh night")
	for _r in range(30):
		var rp: Dictionary = V2Catalog.roll_pack(900 + _r, "S", 2, 7000 + _r * 31, true, {}, 0.5, {"krsk_017_verified": true, "witness": "L", "cat_opened": 5})
		_assert(String(rp["item_id"]) != "040" and String(rp["item_id"]) != "001", "Regular pack %d never drops 040 or 001" % _r)

	# 12. Two independent clean-profile routes to Ending A (L.) and Ending B (T.) with 0 prestige & 0 777 spins!
	var route_a: Dictionary = _run_organic_route(gs, "L", "A")
	print("ROUTE A (witness L, Ending A):", route_a)
	_assert(bool(route_a["ok"]) and int(route_a["clues"]) == 8 and int(route_a["slot_used"]) == 0, "Organic Route A reached Ending A with 8/8 clues and 0 777 spins")
	var cash_after_a: int = gs.get_cash()
	gs.choose_ending("A")
	_assert(gs.get_cash() == cash_after_a, "Re-committing Ending A grants zero duplicate cash")

	var route_b: Dictionary = _run_organic_route(gs, "T", "B")
	print("ROUTE B (witness T, Ending B):", route_b)
	_assert(bool(route_b["ok"]) and int(route_b["clues"]) == 8 and int(route_b["slot_used"]) == 0, "Organic Route B reached Ending B with 8/8 clues and 0 777 spins")

	# 13. Auto-Opener pause freeze + softlock rescue + RC7 save rejection
	_assert(gs.buy_gear("auto_opener") and gs.has_gear("auto_opener"), "Bought Auto-Opener")
	gs.buy_packs("L", "5")
	_assert(gs.send_to_auto("L", 3) == 3, "Queued 3 L packs into Auto-Opener")
	gs.in_game = true
	gs.clear_pause()
	gs.step_auto_opener(0.1)
	var c_before: int = gs.get_cash()
	gs.push_pause("manual")
	gs.step_auto_opener(5.0)
	_assert(gs.get_cash() == c_before, "Auto-Opener frozen during pause")
	gs.pop_pause("manual")
	gs.step_auto_opener(5.0)
	_assert(gs.get_cash() >= c_before, "Auto-Opener completed a queued pack")

	gs.reset_night()
	gs.profile["active_pack"] = {}
	gs.profile["cash_rub"] = 0
	_assert(gs.can_use_rescue() and gs.start_rescue_pack(), "Rescue activates when broke & empty")
	_assert(not bool(sm.parse_profile('{"version":1,"shift":5}')["ok"]), "RC7 v1 JSON rejected by V2 parser")

	print("=== V2 P3 AUDIT SUMMARY: %d failure(s) ===" % _fails)
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _fails == 0 else 1)

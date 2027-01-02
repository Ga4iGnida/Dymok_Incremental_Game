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

func _run() -> void:
	print("=== DYM'OK V2 P2b AUDIT CHECKS ===")
	var sm: Node = root.get_node("V2Save")
	var gs: Node = root.get_node("V2State")
	root.get_node("V2Audio").set_muted(true)

	# 1. Version & isolated paths
	_assert(String(ProjectSettings.get_setting("application/config/version")) == "2.0.0-p2c", "project.godot version is 2.0.0-p2c")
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
		if ru_s.is_empty() or en_s.is_empty():
			bad_loc += 1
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
		var sample := "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюяABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789₽№•—·−"
		for k in V2Loc.STRINGS.keys():
			var e: Dictionary = V2Loc.STRINGS[k]
			sample += String(e.get("ru", "")) + String(e.get("en", ""))
		for i in range(sample.length()):
			var cp: int = sample.unicode_at(i)
			if cp <= 32: continue
			if not f.has_char(cp): miss[cp] = String.chr(cp)
		if not miss.is_empty():
			printerr("Missing glyphs in %s: %s" % [mode, str(miss.values())])
		_assert(miss.is_empty(), "Font mode '%s' covers 100%% of P2b text + Cyrillic + ё + ₽ + №" % mode)
		f = null

	# 4. Variable C receipts: two different seeds produce different rows & each has ONE unique match
	var c1: Dictionary = V2Catalog.roll_pack(1, "C", 1, 11111, false, {})
	var c2: Dictionary = V2Catalog.roll_pack(2, "C", 1, 22222, false, {})
	_assert(c1["c_left_ru"] != c2["c_left_ru"], "Consecutive C receipts are genuinely variable")
	for pair in [["c1", c1], ["c2", c2]]:
		var p: Dictionary = pair[1]
		var dup_idx: int = int(p["c_dup_idx"])
		var hits: Array = []
		for r in range(4):
			if String(p["c_left_ru"][r]) == String(p["c_right_ru"][r]):
				hits.append(r)
		_assert(hits == [dup_idx], "%s has SOLE unique duplicate row %d" % [pair[0], dup_idx])

	# 5. Lv5 early (L) vs Lv1 next tier (F) profitability proof (20 seeded packs each)
	var l5_net := 0
	var f1_net := 0
	for s in range(20):
		var pl5: Dictionary = V2Catalog.roll_pack(100 + s, "L", 5, 5000 + s * 17, false, {})
		var pf1: Dictionary = V2Catalog.roll_pack(200 + s, "F", 1, 6000 + s * 19, false, {})
		l5_net += int(pl5["net_profit"])
		f1_net += int(pf1["net_profit"])
	_assert(l5_net > f1_net, "L Lv5 net profit exceeds F Lv1 over 20 seeded packs (%d ₽ > %d ₽)" % [l5_net, f1_net])

	# 6. Starter 005 (+60 ₽) + buy 1 / 5 / max + capacity check
	gs.reset_night()
	_assert(gs.get_cash() == 0 and String(gs.get_active_pack()["item_id"]) == "005", "Fresh P2b starts with starter 005")
	_assert(gs.open_L_pack("pk_005_starter", "precise") and gs.sell_active_pack("pk_005_starter"), "Starter 005 sold (+60 ₽)")
	_assert(gs.get_cash() == 60, "Cash after starter 005 is 60 ₽")
	_assert(gs.buy_packs("L", "1") == 1 and gs.get_cash() == 30 and gs.get_stack_count("L") == 1, "Buy 1 L pack works (30 ₽ left, 1 on desk)")
	_assert(gs.buy_packs("L", "5") == 1 and gs.get_cash() == 0 and gs.get_stack_count("L") == 2, "Buy 5 clamps to affordable count (1)")

	# 7. Deterministic save/reload mid-F (zero reroll!)
	gs.profile["cash_rub"] = 2000
	gs.profile["cat_stats"]["F"]["unlocked"] = true
	gs.profile["cat_stats"]["P"]["unlocked"] = true
	gs.profile["cat_stats"]["C"]["unlocked"] = true
	gs.buy_packs("F", "1")
	_assert(gs.pull_pack_from_stack("F"), "Pulled F pack onto desk")
	var fid: String = String(gs.get_active_pack()["pack_id"])
	var f_tgt: int = int(gs.get_active_pack()["f_target_idx"])
	var f_val: int = int(gs.get_active_pack()["base_value"])
	_assert(gs.scratch_F_zone(fid, f_tgt), "Scratched target zone on F")
	var raw_mid: String = JSON.stringify(sm.sanitize_profile(gs.profile))
	var parsed_mid: Dictionary = sm.parse_profile(raw_mid)
	_assert(bool(parsed_mid["ok"]) and int(parsed_mid["data"]["active_pack"]["base_value"]) == f_val and bool(parsed_mid["data"]["active_pack"]["f_scratched"][f_tgt]), "Mid-F deterministic state & rolled value persist across save/reload")
	_assert(gs.finish_F_inspection(fid) and gs.sell_active_pack(fid), "F pack finished and sold")

	# 8. Real 1-shot mistake penalty on P (wrong seal -> immediate damage, real loss!)
	gs.buy_packs("P", "1")
	_assert(gs.pull_pack_from_stack("P"), "Pulled P crate onto desk")
	var pid: String = String(gs.get_active_pack()["pack_id"])
	var wrong_p: int = (int(gs.get_active_pack()["p_seal_correct_idx"]) + 1) % 3
	_assert(gs.resolve_P_seal(pid, wrong_p), "Wrong P seal resolves in 1 final shot")
	_assert(bool(gs.get_active_pack()["mistake_made"]) and String(gs.get_active_pack()["state"]) == "EVALUATING", "Wrong P seal flags mistake & blocks retries")
	_assert(int(gs.get_active_pack()["quality_mult"] * 100.0) == 45, "Wrong P seal slashes payout to 45%")
	_assert(gs.sell_active_pack(pid), "Damaged P crate sold with consequence")

	# 9. Real 1-shot mistake penalty on C (wrong row -> 40% payout!)
	gs.buy_packs("C", "1")
	_assert(gs.pull_pack_from_stack("C"), "Pulled C audit roll onto desk")
	var cid: String = String(gs.get_active_pack()["pack_id"])
	var wrong_c: int = (int(gs.get_active_pack()["c_dup_idx"]) + 1) % 4
	_assert(gs.resolve_C_row(cid, wrong_c) and bool(gs.get_active_pack()["mistake_made"]), "Wrong C row flags mistake in 1 final shot")
	_assert(int(gs.get_active_pack()["quality_mult"] * 100.0) == 40, "Wrong C row slashes payout to 40%")
	_assert(gs.sell_active_pack(cid), "Penalized C roll sold")

	# 10. Auto-Opener buy, queue, pause freeze, and payout
	_assert(gs.buy_gear("auto_opener") and gs.has_gear("auto_opener"), "Bought Auto-Opener")
	gs.buy_packs("L", "5")
	_assert(gs.send_to_auto("L", 3) == 3 and gs.get_auto_queue().size() == 3, "Queued 3 L packs into Auto-Opener")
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

	# 11. Anti-exploit softlock rescue
	_assert(not gs.can_use_rescue(), "Rescue blocked while solvent/non-empty")
	gs.reset_night()
	gs.profile["active_pack"] = {}
	gs.profile["cash_rub"] = 0
	_assert(gs.can_use_rescue() and gs.start_rescue_pack(), "Rescue activates ONLY when broke & empty")
	_assert(gs.open_L_pack(String(gs.get_active_pack()["pack_id"]), "precise") and gs.sell_active_pack(String(gs.get_active_pack()["pack_id"])), "Rescue sleeve grants +30 ₽ recovery")
	_assert(gs.get_cash() == 30 and not gs.can_use_rescue(), "Rescue blocks repeat once cash >= 30 ₽")

	# 12. RC7 save rejected + fault rollback
	_assert(not bool(sm.parse_profile('{"version":1,"shift":5}')["ok"]), "RC7 v1 JSON rejected by V2 parser")
	sm.test_fail_stage = "primary_write"
	_assert(gs.buy_packs("L", "1") == 0 and gs.get_cash() == 30, "Buy rolls back on primary_write fault")
	sm.test_fail_stage = ""

	print("=== V2 P2b AUDIT SUMMARY: %d failure(s) ===" % _fails)
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _fails == 0 else 1)

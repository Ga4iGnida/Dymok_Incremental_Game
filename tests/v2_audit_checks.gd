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
	print("=== DYM'OK V2 P2 AUDIT CHECKS ===")
	var sm: Node = root.get_node("V2Save")
	var gs: Node = root.get_node("V2State")
	var au: Node = root.get_node("V2Audio")
	au.set_muted(true)

	# 1. Version & isolated paths
	_assert(String(ProjectSettings.get_setting("application/config/version")) == "2.0.0-p2", "project.godot version is 2.0.0-p2")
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

	# 3. Verify unique duplicate row on ALL Carrier C receipts (003, 017, 026)
	for cid in ["003", "017", "026"]:
		var it: Dictionary = V2Catalog.get_item(cid)
		var dup_idx: int = int(it["dup_idx"])
		for lkey in ["ru", "en"]:
			var lr: Array = it["left_" + lkey]
			var rr: Array = it["right_" + lkey]
			var matches: Array = []
			for i in range(lr.size()):
				if String(lr[i]) == String(rr[i]):
					matches.append(i)
			_assert(matches == [dup_idx], "Receipt %s (%s) has SOLE matching row %d (got %s)" % [cid, lkey, dup_idx, str(matches)])

	# 4. Glyph coverage check on BOTH Pixel & Smooth fonts
	for mode in ["pixel", "smooth"]:
		var f: Font = V2Palette.get_font(false, mode)
		var miss: Dictionary = {}
		var sample := "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюяABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789₽№•—·−"
		for k in V2Loc.STRINGS.keys():
			var e: Dictionary = V2Loc.STRINGS[k]
			sample += String(e.get("ru", "")) + String(e.get("en", ""))
		for iid in V2Catalog.ITEMS.keys():
			var it2: Dictionary = V2Catalog.ITEMS[iid]
			for fkey in ["ru", "en", "source_ru", "source_en", "decl_ru", "decl_en", "found_ru", "found_en", "note_ru", "note_en"]:
				sample += String(it2.get(fkey, ""))
		for i in range(sample.length()):
			var cp: int = sample.unicode_at(i)
			if cp <= 32:
				continue
			if not f.has_char(cp):
				miss[cp] = String.chr(cp)
		if not miss.is_empty():
			printerr("Missing glyphs in %s: %s" % [mode, str(miss.values())])
		_assert(miss.is_empty(), "Font mode '%s' covers 100%% of P2 text + Cyrillic + ё + ₽ + №" % mode)
		f = null

	# 5. Fresh 39-unit finite manifest + unique 017 check
	gs.reset_night()
	_assert(gs.get_cash() == 0 and gs.get_manifest_remaining() == 39, "Fresh P2 night starts at 0 ₽ and EXACTLY 39 manifest units")
	var count_017 := 0
	for qb in gs.get_manifest_queue():
		if String(qb["item_id"]) == "017":
			count_017 += 1
	_assert(count_017 == 1, "Receipt 017 appears EXACTLY ONCE in Night 1 manifest")

	# 6. Tutorial 005 + fault-injection Clamp buy
	_assert(not gs.post_batch_verdict("b_005_tut", "save_evidence"), "Cannot post 005 while OPENING")
	_assert(gs.complete_carrier_open("b_005_tut", "tutorial") and gs.post_batch_verdict("b_005_tut", "save_evidence"), "005 opened & posted once (+40 ₽)")
	_assert(not gs.post_batch_verdict("b_005_tut", "save_evidence"), "Double post of 005 rejected")
	sm.test_fail_stage = "primary_write"
	_assert(not gs.buy_gear("clamp") and gs.get_cash() == 40 and not gs.has_gear("clamp"), "Clamp buy rolls back on primary_write fault")
	sm.test_fail_stage = ""
	_assert(gs.buy_gear("clamp") and gs.get_cash() == 0, "Clamp purchased (-40 ₽ -> 0 ₽)")

	# 7. Link shelf locked before 017 verification!
	_assert(not gs.buy_gear("frame"), "Link shelf (frame) locked before verifying 017")

	# 8. Carrier L (clean 3-pack) -> advances Showcase order (3/6)
	var c0: Array = gs.get_cart_choices()
	_assert(c0.size() == 2, "Cart exposes 2 choices before Dispatcher")
	var bid_l1: String = String(c0[0]["batch_id"])
	_assert(gs.select_batch(bid_l1) and gs.complete_carrier_open(bid_l1, "short") and gs.post_batch_verdict(bid_l1, "quick_return"), "Clean L 3-pack posted (+120 ₽)")
	_assert(int(gs.get_orders()["active"]["progress"]) == 3, "Showcase order advanced to 3/6")

	# 9. Carrier F (006): peel field A, save/reload mid-dispute, verify persisted, then peel B WITHOUT copier -> loses bonus!
	var bid_f1: String = String(gs.get_cart_choices()[0]["batch_id"])
	_assert(String(gs.get_cart_choices()[0]["carrier"]) == "F", "Next varied batch is Carrier F (006)")
	_assert(gs.select_batch(bid_f1) and gs.peel_tag_field(bid_f1, "A"), "Carrier F field A peeled")
	var mid_raw: String = JSON.stringify(sm.sanitize_profile(gs.profile))
	var mid_p: Dictionary = sm.parse_profile(mid_raw)
	_assert(bool(mid_p["ok"]) and bool(mid_p["data"]["active_batch"]["f_peeled_a"]), "Mid-F peeled state survives save/reload serialization")
	_assert(gs.peel_tag_field(bid_f1, "B") and bool(gs.get_active_batch()["tag_compromised"]), "Peeling 2nd F field without Copier marks tag compromised")
	_assert(gs.complete_carrier_open(bid_f1, "f_both") and gs.post_batch_verdict(bid_f1, "save_evidence"), "Compromised F posted")
	_assert(gs.get_cash() == 240, "Compromised F paid ONLY base 120 ₽ (no bonus; total 240 ₽, got %d)" % gs.get_cash())

	# 10. Clean L 3-pack closes Showcase order #1 (+120 + 160 = +280 ₽ -> 520 ₽)
	var bid_l2: String = String(gs.get_cart_choices()[0]["batch_id"])
	_assert(gs.select_batch(bid_l2) and gs.complete_carrier_open(bid_l2, "short") and gs.post_batch_verdict(bid_l2, "quick_return"), "2nd clean L closes Showcase order")
	_assert(gs.get_cash() == 520 and int(gs.get_orders()["completed_count"]) == 1, "Order #1 closed (+160 ₽ -> 520 ₽, tokens still locked)")
	_assert(not gs.is_777_unlocked(), "777 tokens stay locked after 1 order")
	if String(gs.get_orders()["active"]["kind"]) != "returns":
		gs.swap_order(0)
	if String(gs.get_orders()["active"]["kind"]) != "returns":
		gs.swap_order(1)

	# 11. Carrier P (012 re-crimped): match seal, photo before open, save/reload -> earns bonus & advances Returns order!
	var bid_p1: String = String(gs.get_cart_choices()[0]["batch_id"])
	_assert(String(gs.get_cart_choices()[0]["carrier"]) == "P", "Next batch is Carrier P (012)")
	_assert(gs.select_batch(bid_p1), "Selected P (012)")
	_assert(not gs.match_seal_half(bid_p1, 0), "Wrong seal half rejected")
	_assert(gs.match_seal_half(bid_p1, 1) and gs.photograph_seal(bid_p1), "Matched seal & photographed re-crimped 012")
	_assert(gs.complete_carrier_open(bid_p1, "p_photo") and gs.post_batch_verdict(bid_p1, "save_evidence"), "P (012) posted with evidence bonus (+200 ₽)")
	_assert(gs.get_cash() == 720, "Cash after P (012) is 720 ₽ (got %d)" % gs.get_cash())

	# 12. Carrier C (017): match -> unlocks verified_017 flag & Link shelf!
	var bid_c1: String = String(gs.get_cart_choices()[0]["batch_id"])
	_assert(String(gs.get_cart_choices()[0]["item_id"]) == "017", "Story receipt 017 appears once in queue")
	_assert(gs.select_batch(bid_c1) and gs.complete_carrier_open(bid_c1, "match") and gs.post_batch_verdict(bid_c1, "save_evidence"), "017 matched & posted (+200 ₽)")
	_assert(bool(gs.profile["flags"]["verified_017"]), "verified_017 flag set")
	_assert(gs.buy_gear("frame") and gs.has_gear("frame"), "Link shelf (frame) unlocked and purchased after 017")

	# 13. Complete 2nd order (returns was active for 012 + 010) -> unlocks 777 token #1!
	var b_f2: String = ""
	for cb in gs.get_manifest_queue():
		if String(cb["carrier"]) == "F":
			b_f2 = String(cb["batch_id"]); break
	_assert(b_f2 != "" and gs.select_batch(b_f2), "Selected 2nd F batch (010)")
	_assert(gs.peel_tag_field(b_f2, "B") and gs.complete_carrier_open(b_f2, "f_intact") and gs.post_batch_verdict(b_f2, "save_evidence"), "010 target field B intact -> closes order #2")
	_assert(gs.is_777_unlocked() and gs.get_tokens_777() == 1, "2nd closed order unlocks 777 token #1")

	# 14. Shredder seam inspect (+20 ₽ once on clue carton) & clear all
	var c_before: int = gs.get_cash()
	_assert(gs.shred_inspect_next() and gs.get_cash() == c_before + 20, "Shredder inspect recovers +20 ₽ clue mark once from 005 carton")
	_assert(gs.shred_clear_all() >= 0 and gs.get_empty_cartons().is_empty(), "Shredder clear empties all cartons with no scrap currency")

	# 15. Reload +12 check: NEVER respawns 017!
	gs.reload_manifest_12("archive")
	var c_017_after := 0
	for qb2 in gs.get_manifest_queue():
		if String(qb2["item_id"]) == "017":
			c_017_after += 1
	_assert(c_017_after == 0, "Free reload NEVER duplicates story receipt 017")

	# 16. Compare TWO distinct build routes on identical fresh manifest: Inspection (Loupe+Copier) vs Flow (Feeder+Splitter)
	var r_insp := _sim_route(gs, "inspection")
	var r_flow := _sim_route(gs, "flow")
	_assert(int(r_insp["cash"]) > int(r_flow["cash"]), "Inspection route earns higher payout on same manifest (%d > %d)" % [r_insp["cash"], r_flow["cash"]])
	_assert(int(r_flow["auto_batches"]) > int(r_insp["auto_batches"]), "Flow route automates more clean batches (%d > %d)" % [r_flow["auto_batches"], r_insp["auto_batches"]])

	# 17. Ledger exact sum invariant + RC7 rejection
	var sum_d := 0
	for le in gs.profile["ledger"]:
		sum_d += int(le["delta"])
	_assert(sum_d == gs.get_cash(), "Ledger exact sum matches cash_rub (%d == %d)" % [sum_d, gs.get_cash()])
	_assert(not bool(sm.parse_profile('{"version":1,"shift":5}')["ok"]), "RC7 v1 JSON rejected by V2 parser")

	print("=== V2 P2 AUDIT SUMMARY: %d failure(s) ===" % _fails)
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _fails == 0 else 1)

func _sim_route(gs: Node, route: String) -> Dictionary:
	gs.reset_night()
	gs.complete_carrier_open("b_005_tut", "tutorial")
	gs.post_batch_verdict("b_005_tut", "save_evidence")
	gs.buy_gear("clamp")
	gs._record_ledger("test_seed_" + route, 2000, "Тест-бюджет", "Test budget", "test") # equal budget to compare routes on identical 38-unit queue
	if route == "inspection":
		gs.buy_gear("loupe")
		gs.buy_gear("copier")
		while not gs.get_cart_choices().is_empty():
			var b: Dictionary = gs.get_cart_choices()[0]
			var bid: String = String(b["batch_id"])
			var car: String = String(b["carrier"])
			gs.select_batch(bid)
			if car == "F":
				gs.peel_tag_field(bid, "A")
				gs.peel_tag_field(bid, "B")
				gs.complete_carrier_open(bid, "f_copier")
			elif car == "P":
				gs.photograph_seal(bid)
				gs.complete_carrier_open(bid, "p_photo")
			elif car == "C":
				gs.complete_carrier_open(bid, "match")
			else:
				gs.complete_carrier_open(bid, "long" if not bool(b["is_clean"]) else "short")
			gs.post_batch_verdict(bid, "save_evidence")
	else:
		gs.buy_gear("feeder")
		gs.buy_gear("cart")
		gs.buy_gear("splitter")
		gs.in_game = true
		gs.clear_pause()
		for _t in range(12):
			gs.step_shiftmate(0.1)
			gs.step_shiftmate(9.0)
	return {"cash": gs.get_cash(), "auto_batches": int(gs.profile["metrics"]["auto_batches"])}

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
	print("=== DYM'OK V2 P1 AUDIT CHECKS ===")
	var sm: Node = root.get_node("V2Save")
	var gs: Node = root.get_node("V2State")
	var au: Node = root.get_node("V2Audio")
	au.set_muted(true)

	# 1. Version & isolated paths
	_assert(String(ProjectSettings.get_setting("application/config/version")) == "2.0.0-p1", "project.godot version is 2.0.0-p1")
	_assert(sm.PROFILE_PATH == "user://v2_profile.json" and sm.PROFILE_PATH != "user://save_v1.json", "V2 save path strictly isolated from RC7")
	_assert(sm.SETTINGS_PATH == "user://v2_settings.json", "V2 settings path strictly isolated")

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

	# 3. Glyph coverage check on BOTH Pixel (Terminus + single-glyph ruble fallback) & Smooth (Golos)
	for mode in ["pixel", "smooth"]:
		var f: Font = V2Palette.get_font(false, mode)
		var miss: Dictionary = {}
		var sample := "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюяABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789₽№•—·−"
		for k in V2Loc.STRINGS.keys():
			var e: Dictionary = V2Loc.STRINGS[k]
			sample += String(e.get("ru", "")) + String(e.get("en", ""))
		for i in range(sample.length()):
			var cp: int = sample.unicode_at(i)
			if cp <= 32:
				continue
			if not f.has_char(cp):
				miss[cp] = String.chr(cp)
		if not miss.is_empty():
			printerr("Missing glyphs in %s: %s" % [mode, str(miss.values())])
		_assert(miss.is_empty(), "Font mode '%s' covers 100%% of V2Loc + Cyrillic + ё + ₽ + №" % mode)
		f = null

	# 4. Isolated clean V2 profile + full P1 vertical-slice progression
	gs.reset_night()
	_assert(gs.get_cash() == 0 and gs.get_manifest_remaining() == 39, "Fresh V2 night starts at 0 ₽ and 39 manifest units")
	var ab0: Dictionary = gs.get_active_batch()
	_assert(String(ab0.get("kind", "")) == "item_005" and String(ab0.get("state", "")) == "OPENING", "First batch is 005 sleeve OPENING")

	# Reject premature posting before opening!
	_assert(not gs.post_batch_verdict("b_005_tut", "save_evidence"), "Cannot post 005 while still OPENING")
	_assert(gs.get_cash() == 0, "Cash remains 0 after rejected premature post")

	# Complete 005 open + post once (+40 ₽), reject double-post!
	_assert(gs.complete_carrier_open("b_005_tut", "tutorial"), "005 open commits -> EVALUATING")
	_assert(not gs.complete_carrier_open("b_005_tut", "tutorial"), "Double open rejected")
	_assert(gs.post_batch_verdict("b_005_tut", "save_evidence"), "005 post commits -> +40 ₽")
	_assert(not gs.post_batch_verdict("b_005_tut", "save_evidence"), "Double post of 005 rejected (op_id dedup)")
	_assert(gs.get_cash() == 40 and gs.get_manifest_remaining() == 38, "Cash is exactly 40 ₽ and manifest is 38")

	# Fault-injection test on Clamp purchase: write failure rolls back cleanly!
	sm.test_fail_stage = "primary_write"
	_assert(not gs.buy_gear("clamp"), "Clamp buy returns false on primary_write fault")
	_assert(not gs.has_gear("clamp") and gs.get_cash() == 40, "Clamp buy rollback leaves cash=40 ₽ and clamp unowned")
	sm.test_fail_stage = ""

	# Real Clamp purchase (-40 ₽ -> 0 ₽) -> opens two-batch choice!
	_assert(gs.buy_gear("clamp"), "Clamp purchase succeeds (-40 ₽)")
	_assert(not gs.buy_gear("clamp"), "Double Clamp buy rejected")
	_assert(gs.get_cash() == 0 and gs.get_available_batches().size() == 2, "Two batches available after buying Clamp")

	# Batch A: L quick seam (+120 ₽, no bonus)
	var b_l1: String = String(gs.get_available_batches()[0]["batch_id"])
	_assert(gs.select_batch(b_l1), "Selected L batch")
	_assert(gs.complete_carrier_open(b_l1, "short"), "L quick seam open")
	_assert(gs.post_batch_verdict(b_l1, "save_evidence"), "Posting quick seam yields ONLY base 120 ₽ (no bonus)")
	_assert(gs.get_cash() == 120, "Cash after quick L is 120 ₽ (got %d)" % gs.get_cash())

	# Batch B: C training receipt 017 match (+120 + 80 = +200 ₽)
	var b_c1: String = String(gs.get_available_batches()[1]["batch_id"])
	_assert(gs.select_batch(b_c1), "Selected training receipt 017 batch")
	_assert(gs.complete_carrier_open(b_c1, "match"), "Receipt 017 matched")
	_assert(gs.post_batch_verdict(b_c1, "save_evidence"), "Posting matched 017 yields 200 ₽")
	_assert(gs.get_cash() == 320, "Cash after matched 017 is 320 ₽ (got %d)" % gs.get_cash())
	_assert(bool(gs.profile["archive"]["017_training"]["training"]), "017 marked as training outside story profile")

	# Buy Loupe (-200 ₽ -> 120 ₽), verify next L long-seam bonus increases from +80 to +120!
	_assert(gs.buy_gear("loupe") and gs.get_cash() == 120, "Loupe purchased (-200 ₽ -> 120 ₽)")
	var b_l2: String = String(gs.get_available_batches()[0]["batch_id"])
	_assert(int(gs.get_available_batches()[0]["bonus_rub"]) == 120, "Loupe raised verification bonus to +120 ₽")
	_assert(gs.select_batch(b_l2) and gs.complete_carrier_open(b_l2, "long") and gs.post_batch_verdict(b_l2, "save_evidence"), "L long-seam with Loupe posted")
	_assert(gs.get_cash() == 360, "Cash after L long-seam + Loupe is 360 ₽ (120 + 240)")

	# Buy Feeder (-240 ₽ -> 120 ₽) & test shift-mate single-commit on finite manifest
	_assert(gs.buy_gear("feeder") and gs.get_cash() == 120, "Feeder purchased (-240 ₽ -> 120 ₽)")
	var m_before: int = gs.get_manifest_remaining()
	gs.in_game = true
	gs.clear_pause()
	gs.step_shiftmate(0.1) # reserves separate clean 3-pack
	_assert(bool(gs.get_shiftmate()["running"]), "Shift-mate started separate clean 3-pack")
	# While paused, shift-mate must NOT advance!
	gs.push_pause("manual")
	var p_before: float = float(gs.get_shiftmate()["progress"])
	gs.step_shiftmate(3.0)
	_assert(is_equal_approx(float(gs.get_shiftmate()["progress"]), p_before), "Shift-mate frozen during pause")
	gs.pop_pause("manual")
	gs.step_shiftmate(6.5)
	_assert(gs.get_cash() == 240 and gs.get_manifest_remaining() == m_before - 3, "Shift-mate posted +120 ₽ and consumed 3 manifest units")

	# Verify ledger exact sum invariant: sum(deltas) == cash_rub
	var sum_d := 0
	for le in gs.profile["ledger"]:
		sum_d += int(le["delta"])
	_assert(sum_d == gs.get_cash(), "Ledger exact sum matches cash_rub (%d == %d)" % [sum_d, gs.get_cash()])

	# Persistence & backup test
	var exp_raw: String = JSON.stringify(sm.sanitize_profile(gs.profile))
	var parsed: Dictionary = sm.parse_profile(exp_raw)
	_assert(bool(parsed["ok"]) and int(parsed["data"]["cash_rub"]) == 240, "Exported V2 JSON parses cleanly")
	_assert(not bool(sm.parse_profile('{"version":1,"shift":5}')["ok"]), "RC7 v1 save JSON rejected by V2 parser (no silent auto-convert)")

	print("=== V2 P1 AUDIT SUMMARY: %d failure(s) ===" % _fails)
	V2Palette.release_fonts()
	call_deferred("quit", 0 if _fails == 0 else 1)

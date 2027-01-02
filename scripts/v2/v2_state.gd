extends Node

signal state_changed
signal settings_changed
signal pause_changed
signal save_error(msg: String)
signal toast_posted(text: String)
signal result_pop(payout: int, net: int, is_loss: bool)

var settings: Dictionary = {}
var profile: Dictionary = {}
var save_status: String = "ok"
var in_game: bool = false
var pause_reasons: Dictionary = {}

func _ready() -> void:
	settings = V2Save.load_settings()
	_apply_settings_runtime()
	var loaded: Dictionary = V2Save.load_profile()
	save_status = String(loaded["status"])
	profile = loaded["data"]
	_ensure_initial_state()

func _exit_tree() -> void:
	V2Palette.release_fonts()

func _apply_settings_runtime() -> void:
	V2Loc.set_lang(String(settings.get("lang", "ru")))
	V2Palette.font_mode = String(settings.get("font_mode", "pixel"))
	V2Palette.ui_scale = float(settings.get("ui_scale", 1.0))
	V2Palette.high_contrast = bool(settings.get("high_contrast", false))
	V2Audio.muted = bool(settings.get("muted", false))
	V2Audio.sfx_volume = float(settings.get("sfx_volume", 0.75))
	V2Audio.ambient_volume = float(settings.get("ambient_volume", 0.50))
	V2Audio.music_volume = float(settings.get("music_volume", 0.45))
	V2Audio.apply_volumes()

func _ensure_initial_state() -> void:
	if int(profile.get("tutorial_step", 0)) == 0 and (profile.get("active_pack", {}) as Dictionary).is_empty():
		profile["active_pack"] = {
			"pack_id": "pk_005_starter",
			"cat": "L",
			"lv": 1,
			"seed": 1005,
			"cost": 0,
			"rarity": "story",
			"item_id": "005",
			"base_value": 60,
			"state": "OPENING",
			"is_rescue": false,
			"is_tutorial": true,
			"mistake_made": false,
			"tag_torn": false,
			"rough_tear_roll": false,
			"quality_mult": 1.0,
			"final_payout": 60,
			"net_profit": 60,
		}
	_refresh_unlocks()

func _refresh_unlocks() -> void:
	var cs: Dictionary = profile["cat_stats"]
	var cash: int = get_cash()
	var st_story: Dictionary = profile.get("story", {})
	var krsk_ver: bool = bool(st_story.get("krsk_017_verified", false))
	for cat in V2Catalog.PACK_ORDER:
		var def: Dictionary = V2Catalog.PACK_DEFS[cat]
		var st: Dictionary = cs[cat]
		if bool(st.get("unlocked", false)):
			continue
		if bool(def.get("requires_krsk", false)):
			if krsk_ver:
				st["unlocked"] = true
				cs[cat] = st
			continue
		var ucat: String = String(def.get("unlock_cat", ""))
		var ulv: int = int(def.get("unlock_lv", 0))
		var ucash: int = int(def.get("unlock_cash", 0))
		if ucat == "" or (int(cs[ucat]["lv"]) >= ulv) or (cash >= ucash):
			st["unlocked"] = true
			cs[cat] = st
	profile["cat_stats"] = cs

func get_story() -> Dictionary:
	return profile.get("story", {})

func get_tokens_777() -> int:
	return int(profile.get("tokens_777", 0))

func get_core_clue_count() -> int:
	var col: Dictionary = profile.get("collection", {})
	var n: int = 0
	for cid in V2Catalog.CORE_CLUES:
		if col.has(cid):
			n += 1
	return n

func _story_ctx(cat: String) -> Dictionary:
	var st: Dictionary = get_story()
	return {
		"krsk_017_verified": bool(st.get("krsk_017_verified", false)),
		"witness": String(st.get("witness", "")),
		"cat_opened": int(get_cat_stat(cat).get("opened", 0)),
	}

func has_gear(id: String) -> bool:
	return bool((profile.get("gear", {}) as Dictionary).get(id, false))

func get_cash() -> int:
	return int(profile.get("cash_rub", 0))

func get_stack_cap() -> int:
	return 60 if has_gear("rack") else 25

func get_pack_stack(cat: String) -> Array:
	return (profile.get("stacks", {}) as Dictionary).get(cat, [])

func get_stack_count(cat: String) -> int:
	return get_pack_stack(cat).size()

func get_cat_stat(cat: String) -> Dictionary:
	return (profile.get("cat_stats", {}) as Dictionary).get(cat, {"lv": 1, "xp": 0, "opened": 0, "unlocked": cat == "L"})

func is_cat_unlocked(cat: String) -> bool:
	return bool(get_cat_stat(cat).get("unlocked", cat == "L"))

func get_active_pack() -> Dictionary:
	return profile.get("active_pack", {})

func get_collection_count() -> int:
	return (profile.get("collection", {}) as Dictionary).size()

func get_auto_queue() -> Array:
	return profile.get("auto_queue", [])

func get_auto_active() -> Dictionary:
	return profile.get("auto_active", {})

func is_paused() -> bool:
	return not pause_reasons.is_empty()

func push_pause(reason: String) -> void:
	if not pause_reasons.has(reason):
		pause_reasons[reason] = true
		pause_changed.emit()

func pop_pause(reason: String) -> void:
	if pause_reasons.erase(reason):
		pause_changed.emit()

func clear_pause() -> void:
	if not pause_reasons.is_empty():
		pause_reasons.clear()
		pause_changed.emit()

func _snapshot() -> Dictionary:
	return profile.duplicate(true)

func _commit(prev_snap: Dictionary, persist: bool = true) -> bool:
	_refresh_unlocks()
	profile["revision"] = int(profile.get("revision", 0)) + 1
	if persist:
		if not V2Save.write_profile(profile):
			profile = prev_snap
			save_error.emit(V2Loc.t("set_save_err"))
			return false
	save_status = "ok"
	state_changed.emit()
	return true

func update_setting(key: String, value: Variant) -> bool:
	settings[key] = value
	_apply_settings_runtime()
	var ok: bool = V2Save.write_settings(settings)
	settings_changed.emit()
	state_changed.emit()
	return ok

func complete_first_run(font_mode: String, scale_v: float, lang_v: String) -> bool:
	settings["font_mode"] = "smooth" if font_mode == "smooth" else "pixel"
	settings["ui_scale"] = 1.5 if scale_v >= 1.4 else (1.25 if scale_v >= 1.15 else 1.0)
	settings["lang"] = "en" if lang_v == "en" else "ru"
	settings["first_run_done"] = true
	_apply_settings_runtime()
	var ok: bool = V2Save.write_settings(settings)
	settings_changed.emit()
	state_changed.emit()
	return ok

func _next_seed() -> int:
	var s: int = int(profile.get("rng_seed", 20270202))
	var seq: int = int(profile.get("next_pack_seq", 10))
	profile["next_pack_seq"] = seq + 1
	# Simple deterministic hash so every bought pack has a fixed unique seed
	var h: int = (s * 1664525 + seq * 1013904223 + 37) & 0x7FFFFFFF
	profile["rng_seed"] = h if h > 0 else 1234567
	return h

func get_max_buyable(cat: String) -> int:
	if not V2Catalog.PACK_DEFS.has(cat) or not is_cat_unlocked(cat):
		return 0
	var cost: int = int(V2Catalog.PACK_DEFS[cat]["cost"])
	var afford: int = int(get_cash() / maxi(1, cost))
	var room: int = maxi(0, get_stack_cap() - get_stack_count(cat))
	return mini(afford, room)

func buy_packs(cat: String, qty_mode: String) -> int:
	if not V2Catalog.PACK_DEFS.has(cat) or not is_cat_unlocked(cat):
		return 0
	var max_n: int = get_max_buyable(cat)
	if max_n <= 0:
		return 0
	var want: int = max_n if qty_mode == "max" else maxi(1, int(qty_mode))
	var n: int = mini(want, max_n)
	var cost: int = int(V2Catalog.PACK_DEFS[cat]["cost"])
	var snap: Dictionary = _snapshot()
	profile["cash_rub"] = get_cash() - n * cost
	var stacks: Dictionary = profile["stacks"]
	var arr: Array = stacks[cat]
	for _i in range(n):
		var sd: int = _next_seed()
		arr.append({"id": int(profile["next_pack_seq"]), "cat": cat, "seed": sd, "cost": cost})
	stacks[cat] = arr
	profile["stacks"] = stacks
	if int(profile.get("tutorial_step", 0)) == 1:
		profile["tutorial_step"] = 2
	if not _commit(snap):
		return 0
	V2Audio.play("ui_click")
	return n

func pull_pack_from_stack(cat: String) -> bool:
	if not (profile.get("active_pack", {}) as Dictionary).is_empty():
		return false
	var stacks: Dictionary = profile["stacks"]
	var arr: Array = stacks.get(cat, [])
	if arr.is_empty():
		return false
	var snap: Dictionary = _snapshot()
	var token: Dictionary = arr.pop_back()
	stacks[cat] = arr
	profile["stacks"] = stacks
	var lv: int = int(get_cat_stat(cat)["lv"])
	var forecast_bonus: float = 0.0
	if int(profile.get("voucher_forecast", 0)) > 0:
		forecast_bonus = 0.25
		profile["voucher_forecast"] = int(profile["voucher_forecast"]) - 1
	var rolled: Dictionary = V2Catalog.roll_pack(int(token["id"]), cat, lv, int(token["seed"]), has_gear("loupe"), profile["collection"], forecast_bonus, _story_ctx(cat))
	profile["active_pack"] = rolled
	if not _commit(snap):
		return false
	V2Audio.play("tape_grab")
	return true

func send_to_auto(cat: String, count: int) -> int:
	if not has_gear("auto_opener"):
		return 0
	var stacks: Dictionary = profile["stacks"]
	var arr: Array = stacks.get(cat, [])
	if arr.is_empty():
		return 0
	var n: int = mini(maxi(1, count), arr.size())
	var snap: Dictionary = _snapshot()
	var aq: Array = profile["auto_queue"]
	for _i in range(n):
		aq.append(arr.pop_back())
	stacks[cat] = arr
	profile["stacks"] = stacks
	profile["auto_queue"] = aq
	if not _commit(snap):
		return 0
	V2Audio.play("ui_click")
	return n

func toggle_auto() -> bool:
	if not has_gear("auto_opener"):
		return false
	var snap: Dictionary = _snapshot()
	profile["auto_enabled"] = not bool(profile.get("auto_enabled", true))
	return _commit(snap)

func can_use_rescue() -> bool:
	if get_cash() >= 30 or not get_active_pack().is_empty():
		return false
	if not get_auto_queue().is_empty() or not get_auto_active().is_empty():
		return false
	for cat in V2Catalog.PACK_ORDER:
		if get_stack_count(cat) > 0:
			return false
	return true

func start_rescue_pack() -> bool:
	if not can_use_rescue():
		return false
	var snap: Dictionary = _snapshot()
	profile["active_pack"] = {
		"pack_id": "pk_rescue_%d" % _next_seed(),
		"cat": "L",
		"lv": 1,
		"seed": 999,
		"cost": 0,
		"rarity": "common",
		"item_id": "clean_pack",
		"base_value": 30,
		"state": "OPENING",
		"is_rescue": true,
		"is_tutorial": false,
		"mistake_made": false,
		"tag_torn": false,
		"rough_tear_roll": false,
		"quality_mult": 1.0,
		"final_payout": 30,
		"net_profit": 30,
	}
	return _commit(snap)

func _finalize_eval(ap: Dictionary, mult: float) -> void:
	ap["quality_mult"] = mult
	var payout: int = maxi(0, int(round(int(ap["base_value"]) * mult)))
	ap["final_payout"] = payout
	ap["net_profit"] = payout - int(ap["cost"])
	ap["state"] = "EVALUATING"

func open_L_pack(pack_id: String, mode: String) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING":
		return false
	var snap: Dictionary = _snapshot()
	var mult: float = 1.0
	if bool(ap.get("is_tutorial", false)) or bool(ap.get("is_rescue", false)):
		mult = 1.0
	elif mode == "precise":
		mult = 1.35 if has_gear("clamp") else 1.20
	else:
		# Rough rip: faster, 40% chance of tearing tag (-40% value!)
		if bool(ap.get("rough_tear_roll", false)):
			ap["tag_torn"] = true
			ap["mistake_made"] = true
			mult = 0.60
		else:
			mult = 1.0
	_finalize_eval(ap, mult)
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("tape_rip" if bool(ap.get("tag_torn", false)) else "receipt_match")
	return true

func scratch_F_zone(pack_id: String, zone_idx: int) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "F":
		return false
	if zone_idx < 0 or zone_idx > 2:
		return false
	var sc: Array = ap.get("f_scratched", [false, false, false])
	if bool(sc[zone_idx]):
		return false
	var snap: Dictionary = _snapshot()
	sc[zone_idx] = true
	ap["f_scratched"] = sc
	var ztypes: Array = ap.get("f_zones", ["target", "neutral", "trap"])
	var zt: String = String(ztypes[zone_idx])
	var scratched_cnt: int = 0
	for b in sc:
		if bool(b): scratched_cnt += 1
	if zt == "trap":
		ap["mistake_made"] = true
	elif scratched_cnt >= 2 and not has_gear("copier"):
		ap["mistake_made"] = true
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("soft_nudge" if zt == "trap" else "tag_peel")
	return true

func finish_F_inspection(pack_id: String) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "F":
		return false
	var sc: Array = ap.get("f_scratched", [false, false, false])
	var any_sc: bool = bool(sc[0]) or bool(sc[1]) or bool(sc[2])
	if not any_sc:
		return false
	var snap: Dictionary = _snapshot()
	var tgt_idx: int = int(ap.get("f_target_idx", 0))
	var hit_tgt: bool = bool(sc[tgt_idx])
	var mult: float = 1.0
	if bool(ap.get("mistake_made", false)):
		mult = 0.55
	elif hit_tgt:
		mult = 1.40 if has_gear("copier") else 1.25
	else:
		mult = 0.90
	_finalize_eval(ap, mult)
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("receipt_match" if (hit_tgt and not bool(ap.get("mistake_made", false))) else "soft_nudge")
	return true

func photograph_P_seal(pack_id: String) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "P":
		return false
	if bool(ap.get("p_photographed", false)):
		return false
	var snap: Dictionary = _snapshot()
	ap["p_photographed"] = true
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("camera_click")
	return true

func resolve_P_seal(pack_id: String, option_idx: int) -> bool:
	# ONE FINAL SHOT — wrong seal choice snaps seal and damages contents (real loss)!
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "P":
		return false
	var snap: Dictionary = _snapshot()
	var correct: int = int(ap.get("p_seal_correct_idx", 0))
	var mult: float = 1.0
	if option_idx == correct:
		ap["p_seal_ok"] = true
		var recrimp: bool = bool(ap.get("p_recrimped", false))
		if recrimp and not bool(ap.get("p_photographed", false)):
			mult = 0.85
		else:
			mult = 1.35 if has_gear("seal_kit") else 1.15
	else:
		ap["p_seal_ok"] = false
		ap["mistake_made"] = true
		mult = 0.70 if has_gear("seal_kit") else 0.45
	_finalize_eval(ap, mult)
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("latch_pop" if option_idx == correct else "soft_nudge")
	return true

func resolve_C_row(pack_id: String, row_idx: int) -> bool:
	# ONE FINAL SHOT — wrong row incurs real audit penalty!
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "C":
		return false
	var snap: Dictionary = _snapshot()
	var dup_idx: int = int(ap.get("c_dup_idx", 0))
	var mult: float = 1.0
	if row_idx == dup_idx:
		ap["c_match_ok"] = true
		mult = 1.45 if has_gear("seal_kit") else 1.25
	else:
		ap["c_match_ok"] = false
		ap["mistake_made"] = true
		mult = 0.70 if has_gear("seal_kit") else 0.40
	_finalize_eval(ap, mult)
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("receipt_match" if row_idx == dup_idx else "soft_nudge")
	return true

func toggle_K_latch(pack_id: String, latch_idx: int) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "K":
		return false
	if latch_idx < 0 or latch_idx > 1:
		return false
	var latches: Array = ap.get("k_latches", [false, false])
	if bool(latches[latch_idx]):
		return false
	var snap: Dictionary = _snapshot()
	latches[latch_idx] = true
	ap["k_latches"] = latches
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("latch_pop")
	return true

func rotate_K_insert(pack_id: String) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "K":
		return false
	var latches: Array = ap.get("k_latches", [false, false])
	if not (bool(latches[0]) and bool(latches[1])):
		return false
	var snap: Dictionary = _snapshot()
	ap["k_rot"] = (int(ap.get("k_rot", 1)) + 1) % 4
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("paper_step")
	return true

func resolve_K_mark(pack_id: String, opt_idx: int) -> bool:
	# ONE FINAL SHOT after both latches open & insert oriented to 0!
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "K":
		return false
	var latches: Array = ap.get("k_latches", [false, false])
	if not (bool(latches[0]) and bool(latches[1])) or int(ap.get("k_rot", 1)) != int(ap.get("k_target_rot", 0)):
		return false
	var snap: Dictionary = _snapshot()
	var correct: int = int(ap.get("k_mark_correct", 0))
	var mult: float = 1.0
	if opt_idx == correct:
		mult = 1.45 if has_gear("seal_kit") else 1.30
	else:
		ap["mistake_made"] = true
		mult = 0.70 if has_gear("seal_kit") else 0.45
	_finalize_eval(ap, mult)
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("receipt_match" if opt_idx == correct else "soft_nudge")
	return true

func tap_S_knock(pack_id: String, beat: int) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "S":
		return false
	if beat != 0 and beat != 1:
		return false
	var entered: Array = ap.get("s_entered", [])
	if entered.size() >= 2:
		return false
	var snap: Dictionary = _snapshot()
	entered.append(beat)
	ap["s_entered"] = entered
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("latch_pop" if beat == 1 else "tape_grab")
	return true

func reset_S_knock(pack_id: String) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "S":
		return false
	var snap: Dictionary = _snapshot()
	ap["s_entered"] = []
	profile["active_pack"] = ap
	return _commit(snap)

func resolve_S_link(pack_id: String, owner_idx: int) -> bool:
	# ONE FINAL SHOT after 2 knock beats entered!
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "OPENING" or String(ap.get("cat", "")) != "S":
		return false
	var entered: Array = ap.get("s_entered", [])
	var target: Array = ap.get("s_target_pattern", [0, 1])
	if entered.size() != 2 or (owner_idx != 0 and owner_idx != 1):
		return false
	var snap: Dictionary = _snapshot()
	var pat_ok: bool = (int(entered[0]) == int(target[0]) and int(entered[1]) == int(target[1]))
	var own_ok: bool = (owner_idx == int(ap.get("s_owner_correct", 0)))
	var mult: float = 1.0
	if pat_ok and own_ok:
		mult = 1.50 if has_gear("copier") else 1.35
	else:
		ap["mistake_made"] = true
		mult = 0.72 if has_gear("seal_kit") else 0.50
	_finalize_eval(ap, mult)
	profile["active_pack"] = ap
	if not _commit(snap):
		return false
	V2Audio.play("receipt_match" if (pat_ok and own_ok) else "soft_nudge")
	return true

func _grant_xp(cat: String, amount: int) -> void:
	if amount <= 0:
		return
	var cs: Dictionary = profile["cat_stats"]
	var st: Dictionary = cs[cat]
	st["opened"] = int(st.get("opened", 0)) + 1
	st["xp"] = int(st.get("xp", 0)) + amount
	var lv: int = int(st.get("lv", 1))
	while int(st["xp"]) >= V2Catalog.xp_for_next_level(lv):
		st["xp"] = int(st["xp"]) - V2Catalog.xp_for_next_level(lv)
		lv += 1
		st["lv"] = lv
		profile["tokens_777"] = get_tokens_777() + 1
		toast_posted.emit(V2Loc.tf("lv_up_toast", [V2Loc.t("cat_" + cat + "_name"), lv]))
	cs[cat] = st
	profile["cat_stats"] = cs
	var ptt: int = int(profile.get("packs_toward_token", 0)) + 1
	if ptt >= 8:
		ptt = 0
		profile["tokens_777"] = get_tokens_777() + 1
		toast_posted.emit(V2Loc.t("slot_token_earned"))
	profile["packs_toward_token"] = ptt

func sell_active_pack(pack_id: String) -> bool:
	var ap: Dictionary = get_active_pack()
	if ap.is_empty() or String(ap.get("pack_id", "")) != pack_id or String(ap.get("state", "")) != "EVALUATING":
		return false
	var op_id: String = "sell_" + pack_id
	var posted: Dictionary = profile["posted_op_ids"]
	if posted.has(op_id):
		return false
	var snap: Dictionary = _snapshot()
	posted[op_id] = true
	profile["posted_op_ids"] = posted
	var payout: int = int(ap.get("final_payout", 0))
	var cost_p: int = int(ap.get("cost", 0))
	var cat: String = String(ap.get("cat", "L"))
	var item_id: String = String(ap.get("item_id", "clean_pack"))
	if not bool(ap.get("is_rescue", false)) and int(profile.get("voucher_double", 0)) > 0:
		payout *= 2
		profile["voucher_double"] = int(profile["voucher_double"]) - 1
	var net: int = payout - cost_p
	profile["cash_rub"] = get_cash() + payout
	if not bool(ap.get("is_rescue", false)):
		_grant_xp(cat, 12)
		var ds_cnt: int = int(profile.get("krsk_packs_since_dispatch", 0)) + 1
		if ds_cnt >= 2:
			ds_cnt = 0
			profile["krsk_dispatches_avail"] = mini(3, int(profile.get("krsk_dispatches_avail", 3)) + 1)
		profile["krsk_packs_since_dispatch"] = ds_cnt
	if item_id != "clean_pack" and item_id != "dud":
		var it: Dictionary = V2Catalog.get_item(item_id)
		var src_tag: String = "starter_L" if bool(ap.get("is_tutorial", false)) else ("pack_" + cat)
		profile["collection"][item_id] = {
			"id": item_id, "cat": cat, "source": src_tag,
			"ru": String(it["ru"]), "en": String(it["en"]),
			"note_ru": String(it["note_ru"]), "note_en": String(it["note_en"]),
		}
		if item_id == "017" and not bool((profile["story"] as Dictionary).get("krsk_unlocked", false)):
			profile["story"]["krsk_unlocked"] = true
			toast_posted.emit(V2Loc.t("krsk_unlocked_toast"))
	if bool(ap.get("is_tutorial", false)):
		profile["tutorial_step"] = 1
	profile["last_result"] = {"payout": payout, "net": net, "is_loss": net < 0, "rev": int(profile.get("revision", 0)) + 1}
	profile["active_pack"] = {}
	if not _commit(snap):
		return false
	V2Audio.play("receipt_post" if net >= 0 else "soft_nudge")
	result_pop.emit(payout, net, net < 0)
	return true

# --- KRSK Cross-City Station & Story Progression (Дело №40) ---
func verify_krsk_017() -> bool:
	var st: Dictionary = get_story()
	var col: Dictionary = profile.get("collection", {})
	if not col.has("017") or bool(st.get("krsk_017_verified", false)):
		return false
	var op_id: String = "krsk_verify_017"
	if (profile["posted_op_ids"] as Dictionary).has(op_id):
		return false
	var snap: Dictionary = _snapshot()
	profile["story"]["krsk_unlocked"] = true
	profile["story"]["krsk_017_verified"] = true
	profile["posted_op_ids"][op_id] = true
	profile["cash_rub"] = get_cash() + 180
	if not _commit(snap):
		return false
	V2Audio.play("receipt_post")
	toast_posted.emit(V2Loc.t("krsk_verified_toast"))
	return true

func choose_witness(w: String) -> bool:
	if w != "L" and w != "T":
		return false
	var st: Dictionary = get_story()
	if not bool(st.get("krsk_017_verified", false)) or String(st.get("witness", "")) != "":
		return false
	var snap: Dictionary = _snapshot()
	profile["story"]["witness"] = w
	if not _commit(snap):
		return false
	V2Audio.play("latch_pop")
	return true

func dispatch_pack_to_krsk(cat: String) -> Dictionary:
	var st: Dictionary = get_story()
	var avail: int = int(profile.get("krsk_dispatches_avail", 0))
	if not bool(st.get("krsk_017_verified", false)) or avail <= 0 or get_stack_count(cat) <= 0:
		return {"ok": false, "payout": 0}
	var snap: Dictionary = _snapshot()
	var stacks: Dictionary = profile["stacks"]
	var arr: Array = stacks[cat]
	arr.pop_back()
	stacks[cat] = arr
	profile["stacks"] = stacks
	var lv: int = int(get_cat_stat(cat)["lv"])
	var payout: int = maxi(10, int(round(V2Catalog.get_expected_value(cat, lv, has_gear("loupe")) * 1.35)))
	profile["cash_rub"] = get_cash() + payout
	profile["krsk_dispatches_avail"] = avail - 1
	profile["krsk_total_dispatched"] = int(profile.get("krsk_total_dispatched", 0)) + 1
	_grant_xp(cat, 10)
	if not _commit(snap):
		return {"ok": false, "payout": 0}
	V2Audio.play("receipt_post")
	result_pop.emit(payout, payout - int(V2Catalog.PACK_DEFS[cat]["cost"]), false)
	return {"ok": true, "payout": payout}

func can_sync_hatch_040() -> bool:
	var st: Dictionary = get_story()
	var col: Dictionary = profile.get("collection", {})
	if bool(st.get("hatch_040_synced", false)):
		return false
	return String(st.get("witness", "")) != "" and col.has("023") and col.has("035") and col.has("037")

func sync_hatch_040(entered: Array) -> bool:
	if not can_sync_hatch_040():
		return false
	if entered.size() != 2 or int(entered[0]) != 0 or int(entered[1]) != 1:
		V2Audio.play("soft_nudge")
		return false
	var snap: Dictionary = _snapshot()
	profile["story"]["hatch_040_synced"] = true
	var it: Dictionary = V2Catalog.get_item("040")
	profile["collection"]["040"] = {
		"id": "040", "cat": "KRSK", "source": "hatch_sync",
		"ru": String(it["ru"]), "en": String(it["en"]),
		"note_ru": String(it["note_ru"]), "note_en": String(it["note_en"]),
	}
	if not _commit(snap):
		return false
	V2Audio.play("clamp_buy")
	return true

func can_lift_crate_001() -> bool:
	var st: Dictionary = get_story()
	return bool(st.get("hatch_040_synced", false)) and not bool(st.get("crate_001_lifted", false))

func lift_crate_001() -> bool:
	if not can_lift_crate_001():
		return false
	var snap: Dictionary = _snapshot()
	profile["story"]["crate_001_lifted"] = true
	var it: Dictionary = V2Catalog.get_item("001")
	profile["collection"]["001"] = {
		"id": "001", "cat": "KRSK", "source": "hatch_lift",
		"ru": String(it["ru"]), "en": String(it["en"]),
		"note_ru": String(it["note_ru"]), "note_en": String(it["note_en"]),
	}
	if not _commit(snap):
		return false
	V2Audio.play("receipt_post")
	return true

func choose_ending(code: String) -> bool:
	if code != "A" and code != "B":
		return false
	var st: Dictionary = get_story()
	if not bool(st.get("crate_001_lifted", false)):
		return false
	var snap: Dictionary = _snapshot()
	profile["story"]["ending_reached"] = code
	profile["story"]["endings_unlocked"][code] = true
	if not _commit(snap):
		return false
	V2Audio.play("receipt_post")
	return true

# --- Optional 777 Machine (strictly in-game tokens, NEVER rubles, NEVER required!) ---
func use_777_forecast() -> bool:
	if get_tokens_777() < 1:
		return false
	var snap: Dictionary = _snapshot()
	profile["tokens_777"] = get_tokens_777() - 1
	profile["voucher_forecast"] = int(profile.get("voucher_forecast", 0)) + 3
	profile["slot_total_used"] = int(profile.get("slot_total_used", 0)) + 1
	profile["slot_last_outcome"] = "forecast"
	profile["slot_last_reels"] = [7, 1, 7]
	if not _commit(snap):
		return false
	V2Audio.play("camera_click")
	return true

func spin_777() -> Dictionary:
	if get_tokens_777() < 1:
		return {"ok": false, "outcome": "no_tokens", "reels": [0, 0, 0]}
	var snap: Dictionary = _snapshot()
	profile["tokens_777"] = get_tokens_777() - 1
	var roll: int = _next_seed() % 3
	var outcome: String = "bust"
	var reels: Array = [2, 0, 2]
	if roll == 0:
		outcome = "double"
		reels = [7, 7, 7]
		profile["voucher_double"] = int(profile.get("voucher_double", 0)) + 1
	elif roll == 1:
		outcome = "bonus_pack"
		reels = [1, 1, 1]
		var top_cat: String = "L"
		for c in V2Catalog.PACK_ORDER:
			if is_cat_unlocked(c):
				top_cat = c
		var stacks: Dictionary = profile["stacks"]
		var arr: Array = stacks[top_cat]
		var sd: int = _next_seed()
		arr.append({"id": int(profile["next_pack_seq"]), "cat": top_cat, "seed": sd, "cost": 0})
		stacks[top_cat] = arr
		profile["stacks"] = stacks
	profile["slot_total_used"] = int(profile.get("slot_total_used", 0)) + 1
	profile["slot_last_outcome"] = outcome
	profile["slot_last_reels"] = reels
	if not _commit(snap):
		return {"ok": false, "outcome": "save_error", "reels": [0, 0, 0]}
	V2Audio.play("receipt_post" if outcome != "bust" else "soft_nudge")
	return {"ok": true, "outcome": outcome, "reels": reels}

func buy_gear(gear_id: String) -> bool:
	if not V2Catalog.GEAR_DEFS.has(gear_id) or has_gear(gear_id):
		return false
	var def: Dictionary = V2Catalog.GEAR_DEFS[gear_id]
	var req: String = String(def["req"])
	if req != "" and not has_gear(req):
		return false
	var cost: int = int(def["cost"])
	var op_id: String = "buy_gear_" + gear_id
	if get_cash() < cost or (profile["posted_op_ids"] as Dictionary).has(op_id):
		return false
	var snap: Dictionary = _snapshot()
	profile["gear"][gear_id] = true
	profile["posted_op_ids"][op_id] = true
	profile["cash_rub"] = get_cash() - cost
	if not _commit(snap):
		return false
	V2Audio.play("clamp_buy")
	return true

func _process(delta: float) -> void:
	if not in_game or is_paused() or not has_gear("auto_opener"):
		return
	step_auto_opener(minf(delta, 0.1))

func step_auto_opener(dt: float) -> void:
	if not has_gear("auto_opener") or is_paused() or not bool(profile.get("auto_enabled", true)):
		return
	var aa: Dictionary = get_auto_active()
	if aa.is_empty():
		var aq: Array = get_auto_queue()
		if aq.is_empty():
			return
		var tok: Dictionary = aq.pop_front()
		profile["auto_queue"] = aq
		var cat: String = String(tok["cat"])
		var lv: int = int(get_cat_stat(cat)["lv"])
		var rolled: Dictionary = V2Catalog.roll_pack(int(tok["id"]), cat, lv, int(tok["seed"]), has_gear("loupe"), profile["collection"], 0.0, _story_ctx(cat))
		# Set story finds aside cleanly on the desk stack so player inspects them manually!
		if String(rolled.get("rarity", "")) == "story":
			var stacks: Dictionary = profile["stacks"]
			var arr: Array = stacks[cat]
			arr.append(tok)
			stacks[cat] = arr
			profile["stacks"] = stacks
			toast_posted.emit(V2Loc.t("auto_story_saved"))
			state_changed.emit()
			return
		rolled["progress"] = 0.0
		rolled["duration"] = 2.0 if has_gear("auto_speed") else 4.0
		profile["auto_active"] = rolled
		state_changed.emit()
		return

	aa["progress"] = float(aa.get("progress", 0.0)) + dt
	var dur: float = maxf(0.5, float(aa.get("duration", 4.0)))
	if float(aa["progress"]) >= dur:
		var snap: Dictionary = _snapshot()
		var eff: float = 0.92 if has_gear("auto_speed") else 0.85
		var payout: int = maxi(0, int(round(int(aa["base_value"]) * eff)))
		var net: int = payout - int(aa["cost"])
		var op_id: String = "auto_" + String(aa["pack_id"])
		if not (profile["posted_op_ids"] as Dictionary).has(op_id):
			profile["posted_op_ids"][op_id] = true
			profile["cash_rub"] = get_cash() + payout
			_grant_xp(String(aa["cat"]), 7)
			profile["last_result"] = {"payout": payout, "net": net, "is_loss": net < 0, "rev": int(profile.get("revision", 0)) + 1}
		profile["auto_active"] = {}
		if _commit(snap):
			V2Audio.play("shiftmate_tick", -4.0)
			result_pop.emit(payout, net, net < 0)
	else:
		profile["auto_active"] = aa

func reset_night() -> bool:
	var snap: Dictionary = _snapshot()
	profile = V2Save.default_profile()
	_ensure_initial_state()
	return _commit(snap)

func export_json() -> String:
	var raw: String = JSON.stringify(V2Save.sanitize_profile(profile), "\t")
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(raw.to_utf8_buffer(), "dymok_v2_profile.json", "application/json")
	else:
		DisplayServer.clipboard_set(raw)
	return raw

func import_json(raw: String) -> bool:
	var p: Dictionary = V2Save.parse_profile(raw)
	if not bool(p["ok"]):
		return false
	var snap: Dictionary = _snapshot()
	profile = p["data"]
	_ensure_initial_state()
	return _commit(snap)

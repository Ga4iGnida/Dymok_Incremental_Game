extends Node

signal state_changed
signal settings_changed
signal pause_changed
signal save_error(msg: String)
signal toast_posted(text: String)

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
	if not bool(profile.get("p2_manifest_init", false)):
		profile["manifest_queue"] = V2Catalog.build_night1_queue(get_bonus_for_carrier("L"))
		profile["p2_manifest_init"] = true
		_unlock_note("n01")
	if int(profile.get("tutorial_step", 0)) == 0 and (profile.get("active_batch", {}) as Dictionary).is_empty():
		var b0: Dictionary = V2Catalog.make_batch(1, "005", 1, false, 0)
		b0["batch_id"] = "b_005_tut"
		b0["state"] = "OPENING"
		profile["active_batch"] = b0
	_sync_manifest_remaining()

func _unlock_note(note_id: String) -> void:
	if not V2Catalog.NOTES.has(note_id):
		return
	var notes: Dictionary = profile.get("notes", {})
	if not notes.has(note_id):
		notes[note_id] = true
		profile["notes"] = notes

func _sync_manifest_remaining() -> void:
	var total: int = 0
	var ab: Dictionary = profile.get("active_batch", {})
	if not ab.is_empty():
		total += int(ab.get("units", 0))
	for b in profile.get("manifest_queue", []):
		if typeof(b) == TYPE_DICTIONARY:
			total += int((b as Dictionary).get("units", 0))
	for b2 in profile.get("exception_tray", []):
		if typeof(b2) == TYPE_DICTIONARY:
			total += int((b2 as Dictionary).get("units", 0))
	profile["manifest_remaining"] = total

func get_bonus_for_carrier(carrier: String) -> int:
	var bonus: int = 80
	if has_gear("loupe"):
		bonus += 40
	if has_gear("stand"):
		bonus += 40
	if carrier == "C" and has_gear("frame"):
		bonus += 40
	return bonus

func has_gear(id: String) -> bool:
	return bool((profile.get("gear", {}) as Dictionary).get(id, false))

func get_cash() -> int:
	return int(profile.get("cash_rub", 0))

func get_tokens_777() -> int:
	return int(profile.get("tokens_777", 0))

func is_777_unlocked() -> bool:
	return bool(profile.get("tokens_777_unlocked", false))

func get_active_batch() -> Dictionary:
	return profile.get("active_batch", {})

func get_manifest_queue() -> Array:
	return profile.get("manifest_queue", [])

func get_exception_tray() -> Array:
	return profile.get("exception_tray", [])

func get_empty_cartons() -> Array:
	return profile.get("empty_cartons", [])

func get_manifest_remaining() -> int:
	return int(profile.get("manifest_remaining", 0))

func get_shiftmate() -> Dictionary:
	return profile.get("shiftmate", {})

func get_orders() -> Dictionary:
	return profile.get("orders", {})

func get_cart_choices() -> Array:
	if int(profile.get("tutorial_step", 0)) < 2:
		return []
	var reserved: Array = get_shiftmate().get("reserved_batch_ids", [])
	var max_n: int = 3 if has_gear("dispatcher") else 2
	var out: Array = []
	var q: Array = profile.get("manifest_queue", [])
	for b in q:
		if typeof(b) != TYPE_DICTIONARY:
			continue
		var bid: String = String((b as Dictionary).get("batch_id", ""))
		if bid in reserved:
			continue
		var copy: Dictionary = (b as Dictionary).duplicate(true)
		if not bool(copy.get("is_clean", false)):
			copy["bonus_rub"] = get_bonus_for_carrier(String(copy.get("carrier", "L")))
		out.append(copy)
		if out.size() >= max_n:
			break
	# Also allow pulling a deferred exception if cart has room or queue is empty
	if out.size() < max_n:
		for tb in profile.get("exception_tray", []):
			if typeof(tb) != TYPE_DICTIONARY:
				continue
			var tcopy: Dictionary = (tb as Dictionary).duplicate(true)
			tcopy["from_tray"] = true
			tcopy["bonus_rub"] = get_bonus_for_carrier(String(tcopy.get("carrier", "L")))
			out.append(tcopy)
			if out.size() >= max_n:
				break
	return out

func get_available_batches() -> Array:
	return get_cart_choices()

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
	_sync_manifest_remaining()
	profile["revision"] = int(profile.get("revision", 0)) + 1
	if persist:
		if not V2Save.write_profile(profile):
			profile = prev_snap
			save_error.emit(V2Loc.t("set_save_err"))
			return false
	save_status = "ok"
	state_changed.emit()
	return true

func _record_ledger(op_id: String, delta_rub: int, label_ru: String, label_en: String, tag: String) -> bool:
	var posted: Dictionary = profile["posted_op_ids"]
	if posted.has(op_id):
		return false
	posted[op_id] = true
	profile["cash_rub"] = int(profile["cash_rub"]) + delta_rub
	var led: Array = profile["ledger"]
	led.push_front({
		"op_id": op_id,
		"delta": delta_rub,
		"ru": label_ru,
		"en": label_en,
		"tag": tag,
		"rev": int(profile.get("revision", 0)) + 1,
	})
	if led.size() > 80:
		led.resize(80)
	return true

func _record_manual_metric(carrier: String) -> void:
	var m: Dictionary = profile["metrics"]
	m["manual_commands"] = int(m.get("manual_commands", 0)) + 1
	if String(m.get("last_carrier", "")) == carrier:
		m["repeated_same_type"] = int(m.get("repeated_same_type", 0)) + 1
	else:
		m["repeated_same_type"] = 1
		m["last_carrier"] = carrier
	profile["metrics"] = m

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

func select_batch(batch_id: String) -> bool:
	if not (profile.get("active_batch", {}) as Dictionary).is_empty():
		return false
	var reserved: Array = get_shiftmate().get("reserved_batch_ids", [])
	if batch_id in reserved:
		return false
	var q: Array = profile.get("manifest_queue", [])
	var tray: Array = profile.get("exception_tray", [])
	var found: Dictionary = {}
	var from_tray: bool = false
	for i in range(q.size()):
		if String((q[i] as Dictionary).get("batch_id", "")) == batch_id:
			found = (q[i] as Dictionary).duplicate(true)
			q.remove_at(i)
			break
	if found.is_empty():
		for j in range(tray.size()):
			if String((tray[j] as Dictionary).get("batch_id", "")) == batch_id:
				found = (tray[j] as Dictionary).duplicate(true)
				tray.remove_at(j)
				from_tray = true
				break
	if found.is_empty():
		return false
	var snap: Dictionary = _snapshot()
	found["state"] = "OPENING"
	found["from_tray"] = from_tray
	if not bool(found.get("is_clean", false)):
		found["bonus_rub"] = get_bonus_for_carrier(String(found.get("carrier", "L")))
	profile["active_batch"] = found
	profile["manifest_queue"] = q
	profile["exception_tray"] = tray
	if not _commit(snap):
		return false
	V2Audio.play("tape_grab")
	return true

func peel_tag_field(batch_id: String, field: String) -> bool:
	var ab: Dictionary = profile.get("active_batch", {})
	if ab.is_empty() or String(ab.get("batch_id", "")) != batch_id:
		return false
	if String(ab.get("state", "")) != "OPENING" or String(ab.get("carrier", "")) != "F":
		return false
	if field != "A" and field != "B":
		return false
	var key: String = "f_peeled_a" if field == "A" else "f_peeled_b"
	if bool(ab.get(key, false)):
		return false
	var snap: Dictionary = _snapshot()
	ab[key] = true
	if bool(ab.get("f_peeled_a", false)) and bool(ab.get("f_peeled_b", false)) and not has_gear("copier"):
		ab["tag_compromised"] = true
	profile["active_batch"] = ab
	_record_manual_metric("F")
	_unlock_note("n02")
	if not _commit(snap):
		return false
	V2Audio.play("tag_peel")
	return true

func match_seal_half(batch_id: String, option_idx: int) -> bool:
	var ab: Dictionary = profile.get("active_batch", {})
	if ab.is_empty() or String(ab.get("batch_id", "")) != batch_id:
		return false
	if String(ab.get("state", "")) != "OPENING" or String(ab.get("carrier", "")) != "P":
		return false
	var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "")))
	var correct: int = int(it.get("seal_correct_idx", 0))
	if option_idx != correct:
		V2Audio.play("soft_nudge")
		return false
	var snap: Dictionary = _snapshot()
	ab["p_seal_matched"] = true
	profile["active_batch"] = ab
	_record_manual_metric("P")
	if not _commit(snap):
		return false
	V2Audio.play("latch_pop")
	return true

func photograph_seal(batch_id: String) -> bool:
	var ab: Dictionary = profile.get("active_batch", {})
	if ab.is_empty() or String(ab.get("batch_id", "")) != batch_id:
		return false
	if String(ab.get("state", "")) != "OPENING" or String(ab.get("carrier", "")) != "P":
		return false
	if bool(ab.get("p_photographed", false)):
		return false
	var snap: Dictionary = _snapshot()
	ab["p_photographed"] = true
	profile["active_batch"] = ab
	_record_manual_metric("P")
	var it: Dictionary = V2Catalog.get_item(String(ab.get("item_id", "")))
	if bool(it.get("recrimped", false)):
		_unlock_note("n03")
	if not _commit(snap):
		return false
	V2Audio.play("camera_click")
	return true

func complete_carrier_open(batch_id: String, open_mode: String) -> bool:
	var ab: Dictionary = profile.get("active_batch", {})
	if ab.is_empty() or String(ab.get("batch_id", "")) != batch_id:
		return false
	if String(ab.get("state", "")) != "OPENING":
		return false
	var valid_modes := ["tutorial", "short", "long", "f_intact", "f_both", "f_copier", "p_photo", "p_forced", "match", "quick_skip"]
	if not (open_mode in valid_modes):
		return false
	var snap: Dictionary = _snapshot()
	ab["state"] = "EVALUATING"
	ab["open_mode"] = open_mode
	profile["active_batch"] = ab
	_record_manual_metric(String(ab.get("carrier", "L")))
	if not _commit(snap):
		return false
	V2Audio.play("receipt_match" if open_mode in ["match", "f_intact", "f_copier", "p_photo"] else "tape_rip")
	return true

func _advance_orders(units: int, is_manual_ev: bool, carrier: String) -> void:
	var ords: Dictionary = profile["orders"]
	var act: Dictionary = ords.get("active", {})
	if act.is_empty():
		return
	var kind: String = String(act.get("kind", "showcase"))
	var inc: int = 0
	if kind == "showcase":
		if carrier == "L":
			inc = units
	elif kind == "returns":
		if is_manual_ev and carrier in ["L", "F", "P"]:
			inc = 1
	elif kind == "archive":
		if is_manual_ev and carrier == "C":
			inc = 1
	if inc <= 0:
		return
	act["progress"] = mini(int(act.get("target", 1)), int(act.get("progress", 0)) + inc)
	if int(act["progress"]) >= int(act.get("target", 1)):
		var oid: String = String(act.get("order_id", ""))
		var reward: int = int(act.get("reward", 160))
		if kind == "archive" and has_gear("return_run"):
			reward += 60
		if _record_ledger("ord_pay_" + oid, reward, "Заказ закрыт (%s)" % kind, "Order closed (%s)" % kind, "order"):
			var cc: int = int(ords.get("completed_count", 0)) + 1
			ords["completed_count"] = cc
			if cc % 2 == 0:
				profile["tokens_777"] = int(profile.get("tokens_777", 0)) + 1
				profile["tokens_777_unlocked"] = true
				_unlock_note("n09")
			toast_posted.emit(V2Loc.tf("ord_done_toast", [V2Palette.fmt_rub(reward)]))
		# Rotate next order cleanly
		var offers: Array = ords.get("offers", [])
		var nseq: int = int(ords.get("next_order_seq", 4))
		var nxt_kind: String = "showcase"
		if not offers.is_empty():
			var next_o: Dictionary = offers.pop_front()
			ords["active"] = next_o
			nxt_kind = kind
		else:
			ords["active"] = V2Catalog.make_order(nseq, kind)
			nseq += 1
		offers.append(V2Catalog.make_order(nseq, nxt_kind))
		ords["offers"] = offers
		ords["next_order_seq"] = nseq + 1
	else:
		ords["active"] = act
	profile["orders"] = ords

func swap_order(offer_idx: int) -> bool:
	var ords: Dictionary = profile["orders"]
	var offers: Array = ords.get("offers", [])
	if offer_idx < 0 or offer_idx >= offers.size():
		return false
	var snap: Dictionary = _snapshot()
	var old_active: Dictionary = ords.get("active", {})
	var chosen: Dictionary = offers[offer_idx]
	offers[offer_idx] = old_active
	ords["active"] = chosen
	ords["offers"] = offers
	profile["orders"] = ords
	if not _commit(snap):
		return false
	V2Audio.play("ui_click")
	return true

func post_batch_verdict(batch_id: String, verdict: String) -> bool:
	var ab: Dictionary = profile.get("active_batch", {})
	if ab.is_empty() or String(ab.get("batch_id", "")) != batch_id:
		return false
	if String(ab.get("state", "")) != "EVALUATING":
		return false
	var op_id: String = "post_" + batch_id
	if (profile["posted_op_ids"] as Dictionary).has(op_id):
		return false
	var snap: Dictionary = _snapshot()
	var item_id: String = String(ab.get("item_id", "clean_pack"))
	var carrier: String = String(ab.get("carrier", "L"))
	var open_mode: String = String(ab.get("open_mode", ""))
	var is_clean: bool = bool(ab.get("is_clean", false))
	var base: int = int(ab.get("base_rub", 40))
	var units: int = int(ab.get("units", 1))
	var bonus: int = 0
	var is_ev: bool = false

	var eligible_ev: bool = open_mode in ["tutorial", "long", "f_intact", "f_copier", "p_photo", "match"]
	if item_id == "005":
		bonus = 0
		is_ev = true
		profile["tutorial_step"] = 1
	elif not is_clean and verdict == "save_evidence" and eligible_ev:
		bonus = int(ab.get("bonus_rub", get_bonus_for_carrier(carrier)))
		is_ev = true

	var it: Dictionary = V2Catalog.get_item(item_id)
	var label_ru: String = "%s · %s (%d шт)" % [carrier, String(it["ru"]), units]
	var label_en: String = "%s · %s (%d u)" % [carrier, String(it["en"]), units]

	profile["archive"][item_id] = {
		"id": item_id,
		"carrier": carrier,
		"evidence": is_ev,
		"ru": String(it["ru"]),
		"en": String(it["en"]),
		"note_ru": String(it["note_ru"]),
		"note_en": String(it["note_en"]),
	}
	if item_id == "012":
		_unlock_note("n06")
	elif item_id == "013":
		_unlock_note("n07")
	elif item_id == "017" and open_mode == "match":
		profile["flags"]["verified_017"] = true
		_unlock_note("n08")

	var total: int = base + bonus
	_record_ledger(op_id, total, label_ru, label_en, "ev" if is_ev else "quick")
	# Add empty posted carton for Shredder (capped at 8, zero scrap currency!)
	var cartons: Array = profile.get("empty_cartons", [])
	cartons.append({"batch_id": batch_id, "item_id": item_id, "clue": (item_id in ["005", "004", "006", "012", "016"])})
	if cartons.size() > 8:
		cartons.pop_front()
	profile["empty_cartons"] = cartons
	profile["active_batch"] = {}
	if item_id != "005":
		_advance_orders(units, is_ev and not is_clean, carrier)
	if not _commit(snap):
		return false
	V2Audio.play("receipt_post")
	toast_posted.emit("%s · +%s" % [V2Loc.pick(label_ru, label_en), V2Palette.fmt_rub(total)])
	return true

func buy_gear(gear_id: String) -> bool:
	if not V2Catalog.GEAR_DEFS.has(gear_id) or has_gear(gear_id):
		return false
	var def: Dictionary = V2Catalog.GEAR_DEFS[gear_id]
	var req: String = String(def["req"])
	if req != "" and not has_gear(req):
		return false
	var flag_req: String = String(def.get("flag", ""))
	if flag_req != "" and not bool((profile.get("flags", {}) as Dictionary).get(flag_req, false)):
		return false
	var cost: int = int(def["cost"])
	var op_id: String = "buy_gear_" + gear_id
	if get_cash() < cost or (profile["posted_op_ids"] as Dictionary).has(op_id):
		return false
	var snap: Dictionary = _snapshot()
	profile["gear"][gear_id] = true
	var nm_ru: String = V2Loc.STRINGS["gear_" + gear_id + "_name"]["ru"]
	var nm_en: String = V2Loc.STRINGS["gear_" + gear_id + "_name"]["en"]
	_record_ledger(op_id, -cost, "Оснастка: " + nm_ru, "Gear: " + nm_en, "gear")
	if gear_id == "clamp" and int(profile.get("tutorial_step", 0)) < 2:
		profile["tutorial_step"] = 2
	if gear_id == "dispatcher":
		profile["shiftmate"]["duration"] = 6.0
	if not _commit(snap):
		return false
	V2Audio.play("clamp_buy")
	return true

func toggle_shiftmate() -> bool:
	if not has_gear("feeder"):
		return false
	var snap: Dictionary = _snapshot()
	var sm: Dictionary = profile["shiftmate"]
	sm["enabled"] = not bool(sm.get("enabled", true))
	sm["status_key"] = "sm_idle" if bool(sm["enabled"]) else "sm_paused"
	profile["shiftmate"] = sm
	return _commit(snap)

func get_queue_forecast() -> Array:
	var out: Array = []
	var has_split: bool = has_gear("splitter")
	var q: Array = profile.get("manifest_queue", [])
	for i in range(mini(3, q.size())):
		var b: Dictionary = q[i]
		var is_clean_l: bool = bool(b.get("is_clean", false)) and String(b.get("carrier", "")) == "L"
		var fc_key: String = "line_fc_take" if is_clean_l else ("line_fc_bypass" if has_split else "line_fc_tray")
		out.append({"batch": b, "fc_key": fc_key})
	return out

func reload_manifest_12(route: String = "showcase") -> bool:
	var snap: Dictionary = _snapshot()
	var seq: int = int(profile.get("next_batch_seq", 30))
	var added: Array = V2Catalog.build_reload_queue(route, seq, get_bonus_for_carrier("L"), has_gear("return_run"))
	var q: Array = profile.get("manifest_queue", [])
	for b in added:
		q.append(b)
	profile["manifest_queue"] = q
	profile["next_batch_seq"] = seq + added.size()
	return _commit(snap)

func shred_inspect_next() -> bool:
	var cartons: Array = profile.get("empty_cartons", [])
	if cartons.is_empty():
		return false
	var snap: Dictionary = _snapshot()
	var box: Dictionary = cartons.pop_front()
	profile["empty_cartons"] = cartons
	var op_id: String = "shred_insp_" + String(box.get("batch_id", ""))
	if bool(box.get("clue", false)) and _record_ledger(op_id, 20, "Шредер · найденная метка", "Shredder · recovered mark", "shred"):
		profile["flags"]["shredder_clue_found"] = true
		_unlock_note("n04")
		toast_posted.emit(V2Loc.t("line_shred_found"))
	if not _commit(snap):
		return false
	V2Audio.play("shred_crunch")
	return true

func shred_clear_all() -> int:
	var cartons: Array = profile.get("empty_cartons", [])
	var n: int = cartons.size()
	if n == 0:
		return 0
	var snap: Dictionary = _snapshot()
	profile["empty_cartons"] = []
	if not _commit(snap):
		return 0
	V2Audio.play("shred_crunch")
	toast_posted.emit(V2Loc.tf("line_shred_cleared", [n]))
	return n

func _process(delta: float) -> void:
	if not in_game or is_paused() or not has_gear("feeder"):
		return
	step_shiftmate(minf(delta, 0.1))

func step_shiftmate(dt: float) -> void:
	if not has_gear("feeder") or is_paused():
		return
	var sm: Dictionary = profile["shiftmate"]
	if not bool(sm.get("enabled", true)):
		sm["status_key"] = "sm_paused"
		return
	if not bool(sm.get("running", false)):
		var q: Array = profile.get("manifest_queue", [])
		var tray: Array = profile.get("exception_tray", [])
		var max_packs: int = 2 if has_gear("cart") else 1
		var has_split: bool = has_gear("splitter")
		var picked_ids: Array = []
		var picked_units: int = 0
		var moved_exc: bool = false
		var i: int = 0
		while i < q.size() and picked_ids.size() < max_packs:
			var b: Dictionary = q[i]
			var clean_l: bool = bool(b.get("is_clean", false)) and String(b.get("carrier", "")) == "L"
			if clean_l:
				picked_ids.append(String(b.get("batch_id", "")))
				picked_units += int(b.get("units", 3))
				i += 1
			else:
				if not has_split:
					if tray.size() < 3:
						tray.append(b)
						q.remove_at(i)
						moved_exc = true
						sm["status_key"] = "sm_blocked_exception"
					else:
						sm["status_key"] = "sm_tray_full"
					break
				else:
					if tray.size() < 3:
						tray.append(b)
						q.remove_at(i)
						moved_exc = true
					else:
						i += 1
		profile["manifest_queue"] = q
		profile["exception_tray"] = tray
		if picked_ids.is_empty():
			if not moved_exc:
				sm["status_key"] = "sm_idle" if tray.size() < 3 else "sm_tray_full"
			profile["shiftmate"] = sm
			state_changed.emit()
			return
		sm["running"] = true
		sm["reserved_batch_ids"] = picked_ids
		sm["reserved_units"] = picked_units
		sm["progress"] = 0.0
		sm["duration"] = 6.0 if has_gear("dispatcher") else 8.0
		sm["status_key"] = "sm_working"
		profile["shiftmate"] = sm
		state_changed.emit()
		return

	sm["progress"] = float(sm.get("progress", 0.0)) + dt
	var dur: float = maxf(1.0, float(sm.get("duration", 8.0)))
	if float(sm["progress"]) >= dur:
		var snap: Dictionary = _snapshot()
		var rids: Array = sm.get("reserved_batch_ids", [])
		var runits: int = 0
		var q2: Array = profile.get("manifest_queue", [])
		var keep_q: Array = []
		var cartons: Array = profile.get("empty_cartons", [])
		for b2 in q2:
			var bid2: String = String((b2 as Dictionary).get("batch_id", ""))
			if bid2 in rids:
				runits += int((b2 as Dictionary).get("units", 3))
				cartons.append({"batch_id": bid2, "item_id": String((b2 as Dictionary).get("item_id", "clean_pack")), "clue": false})
			else:
				keep_q.append(b2)
		while cartons.size() > 8:
			cartons.pop_front()
		profile["manifest_queue"] = keep_q
		profile["empty_cartons"] = cartons
		sm["running"] = false
		sm["reserved_batch_ids"] = []
		sm["reserved_units"] = 0
		sm["progress"] = 0.0
		sm["completed_batches"] = int(sm.get("completed_batches", 0)) + 1
		sm["status_key"] = "sm_idle"
		profile["shiftmate"] = sm
		if runits > 0:
			var op_id: String = "sm_post_" + "_".join(rids)
			var pay: int = runits * 40
			if _record_ledger(op_id, pay, "Линия · %d шт" % runits, "Line · %d u" % runits, "auto"):
				var m: Dictionary = profile["metrics"]
				m["auto_batches"] = int(m.get("auto_batches", 0)) + 1
				profile["metrics"] = m
				_unlock_note("n05")
				_advance_orders(runits, false, "L")
				if _commit(snap):
					V2Audio.play("shiftmate_tick", -4.0)
					toast_posted.emit(V2Loc.tf("sm_done_log", [runits, V2Palette.fmt_rub(pay)]))
				return
		state_changed.emit()
	else:
		profile["shiftmate"] = sm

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

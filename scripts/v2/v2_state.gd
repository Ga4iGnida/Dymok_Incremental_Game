extends Node

signal state_changed
signal settings_changed
signal pause_changed
signal save_error(msg: String)
signal toast_posted(text: String)

const GEAR_DEFS := {
	"clamp": {"cost": 40, "req": ""},
	"loupe": {"cost": 200, "req": "clamp"},
	"feeder": {"cost": 240, "req": "clamp"},
}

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
	if int(profile.get("tutorial_step", 0)) == 0 and (profile.get("active_batch", {}) as Dictionary).is_empty():
		profile["active_batch"] = {
			"batch_id": "b_005_tut",
			"carrier": "L",
			"kind": "item_005",
			"state": "OPENING",
			"units": 1,
			"base_rub": 40,
			"bonus_rub": 0,
			"open_mode": "",
			"is_training": false,
		}
	elif int(profile.get("tutorial_step", 0)) >= 2 and (profile.get("batches_available", []) as Array).is_empty() and (profile.get("active_batch", {}) as Dictionary).is_empty():
		_replenish_two_batches()

func _bonus_for_current_gear() -> int:
	return 120 if bool((profile.get("gear", {}) as Dictionary).get("loupe", false)) else 80

func _replenish_two_batches() -> void:
	var seq: int = int(profile.get("next_batch_seq", 2))
	var bonus: int = _bonus_for_current_gear()
	profile["batches_available"] = [
		{
			"batch_id": "b_L_%d" % seq,
			"carrier": "L",
			"kind": "clean_3",
			"state": "AVAILABLE",
			"units": 3,
			"base_rub": 120,
			"bonus_rub": bonus,
			"open_mode": "",
			"is_training": false,
		},
		{
			"batch_id": "b_C_%d" % (seq + 1),
			"carrier": "C",
			"kind": "receipt_017",
			"state": "AVAILABLE",
			"units": 3,
			"base_rub": 120,
			"bonus_rub": bonus,
			"open_mode": "",
			"is_training": true,
		},
	]
	profile["next_batch_seq"] = seq + 2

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
	if led.size() > 60:
		led.resize(60)
	return true

func has_gear(id: String) -> bool:
	return bool((profile.get("gear", {}) as Dictionary).get(id, false))

func get_cash() -> int:
	return int(profile.get("cash_rub", 0))

func get_active_batch() -> Dictionary:
	return profile.get("active_batch", {})

func get_available_batches() -> Array:
	return profile.get("batches_available", [])

func get_manifest_remaining() -> int:
	return int(profile.get("manifest_remaining", 0))

func get_shiftmate() -> Dictionary:
	return profile.get("shiftmate", {})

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
	var avail: Array = profile.get("batches_available", [])
	var found_idx: int = -1
	for i in range(avail.size()):
		if String((avail[i] as Dictionary).get("batch_id", "")) == batch_id:
			found_idx = i
			break
	if found_idx == -1:
		return false
	var sm: Dictionary = profile["shiftmate"]
	if String(sm.get("reserved_batch_id", "")) == batch_id:
		return false
	var snap: Dictionary = _snapshot()
	var picked: Dictionary = (avail[found_idx] as Dictionary).duplicate(true)
	picked["state"] = "OPENING"
	picked["bonus_rub"] = _bonus_for_current_gear()
	profile["active_batch"] = picked
	profile["batches_available"] = []
	if not _commit(snap):
		return false
	V2Audio.play("tape_grab")
	return true

func complete_carrier_open(batch_id: String, open_mode: String) -> bool:
	var ab: Dictionary = profile.get("active_batch", {})
	if ab.is_empty() or String(ab.get("batch_id", "")) != batch_id:
		return false
	if String(ab.get("state", "")) != "OPENING":
		return false
	var valid_modes := ["tutorial", "short", "long", "match", "quick_skip"]
	if not (open_mode in valid_modes):
		return false
	var snap: Dictionary = _snapshot()
	ab["state"] = "EVALUATING"
	ab["open_mode"] = open_mode
	profile["active_batch"] = ab
	if not _commit(snap):
		return false
	V2Audio.play("receipt_match" if open_mode == "match" else "tape_rip")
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
	var kind: String = String(ab.get("kind", ""))
	var open_mode: String = String(ab.get("open_mode", ""))
	var base: int = int(ab.get("base_rub", 40))
	var bonus: int = 0
	var is_ev: bool = false
	var label_ru: String = ""
	var label_en: String = ""

	if kind == "item_005":
		bonus = 0
		is_ev = true
		label_ru = "005 · Мятая фольга (1 шт)"
		label_en = "005 · Crumpled Foil (1 unit)"
		profile["archive"]["005"] = {
			"id": "005", "kind": "item_005", "evidence": true, "training": false,
			"ru": "005 · Мятая фольга №7", "en": "005 · Crumpled Foil #7",
			"note_ru": "Списали целый рулон. Вернули одну крышку.",
			"note_en": "Wrote off a full roll. Returned one bowl cap.",
		}
		profile["tutorial_step"] = 1
	elif kind == "receipt_017":
		var can_bonus: bool = (open_mode == "match")
		if verdict == "save_evidence" and can_bonus:
			bonus = int(ab.get("bonus_rub", _bonus_for_current_gear()))
			is_ev = true
		label_ru = "017 · Сверка квитанции (учебная)"
		label_en = "017 · Receipt check (training)"
		profile["archive"]["017_training"] = {
			"id": "017_training", "kind": "receipt_017", "evidence": is_ev, "training": true,
			"ru": "017 · Красный 45 (учебная)", "en": "017 · Krasny 45 (training)",
			"note_ru": "Дубль №017 на 33 087 ₽. Вне сюжетного профиля.",
			"note_en": "Duplicate #017 for 33 087 ₽. Outside story profile.",
		}
	else:
		var can_bonus_l: bool = (open_mode == "long")
		if verdict == "save_evidence" and can_bonus_l:
			bonus = int(ab.get("bonus_rub", _bonus_for_current_gear()))
			is_ev = true
		label_ru = "Л · Возврат расходников (3 шт)"
		label_en = "L · Consumables return (3 units)"
		profile["archive"]["clean_pack"] = {
			"id": "clean_pack", "kind": "clean_3", "evidence": is_ev, "training": false,
			"ru": "Расходники · 3 места", "en": "Consumables · 3 units",
			"note_ru": "Обычная тройка. Зажим и сменщик берут её без окна.",
			"note_en": "Routine 3-pack. Clamp & shift-mate clear it cleanly.",
		}

	var total: int = base + bonus
	var units: int = int(ab.get("units", 1))
	_record_ledger(op_id, total, label_ru, label_en, "ev" if is_ev else "quick")
	profile["manifest_remaining"] = maxi(0, int(profile["manifest_remaining"]) - units)
	profile["active_batch"] = {}
	if int(profile.get("tutorial_step", 0)) >= 2 and int(profile["manifest_remaining"]) > 0:
		_replenish_two_batches()
	if not _commit(snap):
		return false
	V2Audio.play("receipt_post")
	toast_posted.emit("%s · +%s" % [V2Loc.pick(label_ru, label_en), V2Palette.fmt_rub(total)])
	return true

func buy_gear(gear_id: String) -> bool:
	if not GEAR_DEFS.has(gear_id) or has_gear(gear_id):
		return false
	var def: Dictionary = GEAR_DEFS[gear_id]
	var req: String = String(def["req"])
	if req != "" and not has_gear(req):
		return false
	var cost: int = int(def["cost"])
	var op_id: String = "buy_gear_" + gear_id
	if get_cash() < cost or (profile["posted_op_ids"] as Dictionary).has(op_id):
		return false
	var snap: Dictionary = _snapshot()
	profile["gear"][gear_id] = true
	var names := {
		"clamp": ["Оснастка: Зажим", "Gear: Clamp"],
		"loupe": ["Оснастка: Лупа", "Gear: Loupe"],
		"feeder": ["Оснастка: Подача", "Gear: Feeder"],
	}
	var nm: Array = names[gear_id]
	_record_ledger(op_id, -cost, String(nm[0]), String(nm[1]), "gear")
	if gear_id == "clamp" and int(profile.get("tutorial_step", 0)) < 2:
		profile["tutorial_step"] = 2
		_replenish_two_batches()
	elif gear_id == "loupe":
		# Refresh bonus on unpicked available batches immediately
		for b in profile.get("batches_available", []):
			if typeof(b) == TYPE_DICTIONARY:
				b["bonus_rub"] = _bonus_for_current_gear()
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
	profile["shiftmate"] = sm
	return _commit(snap)

func reload_manifest_12() -> bool:
	var snap: Dictionary = _snapshot()
	profile["manifest_remaining"] = int(profile.get("manifest_remaining", 0)) + 12
	if int(profile.get("tutorial_step", 0)) >= 2 and (profile.get("active_batch", {}) as Dictionary).is_empty() and (profile.get("batches_available", []) as Array).is_empty():
		_replenish_two_batches()
	return _commit(snap)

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
		if int(profile.get("manifest_remaining", 0)) < 3:
			sm["status_key"] = "sm_idle"
			return
		var seq: int = int(profile.get("next_batch_seq", 2))
		var bid: String = "sm_clean_%d" % seq
		# Ensure shift-mate NEVER touches active manual batch
		if bid == String((profile.get("active_batch", {}) as Dictionary).get("batch_id", "")):
			return
		profile["next_batch_seq"] = seq + 1
		sm["running"] = true
		sm["reserved_batch_id"] = bid
		sm["progress"] = 0.0
		sm["status_key"] = "sm_working"
		profile["shiftmate"] = sm
		state_changed.emit()
		return
	sm["progress"] = float(sm.get("progress", 0.0)) + dt
	var dur: float = maxf(1.0, float(sm.get("duration", 6.0)))
	if float(sm["progress"]) >= dur:
		var bid2: String = String(sm.get("reserved_batch_id", ""))
		var op_id: String = "sm_post_" + bid2
		var snap: Dictionary = _snapshot()
		sm["running"] = false
		sm["reserved_batch_id"] = ""
		sm["progress"] = 0.0
		sm["completed_batches"] = int(sm.get("completed_batches", 0)) + 1
		sm["status_key"] = "sm_idle"
		profile["shiftmate"] = sm
		if int(profile.get("manifest_remaining", 0)) >= 3 and _record_ledger(op_id, 120, "Сменщик · 3 места", "Shift-mate · 3 units", "auto"):
			profile["manifest_remaining"] = maxi(0, int(profile["manifest_remaining"]) - 3)
			if _commit(snap):
				V2Audio.play("shiftmate_tick", -4.0)
				toast_posted.emit(V2Loc.tf("sm_done_log", [V2Palette.fmt_rub(120)]))
		else:
			state_changed.emit()
	else:
		profile["shiftmate"] = sm

func reset_night() -> bool:
	var snap: Dictionary = _snapshot()
	var fresh: Dictionary = V2Save.default_profile()
	profile = fresh
	_ensure_initial_state()
	if not _commit(snap):
		return false
	return true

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
	if not _commit(snap):
		return false
	return true

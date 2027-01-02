extends Node

const SAVE_PATH := "user://save_v1.json"
const BACKUP_PATH := "user://save_v1.bak.json"
const SETTINGS_PATH := "user://settings_v1.json"
const SAVE_VERSION := 1

const PROGRESS_KEYS := [
	"tugriki", "lifetime_tugriki", "ash", "mist", "shift",
	"opened_count", "selected_tier", "tree", "catalog", "notes",
	"perks", "ending_seen", "endings_unlocked", "vault_unlocked",
	"prestige", "slot_spins", "krsk_comp_lv", "shred_queue",
]

const BUFF_KEYS := ["surge", "hot", "magnet", "veil", "krsk_surge"]

func default_settings() -> Dictionary:
	return {
		"lang": "ru",
		"muted": false,
		"sfx_volume": 0.75,
		"music_volume": 0.55,
		"ambient_volume": 0.60,
		"reduced_motion": false,
		"one_hand_scratch": false,
		"ui_scale": 1.0,
	}

func load_settings() -> Dictionary:
	var out: Dictionary = default_settings()
	if not FileAccess.file_exists(SETTINGS_PATH):
		return out
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return out
	var txt: String = f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return out
	var raw: Dictionary = json.data
	if raw.has("lang"):
		out["lang"] = "en" if String(raw["lang"]) == "en" else "ru"
	if raw.has("muted") and typeof(raw["muted"]) == TYPE_BOOL:
		out["muted"] = bool(raw["muted"])
	for vk in ["sfx_volume", "music_volume", "ambient_volume"]:
		if raw.has(vk) and (typeof(raw[vk]) == TYPE_INT or typeof(raw[vk]) == TYPE_FLOAT):
			out[vk] = clampf(float(raw[vk]), 0.0, 1.0)
	if raw.has("reduced_motion") and typeof(raw["reduced_motion"]) == TYPE_BOOL:
		out["reduced_motion"] = bool(raw["reduced_motion"])
	if raw.has("one_hand_scratch") and typeof(raw["one_hand_scratch"]) == TYPE_BOOL:
		out["one_hand_scratch"] = bool(raw["one_hand_scratch"])
	if raw.has("ui_scale") and (typeof(raw["ui_scale"]) == TYPE_INT or typeof(raw["ui_scale"]) == TYPE_FLOAT):
		var sc: float = float(raw["ui_scale"])
		out["ui_scale"] = 1.5 if sc >= 1.4 else (1.25 if sc >= 1.15 else 1.0)
	return out

func write_settings(settings: Dictionary) -> bool:
	var clean: Dictionary = default_settings()
	if settings.has("lang"):
		clean["lang"] = "en" if String(settings["lang"]) == "en" else "ru"
	if settings.has("muted"):
		clean["muted"] = bool(settings["muted"])
	for vk in ["sfx_volume", "music_volume", "ambient_volume"]:
		if settings.has(vk):
			clean[vk] = clampf(float(settings[vk]), 0.0, 1.0)
	if settings.has("reduced_motion"):
		clean["reduced_motion"] = bool(settings["reduced_motion"])
	if settings.has("one_hand_scratch"):
		clean["one_hand_scratch"] = bool(settings["one_hand_scratch"])
	if settings.has("ui_scale"):
		var sc: float = float(settings["ui_scale"])
		clean["ui_scale"] = 1.5 if sc >= 1.4 else (1.25 if sc >= 1.15 else 1.0)
	var temp_path: String = SETTINGS_PATH + ".tmp"
	var f := FileAccess.open(temp_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(clean, "\t"))
	f.flush()
	var err: Error = f.get_error()
	f.close()
	if err != OK:
		return false
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temp_path),
		ProjectSettings.globalize_path(SETTINGS_PATH)
	) == OK

func default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"lang": "ru",
		"muted": false,
		"sfx_volume": 0.75,
		"tugriki": 0.0,
		"lifetime_tugriki": 0.0,
		"ash": 0.0,
		"mist": 0.0,
		"tokens_777": 2,
		"shift": 1,
		"shift_time": 0.0,
		"cycle_playtime": 0.0,
		"total_playtime": 0.0,
		"prestige": 0,
		"selected_tier": 0,
		"opened_count": 0,
		"manual_opened_count": 0,
		"auto_opened_count": 0,
		"shred_queue": 0,
		"shred_batches": {},
		"shred_heat": 0.0,
		"shred_auto": true,
		"shred_jam_clicks": 0,
		"shred_progress": 0.0,
		"pending_gold_receipts": 0,
		"shift_opened": 0,
		"slot_spins": 0,
		"slot_jackpots": 0,
		"krsk_pressure": 12.0,
		"krsk_comp_lv": 0,
		"krsk_valve_lv": 0,
		"krsk_sync_lv": 0,
		"krsk_synced_once": false,
		"helper_mode": "auto_dups",
		"tree": {"hub_147": 1},
		"perks": [],
		"catalog": {},
		"notes": [],
		"read_notes": [],
		"seen_beats": [],
		"ending_seen": "",
		"cycle_ending_chosen": "",
		"endings_unlocked": [],
		"vault_unlocked": false,
		"vault_ready_for_protocol": false,
		"active_buffs": {},
		"active_audit": {},
		"pending_perk_choices": [],
		"current_parcel": {},
	}

func _build_summary(sanitized: Dictionary) -> Dictionary:
	return {
		"shift": int(sanitized.get("shift", 1)),
		"tugriki": float(sanitized.get("tugriki", 0.0)),
		"lifetime_tugriki": float(sanitized.get("lifetime_tugriki", 0.0)),
		"opened": int(sanitized.get("opened_count", 0)),
		"catalog_count": (sanitized.get("catalog", {}) as Dictionary).size(),
		"notes_count": (sanitized.get("notes", []) as Array).size(),
		"prestige": int(sanitized.get("prestige", 0)),
	}

func parse_save_candidate(raw_text: String) -> Dictionary:
	var trimmed: String = raw_text.strip_edges()
	if trimmed == "":
		return {"ok": false, "status": "invalid", "reason": "empty", "version": 0, "data": {}, "summary": {}}
	var json := JSON.new()
	if json.parse(trimmed) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {"ok": false, "status": "invalid", "reason": "parse_error", "version": 0, "data": {}, "summary": {}}
	var raw: Dictionary = json.data
	if raw.is_empty():
		return {"ok": false, "status": "invalid", "reason": "empty", "version": 0, "data": {}, "summary": {}}
	if raw.has("version"):
		var vt: int = typeof(raw["version"])
		if vt != TYPE_INT and vt != TYPE_FLOAT:
			return {"ok": false, "status": "invalid", "reason": "foreign", "version": 0, "data": {}, "summary": {}}
		var ver: int = int(raw["version"])
		if ver > SAVE_VERSION:
			return {"ok": false, "status": "invalid", "reason": "future_version", "version": ver, "data": {}, "summary": {}}
		if ver < 1:
			return {"ok": false, "status": "invalid", "reason": "foreign", "version": ver, "data": {}, "summary": {}}
	var known_keys: Dictionary = default_data()
	var recognized_count: int = 0
	var progress_hits: int = 0
	for k in raw.keys():
		var ks: String = String(k)
		if known_keys.has(ks):
			recognized_count += 1
		if PROGRESS_KEYS.has(ks):
			progress_hits += 1
	if progress_hits == 0:
		return {"ok": false, "status": "invalid", "reason": "foreign", "version": 0, "data": {}, "summary": {}}
	if not raw.has("version") and recognized_count * 2 < raw.size():
		return {"ok": false, "status": "invalid", "reason": "foreign", "version": 0, "data": {}, "summary": {}}
	var clean: Dictionary = sanitize(raw)
	return {
		"ok": true,
		"status": "ok",
		"reason": "",
		"version": int(clean.get("version", SAVE_VERSION)),
		"data": clean,
		"summary": _build_summary(clean),
	}

func _read_text(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "ok": false, "text": ""}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"exists": true, "ok": false, "text": ""}
	var txt: String = f.get_as_text()
	f.close()
	return {"exists": true, "ok": true, "text": txt}

func load_save_detailed() -> Dictionary:
	var primary: Dictionary = _read_text(SAVE_PATH)
	var backup: Dictionary = _read_text(BACKUP_PATH)
	if not bool(primary["exists"]) and not bool(backup["exists"]):
		return {"status": "new", "data": default_data(), "raw": "", "error": ""}
	if bool(primary["ok"]):
		var parsed: Dictionary = parse_save_candidate(String(primary["text"]))
		if bool(parsed["ok"]):
			return {"status": "ok", "data": parsed["data"], "raw": String(primary["text"]), "error": ""}
		# Primary exists but corrupt/invalid — try backup without destroying primary
		if bool(backup["ok"]):
			var bparsed: Dictionary = parse_save_candidate(String(backup["text"]))
			if bool(bparsed["ok"]):
				return {"status": "recovered_backup", "data": bparsed["data"], "raw": String(primary["text"]), "error": String(parsed["reason"])}
		return {"status": "needs_recovery", "data": default_data(), "raw": String(primary["text"]), "error": String(parsed["reason"])}
	# Primary missing or unreadable — try backup
	if bool(backup["ok"]):
		var bparsed2: Dictionary = parse_save_candidate(String(backup["text"]))
		if bool(bparsed2["ok"]):
			return {"status": "recovered_backup", "data": bparsed2["data"], "raw": "", "error": "primary_unreadable"}
	return {"status": "needs_recovery", "data": default_data(), "raw": String(primary.get("text", "")), "error": "unreadable"}

func load_save() -> Dictionary:
	return load_save_detailed()["data"]

func sanitize(raw: Dictionary) -> Dictionary:
	var out: Dictionary = default_data()
	for k in out.keys():
		if not raw.has(k):
			continue
		var expected_type: int = typeof(out[k])
		var val: Variant = raw[k]
		if expected_type == TYPE_FLOAT and (typeof(val) == TYPE_INT or typeof(val) == TYPE_FLOAT):
			out[k] = maxf(0.0, float(val)) if is_finite(float(val)) else 0.0
		elif expected_type == TYPE_INT and (typeof(val) == TYPE_INT or typeof(val) == TYPE_FLOAT):
			out[k] = maxi(0, int(val))
		elif expected_type == TYPE_BOOL and typeof(val) == TYPE_BOOL:
			out[k] = val
		elif expected_type == TYPE_STRING and typeof(val) == TYPE_STRING:
			out[k] = String(val)
		elif expected_type == TYPE_DICTIONARY and typeof(val) == TYPE_DICTIONARY:
			out[k] = val.duplicate(true)
		elif expected_type == TYPE_ARRAY and typeof(val) == TYPE_ARRAY:
			out[k] = val.duplicate(true)

	# Strict validation of nested structures
	var clean_tree: Dictionary = {"hub_147": 1}
	for k in (out["tree"] as Dictionary).keys():
		var nid: String = String(k)
		var def: Dictionary = DataRegistry.get_node_def(nid)
		if def.is_empty():
			continue
		var lv_raw: Variant = out["tree"][k]
		if typeof(lv_raw) == TYPE_INT or typeof(lv_raw) == TYPE_FLOAT:
			clean_tree[nid] = clampi(int(lv_raw), 0, int(def["max_lv"]))
	clean_tree["hub_147"] = 1
	out["tree"] = clean_tree

	var clean_cat: Dictionary = {}
	for k in (out["catalog"] as Dictionary).keys():
		var oid: String = String(k)
		if DataRegistry.get_object_def(oid).is_empty():
			continue
		var c_raw: Variant = out["catalog"][k]
		if typeof(c_raw) == TYPE_INT or typeof(c_raw) == TYPE_FLOAT:
			var c_int: int = clampi(int(c_raw), 1, 999999)
			clean_cat[oid] = c_int
	out["catalog"] = clean_cat

	var clean_notes: Array = []
	for item in (out["notes"] as Array):
		var nid: String = String(item)
		if not DataRegistry.get_note_def(nid).is_empty() and not clean_notes.has(nid):
			clean_notes.append(nid)
	out["notes"] = clean_notes

	var clean_read: Array = []
	if raw.has("read_notes") and typeof(raw["read_notes"]) == TYPE_ARRAY:
		for item in (raw["read_notes"] as Array):
			var rnid: String = String(item)
			if clean_notes.has(rnid) and not clean_read.has(rnid):
				clean_read.append(rnid)
	out["read_notes"] = clean_read

	var clean_perks: Array = []
	for item in (out["perks"] as Array):
		var pid: String = String(item)
		if not DataRegistry.get_perk_def(pid).is_empty() and not clean_perks.has(pid):
			clean_perks.append(pid)
	out["perks"] = clean_perks

	var es: String = String(out["ending_seen"])
	if not (es in ["", "a", "b"]):
		out["ending_seen"] = ""
	var clean_endings: Array = []
	for item in (out["endings_unlocked"] as Array):
		var eid: String = String(item)
		if (eid in ["a", "b"]) and not clean_endings.has(eid):
			clean_endings.append(eid)
	if out["ending_seen"] in ["a", "b"] and not clean_endings.has(out["ending_seen"]):
		clean_endings.append(out["ending_seen"])
	out["endings_unlocked"] = clean_endings

	# Active buffs (S4)
	var clean_buffs: Dictionary = {}
	for k in (out["active_buffs"] as Dictionary).keys():
		var bk: String = String(k)
		if not BUFF_KEYS.has(bk):
			continue
		var bv: Variant = out["active_buffs"][k]
		if typeof(bv) == TYPE_INT or typeof(bv) == TYPE_FLOAT:
			var sec: float = clampf(float(bv), 0.0, 600.0)
			if sec > 0.0:
				clean_buffs[bk] = sec
	out["active_buffs"] = clean_buffs

	# Active incident audit (S4)
	var clean_audit: Dictionary = {}
	var raw_au: Dictionary = out["active_audit"]
	if raw_au.has("id"):
		var aid: String = String(raw_au["id"])
		for adef in DataRegistry.AUDITS:
			if String(adef["id"]) == aid:
				var dur: float = maxf(5.0, float(adef.get("dur", 25.0)))
				var left_v: float = clampf(float(raw_au.get("left", dur)), 0.0, dur)
				if left_v > 0.0:
					clean_audit = {
						"id": aid,
						"name_ru": String(adef["name_ru"]),
						"name_en": String(adef["name_en"]),
						"left": left_v,
						"dur": dur,
						"curator_open": bool(raw_au.get("curator_open", false)),
						"curator_cd": clampf(float(raw_au.get("curator_cd", 4.0)), 0.0, 20.0),
						"fines": maxi(0, int(raw_au.get("fines", 0))),
						"ok_actions": maxi(0, int(raw_au.get("ok_actions", 0))),
						"smoke_cleared": maxi(0, int(raw_au.get("smoke_cleared", 0))),
						"clip_pulled": bool(raw_au.get("clip_pulled", false)),
					}
				break
	out["active_audit"] = clean_audit

	# Pending perk draft choices (S4)
	var clean_choices: Array = []
	for item in (out["pending_perk_choices"] as Array):
		if typeof(item) == TYPE_DICTIONARY and item.has("id"):
			var pdef: Dictionary = DataRegistry.get_perk_def(String(item["id"]))
			if not pdef.is_empty() and clean_choices.size() < 3:
				clean_choices.append(pdef)
		elif typeof(item) == TYPE_STRING:
			var pdef2: Dictionary = DataRegistry.get_perk_def(String(item))
			if not pdef2.is_empty() and clean_choices.size() < 3:
				clean_choices.append(pdef2)
	out["pending_perk_choices"] = clean_choices

	# Current pre-rolled parcel (A3 + S4)
	var clean_parcel: Dictionary = {}
	var raw_p: Dictionary = out["current_parcel"]
	if raw_p.has("obj_id") and raw_p.has("tier"):
		var odef: Dictionary = DataRegistry.get_object_def(String(raw_p["obj_id"]))
		if not odef.is_empty():
			var m3_clean: Array = []
			var m3_raw: Variant = raw_p.get("match3_row", [])
			if typeof(m3_raw) == TYPE_ARRAY and (m3_raw as Array).size() == 3:
				for mv in (m3_raw as Array):
					m3_clean.append(clampi(int(mv), 0, 2))
			clean_parcel = {
				"tier": clampi(int(raw_p.get("tier", 0)), 0, 5),
				"obj_id": String(odef["id"]),
				"rarity": String(odef["rarity"]),
				"is_golden": bool(raw_p.get("is_golden", false)),
				"match3_row": m3_clean,
				"is_match3_win": bool(raw_p.get("is_match3_win", false)),
				"seal_x": clampi(int(raw_p.get("seal_x", 40)), 18, 62),
				"seal_y": clampi(int(raw_p.get("seal_y", 26)), 14, 38),
			}
	out["current_parcel"] = clean_parcel

	var clean_sb: Dictionary = {}
	var raw_sb: Dictionary = out.get("shred_batches", {})
	for k in raw_sb.keys():
		var tk: int = clampi(int(String(k)), 0, 5)
		var cv: int = clampi(int(raw_sb[k]), 0, 999)
		if cv > 0:
			clean_sb[str(tk)] = int(clean_sb.get(str(tk), 0)) + cv
	out["shred_batches"] = clean_sb
	var hm: String = String(out.get("helper_mode", "auto_dups"))
	out["helper_mode"] = hm if (hm in ["auto_dups", "preserve_seals"]) else "auto_dups"
	var ce: String = String(out.get("cycle_ending_chosen", ""))
	out["cycle_ending_chosen"] = ce if (ce in ["", "a", "b"]) else ""

	var clean_beats: Array = []
	var raw_beats: Variant = out.get("seen_beats", [])
	if typeof(raw_beats) == TYPE_ARRAY:
		for bid in (raw_beats as Array):
			var bs: String = String(bid)
			if bs != "" and not clean_beats.has(bs) and clean_beats.size() < 24:
				clean_beats.append(bs)
	out["seen_beats"] = clean_beats

	out["sfx_volume"] = clampf(float(out["sfx_volume"]), 0.0, 1.0)
	out["selected_tier"] = clampi(int(out["selected_tier"]), 0, 5)
	out["prestige"] = clampi(int(out["prestige"]), 0, 999)
	out["tokens_777"] = clampi(int(out["tokens_777"]), 0, 9999)
	out["shred_queue"] = clampi(int(out["shred_queue"]), 0, 999)
	out["shred_jam_clicks"] = clampi(int(out["shred_jam_clicks"]), 0, 3)
	out["shred_progress"] = clampf(float(out["shred_progress"]), 0.0, 1.0)
	out["pending_gold_receipts"] = clampi(int(out["pending_gold_receipts"]), 0, 20)
	out["krsk_pressure"] = clampf(float(out["krsk_pressure"]), 0.0, 100.0)
	out["shred_heat"] = clampf(float(out["shred_heat"]), 0.0, 100.0)
	out["krsk_comp_lv"] = clampi(int(out["krsk_comp_lv"]), 0, 50)
	out["krsk_valve_lv"] = clampi(int(out["krsk_valve_lv"]), 0, 50)
	out["krsk_sync_lv"] = clampi(int(out["krsk_sync_lv"]), 0, 50)
	out["shift"] = maxi(1, int(out["shift"]))
	out["lang"] = "en" if out["lang"] == "en" else "ru"
	out["version"] = SAVE_VERSION
	return out

func backup_current_save() -> bool:
	var primary: Dictionary = _read_text(SAVE_PATH)
	if not bool(primary["ok"]):
		return false
	var bak_tmp: String = BACKUP_PATH + ".tmp"
	var f := FileAccess.open(bak_tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(String(primary["text"]))
	f.flush()
	var err: Error = f.get_error()
	f.close()
	if err != OK:
		return false
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(bak_tmp),
		ProjectSettings.globalize_path(BACKUP_PATH)
	) == OK

func write_save(data: Dictionary) -> bool:
	var temp_path: String = SAVE_PATH + ".tmp"
	var payload: Dictionary = sanitize(data)
	var text: String = JSON.stringify(payload, "\t")
	var f := FileAccess.open(temp_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var err: Error = f.get_error()
	f.close()
	if err != OK:
		return false
	# Read-back verify temp file before rotating backup or replacing primary
	var verify: Dictionary = _read_text(temp_path)
	if not bool(verify["ok"]) or not bool(parse_save_candidate(String(verify["text"]))["ok"]):
		return false
	# Preserve previous primary as .bak if valid
	var prev: Dictionary = _read_text(SAVE_PATH)
	if bool(prev["ok"]) and bool(parse_save_candidate(String(prev["text"]))["ok"]):
		backup_current_save()
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temp_path),
		ProjectSettings.globalize_path(SAVE_PATH)
	) == OK

func export_json(data: Dictionary) -> String:
	return JSON.stringify(sanitize(data))

func import_json(raw_text: String) -> Dictionary:
	var parsed: Dictionary = parse_save_candidate(raw_text)
	if not bool(parsed["ok"]):
		return {}
	return parsed["data"]

func wipe_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

func wipe_backup() -> void:
	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))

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
const PARCEL_GRID_CELLS := 80 * 52

# Test-only fault injection hook ("", "backup_write", "backup_rename", "primary_write", "primary_rename", "storage_readonly")
var test_fail_stage: String = ""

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
		"human_opened_count": 0,
		"coop_opened_count": 0,
		"auto_opened_count": 0,
		"new_discoveries_count": 0,
		"confirmations_count": 0,
		"clue_events_count": 0,
		"repeat_streak_cur": 0,
		"repeat_streak_max": 0,
		"shred_queue": 0,
		"shred_batches": {},
		"shred_heat": 0.0,
		"shred_auto": true,
		"shred_jam_clicks": 0,
		"shred_progress": 0.0,
		"pending_gold_receipts": 0,
		"pending_gold_tiers": [],
		"shift_opened": 0,
		"slot_spins": 0,
		"slot_jackpots": 0,
		"krsk_pressure": 12.0,
		"krsk_comp_lv": 0,
		"krsk_valve_lv": 0,
		"krsk_sync_lv": 0,
		"krsk_synced_once": false,
		"l_folder_reconciled": false,
		"protocol_stage": 0,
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

func _is_valid_hp_rle(rle: String) -> bool:
	if rle == "":
		return false
	var parts: PackedStringArray = rle.split(",")
	var total: int = 0
	for part in parts:
		var kv: PackedStringArray = part.split(":")
		if kv.size() != 2 or not kv[0].is_valid_int() or not kv[1].is_valid_int():
			return false
		var hv: int = kv[0].to_int()
		var cnt: int = kv[1].to_int()
		if hv < 0 or hv > 4 or cnt <= 0:
			return false
		total += cnt
		if total > PARCEL_GRID_CELLS:
			return false
	return total == PARCEL_GRID_CELLS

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
		var ver_f: float = float(raw["version"])
		if not is_finite(ver_f):
			return {"ok": false, "status": "invalid", "reason": "malformed", "version": 0, "data": {}, "summary": {}}
		var ver: int = int(ver_f)
		if ver > SAVE_VERSION:
			return {"ok": false, "status": "invalid", "reason": "future_version", "version": ver, "data": {}, "summary": {}}
		if ver < 1:
			return {"ok": false, "status": "invalid", "reason": "foreign", "version": ver, "data": {}, "summary": {}}
	var known_keys: Dictionary = default_data()
	var recognized_count: int = 0
	var progress_hits: int = 0
	for k in raw.keys():
		var ks: String = String(k)
		if not known_keys.has(ks):
			continue
		recognized_count += 1
		var expected_type: int = typeof(known_keys[ks])
		var val: Variant = raw[k]
		var vt2: int = typeof(val)
		if expected_type == TYPE_FLOAT or expected_type == TYPE_INT:
			if (vt2 != TYPE_INT and vt2 != TYPE_FLOAT) or not is_finite(float(val)):
				return {"ok": false, "status": "invalid", "reason": "malformed", "version": 0, "data": {}, "summary": {}}
		elif expected_type == TYPE_BOOL:
			if vt2 != TYPE_BOOL:
				return {"ok": false, "status": "invalid", "reason": "malformed", "version": 0, "data": {}, "summary": {}}
		elif expected_type == TYPE_STRING:
			if vt2 != TYPE_STRING:
				return {"ok": false, "status": "invalid", "reason": "malformed", "version": 0, "data": {}, "summary": {}}
		elif expected_type == TYPE_DICTIONARY:
			if vt2 != TYPE_DICTIONARY:
				return {"ok": false, "status": "invalid", "reason": "malformed", "version": 0, "data": {}, "summary": {}}
		elif expected_type == TYPE_ARRAY:
			if vt2 != TYPE_ARRAY:
				return {"ok": false, "status": "invalid", "reason": "malformed", "version": 0, "data": {}, "summary": {}}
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
			var lv_clamped: int = clampi(int(lv_raw), 0, int(def["max_lv"]))
			if lv_clamped > 0:
				clean_tree[nid] = lv_clamped
	clean_tree["hub_147"] = 1
	# Legacy threshold reconciliation (B2): auto-grant station keys if lifetime turnover passed
	var lt_val: float = float(out.get("lifetime_tugriki", 0.0))
	if lt_val >= DataRegistry.SLOT_UNLOCK_COST:
		clean_tree["unlock_slot"] = 1
	if lt_val >= DataRegistry.KRSK_UNLOCK_COST:
		clean_tree["unlock_krsk"] = 1
	# Prerequisite closure: strip unreachable orphan nodes not backed by hub_147 or turnover thresholds
	var reachable: Dictionary = {"hub_147": true}
	if lt_val >= DataRegistry.SLOT_UNLOCK_COST:
		reachable["unlock_slot"] = true
	if lt_val >= DataRegistry.KRSK_UNLOCK_COST:
		reachable["unlock_krsk"] = true
	var closed := true
	while closed:
		closed = false
		for n_def in DataRegistry.TREE_NODES:
			var nid2: String = String(n_def["id"])
			if reachable.has(nid2) or int(clean_tree.get(nid2, 0)) <= 0:
				continue
			var reqs_ok: bool = true
			for rid in n_def["req"]:
				if not reachable.has(String(rid)):
					reqs_ok = false
					break
			if reqs_ok:
				reachable[nid2] = true
				closed = true
	var final_tree: Dictionary = {"hub_147": 1}
	for k in clean_tree.keys():
		var ks: String = String(k)
		if reachable.has(ks) and int(clean_tree[k]) > 0:
			final_tree[ks] = int(clean_tree[k])
	final_tree["hub_147"] = 1
	out["tree"] = final_tree

	var max_tier: int = 0
	for n_def in DataRegistry.TREE_NODES:
		if int(final_tree.get(String(n_def["id"]), 0)) > 0:
			var eff: Dictionary = n_def.get("eff", {})
			if eff.has("unlock_tier"):
				max_tier = maxi(max_tier, int(eff["unlock_tier"]))

	var clean_cat: Dictionary = {}
	for k in (out["catalog"] as Dictionary).keys():
		var oid: String = String(k)
		if DataRegistry.get_object_def(oid).is_empty():
			continue
		var c_raw: Variant = out["catalog"][k]
		if typeof(c_raw) == TYPE_INT or typeof(c_raw) == TYPE_FLOAT:
			var c_val: int = int(c_raw)
			if c_val <= 0:
				continue
			clean_cat[oid] = mini(c_val, 999999)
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
						"fine_total": maxf(0.0, float(raw_au.get("fine_total", 0.0))) if is_finite(float(raw_au.get("fine_total", 0.0))) else 0.0,
						"ok_actions": maxi(0, int(raw_au.get("ok_actions", 0))),
						"smoke_cleared": maxi(0, int(raw_au.get("smoke_cleared", 0))),
						"clip_pulled": bool(raw_au.get("clip_pulled", false)),
					}
				break
	out["active_audit"] = clean_audit

	# Pending perk draft choices (P0 #2: supports permanent perks AND consumables c_tokens/c_ash/c_surge)
	var clean_choices: Array = []
	var seen_choice_ids: Dictionary = {}
	for item in (out["pending_perk_choices"] as Array):
		var cid: String = ""
		if typeof(item) == TYPE_DICTIONARY and item.has("id"):
			cid = String(item["id"])
		elif typeof(item) == TYPE_STRING:
			cid = String(item)
		if cid == "" or seen_choice_ids.has(cid):
			continue
		var pdef: Dictionary = DataRegistry.get_any_choice_def(cid)
		if pdef.is_empty():
			continue
		if not bool(pdef.get("consumable", false)) and clean_perks.has(cid):
			continue
		seen_choice_ids[cid] = true
		clean_choices.append(pdef)
		if clean_choices.size() >= 3:
			break
	out["pending_perk_choices"] = clean_choices

	# Current pre-rolled parcel & live mask progress (A3 + S4 + P1)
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
			var p_tier: int = clampi(int(raw_p.get("tier", 0)), 0, max_tier)
			var rle_raw: String = String(raw_p.get("hp_rle", "")) if typeof(raw_p.get("hp_rle", "")) == TYPE_STRING else ""
			var rle_clean: String = rle_raw if _is_valid_hp_rle(rle_raw) else ""
			var s_max: int = clampi(int(raw_p.get("seal_max_hp", 2)), 1, 12)
			var s_hp: int = clampi(int(raw_p.get("seal_hp", s_max)), 0, s_max)
			var s_broken: bool = bool(raw_p.get("seal_broken", false)) or s_hp <= 0
			clean_parcel = {
				"tier": p_tier,
				"obj_id": String(odef["id"]),
				"rarity": String(odef["rarity"]),
				"is_golden": bool(raw_p.get("is_golden", false)),
				"match3_row": m3_clean,
				"is_match3_win": bool(raw_p.get("is_match3_win", false)),
				"seal_x": clampi(int(raw_p.get("seal_x", 40)), 18, 62),
				"seal_y": clampi(int(raw_p.get("seal_y", 26)), 14, 38),
				"seal_hp": 0 if s_broken else s_hp,
				"seal_max_hp": s_max,
				"seal_broken": s_broken,
				"latch_left_open": bool(raw_p.get("latch_left_open", false)),
				"latch_right_open": bool(raw_p.get("latch_right_open", false)),
				"scratcher_choice_emitted": bool(raw_p.get("scratcher_choice_emitted", false)),
				"scratcher_risk_chosen": bool(raw_p.get("scratcher_risk_chosen", false)),
				"is_l_folder": bool(raw_p.get("is_l_folder", false)),
				"hp_rle": rle_clean,
			}
	out["current_parcel"] = clean_parcel

	out["selected_tier"] = clampi(int(out["selected_tier"]), 0, max_tier)
	var clean_sb: Dictionary = {}
	var raw_sb: Dictionary = out.get("shred_batches", {})
	for k in raw_sb.keys():
		var ks2: String = String(k)
		if not ks2.is_valid_int():
			continue
		var tk: int = clampi(ks2.to_int(), 0, 5)
		var cv_raw: Variant = raw_sb[k]
		if typeof(cv_raw) != TYPE_INT and typeof(cv_raw) != TYPE_FLOAT:
			continue
		var cv: int = clampi(int(cv_raw), 0, 999)
		if cv > 0:
			clean_sb[str(tk)] = mini(999, int(clean_sb.get(str(tk), 0)) + cv)
	# Legacy migration: shred_queue without shred_batches moves to selected_tier
	if clean_sb.is_empty() and int(out.get("shred_queue", 0)) > 0:
		clean_sb[str(int(out["selected_tier"]))] = clampi(int(out["shred_queue"]), 1, 999)
	out["shred_batches"] = clean_sb
	var sb_total: int = 0
	for k in clean_sb.keys():
		sb_total += int(clean_sb[k])
	out["shred_queue"] = mini(999, sb_total)

	# Story / vault / B3 / N1 invariants (S7 + B3 + N1)
	out["protocol_stage"] = clampi(int(out.get("protocol_stage", 0)), 0, 3)
	out["l_folder_reconciled"] = bool(out.get("l_folder_reconciled", false))
	for ck in ["human_opened_count", "coop_opened_count", "new_discoveries_count", "confirmations_count", "clue_events_count", "repeat_streak_cur", "repeat_streak_max"]:
		out[ck] = maxi(0, int(out.get(ck, 0)))
	var clean_gt: Array = []
	var raw_gt: Variant = out.get("pending_gold_tiers", [])
	if typeof(raw_gt) == TYPE_ARRAY:
		for gv in (raw_gt as Array):
			if (typeof(gv) == TYPE_INT or typeof(gv) == TYPE_FLOAT) and clean_gt.size() < 20:
				clean_gt.append(clampi(int(gv), 0, 5))
	out["pending_gold_tiers"] = clean_gt
	if lt_val < DataRegistry.GOAL_CLEARANCE or max_tier < 5:
		out["vault_ready_for_protocol"] = false
		out["vault_unlocked"] = false
		out["protocol_stage"] = 0
		out["cycle_ending_chosen"] = ""
	elif bool(out["vault_unlocked"]) or int(out["protocol_stage"]) >= 3:
		out["vault_unlocked"] = true
		out["vault_ready_for_protocol"] = true
		out["krsk_synced_once"] = true
		out["protocol_stage"] = 3
	elif bool(out["vault_ready_for_protocol"]) and int(out["protocol_stage"]) == 0:
		out["protocol_stage"] = 1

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

	out["shift_time"] = clampf(float(out.get("shift_time", 0.0)), 0.0, maxf(0.0, DataRegistry.SHIFT_DURATION - 0.01))
	out["total_playtime"] = maxf(float(out.get("total_playtime", 0.0)), float(out.get("cycle_playtime", 0.0)))
	out["sfx_volume"] = clampf(float(out["sfx_volume"]), 0.0, 1.0)
	out["prestige"] = clampi(int(out["prestige"]), 0, 999)
	out["tokens_777"] = clampi(int(out["tokens_777"]), 0, 9999)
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

func has_valid_backup() -> bool:
	var backup: Dictionary = _read_text(BACKUP_PATH)
	if not bool(backup["ok"]):
		return false
	return bool(parse_save_candidate(String(backup["text"]))["ok"])

func backup_snapshot(snapshot: Dictionary) -> bool:
	if test_fail_stage == "backup_write" or test_fail_stage == "storage_readonly":
		return false
	var clean: Dictionary = sanitize(snapshot)
	var text: String = JSON.stringify(clean, "\t")
	if not bool(parse_save_candidate(text)["ok"]):
		return false
	var bak_tmp: String = BACKUP_PATH + ".tmp"
	var f := FileAccess.open(bak_tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var err: Error = f.get_error()
	f.close()
	if err != OK:
		return false
	var verify: Dictionary = _read_text(bak_tmp)
	if not bool(verify["ok"]) or not bool(parse_save_candidate(String(verify["text"]))["ok"]):
		return false
	if test_fail_stage == "backup_rename":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(bak_tmp))
		return false
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(bak_tmp),
		ProjectSettings.globalize_path(BACKUP_PATH)
	) == OK

func backup_current_save(fallback_snapshot: Dictionary = {}) -> bool:
	# P0 #3: NEVER promote a corrupt/invalid/future primary over a valid .bak!
	var primary: Dictionary = _read_text(SAVE_PATH)
	if bool(primary["ok"]):
		var parsed: Dictionary = parse_save_candidate(String(primary["text"]))
		if bool(parsed["ok"]):
			return backup_snapshot(parsed["data"])
	if not fallback_snapshot.is_empty():
		return backup_snapshot(fallback_snapshot)
	return has_valid_backup()

func write_save(data: Dictionary, require_backup: bool = false, fallback_backup: Dictionary = {}) -> bool:
	if test_fail_stage == "primary_write" or test_fail_stage == "storage_readonly":
		return false
	if OS.has_feature("web") and not bool(JavaScriptBridge.eval("window.dymokIsStorageOk ? window.dymokIsStorageOk() : true")):
		return false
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
	# Rotate backup safely (never overwrite valid .bak with corrupt primary!)
	var prev: Dictionary = _read_text(SAVE_PATH)
	var bak_ok: bool = false
	if bool(prev["ok"]) and bool(parse_save_candidate(String(prev["text"]))["ok"]):
		bak_ok = backup_current_save()
	elif not fallback_backup.is_empty():
		bak_ok = backup_snapshot(fallback_backup)
	else:
		bak_ok = has_valid_backup()
	if (require_backup and not bak_ok) or test_fail_stage in ["backup_write", "backup_rename"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false
	if test_fail_stage == "primary_rename":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false
	if DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temp_path),
		ProjectSettings.globalize_path(SAVE_PATH)
	) != OK:
		return false
	var post: Dictionary = _read_text(SAVE_PATH)
	return bool(post["ok"]) and bool(parse_save_candidate(String(post["text"]))["ok"])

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

extends Node

# Strictly isolated V2 persistence — NEVER reads, writes, or touches RC7 user://save_v1.json!
const SETTINGS_PATH := "user://v2_settings.json"
const PROFILE_PATH := "user://v2_profile.json"
const BACKUP_PATH := "user://v2_profile.bak.json"
const SCHEMA_VERSION := 2

var test_fail_stage: String = "" # "", "primary_write", "primary_rename", "storage_readonly"

func default_settings() -> Dictionary:
	return {
		"lang": "ru",
		"font_mode": "pixel",
		"ui_scale": 1.0,
		"muted": false,
		"sfx_volume": 0.75,
		"ambient_volume": 0.50,
		"music_volume": 0.45,
		"reduced_motion": false,
		"high_contrast": false,
		"first_run_done": false,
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
	var j := JSON.new()
	if j.parse(txt) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return out
	var raw: Dictionary = j.data
	if raw.has("lang"):
		out["lang"] = "en" if String(raw["lang"]) == "en" else "ru"
	if raw.has("font_mode"):
		out["font_mode"] = "smooth" if String(raw["font_mode"]) == "smooth" else "pixel"
	if raw.has("ui_scale") and (typeof(raw["ui_scale"]) == TYPE_INT or typeof(raw["ui_scale"]) == TYPE_FLOAT):
		var sc: float = float(raw["ui_scale"])
		out["ui_scale"] = 1.5 if sc >= 1.4 else (1.25 if sc >= 1.15 else 1.0)
	for bk in ["muted", "reduced_motion", "high_contrast", "first_run_done"]:
		if raw.has(bk) and typeof(raw[bk]) == TYPE_BOOL:
			out[bk] = bool(raw[bk])
	for vk in ["sfx_volume", "ambient_volume", "music_volume"]:
		if raw.has(vk) and (typeof(raw[vk]) == TYPE_INT or typeof(raw[vk]) == TYPE_FLOAT):
			out[vk] = clampf(float(raw[vk]), 0.0, 1.0)
	return out

func write_settings(settings: Dictionary) -> bool:
	if test_fail_stage == "storage_readonly":
		return false
	var tmp: String = SETTINGS_PATH + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(settings, "\t"))
	f.flush()
	var err: Error = f.get_error()
	f.close()
	if err != OK:
		return false
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(SETTINGS_PATH)
	) == OK

func _default_gear() -> Dictionary:
	var g := {}
	for gid in V2Catalog.GEAR_ORDER:
		g[gid] = false
	return g

func _default_stacks() -> Dictionary:
	var s := {}
	for cat in V2Catalog.PACK_ORDER:
		s[cat] = []
	return s

func _default_cat_stats() -> Dictionary:
	var cs := {}
	for cat in V2Catalog.PACK_ORDER:
		cs[cat] = {"lv": 1, "xp": 0, "opened": 0, "unlocked": cat == "L"}
	return cs

func _default_story() -> Dictionary:
	return {
		"krsk_unlocked": false,
		"krsk_017_verified": false,
		"witness": "",
		"hatch_040_synced": false,
		"crate_001_lifted": false,
		"ending_reached": "",
		"endings_unlocked": {},
	}

func _default_meta() -> Dictionary:
	return {
		"night_index": 1,
		"night_id": "night_1",
		"signatures_total": 0,
		"signatures_avail": 0,
		"unlocked_nodes": {},
		"active_role": "",
		"active_contract": "",
		"completed_contracts": {},
		"handover_ids": {},
		"notes_unlocked": {},
		"endings_archive": {},
		"ordered_item_id": "",
		"contract_failed": false,
	}

func default_profile() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"profile_id": "v2_p4",
		"revision": 0,
		"cash_rub": 0,
		"rng_seed": 20270202,
		"next_pack_seq": 10,
		"tutorial_step": 0, # 0=starter 005, 1=buy first pack, 2=free physical desk play
		"gear": _default_gear(),
		"stacks": _default_stacks(),
		"auto_queue": [],
		"auto_active": {},
		"auto_enabled": true,
		"active_pack": {},
		"cat_stats": _default_cat_stats(),
		"collection": {},
		"last_result": {},
		"posted_op_ids": {},
		"tokens_777": 0,
		"packs_toward_token": 0,
		"slot_total_used": 0,
		"slot_last_outcome": "",
		"slot_last_reels": [0, 0, 0],
		"voucher_forecast": 0,
		"voucher_double": 0,
		"krsk_dispatches_avail": 3,
		"krsk_packs_since_dispatch": 0,
		"krsk_total_dispatched": 0,
		"story": _default_story(),
		"meta": _default_meta(),
	}

func _read_text(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "ok": false, "text": ""}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"exists": true, "ok": false, "text": ""}
	var t: String = f.get_as_text()
	f.close()
	return {"exists": true, "ok": true, "text": t}

func parse_profile(raw_text: String) -> Dictionary:
	if raw_text.strip_edges().is_empty():
		return {"ok": false, "data": {}}
	var j := JSON.new()
	if j.parse(raw_text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {"ok": false, "data": {}}
	var raw: Dictionary = j.data
	if int(raw.get("schema_version", 0)) != SCHEMA_VERSION:
		return {"ok": false, "data": {}}
	return {"ok": true, "data": sanitize_profile(raw)}

func sanitize_profile(raw: Dictionary) -> Dictionary:
	var out: Dictionary = default_profile()
	for ik in ["revision", "cash_rub", "rng_seed", "next_pack_seq", "tutorial_step", "tokens_777", "packs_toward_token", "slot_total_used", "voucher_forecast", "voucher_double", "krsk_dispatches_avail", "krsk_packs_since_dispatch", "krsk_total_dispatched"]:
		if raw.has(ik) and (typeof(raw[ik]) == TYPE_INT or typeof(raw[ik]) == TYPE_FLOAT):
			out[ik] = maxi(0, int(raw[ik]))
	if raw.has("slot_last_outcome") and typeof(raw["slot_last_outcome"]) == TYPE_STRING:
		out["slot_last_outcome"] = String(raw["slot_last_outcome"])
	if raw.has("slot_last_reels") and typeof(raw["slot_last_reels"]) == TYPE_ARRAY:
		var lr: Array = raw["slot_last_reels"]
		if lr.size() == 3:
			out["slot_last_reels"] = [int(lr[0]), int(lr[1]), int(lr[2])]
	if raw.has("story") and typeof(raw["story"]) == TYPE_DICTIONARY:
		var rst: Dictionary = raw["story"]
		var nst: Dictionary = _default_story()
		for sbk in ["krsk_unlocked", "krsk_017_verified", "hatch_040_synced", "crate_001_lifted"]:
			if rst.has(sbk): nst[sbk] = bool(rst[sbk])
		if rst.has("witness"):
			var w: String = String(rst["witness"])
			nst["witness"] = w if (w == "L" or w == "T") else ""
		if rst.has("ending_reached"):
			var er: String = String(rst["ending_reached"])
			nst["ending_reached"] = er if (er == "A" or er == "B") else ""
		if rst.has("endings_unlocked") and typeof(rst["endings_unlocked"]) == TYPE_DICTIONARY:
			nst["endings_unlocked"] = (rst["endings_unlocked"] as Dictionary).duplicate(true)
		out["story"] = nst
	if raw.has("meta") and typeof(raw["meta"]) == TYPE_DICTIONARY:
		var rm: Dictionary = raw["meta"]
		var nm: Dictionary = _default_meta()
		for mik in ["night_index", "signatures_total", "signatures_avail"]:
			if rm.has(mik) and (typeof(rm[mik]) == TYPE_INT or typeof(rm[mik]) == TYPE_FLOAT):
				nm[mik] = maxi(1 if mik == "night_index" else 0, int(rm[mik]))
		if rm.has("night_id") and typeof(rm["night_id"]) == TYPE_STRING and not String(rm["night_id"]).is_empty():
			nm["night_id"] = String(rm["night_id"])
		if rm.has("active_role") and String(rm["active_role"]) in ["", "rev", "brig", "link"]:
			nm["active_role"] = String(rm["active_role"])
		if rm.has("active_contract") and String(rm["active_contract"]) in ["", "zero_writeoff", "hands_free", "one_line"]:
			nm["active_contract"] = String(rm["active_contract"])
		if rm.has("ordered_item_id") and typeof(rm["ordered_item_id"]) == TYPE_STRING:
			nm["ordered_item_id"] = String(rm["ordered_item_id"])
		if rm.has("contract_failed"):
			nm["contract_failed"] = bool(rm["contract_failed"])
		for mdk in ["unlocked_nodes", "completed_contracts", "handover_ids", "notes_unlocked", "endings_archive"]:
			if rm.has(mdk) and typeof(rm[mdk]) == TYPE_DICTIONARY:
				nm[mdk] = (rm[mdk] as Dictionary).duplicate(true)
		out["meta"] = nm
	if raw.has("auto_enabled") and typeof(raw["auto_enabled"]) == TYPE_BOOL:
		out["auto_enabled"] = bool(raw["auto_enabled"])
	if raw.has("gear") and typeof(raw["gear"]) == TYPE_DICTIONARY:
		var rg: Dictionary = raw["gear"]
		var ng: Dictionary = _default_gear()
		for gid in V2Catalog.GEAR_ORDER:
			ng[gid] = bool(rg.get(gid, false))
		out["gear"] = ng
	if raw.has("stacks") and typeof(raw["stacks"]) == TYPE_DICTIONARY:
		var rs: Dictionary = raw["stacks"]
		var ns: Dictionary = _default_stacks()
		for cat in V2Catalog.PACK_ORDER:
			if rs.has(cat) and typeof(rs[cat]) == TYPE_ARRAY:
				ns[cat] = (rs[cat] as Array).duplicate(true)
		out["stacks"] = ns
	if raw.has("cat_stats") and typeof(raw["cat_stats"]) == TYPE_DICTIONARY:
		var rc: Dictionary = raw["cat_stats"]
		var nc: Dictionary = _default_cat_stats()
		for cat in V2Catalog.PACK_ORDER:
			if rc.has(cat) and typeof(rc[cat]) == TYPE_DICTIONARY:
				var e: Dictionary = rc[cat]
				nc[cat] = {
					"lv": maxi(1, int(e.get("lv", 1))),
					"xp": maxi(0, int(e.get("xp", 0))),
					"opened": maxi(0, int(e.get("opened", 0))),
					"unlocked": bool(e.get("unlocked", cat == "L")),
				}
		out["cat_stats"] = nc
	for ak in ["auto_queue"]:
		if raw.has(ak) and typeof(raw[ak]) == TYPE_ARRAY:
			out[ak] = (raw[ak] as Array).duplicate(true)
	for dk in ["auto_active", "active_pack", "collection", "last_result", "posted_op_ids"]:
		if raw.has(dk) and typeof(raw[dk]) == TYPE_DICTIONARY:
			out[dk] = (raw[dk] as Dictionary).duplicate(true)
	out["schema_version"] = SCHEMA_VERSION
	return out

func load_profile() -> Dictionary:
	var pri: Dictionary = _read_text(PROFILE_PATH)
	if bool(pri["ok"]):
		var p: Dictionary = parse_profile(String(pri["text"]))
		if bool(p["ok"]):
			return {"status": "ok", "data": p["data"]}
	var bak: Dictionary = _read_text(BACKUP_PATH)
	if bool(bak["ok"]):
		var bp: Dictionary = parse_profile(String(bak["text"]))
		if bool(bp["ok"]):
			return {"status": "recovered_backup", "data": bp["data"]}
	if not bool(pri["exists"]) and not bool(bak["exists"]):
		return {"status": "new", "data": default_profile()}
	return {"status": "corrupt", "data": default_profile()}

func write_profile(data: Dictionary) -> bool:
	if test_fail_stage == "primary_write" or test_fail_stage == "storage_readonly":
		return false
	if OS.has_feature("web") and not bool(JavaScriptBridge.eval("window.dymokIsStorageOk ? window.dymokIsStorageOk() : true")):
		return false
	var tmp: String = PROFILE_PATH + ".tmp"
	var text: String = JSON.stringify(sanitize_profile(data), "\t")
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var err: Error = f.get_error()
	f.close()
	if err != OK:
		return false
	var ver: Dictionary = _read_text(tmp)
	if not bool(ver["ok"]) or not bool(parse_profile(String(ver["text"]))["ok"]):
		return false
	var cur: Dictionary = _read_text(PROFILE_PATH)
	if bool(cur["ok"]) and bool(parse_profile(String(cur["text"]))["ok"]):
		var btmp: String = BACKUP_PATH + ".tmp"
		var bf := FileAccess.open(btmp, FileAccess.WRITE)
		if bf != null:
			bf.store_string(String(cur["text"]))
			bf.flush()
			bf.close()
			DirAccess.rename_absolute(ProjectSettings.globalize_path(btmp), ProjectSettings.globalize_path(BACKUP_PATH))
	if test_fail_stage == "primary_rename":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return false
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp),
		ProjectSettings.globalize_path(PROFILE_PATH)
	) == OK

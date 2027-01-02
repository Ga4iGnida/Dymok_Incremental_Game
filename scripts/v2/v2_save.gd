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

func default_profile() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"profile_id": "v2_main",
		"night_id": 1,
		"revision": 0,
		"cash_rub": 0,
		"manifest_remaining": 39,
		"p2_manifest_init": false,
		"tutorial_step": 0, # 0=005 open/post, 1=buy clamp prompt, 2=cart loop
		"next_batch_seq": 30,
		"gear": _default_gear(),
		"manifest_queue": [],
		"exception_tray": [],
		"empty_cartons": [],
		"batches_available": [],
		"active_batch": {},
		"orders": {
			"active": V2Catalog.make_order(1, "showcase"),
			"offers": [V2Catalog.make_order(2, "returns"), V2Catalog.make_order(3, "archive")],
			"completed_count": 0,
			"next_order_seq": 4,
		},
		"tokens_777": 0,
		"tokens_777_unlocked": false,
		"flags": {"verified_017": false, "shredder_clue_found": false},
		"notes": {},
		"shiftmate": {
			"enabled": true,
			"rule_mode": "auto_clean",
			"running": false,
			"reserved_batch_ids": [],
			"reserved_units": 0,
			"progress": 0.0,
			"duration": 8.0,
			"completed_batches": 0,
			"status_key": "sm_idle",
		},
		"metrics": {
			"manual_commands": 0,
			"auto_batches": 0,
			"repeated_same_type": 0,
			"last_carrier": "",
		},
		"ledger": [],
		"posted_op_ids": {},
		"archive": {},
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
	for ik in ["night_id", "revision", "cash_rub", "manifest_remaining", "tutorial_step", "next_batch_seq", "tokens_777"]:
		if raw.has(ik) and (typeof(raw[ik]) == TYPE_INT or typeof(raw[ik]) == TYPE_FLOAT):
			out[ik] = maxi(0, int(raw[ik]))
	if raw.has("profile_id") and typeof(raw["profile_id"]) == TYPE_STRING:
		out["profile_id"] = String(raw["profile_id"])
	for bk in ["p2_manifest_init", "tokens_777_unlocked"]:
		if raw.has(bk) and typeof(raw[bk]) == TYPE_BOOL:
			out[bk] = bool(raw[bk])
	if raw.has("gear") and typeof(raw["gear"]) == TYPE_DICTIONARY:
		var rg: Dictionary = raw["gear"]
		var ng: Dictionary = _default_gear()
		for gid in V2Catalog.GEAR_ORDER:
			ng[gid] = bool(rg.get(gid, false))
		out["gear"] = ng
	for ak in ["manifest_queue", "exception_tray", "empty_cartons", "batches_available", "ledger"]:
		if raw.has(ak) and typeof(raw[ak]) == TYPE_ARRAY:
			out[ak] = (raw[ak] as Array).duplicate(true)
	for dk in ["active_batch", "posted_op_ids", "archive", "notes"]:
		if raw.has(dk) and typeof(raw[dk]) == TYPE_DICTIONARY:
			out[dk] = (raw[dk] as Dictionary).duplicate(true)
	if raw.has("flags") and typeof(raw["flags"]) == TYPE_DICTIONARY:
		var rf: Dictionary = raw["flags"]
		out["flags"] = {
			"verified_017": bool(rf.get("verified_017", false)),
			"shredder_clue_found": bool(rf.get("shredder_clue_found", false)),
		}
	if raw.has("orders") and typeof(raw["orders"]) == TYPE_DICTIONARY:
		var ro: Dictionary = raw["orders"]
		out["orders"] = {
			"active": (ro.get("active", out["orders"]["active"]) as Dictionary).duplicate(true) if typeof(ro.get("active")) == TYPE_DICTIONARY else out["orders"]["active"],
			"offers": (ro.get("offers", out["orders"]["offers"]) as Array).duplicate(true) if typeof(ro.get("offers")) == TYPE_ARRAY else out["orders"]["offers"],
			"completed_count": maxi(0, int(ro.get("completed_count", 0))),
			"next_order_seq": maxi(1, int(ro.get("next_order_seq", 4))),
		}
	if raw.has("shiftmate") and typeof(raw["shiftmate"]) == TYPE_DICTIONARY:
		var rsm: Dictionary = raw["shiftmate"]
		out["shiftmate"] = {
			"enabled": bool(rsm.get("enabled", true)),
			"rule_mode": "auto_clean" if String(rsm.get("rule_mode", "auto_clean")) == "auto_clean" else "manual",
			"running": bool(rsm.get("running", false)),
			"reserved_batch_ids": (rsm.get("reserved_batch_ids", []) as Array).duplicate(true) if typeof(rsm.get("reserved_batch_ids")) == TYPE_ARRAY else [],
			"reserved_units": maxi(0, int(rsm.get("reserved_units", 0))),
			"progress": clampf(float(rsm.get("progress", 0.0)), 0.0, 60.0),
			"duration": maxf(1.0, float(rsm.get("duration", 8.0))),
			"completed_batches": maxi(0, int(rsm.get("completed_batches", 0))),
			"status_key": String(rsm.get("status_key", "sm_idle")),
		}
	if raw.has("metrics") and typeof(raw["metrics"]) == TYPE_DICTIONARY:
		var rm: Dictionary = raw["metrics"]
		out["metrics"] = {
			"manual_commands": maxi(0, int(rm.get("manual_commands", 0))),
			"auto_batches": maxi(0, int(rm.get("auto_batches", 0))),
			"repeated_same_type": maxi(0, int(rm.get("repeated_same_type", 0))),
			"last_carrier": String(rm.get("last_carrier", "")),
		}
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

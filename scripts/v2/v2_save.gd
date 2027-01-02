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

func default_profile() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"profile_id": "v2_main",
		"night_id": 1,
		"revision": 0,
		"cash_rub": 0,
		"manifest_remaining": 39,
		"tutorial_step": 0, # 0=005 open/post, 1=buy clamp prompt, 2=two-batch loop
		"next_batch_seq": 2,
		"gear": {"clamp": false, "loupe": false, "feeder": false},
		"batches_available": [],
		"active_batch": {},
		"shiftmate": {
			"enabled": true,
			"running": false,
			"reserved_batch_id": "",
			"progress": 0.0,
			"duration": 6.0,
			"completed_batches": 0,
			"status_key": "sm_idle",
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
	for ik in ["night_id", "revision", "cash_rub", "manifest_remaining", "tutorial_step", "next_batch_seq"]:
		if raw.has(ik) and (typeof(raw[ik]) == TYPE_INT or typeof(raw[ik]) == TYPE_FLOAT):
			out[ik] = maxi(0, int(raw[ik]))
	if raw.has("profile_id") and typeof(raw["profile_id"]) == TYPE_STRING:
		out["profile_id"] = String(raw["profile_id"])
	if raw.has("gear") and typeof(raw["gear"]) == TYPE_DICTIONARY:
		var rg: Dictionary = raw["gear"]
		out["gear"] = {
			"clamp": bool(rg.get("clamp", false)),
			"loupe": bool(rg.get("loupe", false)),
			"feeder": bool(rg.get("feeder", false)),
		}
	if raw.has("batches_available") and typeof(raw["batches_available"]) == TYPE_ARRAY:
		out["batches_available"] = (raw["batches_available"] as Array).duplicate(true)
	if raw.has("active_batch") and typeof(raw["active_batch"]) == TYPE_DICTIONARY:
		out["active_batch"] = (raw["active_batch"] as Dictionary).duplicate(true)
	if raw.has("shiftmate") and typeof(raw["shiftmate"]) == TYPE_DICTIONARY:
		var rsm: Dictionary = raw["shiftmate"]
		out["shiftmate"] = {
			"enabled": bool(rsm.get("enabled", true)),
			"running": bool(rsm.get("running", false)),
			"reserved_batch_id": String(rsm.get("reserved_batch_id", "")),
			"progress": clampf(float(rsm.get("progress", 0.0)), 0.0, 60.0),
			"duration": maxf(1.0, float(rsm.get("duration", 6.0))),
			"completed_batches": maxi(0, int(rsm.get("completed_batches", 0))),
			"status_key": String(rsm.get("status_key", "sm_idle")),
		}
	if raw.has("ledger") and typeof(raw["ledger"]) == TYPE_ARRAY:
		out["ledger"] = (raw["ledger"] as Array).duplicate(true)
	if raw.has("posted_op_ids") and typeof(raw["posted_op_ids"]) == TYPE_DICTIONARY:
		out["posted_op_ids"] = (raw["posted_op_ids"] as Dictionary).duplicate(true)
	if raw.has("archive") and typeof(raw["archive"]) == TYPE_DICTIONARY:
		out["archive"] = (raw["archive"] as Dictionary).duplicate(true)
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
	# Rotate only valid primary to backup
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

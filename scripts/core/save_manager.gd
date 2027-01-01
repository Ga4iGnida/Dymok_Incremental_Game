extends Node

const SAVE_PATH := "user://save_v1.json"
const SAVE_VERSION := 1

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
		"total_playtime": 0.0,
		"prestige": 0,
		"selected_tier": 0,
		"opened_count": 0,
		"shred_queue": 0,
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
		"tree": {"hub_147": 1},
		"perks": [],
		"catalog": {},
		"notes": [],
		"ending_seen": "",
		"endings_unlocked": [],
		"vault_unlocked": false,
	}

func load_save() -> Dictionary:
	var base := default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return base
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return base
	var txt := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return base
	return sanitize(json.data)

func sanitize(raw: Dictionary) -> Dictionary:
	var out := default_data()
	for k in out.keys():
		if not raw.has(k):
			continue
		var expected_type := typeof(out[k])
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
	if not out["tree"].has("hub_147"):
		out["tree"]["hub_147"] = 1
	# Строгая валидация вложенных структур (защита от битых/поддельных сейвов)
	var clean_tree: Dictionary = {"hub_147": 1}
	for k in out["tree"].keys():
		var nid := String(k)
		var def := DataRegistry.get_node_def(nid)
		if def.is_empty():
			continue
		var lv_raw: Variant = out["tree"][k]
		if typeof(lv_raw) == TYPE_INT or typeof(lv_raw) == TYPE_FLOAT:
			clean_tree[nid] = clampi(int(lv_raw), 0, int(def["max_lv"]))
	clean_tree["hub_147"] = 1
	out["tree"] = clean_tree

	var clean_cat: Dictionary = {}
	for k in out["catalog"].keys():
		var oid := String(k)
		if DataRegistry.get_object_def(oid).is_empty():
			continue
		var c_raw: Variant = out["catalog"][k]
		if typeof(c_raw) == TYPE_INT or typeof(c_raw) == TYPE_FLOAT:
			var c_int := clampi(int(c_raw), 1, 999999)
			clean_cat[oid] = c_int
	out["catalog"] = clean_cat

	var clean_notes: Array = []
	for item in out["notes"]:
		var nid := String(item)
		if not DataRegistry.get_note_def(nid).is_empty() and not clean_notes.has(nid):
			clean_notes.append(nid)
	out["notes"] = clean_notes

	var clean_perks: Array = []
	for item in out["perks"]:
		var pid := String(item)
		if not DataRegistry.get_perk_def(pid).is_empty() and not clean_perks.has(pid):
			clean_perks.append(pid)
	out["perks"] = clean_perks

	var es := String(out["ending_seen"])
	if not (es in ["", "a", "b"]):
		out["ending_seen"] = ""
	var clean_endings: Array = []
	for item in out["endings_unlocked"]:
		var eid := String(item)
		if (eid in ["a", "b"]) and not clean_endings.has(eid):
			clean_endings.append(eid)
	if out["ending_seen"] in ["a", "b"] and not clean_endings.has(out["ending_seen"]):
		clean_endings.append(out["ending_seen"])
	out["endings_unlocked"] = clean_endings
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

func write_save(data: Dictionary) -> bool:
	var temp_path := SAVE_PATH + ".tmp"
	var f := FileAccess.open(temp_path, FileAccess.WRITE)
	if f == null:
		return false
	var payload := sanitize(data)
	f.store_string(JSON.stringify(payload, "\t"))
	f.flush()
	var err := f.get_error()
	f.close()
	if err != OK:
		return false
	# A failed or interrupted write never truncates the previous valid save.
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(SAVE_PATH)) == OK

func export_json(data: Dictionary) -> String:
	return JSON.stringify(sanitize(data))

func import_json(raw_text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(raw_text.strip_edges()) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return sanitize(json.data)

func wipe_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

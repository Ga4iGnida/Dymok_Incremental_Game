extends Node

const SAVE_PATH := "user://save_v1.json"
const SAVE_VERSION := 1

func default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"lang": "ru",
		"muted": false,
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
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return base
	return sanitize(parsed)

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
	out["selected_tier"] = clampi(int(out["selected_tier"]), 0, 5)
	out["krsk_pressure"] = clampf(float(out["krsk_pressure"]), 0.0, 100.0)
	out["shred_heat"] = clampf(float(out["shred_heat"]), 0.0, 100.0)
	out["lang"] = "en" if out["lang"] == "en" else "ru"
	out["version"] = SAVE_VERSION
	return out

func write_save(data: Dictionary) -> bool:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	var payload := sanitize(data)
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	return true

func export_json(data: Dictionary) -> String:
	return JSON.stringify(sanitize(data))

func import_json(raw_text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(raw_text.strip_edges())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return sanitize(parsed)

func wipe_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

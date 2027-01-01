extends Node

signal state_changed
signal lang_changed
signal settings_changed
signal parcel_opened(result: Dictionary)
signal audit_started(audit: Dictionary)
signal audit_finished(survived: bool, choices: Array)
signal toast_posted(text: String, col: Color)
signal screen_fx(shake: float, flash_col: Color)
signal vault_ready
signal ending_triggered(ending_id: String)
signal pause_changed(is_paused: bool)
signal run_replaced
signal recovery_needed(info: Dictionary)
signal save_status_changed(ok: bool, msg: String)

var data: Dictionary = {}
var settings: Dictionary = {}
var stats: Dictionary = {}
var active_buffs: Dictionary = {} # "surge" | "hot" | "magnet" | "veil" | "krsk_surge" -> seconds left
var active_audit: Dictionary = {} # {"id", "name_ru", "name_en", "left", "dur", "curator_open", "curator_cd"}
var current_parcel: Dictionary = {} # Pre-rolled parcel identity (A3 + S4)
var combo: float = 1.0
var combo_timer: float = 0.0
var combo_paused: bool = false
var shred_jam_clicks: int = 0
var shred_progress: float = 0.0
var pending_gold_receipts: int = 0
var pending_perk_choices: Array = []
var unread_notes: int = 0
var in_game: bool = false
var paused: bool = false
var modal_pause: bool = false
var pause_reasons: Dictionary = {}
var save_locked: bool = false
var load_status: String = "new"
var recovery_raw: String = ""
var recovery_error: String = ""
var last_save_ok: bool = true
var _autosave_cd: float = 15.0
var _spin_receipt_seq: int = 0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	settings = SaveManager.load_settings()
	var loaded: Dictionary = SaveManager.load_save_detailed()
	load_status = String(loaded.get("status", "new"))
	recovery_raw = String(loaded.get("raw", ""))
	recovery_error = String(loaded.get("error", ""))
	save_locked = (load_status == "needs_recovery")
	data = loaded["data"]
	if load_status == "new":
		data["lang"] = String(settings.get("lang", "ru"))
		data["muted"] = bool(settings.get("muted", false))
		data["sfx_volume"] = float(settings.get("sfx_volume", 0.75))
	else:
		# Keep separate settings file in sync with existing save if settings file wasn't written yet
		if not FileAccess.file_exists(SaveManager.SETTINGS_PATH):
			settings["lang"] = String(data.get("lang", "ru"))
			settings["muted"] = bool(data.get("muted", false))
			settings["sfx_volume"] = float(data.get("sfx_volume", 0.75))
			SaveManager.write_settings(settings)
		else:
			data["lang"] = String(settings.get("lang", data.get("lang", "ru")))
			data["muted"] = bool(settings.get("muted", data.get("muted", false)))
			data["sfx_volume"] = float(settings.get("sfx_volume", data.get("sfx_volume", 0.75)))
	_restore_volatile_from_data()
	Loc.set_lang(String(settings.get("lang", "ru")))
	AudioSynth.muted = bool(settings.get("muted", false))
	AudioSynth.sfx_volume = float(settings.get("sfx_volume", 0.75))
	recalc_stats()
	if save_locked:
		call_deferred("_emit_recovery")

func _emit_recovery() -> void:
	recovery_needed.emit({
		"status": load_status,
		"error": recovery_error,
		"raw": recovery_raw,
	})

func _restore_volatile_from_data() -> void:
	shred_jam_clicks = int(data.get("shred_jam_clicks", 0))
	shred_progress = float(data.get("shred_progress", 0.0))
	pending_gold_receipts = int(data.get("pending_gold_receipts", 0))
	active_buffs = (data.get("active_buffs", {}) as Dictionary).duplicate(true)
	active_audit = (data.get("active_audit", {}) as Dictionary).duplicate(true)
	pending_perk_choices = (data.get("pending_perk_choices", []) as Array).duplicate(true)
	current_parcel = (data.get("current_parcel", {}) as Dictionary).duplicate(true)
	unread_notes = get_unread_notes_count()

func _sync_volatile_to_data() -> void:
	data["shred_jam_clicks"] = clampi(shred_jam_clicks, 0, 3)
	data["shred_progress"] = clampf(shred_progress, 0.0, 1.0)
	data["pending_gold_receipts"] = clampi(pending_gold_receipts, 0, 20)
	data["active_buffs"] = active_buffs.duplicate(true)
	data["active_audit"] = active_audit.duplicate(true)
	data["pending_perk_choices"] = pending_perk_choices.duplicate(true)
	data["current_parcel"] = current_parcel.duplicate(true)
	data["lang"] = String(settings.get("lang", "ru"))
	data["muted"] = bool(settings.get("muted", false))
	data["sfx_volume"] = float(settings.get("sfx_volume", 0.75))

# --- Pause Contract (U1) ---
func push_pause_reason(reason: String) -> void:
	var was_paused: bool = is_paused()
	pause_reasons[reason] = true
	paused = pause_reasons.has("manual")
	modal_pause = pause_reasons.has("modal")
	if is_paused() != was_paused or reason == "manual":
		pause_changed.emit(paused)

func pop_pause_reason(reason: String) -> void:
	var was_paused: bool = is_paused()
	pause_reasons.erase(reason)
	paused = pause_reasons.has("manual")
	modal_pause = pause_reasons.has("modal")
	if is_paused() != was_paused or reason == "manual":
		pause_changed.emit(paused)

func clear_pause_reasons() -> void:
	pause_reasons.clear()
	paused = false
	modal_pause = false
	pause_changed.emit(false)

func is_paused() -> bool:
	return not pause_reasons.is_empty()

func is_station_live(tab_id: String) -> bool:
	return tab_id in ["desk", "777", "krsk"]

func toggle_pause() -> void:
	set_paused(not pause_reasons.has("manual"))

func set_paused(v: bool) -> void:
	if pause_reasons.has("manual") == v:
		return
	if v:
		push_pause_reason("manual")
	else:
		pop_pause_reason("manual")
	AudioSynth.play("pause", 1.0 if v else 1.15, -10.0)

func set_modal_pause(v: bool) -> void:
	if v:
		push_pause_reason("modal")
	else:
		pop_pause_reason("modal")

# --- Separate Settings (S2, S5, U14, Z4) ---
func is_reduced_motion() -> bool:
	return bool(settings.get("reduced_motion", false))

func set_reduced_motion(v: bool) -> void:
	settings["reduced_motion"] = v
	SaveManager.write_settings(settings)
	settings_changed.emit()
	state_changed.emit()

func set_sfx_volume(v: float) -> void:
	var clamped: float = clampf(v, 0.0, 1.0)
	settings["sfx_volume"] = clamped
	data["sfx_volume"] = clamped
	AudioSynth.sfx_volume = clamped
	SaveManager.write_settings(settings)
	settings_changed.emit()

func has_ending(which: String) -> bool:
	return (data.get("endings_unlocked", []) as Array).has(which)

func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	if not in_game or is_paused():
		return
	data["total_playtime"] = float(data["total_playtime"]) + dt
	data["cycle_playtime"] = float(data.get("cycle_playtime", 0.0)) + dt
	# Combo (pauses while player reads a first-time discovery card, U4)
	if not combo_paused and combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - dt)
		if combo_timer == 0.0:
			combo = 1.0
	# Buffs 777
	var buff_dirty: bool = false
	for k in active_buffs.keys().duplicate():
		active_buffs[k] = maxf(0.0, float(active_buffs[k]) - dt)
		if float(active_buffs[k]) <= 0.0:
			active_buffs.erase(k)
			buff_dirty = true
	# Shift timer
	data["shift_time"] = float(data["shift_time"]) + dt
	if float(data["shift_time"]) >= DataRegistry.SHIFT_DURATION:
		_complete_shift()
	# Active night incident
	if not active_audit.is_empty():
		active_audit["left"] = float(active_audit["left"]) - dt
		if active_audit["id"] == "curator_eye":
			active_audit["curator_cd"] = float(active_audit["curator_cd"]) - dt
			if float(active_audit["curator_cd"]) <= 0.0:
				var was_open: bool = bool(active_audit["curator_open"])
				if was_open:
					apply_fine(0.05)
					active_audit["curator_open"] = false
					active_audit["curator_cd"] = _rng.randf_range(5.5, 8.0)
				else:
					active_audit["curator_open"] = true
					active_audit["curator_cd"] = 4.2
					AudioSynth.play("audit", 1.15, -6.0)
					toast_posted.emit(Loc.t("audit_curator_open"), Palette.RED_LT)
		if float(active_audit["left"]) <= 0.0:
			_finish_audit()
	# KRSK passive duct
	if is_krsk_unlocked():
		_step_krsk(dt)
	# Autosave
	_autosave_cd -= dt
	if _autosave_cd <= 0.0:
		_autosave_cd = 15.0
		save_now()
	if buff_dirty:
		state_changed.emit()

func _complete_shift() -> void:
	data["shift_time"] = 0.0
	var opened_now: int = int(data.get("shift_opened", 0))
	data["shift_opened"] = 0
	var tier_scale: float = 1.0 + float(int(data["selected_tier"])) * 1.9
	var shift_cash: float = round((18.0 + opened_now * 10.0) * tier_scale * float(stats["cash_mult"]))
	var shift_ash: float = round((6.0 + opened_now * 3.0) * tier_scale * float(stats["ash_mult"]))
	if opened_now > 0:
		add_tugriki(shift_cash)
		add_ash(shift_ash)
	data["shift"] = int(data["shift"]) + 1
	# Spawn audit BEFORE saving so mid-shift state is persisted cleanly (S4)
	var s: int = int(data["shift"])
	if s % 3 == 0 and active_audit.is_empty() and pending_perk_choices.is_empty():
		var idx: int = ((s / 3) - 1) % DataRegistry.AUDITS.size()
		var def: Dictionary = DataRegistry.AUDITS[idx]
		active_audit = {
			"id": def["id"],
			"name_ru": def["name_ru"],
			"name_en": def["name_en"],
			"left": float(def["dur"]),
			"dur": float(def["dur"]),
			"curator_open": false,
			"curator_cd": 4.0,
		}
		if def["id"] == "kkt_audit":
			pending_gold_receipts = maxi(1, pending_gold_receipts + 1)
			_grant_story_note("n05")
		elif def["id"] == "curator_eye":
			_grant_story_note("n12")
		AudioSynth.play("audit", 1.0, -4.0)
		toast_posted.emit(Loc.tf("audit_banner", [Loc.pick(def["name_ru"], def["name_en"])]), Palette.BURN)
		audit_started.emit(active_audit)
	else:
		var bonus_txt: String = (" (+%s₮ +%s♦)" % [Palette.fmt_num(shift_cash), Palette.fmt_num(shift_ash)]) if opened_now > 0 else ""
		toast_posted.emit(Loc.tf("hud_shift", [s]) + bonus_txt, Palette.GOLD)
	save_now()
	state_changed.emit()

func _finish_audit() -> void:
	active_audit = {}
	var pool: Array = []
	var owned: Array = data["perks"]
	for p in DataRegistry.PERKS:
		if not owned.has(p["id"]):
			pool.append(p)
	if pool.is_empty():
		pool = DataRegistry.PERKS.duplicate()
	pool.shuffle()
	var choices: Array = pool.slice(0, mini(3, pool.size()))
	pending_perk_choices = choices
	save_now()
	AudioSynth.play("open_thaumiel", 1.0, -3.0)
	audit_finished.emit(true, choices)
	state_changed.emit()

func pick_perk(perk_id: String) -> void:
	var owned: Array = data["perks"]
	if not owned.has(perk_id):
		owned.append(perk_id)
	pending_perk_choices = []
	AudioSynth.play("buy", 1.15, -3.0)
	recalc_stats()
	save_now()
	state_changed.emit()

func _step_krsk(dt: float) -> void:
	var p: float = float(data["krsk_pressure"])
	var comp: int = int(data["krsk_comp_lv"])
	var valve: int = int(data["krsk_valve_lv"])
	var p_rate: float = (1.9 + comp * 0.35) * maxf(0.25, 1.0 - float(stats["krsk_slow"]) - valve * 0.12)
	p = clampf(p + p_rate * dt, 0.0, 100.0)
	if p >= 88.0 and float(stats["krsk_auto"]) > 0.0:
		p = maxf(0.0, p - 45.0)
		AudioSynth.play("vent", 1.0, -11.0)
	if p >= 100.0:
		data["mist"] = float(data["mist"]) * 0.8
		data["krsk_pressure"] = 25.0
		AudioSynth.play("jam", 0.75, -2.0)
		screen_fx.emit(8.0, Palette.RED)
		toast_posted.emit(Loc.t("krsk_pop"), Palette.RED_LT)
		state_changed.emit()
		return
	data["krsk_pressure"] = p
	var mist_gain: float = get_krsk_mist_rate() * dt
	data["mist"] = float(data["mist"]) + mist_gain

func get_krsk_mist_rate() -> float:
	if not is_krsk_unlocked():
		return 0.0
	var comp: int = int(data["krsk_comp_lv"])
	var base: float = 0.50 + comp * 0.60
	var p: float = float(data["krsk_pressure"])
	var pressure_bonus: float = 1.0 + (p / 100.0) * 0.85 + (0.35 if p >= 75.0 else 0.0)
	return base * pressure_bonus * float(stats["mist_mult"])

func get_krsk_synergy() -> Dictionary:
	if not is_krsk_unlocked():
		return {"cash": 1.0, "ash": 1.0, "slot": 1.0}
	var sync: int = int(data["krsk_sync_lv"])
	var m: float = float(data["mist"])
	var log_m: float = log(1.0 + m) / log(10.0)
	var mult_c: float = 1.0 + log_m * (0.18 + sync * 0.10)
	var mult_a: float = 1.0 + log_m * (0.18 + sync * 0.10)
	var mult_s: float = 1.0 + sync * 0.08
	return {"cash": mult_c, "ash": mult_a, "slot": mult_s}

func recalc_stats() -> void:
	var s: Dictionary = {
		"radius": 11.0,
		"power": 1.0,
		"combo_keep": 2.4,
		"open_cut": 0.0,
		"cash_pct": 0.0,
		"ash_pct": 0.0,
		"dup_pct": 0.0,
		"mist_pct": 0.0,
		"luck": 0.0,
		"seal_bonus": 0.0,
		"seal_cash": 0.0,
		"match3_chance": 0.22,
		"note_bonus": 0.0,
		"token_chance": 0.07,
		"fine_cut": 0.0,
		"shred_speed": 1.0,
		"shred_batch": 1.0,
		"shred_cool": 0.0,
		"shred_heat_mult": 1.0,
		"jam_bonus": 0.0,
		"shred_mist": 0.0,
		"slot_luck": 0.0,
		"slot_cost_cut": 0.0,
		"slot_dur": 0.0,
		"beetle": 0.0,
		"intern": 0.0,
		"cyclone": 0.0,
		"helper_spd": 1.0,
		"krsk_slow": 0.0,
		"krsk_auto": 0.0,
		"max_tier": 0,
		"kp_biysk": 0.0,
		"kp_dark": 0.0,
		"kp_don": 0.0,
		"kp_chain": 0.0,
	}
	var tree: Dictionary = data["tree"]
	for def in DataRegistry.TREE_NODES:
		var lv: int = int(tree.get(def["id"], 0))
		if lv <= 0:
			continue
		var eff: Dictionary = def["eff"]
		for k in eff.keys():
			if k == "unlock_tier":
				s["max_tier"] = maxi(int(s["max_tier"]), int(eff[k]))
			elif k in ["radius", "power", "combo_keep", "open_cut", "cash_pct", "ash_pct", "dup_pct", "mist_pct",
				"luck", "seal_bonus", "seal_cash", "match3_chance", "note_bonus", "token_chance",
				"fine_cut", "shred_batch", "shred_cool", "jam_bonus", "shred_mist", "slot_luck", "slot_cost_cut",
				"slot_dur", "beetle", "intern", "cyclone", "krsk_slow", "krsk_auto",
				"kp_biysk", "kp_dark", "kp_don", "kp_chain"]:
				s[k] = float(s[k]) + float(eff[k]) * float(lv)
			elif k in ["shred_speed", "helper_spd"]:
				s[k] = float(s[k]) + float(eff[k]) * float(lv)
	for pid in data["perks"]:
		var pdef: Dictionary = DataRegistry.get_perk_def(String(pid))
		if pdef.is_empty():
			continue
		var peff: Dictionary = pdef["eff"]
		for k in peff.keys():
			s[k] = float(s.get(k, 0.0)) + float(peff[k])
	var pres_mult: float = get_prestige_mult()
	if float(s["kp_biysk"]) > 0.0:
		s["power"] = float(s["power"]) * 2.0
		s["combo_keep"] = maxf(1.2, float(s["combo_keep"]) - 0.5)
	if float(s["kp_chain"]) > 0.0:
		s["helper_spd"] = float(s["helper_spd"]) * 2.0
	if has_ending("a"):
		s["ash_pct"] = float(s["ash_pct"]) + 0.15
		s["shred_heat_mult"] = float(s["shred_heat_mult"]) * 0.85
	if has_ending("b"):
		s["cash_pct"] = float(s["cash_pct"]) + 0.15
	s["cash_mult"] = (1.0 + float(s["cash_pct"])) * pres_mult
	s["ash_mult"] = (1.0 + float(s["ash_pct"])) * pres_mult
	s["mist_mult"] = (1.0 + float(s["mist_pct"])) * pres_mult
	s["shred_cool"] = clampf(float(s["shred_cool"]), 0.0, 0.78)
	s["fine_cut"] = clampf(float(s["fine_cut"]), 0.0, 0.85)
	s["slot_cost_cut"] = clampf(float(s["slot_cost_cut"]), 0.0, 0.65)
	s["open_cut"] = clampf(float(s["open_cut"]), 0.0, 0.20)
	stats = s
	data["selected_tier"] = clampi(int(data.get("selected_tier", 0)), 0, int(s["max_tier"]))

func get_prestige_mult() -> float:
	return 1.0 + float(int(data.get("prestige", 0))) * 0.65

func get_scratch_power() -> int:
	var p: float = float(stats.get("power", 1.0))
	if active_buffs.has("surge") or active_buffs.has("veil"):
		p *= 2.0
	return maxi(1, int(round(p)))

func get_scratch_radius() -> float:
	var r: float = float(stats.get("radius", 11.0))
	if active_buffs.has("surge") or active_buffs.has("veil"):
		r += 5.0
	return r

func bump_combo(amount: float = 0.02) -> void:
	var cap: float = 2.4 + (0.6 if float(stats.get("combo_keep", 2.4)) >= 3.2 else 0.0)
	combo = minf(cap, combo + amount)
	combo_timer = float(stats.get("combo_keep", 2.4))

func is_slot_unlocked() -> bool:
	return int(data["tree"].get("unlock_slot", 0)) > 0 or float(data["lifetime_tugriki"]) >= DataRegistry.SLOT_UNLOCK_COST

func is_krsk_unlocked() -> bool:
	return int(data["tree"].get("unlock_krsk", 0)) > 0 or float(data["lifetime_tugriki"]) >= DataRegistry.KRSK_UNLOCK_COST

func add_tugriki(amount: float) -> void:
	if amount <= 0.0:
		return
	var was_slot: bool = is_slot_unlocked()
	var was_krsk: bool = is_krsk_unlocked()
	data["tugriki"] = float(data["tugriki"]) + amount
	data["lifetime_tugriki"] = float(data["lifetime_tugriki"]) + amount
	if not was_slot and is_slot_unlocked():
		toast_posted.emit(Loc.t("toast_slot_unlocked"), Palette.GOLD)
		_grant_story_note("n09")
	if not was_krsk and is_krsk_unlocked():
		toast_posted.emit(Loc.t("toast_krsk_unlocked"), Palette.CYAN)
		_grant_story_note("n13")
	if not (data["notes"] as Array).has("n17") and float(data["lifetime_tugriki"]) >= 20000000.0:
		_grant_story_note("n17")
	if not bool(data["vault_unlocked"]) and float(data["lifetime_tugriki"]) >= DataRegistry.GOAL_CLEARANCE:
		data["vault_unlocked"] = true
		_grant_story_note("n17")
		AudioSynth.play("ending", 1.0, -2.0)
		toast_posted.emit(Loc.t("desk_vault_ready"), Palette.CYAN)
		vault_ready.emit()

# --- Note Read Set (U8) ---
func is_note_read(note_id: String) -> bool:
	var read_arr: Array = data.get("read_notes", [])
	return read_arr.has(note_id)

func mark_note_read(note_id: String) -> void:
	if not (data.get("notes", []) as Array).has(note_id):
		return
	var read_arr: Array = data.get("read_notes", [])
	if not read_arr.has(note_id):
		read_arr.append(note_id)
		data["read_notes"] = read_arr
		unread_notes = get_unread_notes_count()
		state_changed.emit()

func mark_notes_read() -> void:
	var notes_arr: Array = data.get("notes", [])
	data["read_notes"] = notes_arr.duplicate(true)
	if unread_notes != 0:
		unread_notes = 0
		state_changed.emit()

func get_unread_notes_count() -> int:
	var notes_arr: Array = data.get("notes", [])
	var read_arr: Array = data.get("read_notes", [])
	var count: int = 0
	for nid in notes_arr:
		if not read_arr.has(String(nid)):
			count += 1
	return count

func _is_note_eligible(note_id: String) -> bool:
	var max_t: int = int(stats.get("max_tier", 0))
	var opened: int = int(data.get("opened_count", 0))
	match note_id:
		"n01", "n02":
			return true
		"n03", "n04", "n05":
			return opened >= 5
		"n06", "n07":
			return max_t >= 1
		"n08", "n11", "n12":
			return max_t >= 2
		"n09":
			return is_slot_unlocked()
		"n10":
			return max_t >= 3
		"n13", "n14":
			return is_krsk_unlocked()
		"n15":
			return max_t >= 4
		"n16":
			return max_t >= 5
		"n17":
			return max_t >= 5 or float(data.get("lifetime_tugriki", 0.0)) >= 20000000.0
		"n18":
			return bool(data.get("vault_unlocked", false)) or not (data.get("endings_unlocked", []) as Array).is_empty()
	return true

func _grant_story_note(note_id: String) -> Dictionary:
	if (data["notes"] as Array).has(note_id):
		return {}
	var ndef: Dictionary = DataRegistry.get_note_def(note_id)
	if ndef.is_empty():
		return {}
	(data["notes"] as Array).append(note_id)
	unread_notes = get_unread_notes_count()
	if in_game:
		AudioSynth.play("note_chime", 1.0, -9.0)
	toast_posted.emit(Loc.tf("note_found", [(data["notes"] as Array).size()]), Palette.MAGENTA)
	return ndef

func has_affordable_upgrade() -> bool:
	for n in DataRegistry.TREE_NODES:
		if can_buy_node(String(n["id"])):
			return true
	return false

# --- Unified Next Goal (U5) ---
func get_next_goal_info() -> Dictionary:
	var max_t: int = int(stats.get("max_tier", 0))
	var label_key: String = "ms_001"
	var cur: float = float(data.get("lifetime_tugriki", 0.0))
	var target: float = DataRegistry.GOAL_CLEARANCE
	var is_lifetime: bool = true
	var target_node_id: String = ""
	var missing_req_id: String = ""
	if max_t < 1:
		label_key = "ms_t2"
		cur = float(data.get("tugriki", 0.0))
		target = 600.0
		is_lifetime = false
		target_node_id = "tier_2"
		if int(data["tree"].get("d_rad1", 0)) <= 0:
			missing_req_id = "d_rad1"
	elif max_t < 2:
		label_key = "ms_t3"
		cur = float(data.get("tugriki", 0.0))
		target = 4500.0
		is_lifetime = false
		target_node_id = "tier_3"
	elif not is_slot_unlocked():
		label_key = "ms_777"
		cur = float(data.get("lifetime_tugriki", 0.0))
		target = DataRegistry.SLOT_UNLOCK_COST
		is_lifetime = true
		target_node_id = "unlock_slot"
	elif max_t < 3:
		label_key = "ms_t4"
		cur = float(data.get("tugriki", 0.0))
		target = 48000.0
		is_lifetime = false
		target_node_id = "tier_4"
	elif max_t < 4:
		label_key = "ms_t5"
		cur = float(data.get("tugriki", 0.0))
		target = 280000.0
		is_lifetime = false
		target_node_id = "tier_5"
	elif not is_krsk_unlocked():
		label_key = "ms_krsk"
		cur = float(data.get("lifetime_tugriki", 0.0))
		target = DataRegistry.KRSK_UNLOCK_COST
		is_lifetime = true
		target_node_id = "unlock_krsk"
	elif max_t < 5:
		label_key = "ms_t6"
		cur = float(data.get("tugriki", 0.0))
		target = 3800000.0
		is_lifetime = false
		target_node_id = "tier_6"
	var pct: float = clampf(cur / maxf(1.0, target) * 100.0, 0.0, 100.0)
	return {
		"label_key": label_key,
		"cur": cur,
		"target": target,
		"pct": pct,
		"is_lifetime": is_lifetime,
		"target_node_id": target_node_id,
		"missing_req_id": missing_req_id,
	}

func get_next_milestone() -> Dictionary:
	return get_next_goal_info()

func add_ash(amount: float) -> void:
	if amount <= 0.0:
		return
	data["ash"] = float(data["ash"]) + amount

func add_mist(amount: float) -> void:
	if amount <= 0.0:
		return
	data["mist"] = float(data["mist"]) + amount

func apply_fine(pct: float) -> void:
	var real_pct: float = pct * (1.0 - float(stats.get("fine_cut", 0.0)))
	var loss: float = floor(float(data["tugriki"]) * real_pct)
	data["tugriki"] = maxf(0.0, float(data["tugriki"]) - loss)
	combo = 1.0
	combo_timer = 0.0
	AudioSynth.play("error", 0.9, -4.0)
	screen_fx.emit(6.0, Palette.RED)
	toast_posted.emit("%s (-%s₮)" % [Loc.t("penalty_fine"), Palette.fmt_num(loss)], Palette.RED_LT)
	state_changed.emit()

func can_buy_node(id: String) -> bool:
	var def: Dictionary = DataRegistry.get_node_def(id)
	if def.is_empty():
		return false
	var tree: Dictionary = data["tree"]
	var lv: int = int(tree.get(id, 0))
	if lv >= int(def["max_lv"]):
		return false
	for req_id in def["req"]:
		if int(tree.get(String(req_id), 0)) <= 0:
			return false
	var cost: float = DataRegistry.node_cost(def, lv)
	return float(data[String(def["cur"])]) >= cost

func is_node_reachable(id: String) -> bool:
	var def: Dictionary = DataRegistry.get_node_def(id)
	if def.is_empty():
		return false
	var tree: Dictionary = data["tree"]
	if int(tree.get(id, 0)) > 0:
		return true
	for req_id in def["req"]:
		if int(tree.get(String(req_id), 0)) <= 0:
			return false
	return true

func buy_node(id: String) -> bool:
	if not can_buy_node(id):
		AudioSynth.play("error", 1.1, -8.0)
		return false
	var def: Dictionary = DataRegistry.get_node_def(id)
	var tree: Dictionary = data["tree"]
	var lv: int = int(tree.get(id, 0))
	var cost: float = DataRegistry.node_cost(def, lv)
	var cur: String = String(def["cur"])
	data[cur] = maxf(0.0, float(data[cur]) - cost)
	tree[id] = lv + 1
	if id == "tier_2":
		data["selected_tier"] = maxi(int(data["selected_tier"]), 1)
	elif id == "tier_3":
		data["selected_tier"] = maxi(int(data["selected_tier"]), 2)
	elif id == "tier_4":
		data["selected_tier"] = maxi(int(data["selected_tier"]), 3)
	elif id == "tier_5":
		data["selected_tier"] = maxi(int(data["selected_tier"]), 4)
	elif id == "tier_6":
		data["selected_tier"] = maxi(int(data["selected_tier"]), 5)
	elif id == "unlock_slot":
		toast_posted.emit(Loc.t("toast_slot_unlocked"), Palette.GOLD)
		_grant_story_note("n09")
	elif id == "unlock_krsk":
		toast_posted.emit(Loc.t("toast_krsk_unlocked"), Palette.CYAN)
		_grant_story_note("n13")
	elif id == "h_beetle":
		_grant_story_note("n07")
	recalc_stats()
	AudioSynth.play("buy", 1.0 + lv * 0.08, -4.0)
	save_now()
	state_changed.emit()
	return true

# --- Pre-rolled Parcel Identity (A3 + S4) ---
func _roll_object_for_tier(tier: int) -> Dictionary:
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	var luck_mult: float = 1.0 + float(stats.get("luck", 0.0))
	if active_buffs.has("magnet") or active_buffs.has("veil"):
		luck_mult *= 2.1
	var w: Dictionary = pdef["weights"]
	var ws: Dictionary = {
		"safe": float(w["safe"]),
		"euclid": float(w["euclid"]) * (1.0 + (luck_mult - 1.0) * 0.55),
		"keter": float(w["keter"]) * luck_mult,
		"thaumiel": float(w["thaumiel"]) * (luck_mult * 1.15),
		"redacted": float(w["redacted"]) * (luck_mult * 1.3),
	}
	var sum: float = 0.0
	for k in ws.keys():
		sum += float(ws[k])
	var r: float = _rng.randf() * maxf(0.01, sum)
	var picked_rarity: String = "safe"
	for k in ["safe", "euclid", "keter", "thaumiel", "redacted"]:
		r -= float(ws[k])
		if r <= 0.0:
			picked_rarity = k
			break
	var pool: Array = []
	for o in DataRegistry.OBJECTS:
		if String(o["rarity"]) == picked_rarity and (String(o["id"]) != "dym_001" or bool(data["vault_unlocked"])):
			pool.append(o)
	if pool.is_empty():
		pool = [DataRegistry.OBJECTS[0]]
	return pool[_rng.randi_range(0, pool.size() - 1)]

func ensure_current_parcel(tier: int) -> Dictionary:
	var clamped_t: int = clampi(tier, 0, DataRegistry.PARCELS.size() - 1)
	if not current_parcel.is_empty() and int(current_parcel.get("tier", -1)) == clamped_t:
		var existing_def: Dictionary = DataRegistry.get_object_def(String(current_parcel.get("obj_id", "")))
		if not existing_def.is_empty():
			return current_parcel
	var pdef: Dictionary = DataRegistry.get_parcel(clamped_t)
	var obj: Dictionary = _roll_object_for_tier(clamped_t)
	var is_gold: bool = clamped_t >= 1 and _rng.randf() < 0.16
	var m3_row: Array = []
	var m3_win: bool = false
	if bool(pdef.get("is_scratcher", false)):
		var win_chance: float = clampf(float(stats.get("match3_chance", 0.22)), 0.05, 0.90)
		m3_win = _rng.randf() < win_chance
		if m3_win:
			var s: int = _rng.randi_range(0, 2)
			m3_row = [s, s, s]
		else:
			m3_row = [_rng.randi_range(0, 2), _rng.randi_range(0, 2), _rng.randi_range(0, 2)]
			if int(m3_row[0]) == int(m3_row[1]) and int(m3_row[1]) == int(m3_row[2]):
				m3_row[2] = (int(m3_row[2]) + 1) % 3
	current_parcel = {
		"tier": clamped_t,
		"obj_id": String(obj["id"]),
		"rarity": String(obj["rarity"]),
		"is_golden": is_gold,
		"match3_row": m3_row,
		"is_match3_win": m3_win,
		"seal_x": _rng.randi_range(22, 58),
		"seal_y": _rng.randi_range(16, 36),
	}
	data["current_parcel"] = current_parcel.duplicate(true)
	return current_parcel

func open_parcel(tier: int, seal_broken: bool, match3: bool, is_golden: bool = false) -> Dictionary:
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	var obj: Dictionary = {}
	var picked_rarity: String = "safe"
	var final_golden: bool = is_golden
	var final_match3: bool = match3
	if not current_parcel.is_empty() and int(current_parcel.get("tier", -1)) == tier:
		var pre_def: Dictionary = DataRegistry.get_object_def(String(current_parcel.get("obj_id", "")))
		if not pre_def.is_empty():
			obj = pre_def
			picked_rarity = String(pre_def["rarity"])
			final_golden = bool(current_parcel.get("is_golden", is_golden))
			final_match3 = bool(current_parcel.get("is_match3_win", match3))
	if obj.is_empty():
		obj = _roll_object_for_tier(tier)
		picked_rarity = String(obj["rarity"])
	current_parcel = {}
	data["current_parcel"] = {}

	var cat: Dictionary = data["catalog"]
	var is_new: bool = not cat.has(obj["id"])
	cat[obj["id"]] = int(cat.get(obj["id"], 0)) + 1

	var syn: Dictionary = get_krsk_synergy()
	var cash_mult: float = float(stats["cash_mult"]) * float(syn["cash"]) * combo
	if active_buffs.has("krsk_surge"):
		cash_mult *= 1.25
	if active_buffs.has("veil"):
		cash_mult *= 3.0
	elif active_buffs.has("surge"):
		cash_mult *= 1.4
	if seal_broken:
		cash_mult *= 1.18 + float(stats["seal_cash"]) * 0.45
	if final_match3:
		cash_mult *= 2.25
	if final_golden:
		cash_mult *= 1.75
	if float(stats["kp_dark"]) > 0.0 and picked_rarity in ["keter", "thaumiel", "redacted"]:
		cash_mult *= 1.4
	var rarity_val: float = pow(maxf(1.0, float(obj["val"])), 0.45)
	var cash: float = round(float(pdef["base_cash"]) * rarity_val * cash_mult)
	if not is_new:
		cash = round(cash * (1.0 + float(stats["dup_pct"]) * 0.20))
	var ash_surge: float = 1.25 if active_buffs.has("krsk_surge") else 1.0
	var ash_gain: float = round(float(pdef["base_ash"]) * pow(maxf(1.0, float(obj["ash"])), 0.45) * (0.65 if final_golden else 0.35) * float(stats["ash_mult"]) * float(syn["ash"]) * ash_surge)

	add_tugriki(cash)
	add_ash(ash_gain)
	data["opened_count"] = int(data["opened_count"]) + 1
	data["shift_opened"] = int(data.get("shift_opened", 0)) + 1
	var queue_add: int = 1 if is_new else 2
	if not active_audit.is_empty() and active_audit["id"] == "kkt_audit" and _rng.randf() < 0.25:
		pending_gold_receipts += 1
		toast_posted.emit(Loc.t("gold_receipt_warn"), Palette.GOLD)
	data["shred_queue"] = mini(999, int(data["shred_queue"]) + queue_add)
	if is_krsk_unlocked() and picked_rarity in ["keter", "thaumiel", "redacted"]:
		data["krsk_pressure"] = maxf(0.0, float(data["krsk_pressure"]) - 10.0)
	var note_found: Dictionary = {}
	var opened_now: int = int(data["opened_count"])
	if opened_now == 1:
		note_found = _grant_story_note("n01")
	elif opened_now == 5:
		note_found = _grant_story_note("n02")
	elif tier == 1 and not (data["notes"] as Array).has("n03"):
		note_found = _grant_story_note("n03")
	elif tier == 2 and not (data["notes"] as Array).has("n08"):
		note_found = _grant_story_note("n08")
	elif tier == 3 and not (data["notes"] as Array).has("n10"):
		note_found = _grant_story_note("n10")
	elif tier == 4 and not (data["notes"] as Array).has("n15"):
		note_found = _grant_story_note("n15")
	elif tier == 5 and not (data["notes"] as Array).has("n16"):
		note_found = _grant_story_note("n16")
	if note_found.is_empty() and _rng.randf() < float(pdef["note_chance"]) + float(stats["note_bonus"]):
		var missing: Array = []
		for n in DataRegistry.NOTES:
			var nid: String = String(n["id"])
			if not (data["notes"] as Array).has(nid) and _is_note_eligible(nid):
				missing.append(n)
		if not missing.is_empty():
			note_found = _grant_story_note(String(missing[0]["id"]))
	var got_token: bool = false
	if is_slot_unlocked() and _rng.randf() < float(stats["token_chance"]):
		data["tokens_777"] = int(data["tokens_777"]) + 1
		got_token = true
		toast_posted.emit(Loc.t("token_drop"), Palette.GOLD)

	var res: Dictionary = {
		"obj": obj,
		"rarity": picked_rarity,
		"is_new": is_new,
		"cash": cash,
		"ash": ash_gain,
		"note": note_found,
		"match3": final_match3,
		"seal_broken": seal_broken,
		"golden": final_golden,
		"token": got_token,
	}
	AudioSynth.play_open(picked_rarity)
	if picked_rarity in ["keter", "thaumiel", "redacted"]:
		screen_fx.emit(6.5 if picked_rarity == "redacted" else 4.0, Palette.RARITY_COLOR[picked_rarity])
	else:
		screen_fx.emit(2.0, Palette.WHITE)
	parcel_opened.emit(res)
	state_changed.emit()
	return res

func process_shred_item(from_auto: bool = false) -> float:
	if int(data["shred_queue"]) <= 0:
		return 0.0
	if pending_gold_receipts > 0 and not active_audit.is_empty() and active_audit["id"] == "kkt_audit":
		if from_auto:
			return 0.0
		pending_gold_receipts = maxi(0, pending_gold_receipts - 1)
		apply_fine(0.05)
		return 0.0
	var batch: int = mini(int(data["shred_queue"]), maxi(1, int(stats.get("shred_batch", 1.0))))
	data["shred_queue"] = maxi(0, int(data["shred_queue"]) - batch)
	var tier_scale: float = 1.0 + float(int(data["selected_tier"])) * 1.45
	var syn: Dictionary = get_krsk_synergy()
	var buff_m: float = 2.5 if (active_buffs.has("hot") or active_buffs.has("veil")) else 1.0
	var heat_now: float = float(data["shred_heat"])
	var hot_zone_m: float = 1.5 if (heat_now >= 55.0 and heat_now < 99.0) else 1.0
	var gain: float = round((4.0 + tier_scale * 5.0) * float(batch) * float(stats["ash_mult"]) * float(syn["ash"]) * buff_m * hot_zone_m)
	add_ash(gain)
	if not (data["notes"] as Array).has("n04") and float(data["ash"]) >= 18.0:
		_grant_story_note("n04")
	if is_krsk_unlocked() and float(stats["shred_mist"]) > 0.0:
		add_mist(0.6 * float(batch) * float(stats["shred_mist"]))
	var heat_add: float = (14.0 if (not active_audit.is_empty() and active_audit["id"] == "clip_jam") else 7.5) * (0.65 + 0.35 * float(batch))
	heat_add *= (1.0 - float(stats["shred_cool"])) * float(stats.get("shred_heat_mult", 1.0))
	if active_buffs.has("hot"):
		heat_add *= 0.65
	data["shred_heat"] = clampf(heat_now + heat_add, 0.0, 100.0)
	if float(data["shred_heat"]) >= 100.0:
		shred_jam_clicks = 3
		AudioSynth.play("jam", 1.0, -3.0)
	else:
		AudioSynth.play("shred", _rng.randf_range(0.9, 1.15), -9.0)
	state_changed.emit()
	return gain

func slam_unjam() -> float:
	if shred_jam_clicks <= 0:
		return 0.0
	shred_jam_clicks -= 1
	AudioSynth.play("stamp", 1.0 + (3 - shred_jam_clicks) * 0.14, -4.0)
	screen_fx.emit(3.0, Palette.BURN)
	if shred_jam_clicks <= 0:
		data["shred_heat"] = 18.0
		var tier_scale: float = 1.0 + float(int(data["selected_tier"])) * 2.2
		var jam_m: float = 1.0 + float(stats["jam_bonus"])
		if not active_audit.is_empty() and active_audit["id"] == "clip_jam":
			jam_m *= 2.0
		var burst: float = round((30.0 + tier_scale * 22.0) * float(stats["ash_mult"]) * jam_m)
		add_ash(burst)
		AudioSynth.play("unjam", 1.0, -3.0)
		screen_fx.emit(5.0, Palette.TOXIC)
		toast_posted.emit(Loc.tf("shred_unjammed", [int(burst)]), Palette.TOXIC)
		state_changed.emit()
		return burst
	state_changed.emit()
	return 0.0

func stamp_action() -> void:
	if not active_audit.is_empty() and active_audit["id"] == "curator_eye" and bool(active_audit["curator_open"]):
		AudioSynth.play("stamp", 1.0, -4.0)
		screen_fx.emit(3.0, Palette.GOLD)
		active_audit["curator_open"] = false
		active_audit["curator_cd"] = _rng.randf_range(6.0, 8.5)
		var bonus: float = round((45.0 + float(data["opened_count"]) * 4.0) * float(stats["ash_mult"]))
		add_ash(bonus)
		toast_posted.emit(Loc.tf("audit_curator_ok", [Palette.fmt_num(bonus)]), Palette.TOXIC)
		state_changed.emit()
		return
	if pending_gold_receipts > 0:
		AudioSynth.play("stamp", 1.0, -4.0)
		screen_fx.emit(3.0, Palette.GOLD)
		pending_gold_receipts -= 1
		var reward: float = round(40.0 * (1.0 + int(data["selected_tier"]) * 2.5) * float(stats["cash_mult"]))
		add_tugriki(reward)
		toast_posted.emit("+%s₮!" % Palette.fmt_num(reward), Palette.GOLD)
		state_changed.emit()
		return
	if shred_jam_clicks > 0:
		slam_unjam()
		return
	AudioSynth.play("stamp_idle", 1.0, -10.0)

func spin_slot_cost() -> float:
	var base: float = maxf(250.0, round(float(data["lifetime_tugriki"]) * 0.035))
	base = minf(base, 85000.0)
	return round(base * (1.0 - float(stats["slot_cost_cut"])))

func _roll_slot_weighted() -> int:
	var luck: float = float(stats.get("slot_luck", 0.0))
	var w: Array = [24.0, 22.0, 16.0, 14.0, 12.0, 7.0 + luck * 14.0]
	var total: float = 0.0
	for v in w:
		total += float(v)
	var r: float = _rng.randf() * total
	for i in range(w.size()):
		r -= float(w[i])
		if r <= 0.0:
			return i
	return 0

# --- Atomic Slot 777 Transaction (S3) ---
func commit_slot_spin(use_token: bool, high_roller: bool = false) -> Dictionary:
	if not is_slot_unlocked() or is_paused():
		return {"ok": false, "reason": "locked_or_paused"}
	var tok_cost: int = 2 if high_roller else 1
	var cost_mult: float = 3.0 if high_roller else 1.0
	var locked_bet: float = spin_slot_cost() * cost_mult
	if use_token:
		if int(data["tokens_777"]) < tok_cost:
			AudioSynth.play("error", 1.0, -7.0)
			return {"ok": false, "reason": "no_tokens"}
		data["tokens_777"] = int(data["tokens_777"]) - tok_cost
	else:
		if float(data["tugriki"]) < locked_bet:
			AudioSynth.play("error", 1.0, -7.0)
			return {"ok": false, "reason": "no_cash"}
		data["tugriki"] = float(data["tugriki"]) - locked_bet
	var reels: Array = [_roll_slot_weighted(), _roll_slot_weighted(), _roll_slot_weighted()]
	if int(reels[0]) == int(reels[1]) and _rng.randf() < (0.08 + float(stats.get("slot_luck", 0.0)) * 0.14):
		reels[2] = reels[0]
	_spin_receipt_seq += 1
	var res: Dictionary = resolve_slot_spin(reels, locked_bet, high_roller)
	save_now()
	return {
		"ok": true,
		"reels": reels,
		"bet": locked_bet,
		"outcome": String(res["outcome"]),
		"msg": String(res["msg"]),
		"receipt_id": _spin_receipt_seq,
	}

func resolve_slot_spin(reels: Array, locked_bet: float = -1.0, high_roller: bool = false) -> Dictionary:
	var bet: float = locked_bet if locked_bet > 0.0 else spin_slot_cost()
	if high_roller and locked_bet <= 0.0:
		bet = bet * 3.0
	data["slot_spins"] = int(data["slot_spins"]) + 1
	var dur_mult: float = (1.0 + float(stats["slot_dur"])) * (1.75 if high_roller else 1.0)
	var res_mult: float = 2.5 if high_roller else 1.0
	var syn: Dictionary = get_krsk_synergy()
	var s0: int = int(reels[0])
	var s1: int = int(reels[1])
	var s2: int = int(reels[2])
	var outcome: String = "lose"
	var msg: String = Loc.t("slot_lose")
	if s0 == s1 and s1 == s2:
		if s0 == 5:
			outcome = "jackpot"
			data["slot_jackpots"] = int(data["slot_jackpots"]) + 1
			active_buffs["veil"] = 26.0 * dur_mult
			add_tugriki(round(bet * 18.0))
			add_ash(round(220.0 * (1.0 + int(data["selected_tier"]) * 0.8) * float(stats["ash_mult"]) * float(syn["slot"]) * res_mult))
			AudioSynth.play("slot_jackpot", 1.0, -2.0)
			screen_fx.emit(9.0, Palette.GOLD)
			msg = Loc.t("slot_jackpot")
		elif s0 == 0:
			outcome = "triple"
			var win_c: float = round(bet * 10.5)
			add_tugriki(win_c)
			msg = "+%s₮!" % Palette.fmt_num(win_c)
			AudioSynth.play("slot_win", 1.0, -3.0)
		elif s0 == 1:
			outcome = "triple"
			var g: float = round(140.0 * (1.0 + int(data["selected_tier"])) * float(stats["ash_mult"]) * float(syn["slot"]) * res_mult)
			add_ash(g)
			msg = "+%s♦!" % Palette.fmt_num(g)
			AudioSynth.play("slot_win", 1.0, -3.0)
		elif s0 == 2:
			outcome = "triple"
			active_buffs["hot"] = 30.0 * dur_mult
			msg = Loc.tf("slot_buff_hot", [int(30.0 * dur_mult)])
			AudioSynth.play("slot_win", 1.05, -3.0)
		elif s0 == 3:
			outcome = "triple"
			active_buffs["magnet"] = 32.0 * dur_mult
			msg = Loc.tf("slot_buff_magnet", [int(32.0 * dur_mult)])
			AudioSynth.play("slot_win", 1.1, -3.0)
		else:
			outcome = "triple"
			if is_krsk_unlocked():
				var mg: float = round(12.0 * float(stats["mist_mult"]) * res_mult)
				add_mist(mg)
				msg = "+%s≈!" % Palette.fmt_num(mg)
			else:
				active_buffs["surge"] = 28.0 * dur_mult
				msg = Loc.tf("slot_buff_surge", [int(28.0 * dur_mult)])
			AudioSynth.play("slot_win", 1.15, -3.0)
	elif s0 == s1 or s1 == s2 or s0 == s2:
		outcome = "pair"
		var match_sym: int = s0 if (s0 == s1 or s0 == s2) else s1
		if match_sym == 0:
			add_tugriki(round(bet * 2.55))
		elif match_sym == 1:
			add_ash(round(45.0 * (1.0 + int(data["selected_tier"])) * float(stats["ash_mult"]) * res_mult))
		elif match_sym == 2:
			active_buffs["hot"] = 14.0 * dur_mult
		elif match_sym == 3:
			active_buffs["magnet"] = 15.0 * dur_mult
		elif match_sym == 4 and is_krsk_unlocked():
			add_mist(round(4.0 * float(stats["mist_mult"]) * res_mult))
		else:
			active_buffs["surge"] = 14.0 * dur_mult
		AudioSynth.play("slot_win", 0.92, -5.0)
		msg = Loc.t("slot_win_pair")
	else:
		AudioSynth.play("error", 0.85, -8.0)
	state_changed.emit()
	return {"outcome": outcome, "msg": msg}

func krsk_vent() -> void:
	if not is_krsk_unlocked():
		return
	data["krsk_pressure"] = maxf(0.0, float(data["krsk_pressure"]) - 35.0)
	AudioSynth.play("vent", 1.0, -5.0)
	state_changed.emit()

func krsk_condense() -> float:
	if not is_krsk_unlocked():
		return 0.0
	var p: float = float(data["krsk_pressure"])
	if p < 15.0:
		AudioSynth.play("error", 1.0, -9.0)
		return 0.0
	var redline: bool = p >= 75.0
	var gain: float = round((2.5 + p * 0.16) * (1.0 + int(data["krsk_comp_lv"]) * 0.45) * float(stats["mist_mult"]) * (1.25 if redline else 1.0))
	data["krsk_pressure"] = maxf(0.0, p - 18.0)
	add_mist(gain)
	_grant_story_note("n14")
	if redline:
		active_buffs["krsk_surge"] = 15.0
		AudioSynth.play("krsk_surge", 1.0, -6.0)
		screen_fx.emit(4.5, Palette.AMBER)
		toast_posted.emit(Loc.t("toast_krsk_surge"), Palette.AMBER)
	else:
		AudioSynth.play("open_thaumiel", 1.1, -6.0)
		screen_fx.emit(2.5, Palette.CYAN)
	state_changed.emit()
	return gain

func krsk_upgrade_cost(kind: String) -> float:
	match kind:
		"comp": return round(1800000.0 * pow(2.3, float(int(data["krsk_comp_lv"]))))
		"valve": return round(480.0 * pow(2.4, float(int(data["krsk_valve_lv"]))))
		"sync": return round(14.0 * pow(2.25, float(int(data["krsk_sync_lv"]))))
	return 999999.0

func krsk_buy(kind: String) -> bool:
	var cost: float = krsk_upgrade_cost(kind)
	if kind == "comp" and float(data["tugriki"]) >= cost:
		data["tugriki"] = float(data["tugriki"]) - cost
		data["krsk_comp_lv"] = int(data["krsk_comp_lv"]) + 1
	elif kind == "valve" and float(data["ash"]) >= cost:
		data["ash"] = float(data["ash"]) - cost
		data["krsk_valve_lv"] = int(data["krsk_valve_lv"]) + 1
	elif kind == "sync" and float(data["mist"]) >= cost:
		data["mist"] = float(data["mist"]) - cost
		data["krsk_sync_lv"] = int(data["krsk_sync_lv"]) + 1
	else:
		AudioSynth.play("error", 1.0, -8.0)
		return false
	AudioSynth.play("buy", 1.05, -4.0)
	save_now()
	state_changed.emit()
	return true

func choose_ending(ending_id: String) -> void:
	data["ending_seen"] = ending_id
	var unlocked: Array = data["endings_unlocked"]
	if ending_id in ["a", "b"] and not unlocked.has(ending_id):
		unlocked.append(ending_id)
	if not (data["catalog"] as Dictionary).has("dym_001"):
		data["catalog"]["dym_001"] = 1
	_grant_story_note("n18")
	recalc_stats()
	AudioSynth.play("ending", 1.0, -2.0)
	save_now()
	ending_triggered.emit(ending_id)
	state_changed.emit()

func trigger_prestige() -> void:
	SaveManager.backup_current_save()
	var keep_cat: Dictionary = (data["catalog"] as Dictionary).duplicate(true)
	var keep_notes: Array = (data["notes"] as Array).duplicate(true)
	var keep_read: Array = (data.get("read_notes", []) as Array).duplicate(true)
	var keep_endings: Array = (data.get("endings_unlocked", []) as Array).duplicate(true)
	var keep_time: float = float(data["total_playtime"])
	var next_p: int = int(data["prestige"]) + 1
	data = SaveManager.default_data()
	data["catalog"] = keep_cat
	data["notes"] = keep_notes
	data["read_notes"] = keep_read
	data["endings_unlocked"] = keep_endings
	data["total_playtime"] = keep_time
	data["cycle_playtime"] = 0.0
	data["prestige"] = next_p
	data["tokens_777"] = 4 if keep_endings.has("b") else 2
	active_buffs.clear()
	active_audit.clear()
	pending_perk_choices.clear()
	current_parcel.clear()
	pending_gold_receipts = 0
	unread_notes = get_unread_notes_count()
	shred_jam_clicks = 0
	shred_progress = 0.0
	combo = 1.0
	combo_timer = 0.0
	combo_paused = false
	save_locked = false
	clear_pause_reasons()
	recalc_stats()
	save_now()
	AudioSynth.play("slot_jackpot", 1.0, -3.0)
	run_replaced.emit()
	state_changed.emit()

func toggle_lang() -> void:
	var nl: String = "en" if Loc.lang == "ru" else "ru"
	Loc.set_lang(nl)
	settings["lang"] = nl
	data["lang"] = nl
	SaveManager.write_settings(settings)
	save_now()
	lang_changed.emit()
	settings_changed.emit()
	state_changed.emit()

func toggle_mute() -> void:
	AudioSynth.muted = not AudioSynth.muted
	settings["muted"] = AudioSynth.muted
	data["muted"] = AudioSynth.muted
	SaveManager.write_settings(settings)
	settings_changed.emit()
	state_changed.emit()

func save_now(force: bool = false) -> bool:
	if save_locked and not force:
		last_save_ok = false
		save_status_changed.emit(false, Loc.t("set_save_locked"))
		return false
	_sync_volatile_to_data()
	var ok: bool = SaveManager.write_save(data)
	last_save_ok = ok
	save_status_changed.emit(ok, Loc.t("set_saved") if ok else Loc.t("set_save_failed"))
	return ok

func try_recover_backup() -> bool:
	var loaded: Dictionary = SaveManager.load_save_detailed()
	if String(loaded["status"]) in ["ok", "recovered_backup"]:
		load_status = String(loaded["status"])
		save_locked = false
		data = loaded["data"]
		_restore_volatile_from_data()
		recalc_stats()
		run_replaced.emit()
		state_changed.emit()
		return true
	return false

func export_save() -> String:
	_sync_volatile_to_data()
	return SaveManager.export_json(data)

func get_current_summary() -> Dictionary:
	return {
		"shift": int(data.get("shift", 1)),
		"tugriki": float(data.get("tugriki", 0.0)),
		"lifetime_tugriki": float(data.get("lifetime_tugriki", 0.0)),
		"opened": int(data.get("opened_count", 0)),
		"catalog_count": (data.get("catalog", {}) as Dictionary).size(),
		"notes_count": (data.get("notes", []) as Array).size(),
		"prestige": int(data.get("prestige", 0)),
	}

func preview_import(raw: String) -> Dictionary:
	var parsed: Dictionary = SaveManager.parse_save_candidate(raw)
	parsed["current"] = get_current_summary()
	return parsed

func import_save(raw: String) -> bool:
	var parsed: Dictionary = SaveManager.parse_save_candidate(raw)
	if not bool(parsed["ok"]):
		return false
	var candidate: Dictionary = parsed["data"]
	# Backup current valid save AND verify writing candidate BEFORE mutating live state (S1)
	SaveManager.backup_current_save()
	if not SaveManager.write_save(candidate):
		last_save_ok = false
		save_status_changed.emit(false, Loc.t("set_save_failed"))
		return false
	save_locked = false
	load_status = "ok"
	last_save_ok = true
	data = candidate
	_autosave_cd = 15.0
	_restore_volatile_from_data()
	combo = 1.0
	combo_timer = 0.0
	combo_paused = false
	if candidate.has("lang"):
		settings["lang"] = String(candidate["lang"])
		Loc.set_lang(String(settings["lang"]))
	if candidate.has("muted"):
		settings["muted"] = bool(candidate["muted"])
		AudioSynth.muted = bool(settings["muted"])
	if candidate.has("sfx_volume"):
		settings["sfx_volume"] = float(candidate["sfx_volume"])
		AudioSynth.sfx_volume = float(settings["sfx_volume"])
	SaveManager.write_settings(settings)
	clear_pause_reasons()
	recalc_stats()
	run_replaced.emit()
	lang_changed.emit()
	settings_changed.emit()
	state_changed.emit()
	return true

func wipe_all() -> void:
	SaveManager.backup_current_save()
	SaveManager.wipe_save()
	data = SaveManager.default_data()
	# Preserve user settings across save wipe (S5, Z4)
	data["lang"] = String(settings.get("lang", "ru"))
	data["muted"] = bool(settings.get("muted", false))
	data["sfx_volume"] = float(settings.get("sfx_volume", 0.75))
	Loc.set_lang(String(settings.get("lang", "ru")))
	AudioSynth.muted = bool(settings.get("muted", false))
	AudioSynth.sfx_volume = float(settings.get("sfx_volume", 0.75))
	save_locked = false
	load_status = "new"
	clear_pause_reasons()
	active_buffs.clear()
	active_audit.clear()
	pending_perk_choices.clear()
	current_parcel.clear()
	pending_gold_receipts = 0
	unread_notes = 0
	shred_jam_clicks = 0
	shred_progress = 0.0
	combo = 1.0
	combo_timer = 0.0
	combo_paused = false
	recalc_stats()
	run_replaced.emit()
	state_changed.emit()

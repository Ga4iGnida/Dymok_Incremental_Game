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
signal auto_dup_logged(line: String)
signal auto_dup_batch(count: int, cash: float, ash: float)
signal story_beat_triggered(beat: Dictionary)
signal shred_auto_ticked(gain: float)
signal coax_knocked

var data: Dictionary = {}
var settings: Dictionary = {}
var stats: Dictionary = {}
var active_buffs: Dictionary = {} # "surge" | "hot" | "magnet" | "veil" | "krsk_surge" -> seconds left
var active_audit: Dictionary = {} # {"id", "name_ru", "name_en", "left", "dur", "curator_open", "curator_cd", "fines", "ok_actions"}
var current_parcel: Dictionary = {} # Pre-rolled parcel identity (A3 + S4)
var combo: float = 1.0
var combo_timer: float = 0.0
var combo_paused: bool = false
var shred_jam_clicks: int = 0
var shred_progress: float = 0.0
var pending_gold_receipts: int = 0
var pending_perk_choices: Array = []
var last_audit_result: Dictionary = {}
var parcel_sync_hook: Callable = Callable()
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
var _auto_dup_cd: float = 4.2
var _last_mist_notify_bucket: int = -1
var _spin_receipt_seq: int = 0
var last_ending_delta: Dictionary = {"obj": 0, "note": 0}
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
	AudioSynth.music_volume = float(settings.get("music_volume", 0.55))
	AudioSynth.ambient_volume = float(settings.get("ambient_volume", 0.60))
	AudioSynth.apply_volumes()
	Palette.font_scale = float(settings.get("ui_scale", 1.0))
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
	if parcel_sync_hook.is_valid():
		parcel_sync_hook.call()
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

func set_sfx_volume(v: float, persist: bool = true) -> void:
	var clamped: float = clampf(v, 0.0, 1.0)
	settings["sfx_volume"] = clamped
	data["sfx_volume"] = clamped
	AudioSynth.sfx_volume = clamped
	AudioSynth.apply_volumes()
	if persist:
		SaveManager.write_settings(settings)
		settings_changed.emit()

func set_music_volume(v: float, persist: bool = true) -> void:
	var clamped: float = clampf(v, 0.0, 1.0)
	settings["music_volume"] = clamped
	AudioSynth.music_volume = clamped
	AudioSynth.apply_volumes()
	if persist:
		SaveManager.write_settings(settings)
		settings_changed.emit()

func set_ambient_volume(v: float, persist: bool = true) -> void:
	var clamped: float = clampf(v, 0.0, 1.0)
	settings["ambient_volume"] = clamped
	AudioSynth.ambient_volume = clamped
	AudioSynth.apply_volumes()
	if persist:
		SaveManager.write_settings(settings)
		settings_changed.emit()

func set_ui_scale(v: float) -> void:
	var snapped: float = 1.5 if v >= 1.4 else (1.25 if v >= 1.15 else 1.0)
	settings["ui_scale"] = snapped
	Palette.font_scale = snapped
	SaveManager.write_settings(settings)
	settings_changed.emit()
	lang_changed.emit()
	state_changed.emit()

func trigger_story_beat(beat_id: String) -> bool:
	var seen: Array = data.get("seen_beats", [])
	if seen.has(beat_id):
		return false
	var b: Dictionary = DataRegistry.get_story_beat(beat_id)
	if b.is_empty():
		return false
	seen.append(beat_id)
	data["seen_beats"] = seen
	story_beat_triggered.emit(b)
	return true

func use_exhaust_fan() -> int:
	if active_audit.is_empty() or String(active_audit.get("id", "")) != "smoke_leak":
		return 0
	active_audit["smoke_cleared"] = int(active_audit.get("smoke_cleared", 0)) + 1
	active_audit["ok_actions"] = int(active_audit.get("ok_actions", 0)) + 1
	AudioSynth.play("vent", 1.15, -5.0)
	toast_posted.emit(Loc.t("fan_cleared_toast"), Palette.CYAN)
	state_changed.emit()
	return int(active_audit["smoke_cleared"])

func writeoff_gold_receipt() -> bool:
	if pending_gold_receipts <= 0:
		return false
	pending_gold_receipts = maxi(0, pending_gold_receipts - 1)
	_enqueue_scrap(int(data.get("selected_tier", 0)), 1)
	AudioSynth.play("stamp_idle", 1.0, -6.0)
	toast_posted.emit(Loc.t("kkt_writeoff_toast"), Palette.PAPER_LT)
	state_changed.emit()
	return true

func pull_paperclip_safe() -> bool:
	if active_audit.is_empty() or String(active_audit.get("id", "")) != "clip_jam":
		return false
	if bool(active_audit.get("clip_pulled", false)):
		return false
	active_audit["clip_pulled"] = true
	active_audit["ok_actions"] = int(active_audit.get("ok_actions", 0)) + 1
	data["shred_heat"] = maxf(0.0, float(data.get("shred_heat", 0.0)) - 20.0)
	AudioSynth.play("latch", 1.1, -5.0)
	toast_posted.emit(Loc.t("clip_pulled_toast"), Palette.TOXIC)
	state_changed.emit()
	return true

func has_ending(which: String) -> bool:
	return (data.get("endings_unlocked", []) as Array).has(which)

func get_helper_mode() -> String:
	return String(data.get("helper_mode", "auto_dups"))

func toggle_helper_mode() -> void:
	data["helper_mode"] = "preserve_seals" if get_helper_mode() == "auto_dups" else "auto_dups"
	state_changed.emit()

func _process(delta: float) -> void:
	if not in_game or is_paused():
		return
	step_simulation(delta)

# T3: FPS-invariant simulation step using deterministic <=0.05s sub-steps
func step_simulation(delta: float) -> void:
	var rem: float = minf(maxf(0.0, delta), 0.25)
	while rem > 0.0001:
		var dt: float = minf(rem, 0.05)
		rem -= dt
		_step_once(dt)

func _step_once(dt: float) -> void:
	data["total_playtime"] = float(data["total_playtime"]) + dt
	data["cycle_playtime"] = float(data.get("cycle_playtime", 0.0)) + dt
	if not combo_paused and combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - dt)
		if combo_timer == 0.0:
			combo = 1.0
	var buff_dirty: bool = false
	for k in active_buffs.keys().duplicate():
		active_buffs[k] = maxf(0.0, float(active_buffs[k]) - dt)
		if float(active_buffs[k]) <= 0.0:
			active_buffs.erase(k)
			buff_dirty = true
	data["shift_time"] = float(data["shift_time"]) + dt
	if float(data["shift_time"]) >= DataRegistry.SHIFT_DURATION:
		_complete_shift()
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
					active_audit["curator_cd"] = 6.5 if is_reduced_motion() else 4.2
					AudioSynth.play("audit", 1.15, -6.0)
					toast_posted.emit(Loc.t("audit_curator_open"), Palette.RED_LT)
		if float(active_audit["left"]) <= 0.0:
			_finish_audit()
	# KRSK passive duct (G8: notify UI when affordable threshold crossed!)
	if is_krsk_unlocked():
		_step_krsk(dt)
		var mist_b: int = int(floor(float(data.get("mist", 0.0))))
		if mist_b != _last_mist_notify_bucket:
			_last_mist_notify_bucket = mist_b
			if float(data["mist"]) >= krsk_upgrade_cost("sync"):
				buff_dirty = true
	_step_shredder(dt)
	# Bulk Duplicate Belt for routine duplicates (G1, G9, G10, B1/B5)
	var has_crew: bool = int(stats.get("beetle", 0.0)) > 0 or int(stats.get("intern", 0.0)) > 0
	if has_crew and get_helper_mode() == "auto_dups":
		_auto_dup_cd -= dt * float(stats.get("helper_spd", 1.0))
		if _auto_dup_cd <= 0.0:
			_auto_dup_cd = 2.4
			_process_auto_dup()
	_autosave_cd -= dt
	if _autosave_cd <= 0.0:
		_autosave_cd = 15.0
		save_now()
	if buff_dirty:
		state_changed.emit()

func _step_shredder(dt: float) -> void:
	var cooling: float = 9.5 + float(stats.get("cyclone", 0.0)) * 5.0
	if shred_jam_clicks <= 0:
		data["shred_heat"] = maxf(0.0, float(data.get("shred_heat", 0.0)) - cooling * dt)
		if bool(data.get("shred_auto", true)) and int(data.get("shred_queue", 0)) > 0:
			var speed: float = float(stats.get("shred_speed", 1.0))
			if active_buffs.has("hot") or active_buffs.has("veil"):
				speed *= 2.0
			shred_progress += dt * (0.45 * speed)
			if shred_progress >= 1.0:
				shred_progress -= 1.0
				var g: float = process_shred_item(true)
				if g > 0.0:
					shred_auto_ticked.emit(g)

func _process_auto_dup() -> void:
	# Never silently eat a new discovery, clue, or story note — bulk-belt ONLY known routine duplicates!
	var t: int = int(data.get("selected_tier", 0))
	var pdef: Dictionary = DataRegistry.get_parcel(t)
	var cat: Dictionary = data.get("catalog", {})
	var seen_pool: Array = []
	for o in DataRegistry.OBJECTS:
		var oid: String = String(o["id"])
		var allow_high: bool = int(data.get("selected_tier", 0)) >= 3 and String(o["rarity"]) in ["keter", "thaumiel"]
		if oid != "dym_001" and not bool(o.get("clue", false)) and cat.has(oid) and (String(o["rarity"]) in ["safe", "euclid"] or allow_high):
			seen_pool.append(o)
	if seen_pool.is_empty():
		return
	var crew_sum: int = int(stats.get("beetle", 0.0)) + int(stats.get("intern", 0.0))
	var batch_n: int = clampi(1 + int(crew_sum / 2), 1, 8 if crew_sum >= 6 else 6)
	var syn: Dictionary = get_krsk_synergy()
	var total_cash: float = 0.0
	var total_ash: float = 0.0
	for _b in range(batch_n):
		var obj: Dictionary = seen_pool[_rng.randi_range(0, seen_pool.size() - 1)]
		var cash: float = round(float(pdef["base_cash"]) * pow(maxf(1.0, float(obj["val"])), 0.45) * float(stats["cash_mult"]) * float(syn["cash"]) * (1.0 + float(stats["dup_pct"])))
		var ash_gain: float = round(float(pdef["base_ash"]) * pow(maxf(1.0, float(obj["ash"])), 0.45) * 0.30 * float(stats["ash_mult"]) * float(syn["ash"]))
		total_cash += cash
		total_ash += ash_gain
		cat[obj["id"]] = int(cat.get(obj["id"], 0)) + 1
	add_tugriki(total_cash)
	add_ash(total_ash)
	data["opened_count"] = int(data["opened_count"]) + batch_n
	data["auto_opened_count"] = int(data.get("auto_opened_count", 0)) + batch_n
	_enqueue_scrap(t, batch_n)
	var line: String = Loc.tf("belt_dup_line", [batch_n, Palette.fmt_num(total_cash), Palette.fmt_num(total_ash)])
	auto_dup_logged.emit(line)
	auto_dup_batch.emit(batch_n, total_cash, total_ash)
	state_changed.emit()

func _enqueue_scrap(tier: int, count: int) -> void:
	if count <= 0:
		return
	var t_clamped: int = clampi(tier, 0, 5)
	var batches: Dictionary = data.get("shred_batches", {})
	var key: String = str(t_clamped)
	batches[key] = mini(999, int(batches.get(key, 0)) + count)
	data["shred_batches"] = batches
	var total: int = 0
	for k in batches.keys():
		total += int(batches[k])
	data["shred_queue"] = mini(999, total)

func _peek_scrap_batch(max_count: int) -> Dictionary:
	var batches: Dictionary = data.get("shred_batches", {})
	var taken: int = 0
	var tier_sum: float = 0.0
	var keys: Array = batches.keys()
	keys.sort()
	for k in keys:
		if taken >= max_count:
			break
		var avail: int = int(batches[k])
		if avail <= 0:
			continue
		var take_now: int = mini(avail, max_count - taken)
		taken += take_now
		tier_sum += float(int(String(k))) * float(take_now)
	if taken == 0 and int(data.get("shred_queue", 0)) > 0:
		var q_old: int = int(data["shred_queue"])
		taken = mini(q_old, max_count)
		tier_sum = float(int(data.get("selected_tier", 0))) * float(taken)
	return {"count": taken, "avg_tier": tier_sum / maxf(1.0, float(taken))}

func _calc_shred_ash(batch: int, avg_tier: float) -> float:
	if batch <= 0:
		return 0.0
	var tier_scale: float = 1.0 + avg_tier * 1.45
	var syn: Dictionary = get_krsk_synergy()
	var buff_m: float = 2.5 if (active_buffs.has("hot") or active_buffs.has("veil")) else 1.0
	var heat_now: float = float(data.get("shred_heat", 0.0))
	var hot_zone_m: float = 1.5 if (heat_now >= 55.0 and heat_now < 90.0) else 1.0
	return round((4.0 + tier_scale * 5.0) * float(batch) * float(stats.get("ash_mult", 1.0)) * float(syn["ash"]) * buff_m * hot_zone_m)

func _dequeue_scrap(max_count: int) -> Dictionary:
	var batches: Dictionary = data.get("shred_batches", {})
	var taken: int = 0
	var tier_sum: float = 0.0
	var keys: Array = batches.keys()
	keys.sort()
	# Pull oldest/lowest tier first so switching selected tier never inflates old scrap (G4)!
	for k in keys:
		if taken >= max_count:
			break
		var avail: int = int(batches[k])
		if avail <= 0:
			batches.erase(k)
			continue
		var take_now: int = mini(avail, max_count - taken)
		batches[k] = avail - take_now
		if int(batches[k]) <= 0:
			batches.erase(k)
		taken += take_now
		tier_sum += float(int(String(k))) * float(take_now)
	# Fallback for legacy saves that had shred_queue without shred_batches
	if taken == 0 and int(data.get("shred_queue", 0)) > 0:
		var q_old: int = int(data["shred_queue"])
		taken = mini(q_old, max_count)
		data["shred_queue"] = q_old - taken
		tier_sum = float(int(data.get("selected_tier", 0))) * float(taken)
		return {"count": taken, "avg_tier": tier_sum / maxf(1.0, float(taken))}
	data["shred_batches"] = batches
	var rem: int = 0
	for k in batches.keys():
		rem += int(batches[k])
	data["shred_queue"] = rem
	return {"count": taken, "avg_tier": tier_sum / maxf(1.0, float(taken))}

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
			"fines": 0,
			"ok_actions": 0,
		}
		if def["id"] == "kkt_audit":
			pending_gold_receipts = maxi(1, pending_gold_receipts + 1)
			var gt: Array = data.get("pending_gold_tiers", [])
			gt.append(int(data.get("selected_tier", 0)))
			data["pending_gold_tiers"] = gt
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

func _snapshot_live() -> Dictionary:
	_sync_volatile_to_data()
	return {
		"data": data.duplicate(true),
		"active_buffs": active_buffs.duplicate(true),
		"active_audit": active_audit.duplicate(true),
		"pending_perk_choices": pending_perk_choices.duplicate(true),
		"current_parcel": current_parcel.duplicate(true),
		"shred_jam_clicks": shred_jam_clicks,
		"shred_progress": shred_progress,
		"pending_gold_receipts": pending_gold_receipts,
		"combo": combo,
		"combo_timer": combo_timer,
		"last_ending_delta": last_ending_delta.duplicate(true),
		"spin_receipt_seq": _spin_receipt_seq,
	}

func _restore_snapshot(snap: Dictionary) -> void:
	data = (snap["data"] as Dictionary).duplicate(true)
	active_buffs = (snap["active_buffs"] as Dictionary).duplicate(true)
	active_audit = (snap["active_audit"] as Dictionary).duplicate(true)
	pending_perk_choices = (snap["pending_perk_choices"] as Array).duplicate(true)
	current_parcel = (snap["current_parcel"] as Dictionary).duplicate(true)
	shred_jam_clicks = int(snap["shred_jam_clicks"])
	shred_progress = float(snap["shred_progress"])
	pending_gold_receipts = int(snap["pending_gold_receipts"])
	combo = float(snap["combo"])
	combo_timer = float(snap["combo_timer"])
	last_ending_delta = (snap["last_ending_delta"] as Dictionary).duplicate(true)
	_spin_receipt_seq = int(snap["spin_receipt_seq"])
	unread_notes = get_unread_notes_count()
	recalc_stats()

func _finish_audit() -> void:
	var prev_id: String = String(active_audit.get("id", ""))
	var prev_ru: String = String(active_audit.get("name_ru", prev_id))
	var prev_en: String = String(active_audit.get("name_en", prev_id))
	var fines_hit: int = int(active_audit.get("fines", 0))
	var fine_total: float = float(active_audit.get("fine_total", 0.0))
	var ok_actions: int = int(active_audit.get("ok_actions", 0))
	var survived: bool = (fines_hit == 0)
	active_audit = {}
	# G11: leftover un-stamped KKT receipts revert cleanly to normal scrap without double-pay or surprise fines
	if prev_id == "kkt_audit" and pending_gold_receipts > 0:
		_enqueue_scrap(int(data.get("selected_tier", 0)), pending_gold_receipts)
		pending_gold_receipts = 0
		data["pending_gold_tiers"] = []
	if not survived:
		# P0 #1: Record explicit failure receipt with exact fine sum — NEVER emit empty perk draft!
		pending_perk_choices = []
		last_audit_result = {
			"id": prev_id,
			"name_ru": prev_ru,
			"name_en": prev_en,
			"survived": false,
			"fines": fines_hit,
			"fine_total": fine_total,
			"ok_actions": ok_actions,
		}
		toast_posted.emit(Loc.tf("audit_failed", [fines_hit]), Palette.RED_LT)
		save_now()
		audit_finished.emit(false, [])
		state_changed.emit()
		return
	var pool: Array = []
	var owned: Array = data["perks"]
	for p in DataRegistry.PERKS:
		if not owned.has(p["id"]):
			pool.append(p)
	# Deterministic Fisher-Yates shuffle using GameState._rng (not global shuffle!)
	for i in range(pool.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var choices: Array = pool.slice(0, mini(3, pool.size()))
	# Always fill remaining slots with canonical consumable defs so reload/import preserves them!
	for cid in DataRegistry.CONSUMABLE_PERK_IDS:
		if choices.size() >= 3:
			break
		choices.append(DataRegistry.get_consumable_perk_def(cid))
	pending_perk_choices = choices
	var active_clear: bool = ok_actions > 0
	if active_clear:
		var bonus_ash: float = round((35.0 + float(int(data.get("selected_tier", 0))) * 40.0) * float(stats.get("ash_mult", 1.0)))
		add_ash(bonus_ash)
	last_audit_result = {
		"id": prev_id,
		"name_ru": prev_ru,
		"name_en": prev_en,
		"survived": true,
		"active_clear": active_clear,
		"fines": 0,
		"fine_total": 0.0,
		"ok_actions": ok_actions,
	}
	save_now()
	AudioSynth.play("open_thaumiel", 1.0, -3.0)
	audit_finished.emit(true, choices.duplicate(true))
	state_changed.emit()

func pick_perk(perk_id: String) -> bool:
	# P0 #2: Strictly one-shot — only accept an id present in pending_perk_choices!
	var found: bool = false
	for ch in pending_perk_choices:
		if typeof(ch) == TYPE_DICTIONARY and String(ch.get("id", "")) == perk_id:
			found = true
			break
		elif typeof(ch) == TYPE_STRING and String(ch) == perk_id:
			found = true
			break
	if not found:
		return false
	var snap: Dictionary = _snapshot_live()
	if perk_id == "c_tokens":
		data["tokens_777"] = int(data.get("tokens_777", 0)) + 2
	elif perk_id == "c_ash":
		var burst: float = round((120.0 + float(int(data.get("selected_tier", 0))) * 180.0) * float(stats.get("ash_mult", 1.0)))
		add_ash(burst)
	elif perk_id == "c_surge":
		active_buffs["surge"] = maxf(float(active_buffs.get("surge", 0.0)), 35.0)
		active_buffs["hot"] = maxf(float(active_buffs.get("hot", 0.0)), 35.0)
	else:
		var owned: Array = data["perks"]
		if not owned.has(perk_id):
			owned.append(perk_id)
	pending_perk_choices = []
	recalc_stats()
	if not save_now():
		_restore_snapshot(snap)
		return false
	if perk_id == "c_tokens":
		toast_posted.emit("+2 777!", Palette.GOLD)
	elif perk_id == "c_ash":
		var burst_msg: float = round((120.0 + float(int(data.get("selected_tier", 0))) * 180.0) * float(stats.get("ash_mult", 1.0)))
		toast_posted.emit("+%s♦!" % Palette.fmt_num(burst_msg), Palette.TOXIC)
	elif perk_id == "c_surge":
		toast_posted.emit(Loc.t("toast_c_surge"), Palette.CYAN)
	AudioSynth.play("buy", 1.15, -3.0)
	state_changed.emit()
	return true

func _get_krsk_auto_threshold() -> float:
	var lv: int = int(data["tree"].get("k_auto_v", 0))
	if lv <= 0:
		return 999.0
	if lv == 1:
		return 88.0
	if lv == 2:
		return 82.0
	return 76.0

func _step_krsk(dt: float) -> void:
	var p: float = float(data["krsk_pressure"])
	var comp: int = int(data["krsk_comp_lv"])
	var valve: int = int(data["krsk_valve_lv"])
	var p_rate: float = (1.9 + comp * 0.35) * maxf(0.25, 1.0 - float(stats["krsk_slow"]) - valve * 0.12)
	p = clampf(p + p_rate * dt, 0.0, 100.0)
	var auto_thr: float = _get_krsk_auto_threshold()
	if p >= auto_thr:
		p = maxf(0.0, p - 45.0)
		var auto_bonus_mist: float = float(int(data["tree"].get("k_auto_v", 0))) * 2.5 * float(stats["mist_mult"])
		add_mist(auto_bonus_mist)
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
	var pressure_bonus: float = 1.0 + (p / 100.0) * 0.85 + (0.35 if (p >= 75.0 and p < 95.0) else 0.0)
	var chain_m: float = 1.75 if float(stats.get("kp_chain", 0.0)) > 0.0 else 1.0
	return base * pressure_bonus * float(stats["mist_mult"]) * chain_m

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

func get_krsk_condense_preview() -> Dictionary:
	var p: float = float(data.get("krsk_pressure", 0.0))
	var can_c: bool = is_krsk_unlocked() and p >= 15.0
	var in_red: bool = (p >= 75.0 and p < 95.0)
	var in_danger: bool = (p >= 95.0)
	var chain_m: float = 1.75 if float(stats.get("kp_chain", 0.0)) > 0.0 else 1.0
	var est: float = round((2.5 + p * 0.16) * (1.0 + int(data.get("krsk_comp_lv", 0)) * 0.45) * float(stats.get("mist_mult", 1.0)) * chain_m * (1.25 if in_red else 1.0))
	return {
		"can_condense": can_c,
		"est_mist": est if can_c else 0.0,
		"in_redline": in_red,
		"in_danger": in_danger,
		"need_more": maxi(0, int(ceil(15.0 - p))),
	}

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

func get_node_effect_preview(node_id: String) -> String:
	var def: Dictionary = DataRegistry.get_node_def(node_id)
	if def.is_empty():
		return ""
	var lv: int = int(data["tree"].get(node_id, 0))
	if lv >= int(def["max_lv"]):
		return Loc.t("tree_maxed")
	var eff: Dictionary = def["eff"]
	if eff.has("radius"):
		return Loc.tf("tree_preview_fmt", ["%.1f" % float(stats["radius"]), "%.1f" % (float(stats["radius"]) + float(eff["radius"]))])
	if eff.has("power"):
		return Loc.tf("tree_preview_fmt", ["%d HP" % int(stats["power"]), "%d HP" % int(float(stats["power"]) + float(eff["power"]))])
	if eff.has("shred_cool"):
		if float(stats["shred_cool"]) >= 0.78:
			return Loc.t("tree_cap_reached")
		return Loc.tf("tree_preview_fmt", ["%d%%" % int(round(float(stats["shred_cool"]) * 100.0)), "%d%%" % int(round(minf(0.78, float(stats["shred_cool"]) + float(eff["shred_cool"])) * 100.0))])
	if eff.has("fine_cut"):
		if float(stats["fine_cut"]) >= 0.85:
			return Loc.t("tree_cap_reached")
		return Loc.tf("tree_preview_fmt", ["%d%%" % int(round(float(stats["fine_cut"]) * 100.0)), "%d%%" % int(round(minf(0.85, float(stats["fine_cut"]) + float(eff["fine_cut"])) * 100.0))])
	if eff.has("dup_pct"):
		return Loc.tf("tree_preview_fmt", ["+%d%%" % int(round(float(stats["dup_pct"]) * 100.0)), "+%d%%" % int(round((float(stats["dup_pct"]) + float(eff["dup_pct"])) * 100.0))])
	if eff.has("cash_pct"):
		return Loc.tf("tree_preview_fmt", ["+%d%%" % int(round(float(stats["cash_pct"]) * 100.0)), "+%d%%" % int(round((float(stats["cash_pct"]) + float(eff["cash_pct"])) * 100.0))])
	if eff.has("ash_pct"):
		return Loc.tf("tree_preview_fmt", ["+%d%%" % int(round(float(stats["ash_pct"]) * 100.0)), "+%d%%" % int(round((float(stats["ash_pct"]) + float(eff["ash_pct"])) * 100.0))])
	if eff.has("mist_pct"):
		return Loc.tf("tree_preview_fmt", ["+%d%%" % int(round(float(stats["mist_pct"]) * 100.0)), "+%d%%" % int(round((float(stats["mist_pct"]) + float(eff["mist_pct"])) * 100.0))])
	if eff.has("luck"):
		return Loc.tf("tree_preview_fmt", ["+%d%%" % int(round(float(stats["luck"]) * 100.0)), "+%d%%" % int(round((float(stats["luck"]) + float(eff["luck"])) * 100.0))])
	if eff.has("shred_batch"):
		return Loc.tf("tree_preview_fmt", ["×%d" % int(stats["shred_batch"]), "×%d" % (int(stats["shred_batch"]) + int(eff["shred_batch"]))])
	if eff.has("shred_speed"):
		return Loc.tf("tree_preview_fmt", ["%.2f×" % float(stats["shred_speed"]), "%.2f×" % (float(stats["shred_speed"]) + float(eff["shred_speed"]))])
	if eff.has("slot_cost_cut"):
		if float(stats["slot_cost_cut"]) >= 0.65:
			return Loc.t("tree_cap_reached")
		return Loc.tf("tree_preview_fmt", ["-%d%%" % int(round(float(stats["slot_cost_cut"]) * 100.0)), "-%d%%" % int(round(minf(0.65, float(stats["slot_cost_cut"]) + float(eff["slot_cost_cut"])) * 100.0))])
	if eff.has("open_cut"):
		if float(stats["open_cut"]) >= 0.20:
			return Loc.t("tree_cap_reached")
		return Loc.tf("tree_preview_fmt", ["-%d%%" % int(round(float(stats["open_cut"]) * 100.0)), "-%d%%" % int(round(minf(0.20, float(stats["open_cut"]) + float(eff["open_cut"])) * 100.0))])
	if eff.has("krsk_auto"):
		var cur_t: String = "OFF" if lv == 0 else ("%d%%" % int(_get_krsk_auto_threshold()))
		var nxt_t: String = "88%" if lv == 0 else ("82%" if lv == 1 else "76%")
		return Loc.tf("tree_preview_fmt", [cur_t, nxt_t])
	return ""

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

func add_tugriki(amount: float, count_turnover: bool = true) -> void:
	if amount <= 0.0:
		return
	var was_slot: bool = is_slot_unlocked()
	var was_krsk: bool = is_krsk_unlocked()
	data["tugriki"] = float(data["tugriki"]) + amount
	if count_turnover:
		data["lifetime_tugriki"] = float(data["lifetime_tugriki"]) + amount
	# B2: Auto-mark unlock nodes FREE when turnover threshold is crossed so no double-paying!
	if not was_slot and is_slot_unlocked():
		data["tree"]["unlock_slot"] = 1
		toast_posted.emit(Loc.t("toast_slot_unlocked"), Palette.GOLD)
		_grant_story_note("n09")
		trigger_story_beat("beat_777")
	if not was_krsk and is_krsk_unlocked():
		data["tree"]["unlock_krsk"] = 1
		toast_posted.emit(Loc.t("toast_krsk_unlocked"), Palette.CYAN)
		_grant_story_note("n13")
		trigger_story_beat("beat_krsk")
	if not (data["notes"] as Array).has("n17") and float(data["lifetime_tugriki"]) >= 20000000.0:
		_grant_story_note("n17")
	_check_protocol_ready()

func notify_station_visited(tab_id: String) -> void:
	if tab_id == "777" and is_slot_unlocked():
		trigger_story_beat("beat_777")
	elif tab_id == "krsk" and is_krsk_unlocked():
		trigger_story_beat("beat_krsk")

func _check_protocol_ready() -> void:
	# B3 + N1: Require BOTH 42M turnover AND Batch 6 (max_tier >= 5) before Vzlyotka knocks!
	if float(data.get("lifetime_tugriki", 0.0)) < DataRegistry.GOAL_CLEARANCE:
		return
	if int(stats.get("max_tier", 0)) < 5:
		return
	if int(data.get("protocol_stage", 0)) == 0 and not bool(data.get("vault_unlocked", false)):
		data["vault_ready_for_protocol"] = true
		data["protocol_stage"] = 1
		_grant_story_note("n17")
		if in_game:
			AudioSynth.play("coax_knock", 1.0, -2.0)
		toast_posted.emit(Loc.t("coax_knock_toast"), Palette.CYAN)
		coax_knocked.emit()
		state_changed.emit()

func answer_krsk_protocol() -> bool:
	# N1: Always-accessible co-op valve answer in KRSK (works at 0% pressure & 0 upgrades, no timer!)
	if not is_krsk_unlocked() or int(data.get("protocol_stage", 0)) != 1:
		return false
	var snap: Dictionary = _snapshot_live()
	data["protocol_stage"] = 2
	data["krsk_synced_once"] = true
	data["krsk_pressure"] = maxf(0.0, float(data.get("krsk_pressure", 0.0)) - 25.0)
	if not save_now():
		_restore_snapshot(snap)
		return false
	if in_game:
		AudioSynth.play("vent", 1.0, -4.0)
		AudioSynth.play("coax_knock", 1.15, -4.0)
	toast_posted.emit(Loc.t("krsk_sync_done"), Palette.CYAN)
	state_changed.emit()
	return true

func raise_crate_001() -> bool:
	if int(data.get("protocol_stage", 0)) != 2:
		return false
	var snap: Dictionary = _snapshot_live()
	data["protocol_stage"] = 3
	data["vault_unlocked"] = true
	data["vault_ready_for_protocol"] = true
	data["krsk_synced_once"] = true
	_grant_story_note("n16")
	trigger_story_beat("beat_001")
	if not save_now():
		_restore_snapshot(snap)
		return false
	AudioSynth.play("ending", 1.0, -2.0)
	toast_posted.emit(Loc.t("desk_vault_ready"), Palette.CYAN)
	vault_ready.emit()
	state_changed.emit()
	return true

func trigger_joint_protocol() -> bool:
	# Desk shortcut CANNOT bypass KRSK valve answer! Only raises Crate #001 after protocol_stage == 2.
	if int(data.get("protocol_stage", 0)) != 2:
		return false
	return raise_crate_001()

func reconcile_l_folder() -> bool:
	# N3: Reconcile Folder L.'s 33,087 RUB shortage (persists to Catalog & Ending A/B!)
	var first_time: bool = not bool(data.get("l_folder_reconciled", false))
	var bonus_c: float = round(float(DataRegistry.get_parcel(4)["base_cash"]) * 0.20 * float(stats.get("cash_mult", 1.0)))
	if first_time:
		data["l_folder_reconciled"] = true
		add_tugriki(bonus_c)
		toast_posted.emit(Loc.t("l_reconciled_toast"), Palette.GOLD)
		save_now()
	else:
		add_tugriki(bonus_c)
	state_changed.emit()
	return first_time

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
	# N5: Only flavor notes n06 & n11 enter the random pool; all story notes have strict causal triggers!
	var max_t: int = int(stats.get("max_tier", 0))
	match note_id:
		"n06":
			return max_t >= 1
		"n11":
			return max_t >= 2
	return false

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
	var note_num: int = int(note_id.substr(1)) if note_id.substr(1).is_valid_int() else (data["notes"] as Array).size()
	toast_posted.emit(Loc.tf("note_found", [note_num]), Palette.MAGENTA)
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
	if not active_audit.is_empty():
		active_audit["fines"] = int(active_audit.get("fines", 0)) + 1
		active_audit["fine_total"] = float(active_audit.get("fine_total", 0.0)) + loss
	combo = 1.0
	combo_timer = 0.0
	AudioSynth.play("error", 0.9, -4.0)
	screen_fx.emit(6.0, Palette.RED)
	toast_posted.emit("%s (-%s₮)" % [Loc.t("penalty_fine"), Palette.fmt_num(loss)], Palette.RED_LT)
	state_changed.emit()

func would_node_have_effect(id: String) -> bool:
	var def: Dictionary = DataRegistry.get_node_def(id)
	if def.is_empty():
		return false
	var eff: Dictionary = def.get("eff", {})
	if eff.size() == 1 and eff.has("shred_cool") and float(stats.get("shred_cool", 0.0)) >= 0.78:
		return false
	if eff.size() == 1 and eff.has("fine_cut") and float(stats.get("fine_cut", 0.0)) >= 0.85:
		return false
	if eff.size() == 1 and eff.has("slot_cost_cut") and float(stats.get("slot_cost_cut", 0.0)) >= 0.65:
		return false
	if eff.size() == 1 and eff.has("open_cut") and float(stats.get("open_cut", 0.0)) >= 0.20:
		return false
	return true

func can_buy_node(id: String) -> bool:
	var def: Dictionary = DataRegistry.get_node_def(id)
	if def.is_empty():
		return false
	var tree: Dictionary = data["tree"]
	var lv: int = int(tree.get(id, 0))
	if lv >= int(def["max_lv"]):
		return false
	if not would_node_have_effect(id):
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

func get_first_actionable_node() -> String:
	for n in DataRegistry.TREE_NODES:
		var nid: String = String(n["id"])
		if can_buy_node(nid):
			return nid
	for n in DataRegistry.TREE_NODES:
		var nid: String = String(n["id"])
		if nid != "hub_147" and int(data["tree"].get(nid, 0)) < int(n["max_lv"]) and is_node_reachable(nid):
			return nid
	return "d_rad1"

func buy_node(id: String) -> bool:
	if not can_buy_node(id):
		AudioSynth.play("error", 1.1, -8.0)
		return false
	var snap: Dictionary = _snapshot_live()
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
	recalc_stats()
	if id == "tier_6":
		_check_protocol_ready()
	if not save_now():
		_restore_snapshot(snap)
		AudioSynth.play("error", 1.0, -8.0)
		return false
	if id == "unlock_slot":
		toast_posted.emit(Loc.t("toast_slot_unlocked"), Palette.GOLD)
		_grant_story_note("n09")
		trigger_story_beat("beat_777")
	elif id == "unlock_krsk":
		toast_posted.emit(Loc.t("toast_krsk_unlocked"), Palette.CYAN)
		_grant_story_note("n13")
		trigger_story_beat("beat_krsk")
	elif id == "h_beetle":
		_grant_story_note("n07")
	AudioSynth.play("buy", 1.0 + lv * 0.08, -4.0)
	state_changed.emit()
	return true

# --- Pre-rolled Parcel Identity (A3 + S4 + N1: dym_001 never random!) ---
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
		# N1: Crate #001 (dym_001) is strictly a climax event, NEVER a random parcel drop!
		if String(o["rarity"]) == picked_rarity and String(o["id"]) != "dym_001":
			pool.append(o)
	if pool.is_empty():
		pool = [DataRegistry.OBJECTS[0]]
	return pool[_rng.randi_range(0, pool.size() - 1)]

func _handoff_routine_stack(tier: int, count: int) -> void:
	var pdef: Dictionary = DataRegistry.get_parcel(tier)
	var cat: Dictionary = data.get("catalog", {})
	var pool: Array = []
	for o in DataRegistry.OBJECTS:
		var oid: String = String(o["id"])
		if oid != "dym_001" and not bool(o.get("clue", false)) and cat.has(oid) and String(o["rarity"]) in ["safe", "euclid"]:
			pool.append(o)
	if pool.is_empty():
		return
	var syn: Dictionary = get_krsk_synergy()
	var total_cash: float = 0.0
	var total_ash: float = 0.0
	for _i in range(count):
		var obj: Dictionary = pool[_rng.randi_range(0, pool.size() - 1)]
		total_cash += round(float(pdef["base_cash"]) * pow(maxf(1.0, float(obj["val"])), 0.45) * float(stats["cash_mult"]) * float(syn["cash"]) * (1.0 + float(stats["dup_pct"])))
		total_ash += round(float(pdef["base_ash"]) * pow(maxf(1.0, float(obj["ash"])), 0.45) * 0.30 * float(stats["ash_mult"]) * float(syn["ash"]))
		cat[obj["id"]] = int(cat.get(obj["id"], 0)) + 1
	add_tugriki(total_cash)
	add_ash(total_ash)
	data["opened_count"] = int(data["opened_count"]) + count
	data["auto_opened_count"] = int(data.get("auto_opened_count", 0)) + count
	data["repeat_streak_cur"] = 0
	_enqueue_scrap(tier, count)
	var line: String = Loc.tf("belt_dup_line", [count, Palette.fmt_num(total_cash), Palette.fmt_num(total_ash)])
	auto_dup_logged.emit(line)
	auto_dup_batch.emit(count, total_cash, total_ash)

func ensure_current_parcel(tier: int, allow_existing_other_tier: bool = false) -> Dictionary:
	var clamped_t: int = clampi(tier, 0, DataRegistry.PARCELS.size() - 1)
	if not current_parcel.is_empty():
		var cur_t: int = int(current_parcel.get("tier", -1))
		if allow_existing_other_tier or cur_t == clamped_t:
			var existing_def: Dictionary = DataRegistry.get_object_def(String(current_parcel.get("obj_id", "")))
			if not existing_def.is_empty():
				return current_parcel
	var pdef: Dictionary = DataRegistry.get_parcel(clamped_t)
	var obj: Dictionary = _roll_object_for_tier(clamped_t)
	var is_l_folder: bool = (clamped_t == 4 and not bool(data.get("l_folder_reconciled", false)))
	# Real duplicate-handoff belt: keep streak <= 6 once crew is hired & auto_dups is on!
	var has_crew: bool = int(stats.get("beetle", 0.0)) > 0 or int(stats.get("intern", 0.0)) > 0
	var cat: Dictionary = data.get("catalog", {})
	if has_crew and get_helper_mode() == "auto_dups" and int(data.get("repeat_streak_cur", 0)) >= 4 and clamped_t != 1 and not is_l_folder:
		if cat.has(String(obj["id"])) and not bool(obj.get("clue", false)):
			_handoff_routine_stack(clamped_t, 3)
			var fresh_pool: Array = []
			for cand in DataRegistry.OBJECTS:
				var cid: String = String(cand["id"])
				if cid != "dym_001" and (not cat.has(cid) or bool(cand.get("clue", false))):
					fresh_pool.append(cand)
			if not fresh_pool.is_empty():
				obj = fresh_pool[_rng.randi_range(0, fresh_pool.size() - 1)]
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
	var sx: int = 40
	var sy: int = 23 if clamped_t == 0 else 26
	var s_max: int = maxi(1, int(pdef["hp"]) * 2 if clamped_t == 2 else int(pdef["hp"]))
	current_parcel = {
		"tier": clamped_t,
		"obj_id": String(obj["id"]),
		"rarity": String(obj["rarity"]),
		"is_golden": is_gold,
		"match3_row": m3_row,
		"is_match3_win": m3_win,
		"seal_x": sx,
		"seal_y": sy,
		"seal_hp": s_max,
		"seal_max_hp": s_max,
		"seal_broken": false,
		"latch_left_open": false,
		"latch_right_open": false,
		"scratcher_choice_emitted": false,
		"scratcher_risk_chosen": false,
		"is_l_folder": is_l_folder,
		"hp_rle": "",
	}
	data["current_parcel"] = current_parcel.duplicate(true)
	return current_parcel

func open_parcel(tier: int, seal_broken: bool, match3: bool, is_golden: bool = false, safe_cashout_mult: float = 0.0, source: String = "human") -> Dictionary:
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
		cash_mult *= 1.18 + float(stats["seal_cash"])
	if safe_cashout_mult > 0.0:
		cash_mult *= safe_cashout_mult
	elif final_match3:
		cash_mult *= 2.25
	if final_golden:
		cash_mult *= 1.75
	if float(stats["kp_dark"]) > 0.0 and picked_rarity in ["keter", "thaumiel", "redacted"]:
		cash_mult *= 1.4
	var rarity_val: float = pow(maxf(1.0, float(obj["val"])), 0.45)
	var cash: float = round(float(pdef["base_cash"]) * rarity_val * cash_mult)
	if not is_new:
		# B4: Honest direct dup_pct bonus (no hidden 0.20x haircut!)
		cash = round(cash * (1.0 + float(stats["dup_pct"])))
	var ash_surge: float = 1.25 if active_buffs.has("krsk_surge") else 1.0
	var ash_gain: float = round(float(pdef["base_ash"]) * pow(maxf(1.0, float(obj["ash"])), 0.45) * (0.65 if final_golden else 0.35) * float(stats["ash_mult"]) * float(syn["ash"]) * ash_surge)

	add_tugriki(cash)
	add_ash(ash_gain)
	data["opened_count"] = int(data["opened_count"]) + 1
	data["manual_opened_count"] = int(data.get("manual_opened_count", 0)) + 1
	if source == "coop":
		data["coop_opened_count"] = int(data.get("coop_opened_count", 0)) + 1
	else:
		data["human_opened_count"] = int(data.get("human_opened_count", 0)) + 1
	if is_new:
		data["new_discoveries_count"] = int(data.get("new_discoveries_count", 0)) + 1
	data["shift_opened"] = int(data.get("shift_opened", 0)) + 1
	var queue_add: int = 1 if is_new else 2
	if not active_audit.is_empty() and active_audit["id"] == "kkt_audit" and _rng.randf() < 0.25:
		pending_gold_receipts += 1
		var gt2: Array = data.get("pending_gold_tiers", [])
		gt2.append(tier)
		data["pending_gold_tiers"] = gt2
		toast_posted.emit(Loc.t("gold_receipt_warn"), Palette.GOLD)
	_enqueue_scrap(tier, queue_add)
	if is_krsk_unlocked() and picked_rarity in ["keter", "thaumiel", "redacted"]:
		data["krsk_pressure"] = maxf(0.0, float(data["krsk_pressure"]) - 10.0)
	var note_found: Dictionary = {}
	var opened_now: int = int(data["opened_count"])
	if opened_now == 1:
		note_found = _grant_story_note("n01")
		trigger_story_beat("beat_van")
	elif opened_now == 5:
		note_found = _grant_story_note("n02")
		trigger_story_beat("beat_floor")
	elif tier == 1 and not (data["notes"] as Array).has("n03"):
		note_found = _grant_story_note("n03")
	elif tier == 2 and not (data["notes"] as Array).has("n08"):
		note_found = _grant_story_note("n08")
	elif tier == 3 and not (data["notes"] as Array).has("n10"):
		note_found = _grant_story_note("n10")
	elif tier == 4 and not (data["notes"] as Array).has("n15"):
		note_found = _grant_story_note("n15")
	if note_found.is_empty() and _rng.randf() < float(pdef["note_chance"]) + float(stats["note_bonus"]):
		var missing: Array = []
		for n in DataRegistry.NOTES:
			var nid: String = String(n["id"])
			if not (data["notes"] as Array).has(nid) and _is_note_eligible(nid):
				missing.append(n)
		if not missing.is_empty():
			note_found = _grant_story_note(String(missing[0]["id"]))
	# Q5: Match DeskStation._on_parcel_opened exactly (mandatory card only on is_new or note_found)
	var show_card: bool = is_new or not note_found.is_empty()
	if bool(obj.get("clue", false)):
		data["clue_events_count"] = int(data.get("clue_events_count", 0)) + 1
	if show_card:
		data["confirmations_count"] = int(data.get("confirmations_count", 0)) + 1
		data["repeat_streak_cur"] = 0
	else:
		var st_now: int = int(data.get("repeat_streak_cur", 0)) + 1
		data["repeat_streak_cur"] = st_now
		data["repeat_streak_max"] = maxi(int(data.get("repeat_streak_max", 0)), st_now)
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
		"match3": final_match3 and safe_cashout_mult <= 0.0,
		"seal_broken": seal_broken,
		"golden": final_golden,
		"token": got_token,
	}
	AudioSynth.play_open(picked_rarity, is_new)
	if picked_rarity in ["keter", "thaumiel", "redacted"]:
		screen_fx.emit(6.5 if picked_rarity == "redacted" else 4.0, Palette.RARITY_COLOR[picked_rarity])
	else:
		screen_fx.emit(2.0, Palette.WHITE)
	parcel_opened.emit(res)
	state_changed.emit()
	return res

# --- Shredder Preview & Unified [55, 90) Hot Zone (G3, G4) ---
func get_shred_preview() -> Dictionary:
	var heat_now: float = float(data.get("shred_heat", 0.0))
	var want_batch: int = maxi(1, int(stats.get("shred_batch", 1.0)))
	var peek: Dictionary = _peek_scrap_batch(want_batch)
	var batch: int = int(peek["count"])
	var is_clip_hot: bool = (not active_audit.is_empty() and String(active_audit["id"]) == "clip_jam" and not bool(active_audit.get("clip_pulled", false)))
	var heat_add: float = (14.0 if is_clip_hot else 7.5) * (0.65 + 0.35 * float(maxi(1, batch)))
	heat_add *= (1.0 - float(stats.get("shred_cool", 0.0))) * float(stats.get("shred_heat_mult", 1.0))
	if active_buffs.has("hot"):
		heat_add *= 0.65
	var next_heat: float = clampf(heat_now + heat_add, 0.0, 100.0)
	var in_hot: bool = (heat_now >= 55.0 and heat_now < 90.0)
	var over_warn: bool = (heat_now >= 90.0 and heat_now < 100.0)
	var est_ash: float = _calc_shred_ash(batch, float(peek["avg_tier"]))
	return {
		"next_heat": next_heat,
		"est_ash": est_ash,
		"in_hot_zone": in_hot,
		"overheat_warn": over_warn,
		"will_jam": next_heat >= 100.0,
	}

func process_shred_item(from_auto: bool = false) -> float:
	if int(data["shred_queue"]) <= 0:
		return 0.0
	if pending_gold_receipts > 0 and not active_audit.is_empty() and active_audit["id"] == "kkt_audit":
		if from_auto:
			return 0.0
		pending_gold_receipts = maxi(0, pending_gold_receipts - 1)
		apply_fine(0.05)
		return 0.0
	var want_batch: int = maxi(1, int(stats.get("shred_batch", 1.0)))
	var dq: Dictionary = _dequeue_scrap(want_batch)
	var batch: int = int(dq["count"])
	if batch <= 0:
		return 0.0
	# G4: Exact shared formula with get_shred_preview() using original parcel tiers!
	var gain: float = _calc_shred_ash(batch, float(dq["avg_tier"]))
	add_ash(gain)
	if gain > 0.0:
		trigger_story_beat("beat_shred")
	if not (data["notes"] as Array).has("n04") and float(data["ash"]) >= 18.0:
		_grant_story_note("n04")
	if is_krsk_unlocked() and float(stats["shred_mist"]) > 0.0:
		add_mist(0.6 * float(batch) * float(stats["shred_mist"]))
	var heat_now: float = float(data["shred_heat"])
	var is_clip_hot2: bool = (not active_audit.is_empty() and String(active_audit["id"]) == "clip_jam" and not bool(active_audit.get("clip_pulled", false)))
	var heat_add: float = (14.0 if is_clip_hot2 else 7.5) * (0.65 + 0.35 * float(batch))
	heat_add *= (1.0 - float(stats["shred_cool"])) * float(stats.get("shred_heat_mult", 1.0))
	if active_buffs.has("hot"):
		heat_add *= 0.65
	data["shred_heat"] = clampf(heat_now + heat_add, 0.0, 100.0)
	if float(data["shred_heat"]) >= 100.0:
		shred_jam_clicks = 3
		AudioSynth.play("jam", 1.0, -3.0)
	else:
		AudioSynth.play_shred()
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
		active_audit["ok_actions"] = int(active_audit.get("ok_actions", 0)) + 1
		var bonus: float = round((45.0 + float(data["opened_count"]) * 4.0) * float(stats["ash_mult"]))
		add_ash(bonus)
		toast_posted.emit(Loc.tf("audit_curator_ok", [Palette.fmt_num(bonus)]), Palette.TOXIC)
		state_changed.emit()
		return
	if pending_gold_receipts > 0:
		AudioSynth.play("stamp", 1.0, -4.0)
		screen_fx.emit(3.0, Palette.GOLD)
		pending_gold_receipts -= 1
		var gt_pop: Array = data.get("pending_gold_tiers", [])
		var rcpt_tier: int = int(gt_pop.pop_front()) if not gt_pop.is_empty() else int(data["selected_tier"])
		data["pending_gold_tiers"] = gt_pop
		var reward: float = round(40.0 * (1.0 + rcpt_tier * 2.5) * float(stats["cash_mult"]))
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

func get_slot_payout_info(high_roller: bool = false) -> Dictionary:
	var dur_mult: float = (1.0 + float(stats.get("slot_dur", 0.0))) * (1.75 if high_roller else 1.0)
	return {
		"cost_cash": spin_slot_cost() * (3.0 if high_roller else 1.0),
		"cost_tok": 2 if high_roller else 1,
		"pair_hot_s": int(round(14.0 * dur_mult)),
		"triple_hot_s": int(round(30.0 * dur_mult)),
		"veil_s": int(round(26.0 * dur_mult)),
	}

# --- Atomic Slot 777 Transaction (S3, G5, G6) ---
func commit_slot_spin(use_token: bool, high_roller: bool = false) -> Dictionary:
	if not is_slot_unlocked() or is_paused():
		return {"ok": false, "reason": "locked_or_paused"}
	var tok_cost: int = 2 if high_roller else 1
	var cost_mult: float = 3.0 if high_roller else 1.0
	var locked_bet: float = spin_slot_cost() * cost_mult
	var paid_label: String = ""
	if use_token:
		if int(data["tokens_777"]) < tok_cost:
			AudioSynth.play("error", 1.0, -7.0)
			return {"ok": false, "reason": "no_tokens"}
	else:
		if float(data["tugriki"]) < locked_bet:
			AudioSynth.play("error", 1.0, -7.0)
			return {"ok": false, "reason": "no_cash"}
	var snap: Dictionary = _snapshot_live()
	if use_token:
		data["tokens_777"] = int(data["tokens_777"]) - tok_cost
		paid_label = Loc.tf("slot_tok_short", [tok_cost])
	else:
		data["tugriki"] = float(data["tugriki"]) - locked_bet
		paid_label = "%s₮" % Palette.fmt_num(locked_bet)
	var reels: Array = [_roll_slot_weighted(), _roll_slot_weighted(), _roll_slot_weighted()]
	if int(reels[0]) == int(reels[1]) and _rng.randf() < (0.08 + float(stats.get("slot_luck", 0.0)) * 0.14):
		reels[2] = reels[0]
	_spin_receipt_seq += 1
	var res: Dictionary = resolve_slot_spin(reels, locked_bet, high_roller, paid_label)
	if not save_now():
		_restore_snapshot(snap)
		AudioSynth.play("error", 1.0, -7.0)
		return {"ok": false, "reason": "save_failed"}
	return {
		"ok": true,
		"reels": reels,
		"bet": locked_bet,
		"outcome": String(res["outcome"]),
		"msg": String(res["msg"]),
		"receipt_id": _spin_receipt_seq,
	}

func _set_buff_no_shrink(key: String, dur: float) -> void:
	active_buffs[key] = maxf(float(active_buffs.get(key, 0.0)), dur)

func resolve_slot_spin(reels: Array, locked_bet: float = -1.0, high_roller: bool = false, paid_label: String = "") -> Dictionary:
	var bet: float = locked_bet if locked_bet > 0.0 else spin_slot_cost()
	if high_roller and locked_bet <= 0.0:
		bet = bet * 3.0
	if paid_label == "":
		paid_label = "%s₮" % Palette.fmt_num(bet)
	data["slot_spins"] = int(data["slot_spins"]) + 1
	var dur_mult: float = (1.0 + float(stats["slot_dur"])) * (1.75 if high_roller else 1.0)
	var res_mult: float = 2.5 if high_roller else 1.0
	var syn: Dictionary = get_krsk_synergy()
	var s0: int = int(reels[0])
	var s1: int = int(reels[1])
	var s2: int = int(reels[2])
	var outcome: String = "lose"
	var msg: String = Loc.tf("slot_receipt_lose", [paid_label])
	if s0 == s1 and s1 == s2:
		if s0 == 5:
			outcome = "jackpot"
			data["slot_jackpots"] = int(data["slot_jackpots"]) + 1
			_set_buff_no_shrink("veil", round(26.0 * dur_mult))
			# G6: Slot winnings credit cash ONLY, NOT lifetime turnover plan!
			var jc: float = round(bet * 18.0 * float(syn["slot"]))
			add_tugriki(jc, false)
			var ga: float = round(220.0 * (1.0 + int(data["selected_tier"]) * 0.8) * float(stats["ash_mult"]) * float(syn["slot"]) * res_mult)
			add_ash(ga)
			AudioSynth.play("slot_jackpot", 1.0, -2.0)
			screen_fx.emit(9.0, Palette.GOLD)
			msg = Loc.tf("slot_receipt_win", [paid_label, "7-7-7", "%s₮ +%s♦" % [Palette.fmt_num(jc), Palette.fmt_num(ga)]])
		elif s0 == 0:
			outcome = "triple"
			var win_c: float = round(bet * 10.5 * float(syn["slot"]))
			add_tugriki(win_c, false)
			msg = Loc.tf("slot_receipt_win", [paid_label, "₮₮₮", "%s₮" % Palette.fmt_num(win_c)])
			AudioSynth.play("slot_win", 1.0, -3.0)
		elif s0 == 1:
			outcome = "triple"
			var g: float = round(140.0 * (1.0 + int(data["selected_tier"])) * float(stats["ash_mult"]) * float(syn["slot"]) * res_mult)
			add_ash(g)
			msg = Loc.tf("slot_receipt_win", [paid_label, "♦♦♦", "%s♦" % Palette.fmt_num(g)])
			AudioSynth.play("slot_win", 1.0, -3.0)
		elif s0 == 2:
			outcome = "triple"
			var hd: float = round(30.0 * dur_mult)
			_set_buff_no_shrink("hot", hd)
			msg = Loc.tf("slot_receipt_win", [paid_label, "▲▲▲", Loc.tf("slot_buff_hot", [int(round(hd))])])
			AudioSynth.play("slot_win", 1.05, -3.0)
		elif s0 == 3:
			outcome = "triple"
			var md: float = round(32.0 * dur_mult)
			_set_buff_no_shrink("magnet", md)
			msg = Loc.tf("slot_receipt_win", [paid_label, "★★★", Loc.tf("slot_buff_magnet", [int(round(md))])])
			AudioSynth.play("slot_win", 1.1, -3.0)
		else:
			outcome = "triple"
			if is_krsk_unlocked():
				var mg: float = round(12.0 * float(stats["mist_mult"]) * float(syn["slot"]) * res_mult)
				add_mist(mg)
				msg = Loc.tf("slot_receipt_win", [paid_label, "≈≈≈", "%s≈" % Palette.fmt_num(mg)])
			else:
				var sd: float = round(28.0 * dur_mult)
				_set_buff_no_shrink("surge", sd)
				msg = Loc.tf("slot_receipt_win", [paid_label, "≈≈≈", Loc.tf("slot_buff_surge", [int(round(sd))])])
			AudioSynth.play("slot_win", 1.15, -3.0)
	elif s0 == s1 or s1 == s2 or s0 == s2:
		outcome = "pair"
		var match_sym: int = s0 if (s0 == s1 or s0 == s2) else s1
		var reward_txt: String = ""
		if match_sym == 0:
			var pc: float = round(bet * 2.55 * float(syn["slot"]))
			add_tugriki(pc, false)
			reward_txt = "%s₮" % Palette.fmt_num(pc)
		elif match_sym == 1:
			var pa: float = round(45.0 * (1.0 + int(data["selected_tier"])) * float(stats["ash_mult"]) * float(syn["slot"]) * res_mult)
			add_ash(pa)
			reward_txt = "%s♦" % Palette.fmt_num(pa)
		elif match_sym == 2:
			var ph: float = round(14.0 * dur_mult)
			_set_buff_no_shrink("hot", ph)
			reward_txt = Loc.tf("slot_buff_hot", [int(round(ph))])
		elif match_sym == 3:
			var pm_d: float = round(15.0 * dur_mult)
			_set_buff_no_shrink("magnet", pm_d)
			reward_txt = Loc.tf("slot_buff_magnet", [int(round(pm_d))])
		elif match_sym == 4 and is_krsk_unlocked():
			var pm: float = round(4.0 * float(stats["mist_mult"]) * float(syn["slot"]) * res_mult)
			add_mist(pm)
			reward_txt = "%s≈" % Palette.fmt_num(pm)
		else:
			var ps: float = round(14.0 * dur_mult)
			_set_buff_no_shrink("surge", ps)
			reward_txt = Loc.tf("slot_buff_surge", [int(round(ps))])
		AudioSynth.play("slot_win", 0.92, -5.0)
		msg = Loc.tf("slot_receipt_win", [paid_label, String(DataRegistry.SLOT_SYMBOLS[match_sym]["label"]).repeat(2), reward_txt])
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
	var prev: Dictionary = get_krsk_condense_preview()
	if not bool(prev["can_condense"]):
		AudioSynth.play("error", 1.0, -9.0)
		return 0.0
	var gain: float = float(prev["est_mist"])
	var redline: bool = bool(prev["in_redline"])
	data["krsk_pressure"] = maxf(0.0, float(data["krsk_pressure"]) - 18.0)
	add_mist(gain)
	# Early condensation grants n14 and records mist history, but CANNOT bypass post-42M Vzlyotka knock!
	data["krsk_synced_once"] = true
	_grant_story_note("n14")
	if redline:
		_set_buff_no_shrink("krsk_surge", 15.0)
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
	var snap: Dictionary = _snapshot_live()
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
	if not save_now():
		_restore_snapshot(snap)
		AudioSynth.play("error", 1.0, -8.0)
		return false
	AudioSynth.play("buy", 1.05, -4.0)
	state_changed.emit()
	return true

func choose_ending(ending_id: String) -> bool:
	# N1: Endings are mutually exclusive within a single shift cycle!
	var chosen: String = String(data.get("cycle_ending_chosen", ""))
	if chosen == ending_id:
		return true # Idempotent: never re-grant rewards or duplicate ending triggers
	if chosen != "" and chosen != ending_id:
		toast_posted.emit(Loc.t("end_cycle_locked"), Palette.GOLD)
		return false
	var snap: Dictionary = _snapshot_live()
	data["cycle_ending_chosen"] = ending_id
	data["ending_seen"] = ending_id
	var unlocked: Array = data["endings_unlocked"]
	if ending_id in ["a", "b"] and not unlocked.has(ending_id):
		unlocked.append(ending_id)
	var d_obj: int = 0
	var d_note: int = 0
	if not (data["catalog"] as Dictionary).has("dym_001"):
		data["catalog"]["dym_001"] = 1
		d_obj = 1
	var got_n18: Dictionary = _grant_story_note("n18")
	if not got_n18.is_empty():
		d_note = 1
	last_ending_delta = {"obj": d_obj, "note": d_note}
	recalc_stats()
	if not save_now():
		_restore_snapshot(snap)
		AudioSynth.play("error", 1.0, -6.0)
		return false
	AudioSynth.play("ending_a" if ending_id == "a" else "ending_b", 1.0, -2.0)
	ending_triggered.emit(ending_id)
	state_changed.emit()
	return true

func trigger_prestige() -> bool:
	var prev_snap: Dictionary = _snapshot_live()
	var keep_cat: Dictionary = (data["catalog"] as Dictionary).duplicate(true)
	var keep_notes: Array = (data["notes"] as Array).duplicate(true)
	var keep_read: Array = (data.get("read_notes", []) as Array).duplicate(true)
	var keep_endings: Array = (data.get("endings_unlocked", []) as Array).duplicate(true)
	var keep_time: float = float(data["total_playtime"])
	var next_p: int = int(data["prestige"]) + 1
	var next_data: Dictionary = SaveManager.default_data()
	next_data["catalog"] = keep_cat
	next_data["notes"] = keep_notes
	next_data["read_notes"] = keep_read
	next_data["endings_unlocked"] = keep_endings
	next_data["total_playtime"] = keep_time
	next_data["cycle_playtime"] = 0.0
	next_data["cycle_ending_chosen"] = ""
	next_data["prestige"] = next_p
	next_data["tokens_777"] = 4 if keep_endings.has("b") else 2
	next_data["lang"] = String(settings.get("lang", "ru"))
	next_data["muted"] = bool(settings.get("muted", false))
	next_data["sfx_volume"] = float(settings.get("sfx_volume", 0.75))
	if not SaveManager.write_save(next_data, true, prev_snap["data"]):
		last_save_ok = false
		save_status_changed.emit(false, Loc.t("set_save_failed"))
		return false
	data = next_data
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
	last_save_ok = true
	clear_pause_reasons()
	recalc_stats()
	AudioSynth.play("slot_jackpot", 1.0, -3.0)
	toast_posted.emit(Loc.tf("cycle2_greeting", [next_p + 1]), Palette.CYAN)
	run_replaced.emit()
	state_changed.emit()
	return true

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
	AudioSynth.apply_volumes()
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

func export_current_json_now() -> bool:
	var raw: String = export_save()
	if raw.is_empty():
		return false
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(raw.to_utf8_buffer(), "dymok_save.json", "application/json")
	else:
		DisplayServer.clipboard_set(raw)
	toast_posted.emit(Loc.t("save_modal_exported"), Palette.CYAN)
	return true

func import_save(raw: String) -> bool:
	var parsed: Dictionary = SaveManager.parse_save_candidate(raw)
	if not bool(parsed["ok"]):
		return false
	var candidate: Dictionary = parsed["data"]
	var prev_snap: Dictionary = _snapshot_live()
	var valid_prev: Dictionary = (prev_snap["data"] as Dictionary) if load_status != "needs_recovery" else {}
	if not valid_prev.is_empty():
		if not SaveManager.backup_current_save(valid_prev) and not SaveManager.has_valid_backup():
			last_save_ok = false
			save_status_changed.emit(false, Loc.t("set_save_failed"))
			return false
	if not SaveManager.write_save(candidate, not valid_prev.is_empty(), valid_prev):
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
	AudioSynth.apply_volumes()
	SaveManager.write_settings(settings)
	recalc_stats()
	run_replaced.emit()
	lang_changed.emit()
	settings_changed.emit()
	state_changed.emit()
	return true

func wipe_all(persist_fresh: bool = true) -> bool:
	var fresh: Dictionary = SaveManager.default_data()
	fresh["lang"] = String(settings.get("lang", "ru"))
	fresh["muted"] = bool(settings.get("muted", false))
	fresh["sfx_volume"] = float(settings.get("sfx_volume", 0.75))
	if persist_fresh:
		var prev_snap: Dictionary = _snapshot_live()
		var valid_prev: Dictionary = (prev_snap["data"] as Dictionary) if load_status != "needs_recovery" else {}
		if not SaveManager.write_save(fresh, not valid_prev.is_empty(), valid_prev):
			last_save_ok = false
			save_status_changed.emit(false, Loc.t("set_save_failed"))
			return false
	data = fresh
	Loc.set_lang(String(settings.get("lang", "ru")))
	AudioSynth.muted = bool(settings.get("muted", false))
	AudioSynth.sfx_volume = float(settings.get("sfx_volume", 0.75))
	AudioSynth.apply_volumes()
	save_locked = false
	load_status = "new"
	last_save_ok = true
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
	return true

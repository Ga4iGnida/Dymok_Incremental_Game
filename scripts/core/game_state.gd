extends Node

signal state_changed
signal lang_changed
signal parcel_opened(result: Dictionary)
signal audit_started(audit: Dictionary)
signal audit_finished(survived: bool, choices: Array)
signal toast_posted(text: String, col: Color)
signal screen_fx(shake: float, flash_col: Color)
signal vault_ready
signal ending_triggered(ending_id: String)
signal pause_changed(is_paused: bool)
signal run_replaced

var data: Dictionary = {}
var stats: Dictionary = {}
var active_buffs: Dictionary = {} # "surge" | "hot" | "magnet" | "veil" | "krsk_surge" -> seconds left
var active_audit: Dictionary = {} # {"id", "name_ru", "name_en", "left", "dur", "curator_open", "curator_cd", "gold_pending"}
var combo: float = 1.0
var combo_timer: float = 0.0
var shred_jam_clicks: int = 0
var shred_progress: float = 0.0
var pending_gold_receipts: int = 0
var pending_perk_choices: Array = []
var unread_notes: int = 0
var in_game: bool = false
var paused: bool = false
var modal_pause: bool = false
var _autosave_cd: float = 15.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	data = SaveManager.load_save()
	shred_jam_clicks = int(data.get("shred_jam_clicks", 0))
	shred_progress = float(data.get("shred_progress", 0.0))
	pending_gold_receipts = int(data.get("pending_gold_receipts", 0))
	Loc.set_lang(String(data.get("lang", "ru")))
	AudioSynth.muted = bool(data.get("muted", false))
	AudioSynth.sfx_volume = float(data.get("sfx_volume", 0.75))
	recalc_stats()

func is_paused() -> bool:
	return paused or modal_pause

func toggle_pause() -> void:
	set_paused(not paused)

func set_paused(v: bool) -> void:
	if paused == v:
		return
	paused = v
	AudioSynth.play("pause", 1.0 if v else 1.15, -10.0)
	pause_changed.emit(paused)

func set_modal_pause(v: bool) -> void:
	modal_pause = v

func set_sfx_volume(v: float) -> void:
	var clamped: float = clampf(v, 0.0, 1.0)
	data["sfx_volume"] = clamped
	AudioSynth.sfx_volume = clamped
	save_now()

func has_ending(which: String) -> bool:
	return data.get("endings_unlocked", []).has(which)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if not in_game or is_paused():
		return
	data["total_playtime"] = float(data["total_playtime"]) + dt
	# Комбо
	if combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - dt)
		if combo_timer == 0.0:
			combo = 1.0
	# Баффы 777
	var buff_dirty := false
	for k in active_buffs.keys().duplicate():
		active_buffs[k] = maxf(0.0, float(active_buffs[k]) - dt)
		if active_buffs[k] <= 0.0:
			active_buffs.erase(k)
			buff_dirty = true
	# Смена
	data["shift_time"] = float(data["shift_time"]) + dt
	if float(data["shift_time"]) >= DataRegistry.SHIFT_DURATION:
		_complete_shift()
	# Активный инцидент ОУС
	if not active_audit.is_empty():
		active_audit["left"] = float(active_audit["left"]) - dt
		if active_audit["id"] == "curator_eye":
			active_audit["curator_cd"] = float(active_audit["curator_cd"]) - dt
			if float(active_audit["curator_cd"]) <= 0.0:
				var was_open := bool(active_audit["curator_open"])
				if was_open:
					# Пропустил штамп — штраф по статье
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
	# Филиал КРСК (пассивно тикает когда открыт!)
	if is_krsk_unlocked():
		_step_krsk(dt)
	# Автосейв
	_autosave_cd -= dt
	if _autosave_cd <= 0.0:
		_autosave_cd = 15.0
		_sync_volatile_to_data()
		save_now()
	if buff_dirty:
		state_changed.emit()

func _sync_volatile_to_data() -> void:
	data["shred_jam_clicks"] = clampi(shred_jam_clicks, 0, 3)
	data["shred_progress"] = clampf(shred_progress, 0.0, 1.0)
	data["pending_gold_receipts"] = clampi(pending_gold_receipts, 0, 20)

func _complete_shift() -> void:
	data["shift_time"] = 0.0
	var opened_now := int(data.get("shift_opened", 0))
	data["shift_opened"] = 0
	var tier_scale := 1.0 + float(int(data["selected_tier"])) * 1.9
	var shift_cash: float = round((18.0 + opened_now * 10.0) * tier_scale * float(stats["cash_mult"]))
	var shift_ash: float = round((6.0 + opened_now * 3.0) * tier_scale * float(stats["ash_mult"]))
	if opened_now > 0:
		add_tugriki(shift_cash)
		add_ash(shift_ash)
	data["shift"] = int(data["shift"]) + 1
	_sync_volatile_to_data()
	save_now()
	# Каждую 3-ю смену (и начиная с 3-й) запускаем Инцидент ОУС
	var s := int(data["shift"])
	if s % 3 == 0 and active_audit.is_empty() and pending_perk_choices.is_empty():
		var idx := ((s / 3) - 1) % DataRegistry.AUDITS.size()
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
		var bonus_txt := (" (+%s₮ +%s✦)" % [Palette.fmt_num(shift_cash), Palette.fmt_num(shift_ash)]) if opened_now > 0 else ""
		toast_posted.emit(Loc.tf("hud_shift", [s]) + bonus_txt, Palette.GOLD)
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
	var choices := pool.slice(0, mini(3, pool.size()))
	pending_perk_choices = choices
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
	var p := float(data["krsk_pressure"])
	var comp := int(data["krsk_comp_lv"])
	var valve := int(data["krsk_valve_lv"])
	var p_rate := (1.9 + comp * 0.35) * maxf(0.25, 1.0 - float(stats["krsk_slow"]) - valve * 0.12)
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
	var mist_gain := get_krsk_mist_rate() * dt
	data["mist"] = float(data["mist"]) + mist_gain

func get_krsk_mist_rate() -> float:
	if not is_krsk_unlocked():
		return 0.0
	var comp := int(data["krsk_comp_lv"])
	var base := 0.50 + comp * 0.60
	var p := float(data["krsk_pressure"])
	var pressure_bonus := 1.0 + (p / 100.0) * 0.85 + (0.35 if p >= 75.0 else 0.0)
	return base * pressure_bonus * float(stats["mist_mult"])

func get_krsk_synergy() -> Dictionary:
	if not is_krsk_unlocked():
		return {"cash": 1.0, "ash": 1.0, "slot": 1.0}
	var sync := int(data["krsk_sync_lv"])
	var m := float(data["mist"])
	var log_m := log(1.0 + m) / log(10.0)
	var mult_c := 1.0 + log_m * (0.18 + sync * 0.10)
	var mult_a := 1.0 + log_m * (0.18 + sync * 0.10)
	var mult_s := 1.0 + sync * 0.08
	return {"cash": mult_c, "ash": mult_a, "slot": mult_s}

func recalc_stats() -> void:
	var s := {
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
		var lv := int(tree.get(def["id"], 0))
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
		var pdef := DataRegistry.get_perk_def(String(pid))
		if pdef.is_empty():
			continue
		var peff: Dictionary = pdef["eff"]
		for k in peff.keys():
			s[k] = float(s.get(k, 0.0)) + float(peff[k])
	var pres_mult := get_prestige_mult()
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
	var p := float(stats.get("power", 1.0))
	if active_buffs.has("surge") or active_buffs.has("veil"):
		p *= 2.0
	return maxi(1, int(round(p)))

func get_scratch_radius() -> float:
	var r := float(stats.get("radius", 11.0))
	if active_buffs.has("surge") or active_buffs.has("veil"):
		r += 5.0
	return r

func bump_combo(amount: float = 0.02) -> void:
	var cap := 2.4 + (0.6 if float(stats.get("combo_keep", 2.4)) >= 3.2 else 0.0)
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
	if not data["notes"].has("n17") and float(data["lifetime_tugriki"]) >= 20000000.0:
		_grant_story_note("n17")
	if not bool(data["vault_unlocked"]) and float(data["lifetime_tugriki"]) >= DataRegistry.GOAL_CLEARANCE:
		data["vault_unlocked"] = true
		_grant_story_note("n17")
		AudioSynth.play("ending", 1.0, -2.0)
		toast_posted.emit(Loc.t("desk_vault_ready"), Palette.CYAN)
		vault_ready.emit()

func mark_notes_read() -> void:
	if unread_notes != 0:
		unread_notes = 0
		state_changed.emit()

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
			return bool(data.get("vault_unlocked", false)) or not data.get("endings_unlocked", []).is_empty()
	return true

func _grant_story_note(note_id: String) -> Dictionary:
	if data["notes"].has(note_id):
		return {}
	var ndef: Dictionary = DataRegistry.get_note_def(note_id)
	if ndef.is_empty():
		return {}
	data["notes"].append(note_id)
	unread_notes += 1
	if in_game:
		AudioSynth.play("note_chime", 1.0, -9.0)
	toast_posted.emit(Loc.tf("note_found", [data["notes"].size()]), Palette.MAGENTA)
	return ndef

func has_affordable_upgrade() -> bool:
	for n in DataRegistry.TREE_NODES:
		if can_buy_node(String(n["id"])):
			return true
	return false

func get_next_milestone() -> Dictionary:
	var max_t: int = int(stats.get("max_tier", 0))
	var label_key: String = "ms_001"
	var cur: float = float(data.get("lifetime_tugriki", 0.0))
	var target: float = DataRegistry.GOAL_CLEARANCE
	if max_t < 1:
		label_key = "ms_t2"
		cur = float(data.get("tugriki", 0.0))
		target = 600.0
	elif max_t < 2:
		label_key = "ms_t3"
		cur = float(data.get("tugriki", 0.0))
		target = 4500.0
	elif not is_slot_unlocked():
		label_key = "ms_777"
		cur = float(data.get("lifetime_tugriki", 0.0))
		target = DataRegistry.SLOT_UNLOCK_COST
	elif max_t < 3:
		label_key = "ms_t4"
		cur = float(data.get("tugriki", 0.0))
		target = 48000.0
	elif max_t < 4:
		label_key = "ms_t5"
		cur = float(data.get("tugriki", 0.0))
		target = 280000.0
	elif not is_krsk_unlocked():
		label_key = "ms_krsk"
		cur = float(data.get("lifetime_tugriki", 0.0))
		target = DataRegistry.KRSK_UNLOCK_COST
	elif max_t < 5:
		label_key = "ms_t6"
		cur = float(data.get("tugriki", 0.0))
		target = 3800000.0
	var pct: float = clampf(cur / maxf(1.0, target) * 100.0, 0.0, 100.0)
	return {"label_key": label_key, "cur": cur, "target": target, "pct": pct}

func add_ash(amount: float) -> void:
	if amount <= 0.0:
		return
	data["ash"] = float(data["ash"]) + amount

func add_mist(amount: float) -> void:
	if amount <= 0.0:
		return
	data["mist"] = float(data["mist"]) + amount

func apply_fine(pct: float) -> void:
	var real_pct := pct * (1.0 - float(stats.get("fine_cut", 0.0)))
	var loss: float = floor(float(data["tugriki"]) * real_pct)
	data["tugriki"] = maxf(0.0, float(data["tugriki"]) - loss)
	combo = 1.0
	combo_timer = 0.0
	AudioSynth.play("error", 0.9, -4.0)
	screen_fx.emit(6.0, Palette.RED)
	toast_posted.emit("%s (-%s₮)" % [Loc.t("penalty_fine"), Palette.fmt_num(loss)], Palette.RED_LT)
	state_changed.emit()

func can_buy_node(id: String) -> bool:
	var def := DataRegistry.get_node_def(id)
	if def.is_empty():
		return false
	var tree: Dictionary = data["tree"]
	var lv := int(tree.get(id, 0))
	if lv >= int(def["max_lv"]):
		return false
	for req_id in def["req"]:
		if int(tree.get(String(req_id), 0)) <= 0:
			return false
	var cost := DataRegistry.node_cost(def, lv)
	return float(data[String(def["cur"])]) >= cost

func is_node_reachable(id: String) -> bool:
	var def := DataRegistry.get_node_def(id)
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
	var def := DataRegistry.get_node_def(id)
	var tree: Dictionary = data["tree"]
	var lv := int(tree.get(id, 0))
	var cost := DataRegistry.node_cost(def, lv)
	var cur := String(def["cur"])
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

func open_parcel(tier: int, seal_broken: bool, match3: bool, is_golden: bool = false) -> Dictionary:
	var pdef := DataRegistry.get_parcel(tier)
	var luck_mult := 1.0 + float(stats["luck"])
	if active_buffs.has("magnet") or active_buffs.has("veil"):
		luck_mult *= 2.1
	# Взвешенный выбор класса
	var w: Dictionary = pdef["weights"]
	var ws := {
		"safe": float(w["safe"]),
		"euclid": float(w["euclid"]) * (1.0 + (luck_mult - 1.0) * 0.55),
		"keter": float(w["keter"]) * luck_mult,
		"thaumiel": float(w["thaumiel"]) * (luck_mult * 1.15),
		"redacted": float(w["redacted"]) * (luck_mult * 1.3),
	}
	var sum := 0.0
	for k in ws.keys():
		sum += float(ws[k])
	var r := _rng.randf() * maxf(0.01, sum)
	var picked_rarity := "safe"
	for k in ["safe", "euclid", "keter", "thaumiel", "redacted"]:
		r -= float(ws[k])
		if r <= 0.0:
			picked_rarity = k
			break
	# Выбор объекта
	var pool: Array = []
	for o in DataRegistry.OBJECTS:
		if o["rarity"] == picked_rarity and (o["id"] != "dym_001" or bool(data["vault_unlocked"])):
			pool.append(o)
	if pool.is_empty():
		pool = [DataRegistry.OBJECTS[0]]
	var obj: Dictionary = pool[_rng.randi_range(0, pool.size() - 1)]
	var cat: Dictionary = data["catalog"]
	var is_new := not cat.has(obj["id"])
	cat[obj["id"]] = int(cat.get(obj["id"], 0)) + 1

	var syn := get_krsk_synergy()
	var cash_mult := float(stats["cash_mult"]) * float(syn["cash"]) * combo
	if active_buffs.has("krsk_surge"):
		cash_mult *= 1.25
	if active_buffs.has("veil"):
		cash_mult *= 3.0
	elif active_buffs.has("surge"):
		cash_mult *= 1.4
	if seal_broken:
		cash_mult *= 1.18 + float(stats["seal_cash"]) * 0.45
	if match3:
		cash_mult *= 2.25
	if is_golden:
		cash_mult *= 1.75
	if float(stats["kp_dark"]) > 0.0 and picked_rarity in ["keter", "thaumiel", "redacted"]:
		cash_mult *= 1.4
	var rarity_val: float = pow(maxf(1.0, float(obj["val"])), 0.45)
	var cash: float = round(float(pdef["base_cash"]) * rarity_val * cash_mult)
	if not is_new:
		cash = round(cash * (1.0 + float(stats["dup_pct"]) * 0.20))
	var ash_surge: float = 1.25 if active_buffs.has("krsk_surge") else 1.0
	var ash_gain: float = round(float(pdef["base_ash"]) * pow(maxf(1.0, float(obj["ash"])), 0.45) * (0.65 if is_golden else 0.35) * float(stats["ash_mult"]) * float(syn["ash"]) * ash_surge)

	add_tugriki(cash)
	add_ash(ash_gain)
	data["opened_count"] = int(data["opened_count"]) + 1
	data["shift_opened"] = int(data.get("shift_opened", 0)) + 1
	# Мусор / дубликаты в шредер
	var queue_add := 1 if is_new else 2
	if not active_audit.is_empty() and active_audit["id"] == "kkt_audit" and _rng.randf() < 0.25:
		pending_gold_receipts += 1
		toast_posted.emit(Loc.t("gold_receipt_warn"), Palette.GOLD)
	data["shred_queue"] = mini(999, int(data["shred_queue"]) + queue_add)
	# Редкие находки стравливают давление КРСК!
	if is_krsk_unlocked() and picked_rarity in ["keter", "thaumiel", "redacted"]:
		data["krsk_pressure"] = maxf(0.0, float(data["krsk_pressure"]) - 10.0)
	# Секретная записка: сюжетные вехи первых минут + причинно-следственный добор по порядку
	var note_found: Dictionary = {}
	var opened_now: int = int(data["opened_count"])
	if opened_now == 1:
		note_found = _grant_story_note("n01")
	elif opened_now == 5:
		note_found = _grant_story_note("n02")
	elif tier == 1 and not data["notes"].has("n03"):
		note_found = _grant_story_note("n03")
	elif tier == 2 and not data["notes"].has("n08"):
		note_found = _grant_story_note("n08")
	elif tier == 3 and not data["notes"].has("n10"):
		note_found = _grant_story_note("n10")
	elif tier == 4 and not data["notes"].has("n15"):
		note_found = _grant_story_note("n15")
	elif tier == 5 and not data["notes"].has("n16"):
		note_found = _grant_story_note("n16")
	if note_found.is_empty() and _rng.randf() < float(pdef["note_chance"]) + float(stats["note_bonus"]):
		var missing: Array = []
		for n in DataRegistry.NOTES:
			var nid: String = String(n["id"])
			if not data["notes"].has(nid) and _is_note_eligible(nid):
				missing.append(n)
		if not missing.is_empty():
			note_found = _grant_story_note(String(missing[0]["id"]))
	# Жетон 777
	var got_token := false
	if is_slot_unlocked() and _rng.randf() < float(stats["token_chance"]):
		data["tokens_777"] = int(data["tokens_777"]) + 1
		got_token = true
		toast_posted.emit(Loc.t("token_drop"), Palette.GOLD)

	var res := {
		"obj": obj,
		"rarity": picked_rarity,
		"is_new": is_new,
		"cash": cash,
		"ash": ash_gain,
		"note": note_found,
		"match3": match3,
		"seal_broken": seal_broken,
		"golden": is_golden,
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
			# Авто-лоток не штрафует игрока втихаря — ждёт ручного штампа!
			return 0.0
		pending_gold_receipts = maxi(0, pending_gold_receipts - 1)
		apply_fine(0.05)
		return 0.0
	var batch := mini(int(data["shred_queue"]), maxi(1, int(stats.get("shred_batch", 1.0))))
	data["shred_queue"] = maxi(0, int(data["shred_queue"]) - batch)
	var tier_scale := 1.0 + float(int(data["selected_tier"])) * 1.45
	var syn := get_krsk_synergy()
	var buff_m := 2.5 if (active_buffs.has("hot") or active_buffs.has("veil")) else 1.0
	var heat_now := float(data["shred_heat"])
	var hot_zone_m := 1.5 if (heat_now >= 55.0 and heat_now < 99.0) else 1.0
	var gain: float = round((4.0 + tier_scale * 5.0) * float(batch) * float(stats["ash_mult"]) * float(syn["ash"]) * buff_m * hot_zone_m)
	add_ash(gain)
	if not data["notes"].has("n04") and float(data["ash"]) >= 18.0:
		_grant_story_note("n04")
	if is_krsk_unlocked() and float(stats["shred_mist"]) > 0.0:
		add_mist(0.6 * float(batch) * float(stats["shred_mist"]))
	var heat_add := (14.0 if (not active_audit.is_empty() and active_audit["id"] == "clip_jam") else 7.5) * (0.65 + 0.35 * float(batch))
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
		var tier_scale := 1.0 + float(int(data["selected_tier"])) * 2.2
		var jam_m := 1.0 + float(stats["jam_bonus"])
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
	var base := maxf(250.0, round(float(data["lifetime_tugriki"]) * 0.035))
	base = minf(base, 85000.0)
	return round(base * (1.0 - float(stats["slot_cost_cut"])))

func resolve_slot_spin(reels: Array, locked_bet: float = -1.0, high_roller: bool = false) -> Dictionary:
	var bet := locked_bet if locked_bet > 0.0 else spin_slot_cost()
	if high_roller and locked_bet <= 0.0:
		bet = bet * 3.0
	data["slot_spins"] = int(data["slot_spins"]) + 1
	var dur_mult := (1.0 + float(stats["slot_dur"])) * (1.75 if high_roller else 1.0)
	var res_mult := 2.5 if high_roller else 1.0
	var syn := get_krsk_synergy()
	var s0 := int(reels[0])
	var s1 := int(reels[1])
	var s2 := int(reels[2])
	var outcome := "lose"
	var msg := Loc.t("slot_lose")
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
			msg = "+%s✦!" % Palette.fmt_num(g)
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
				msg = "+%s◌!" % Palette.fmt_num(mg)
			else:
				active_buffs["surge"] = 28.0 * dur_mult
				msg = Loc.tf("slot_buff_surge", [int(28.0 * dur_mult)])
			AudioSynth.play("slot_win", 1.15, -3.0)
	elif s0 == s1 or s1 == s2 or s0 == s2:
		outcome = "pair"
		var match_sym := s0 if (s0 == s1 or s0 == s2) else s1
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
	var p := float(data["krsk_pressure"])
	if p < 15.0:
		AudioSynth.play("error", 1.0, -9.0)
		return 0.0
	var redline := p >= 75.0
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
	var cost := krsk_upgrade_cost(kind)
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
	if not data["catalog"].has("dym_001"):
		data["catalog"]["dym_001"] = 1
	_grant_story_note("n18")
	recalc_stats()
	AudioSynth.play("ending", 1.0, -2.0)
	save_now()
	ending_triggered.emit(ending_id)
	state_changed.emit()

func trigger_prestige() -> void:
	var keep_lang := String(data["lang"])
	var keep_mute := bool(data["muted"])
	var keep_vol := float(data.get("sfx_volume", 0.75))
	var keep_cat: Dictionary = data["catalog"].duplicate(true)
	var keep_notes: Array = data["notes"].duplicate(true)
	var keep_endings: Array = data.get("endings_unlocked", []).duplicate(true)
	var keep_time := float(data["total_playtime"])
	var next_p := int(data["prestige"]) + 1
	data = SaveManager.default_data()
	data["lang"] = keep_lang
	data["muted"] = keep_mute
	data["sfx_volume"] = keep_vol
	data["catalog"] = keep_cat
	data["notes"] = keep_notes
	data["endings_unlocked"] = keep_endings
	data["total_playtime"] = keep_time
	data["prestige"] = next_p
	data["tokens_777"] = 4 if keep_endings.has("b") else 2
	active_buffs.clear()
	active_audit.clear()
	pending_perk_choices.clear()
	pending_gold_receipts = 0
	unread_notes = 0
	shred_jam_clicks = 0
	shred_progress = 0.0
	combo = 1.0
	combo_timer = 0.0
	paused = false
	modal_pause = false
	recalc_stats()
	_sync_volatile_to_data()
	save_now()
	AudioSynth.play("slot_jackpot", 1.0, -3.0)
	run_replaced.emit()
	state_changed.emit()

func toggle_lang() -> void:
	var nl := "en" if Loc.lang == "ru" else "ru"
	Loc.set_lang(nl)
	data["lang"] = nl
	save_now()
	lang_changed.emit()
	state_changed.emit()

func toggle_mute() -> void:
	AudioSynth.muted = not AudioSynth.muted
	data["muted"] = AudioSynth.muted
	save_now()
	state_changed.emit()

func save_now() -> bool:
	_sync_volatile_to_data()
	return SaveManager.write_save(data)

func export_save() -> String:
	_sync_volatile_to_data()
	return SaveManager.export_json(data)

func import_save(raw: String) -> bool:
	var parsed := SaveManager.import_json(raw)
	if parsed.is_empty():
		return false
	data = parsed
	active_buffs.clear()
	active_audit.clear()
	pending_perk_choices.clear()
	combo = 1.0
	combo_timer = 0.0
	_autosave_cd = 15.0
	shred_jam_clicks = int(data.get("shred_jam_clicks", 0))
	shred_progress = float(data.get("shred_progress", 0.0))
	pending_gold_receipts = int(data.get("pending_gold_receipts", 0))
	unread_notes = 0
	Loc.set_lang(String(data["lang"]))
	AudioSynth.muted = bool(data["muted"])
	AudioSynth.sfx_volume = float(data.get("sfx_volume", 0.75))
	paused = false
	modal_pause = false
	recalc_stats()
	_sync_volatile_to_data()
	save_now()
	run_replaced.emit()
	lang_changed.emit()
	state_changed.emit()
	return true

func wipe_all() -> void:
	SaveManager.wipe_save()
	data = SaveManager.default_data()
	Loc.set_lang(String(data["lang"]))
	AudioSynth.muted = false
	AudioSynth.sfx_volume = float(data.get("sfx_volume", 0.75))
	paused = false
	modal_pause = false
	active_buffs.clear()
	active_audit.clear()
	pending_perk_choices.clear()
	pending_gold_receipts = 0
	unread_notes = 0
	shred_jam_clicks = 0
	shred_progress = 0.0
	combo = 1.0
	combo_timer = 0.0
	recalc_stats()
	run_replaced.emit()
	lang_changed.emit()
	state_changed.emit()

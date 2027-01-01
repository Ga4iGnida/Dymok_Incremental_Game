class_name DeskStation
extends Control

signal request_ending
signal request_open_tree(node_id: String)

var mask: MaskCanvas
var shredder: ShredderStation
var helpers: DeskHelpers
var _particles: Array = [] # {"pos", "vel", "size", "col", "life", "max"}
var _popups: Array = [] # {"pos", "text", "col", "life", "max"}
var _smoke_puffs: Array = [] # {"pos", "vel", "r", "alpha"} (Smoke Leak incident!)
var _dust: Array = [] # {"pos", "spd", "sz"}
var _ambient_smoke: Array = [] # {"pos", "vy", "sz", "life"}
var _parallax: Vector2 = Vector2.ZERO
var _result_panel: PanelContainer
var _result_icon: TextureRect
var _result_title: Label
var _result_meta: Label
var _result_desc: Label
var _result_note_lbl: Label
var _result_skip_lbl: Label
var _result_timer: float = 0.0
var _tier_lbl: Label
var _tier_hint_lbl: Label
var _tier_prev: Button
var _tier_next: Button
var _pct_bar: ProgressBar
var _pct_lbl: Label
var _combo_lbl: Label
var _stamp_btn: Button
var _vault_btn: Button
var _hint_lbl: Label
var _audit_lbl: Label
var _directive_lbl: Label
var _last_mouse: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for _i in range(28):
		_dust.append({
			"pos": Vector2(_rng.randf_range(80, 1200), _rng.randf_range(60, 620)),
			"spd": _rng.randf_range(8.0, 22.0),
			"sz": 2.0 if _rng.randf() > 0.35 else 4.0,
		})
	_build_scene()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.parcel_opened.connect(_on_parcel_opened)
	GameState.audit_started.connect(_on_audit_started)
	GameState.run_replaced.connect(_reset_run_view)
	_refresh()

func _build_scene() -> void:
	# Маска посылки по центру коврика
	mask = MaskCanvas.new()
	mask.position = Vector2(360, 198)
	mask.mask_opened.connect(_handle_mask_opened)
	mask.debris_emitted.connect(_spawn_debris)
	mask.seal_popped.connect(func(gp):
		_add_popup(gp - global_position + Vector2(0, -18), Loc.t("desk_seal"), Palette.GOLD)
	)
	mask.progress_changed.connect(func(pct):
		if _pct_bar != null:
			_pct_bar.value = pct * 100.0
		if _pct_lbl != null:
			_pct_lbl.text = "%d%%" % int(round(pct * 100.0))
	)
	add_child(mask)

	# Шредер справа (2.5D)
	shredder = ShredderStation.new()
	shredder.position = Vector2(950, 166)
	shredder.ash_popped.connect(func(gp, amt):
		_add_popup(gp - global_position, "+%s♦" % Palette.fmt_num(amt), Palette.TOXIC)
	)
	add_child(shredder)

	# Помощники поверх стола
	helpers = DeskHelpers.new()
	helpers.mask = mask
	helpers.helper_chomped.connect(func(gp, col): _spawn_debris(gp, col, 2))
	helpers.intern_slammed.connect(func(gp):
		_spawn_debris(gp, Palette.BURN, 12)
		_add_popup(gp - global_position + Vector2(0, -16), "BAM!", Palette.BURN)
	)
	add_child(helpers)

	# Прогресс вскрытия и подсказка над посылкой
	_pct_bar = ProgressBar.new()
	_pct_bar.position = Vector2(346, 158)
	_pct_bar.size = Vector2(396, 18)
	_pct_bar.min_value = 0.0
	_pct_bar.max_value = 100.0
	_pct_bar.show_percentage = false
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Palette.BG_DEEP
	pb_bg.border_color = Palette.STEEL_LT
	pb_bg.set_border_width_all(2)
	var pb_fg := StyleBoxFlat.new()
	pb_fg.bg_color = Palette.TOXIC
	_pct_bar.add_theme_stylebox_override("background", pb_bg)
	_pct_bar.add_theme_stylebox_override("fill", pb_fg)
	add_child(_pct_bar)

	_pct_lbl = Label.new()
	_pct_lbl.position = Vector2(748, 156)
	_pct_lbl.size = Vector2(54, 22)
	Palette.style_label(_pct_lbl, Palette.TOXIC, 13, false)
	_pct_lbl.text = "0%"
	add_child(_pct_lbl)

	_combo_lbl = Label.new()
	_combo_lbl.position = Vector2(804, 156)
	_combo_lbl.size = Vector2(70, 24)
	_combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Palette.style_label(_combo_lbl, Palette.GOLD, 15, true)
	add_child(_combo_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.position = Vector2(360, 540)
	_hint_lbl.size = Vector2(480, 24)
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_hint_lbl, Palette.MUTED, 14)
	add_child(_hint_lbl)

	# Левая колонка: выбор тира + штамп + кнопка 001 + инцидент
	_tier_prev = Button.new()
	_tier_prev.position = Vector2(46, 200)
	_tier_prev.size = Vector2(42, 36)
	Palette.style_button(_tier_prev, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 14, true)
	_tier_prev.text = "<"
	_tier_prev.pressed.connect(func(): _change_tier(-1))
	add_child(_tier_prev)

	_tier_lbl = Label.new()
	_tier_lbl.position = Vector2(92, 198)
	_tier_lbl.size = Vector2(168, 42)
	_tier_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tier_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tier_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_tier_lbl, Palette.NICOTINE_LT, 13)
	add_child(_tier_lbl)

	_tier_next = Button.new()
	_tier_next.position = Vector2(264, 200)
	_tier_next.size = Vector2(42, 36)
	Palette.style_button(_tier_next, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 14, true)
	_tier_next.text = ">"
	_tier_next.pressed.connect(func(): _change_tier(1))
	add_child(_tier_next)

	_tier_hint_lbl = Label.new()
	_tier_hint_lbl.position = Vector2(46, 244)
	_tier_hint_lbl.size = Vector2(260, 22)
	_tier_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_tier_hint_lbl, Palette.GOLD, 12)
	add_child(_tier_hint_lbl)

	_stamp_btn = Button.new()
	_stamp_btn.position = Vector2(46, 480)
	_stamp_btn.size = Vector2(260, 48)
	Palette.style_button(_stamp_btn, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 13, true)
	_stamp_btn.pressed.connect(func():
		GameState.stamp_action()
		_add_popup(Vector2(176, 460), "STAMP!", Palette.GOLD)
	)
	add_child(_stamp_btn)

	_vault_btn = Button.new()
	_vault_btn.position = Vector2(46, 540)
	_vault_btn.size = Vector2(260, 44)
	_vault_btn.visible = false
	Palette.style_button(_vault_btn, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 12, true)
	_vault_btn.pressed.connect(func(): request_ending.emit())
	add_child(_vault_btn)

	_audit_lbl = Label.new()
	_audit_lbl.position = Vector2(360, 114)
	_audit_lbl.size = Vector2(480, 28)
	_audit_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_audit_lbl.visible = false
	Palette.style_label(_audit_lbl, Palette.RED_LT, 14, true)
	add_child(_audit_lbl)

	_directive_lbl = Label.new()
	_directive_lbl.position = Vector2(330, 114)
	_directive_lbl.size = Vector2(540, 28)
	_directive_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_directive_lbl, Palette.GOLD, 14)
	add_child(_directive_lbl)

	# Карточка результата вскрытия (поверх посылки)
	_result_panel = PanelContainer.new()
	_result_panel.position = Vector2(390, 228)
	_result_panel.size = Vector2(420, 246)
	_result_panel.visible = false
	_result_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.GOLD, 12, 6))
	_result_panel.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			_dismiss_result()
	)
	add_child(_result_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	_result_panel.add_child(rv)

	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 12)
	rv.add_child(rh)

	_result_icon = TextureRect.new()
	_result_icon.custom_minimum_size = Vector2(64, 64)
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_result_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rh.add_child(_result_icon)

	var rmeta_box := VBoxContainer.new()
	rmeta_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rh.add_child(rmeta_box)

	_result_title = Label.new()
	_result_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_result_title, Palette.GOLD, 17)
	rmeta_box.add_child(_result_title)

	_result_meta = Label.new()
	Palette.style_label(_result_meta, Palette.TOXIC, 14)
	rmeta_box.add_child(_result_meta)

	_result_desc = Label.new()
	_result_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_desc.custom_minimum_size = Vector2(380, 72)
	Palette.style_label(_result_desc, Palette.PAPER_LT, 14)
	rv.add_child(_result_desc)

	_result_note_lbl = Label.new()
	_result_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_note_lbl.visible = false
	Palette.style_label(_result_note_lbl, Palette.MAGENTA, 13)
	rv.add_child(_result_note_lbl)

	_result_skip_lbl = Label.new()
	_result_skip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Palette.style_label(_result_skip_lbl, Palette.MUTED, 11)
	rv.add_child(_result_skip_lbl)

	mask.spawn_parcel(int(GameState.data.get("selected_tier", 0)))

func _reset_run_view() -> void:
	_smoke_puffs.clear()
	_particles.clear()
	_popups.clear()
	_dismiss_result(true)

func _change_tier(dir: int) -> void:
	var max_t := int(GameState.stats.get("max_tier", 0))
	var cur := int(GameState.data.get("selected_tier", 0))
	var nxt := clampi(cur + dir, 0, max_t)
	if nxt != cur:
		GameState.data["selected_tier"] = nxt
		AudioSynth.play("coin", 0.9 + nxt * 0.08, -7.0)
		_dismiss_result(true)
		_refresh()

func _handle_mask_opened(tier: int, seal_broken: bool, match3: bool, is_golden: bool) -> void:
	GameState.open_parcel(tier, seal_broken, match3, is_golden)

func _on_parcel_opened(res: Dictionary) -> void:
	var obj: Dictionary = res["obj"]
	var rarity := String(res["rarity"])
	var rcol: Color = Palette.RARITY_COLOR.get(rarity, Palette.TOXIC)
	_result_icon.texture = PixelArt.get_object_icon(String(obj["icon"]), rarity)
	var badge := Loc.t("class_" + rarity)
	if bool(res["is_new"]):
		badge += " · " + Loc.t("new_entry")
	_result_title.text = "%s — %s" % [String(obj["code"]), Loc.pick(obj["name_ru"], obj["name_en"])]
	_result_title.add_theme_color_override("font_color", rcol)
	var bonus := ""
	if bool(res["match3"]):
		bonus = " · " + Loc.t("desk_match3")
	if bool(res.get("golden", false)):
		bonus += " · GOLD ×1.75!"
	_result_meta.text = "[%s]  +%s₮  +%s♦%s" % [badge, Palette.fmt_num(float(res["cash"])), Palette.fmt_num(float(res["ash"])), bonus]
	_result_desc.text = Loc.pick(obj["desc_ru"], obj["desc_en"])
	var note_dict: Dictionary = res.get("note", {})
	if not note_dict.is_empty():
		var nt: String = Loc.pick(String(note_dict["title_ru"]), String(note_dict["title_en"]))
		_result_note_lbl.text = Loc.tf("result_note_banner", [int(GameState.data["notes"].size()), nt])
		_result_note_lbl.visible = true
	else:
		_result_note_lbl.visible = false
	_result_skip_lbl.text = Loc.t("result_click_skip")
	_result_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, rcol, 12, 6))
	_result_panel.visible = true
	var show_longer: bool = (not note_dict.is_empty()) or int(GameState.data.get("opened_count", 0)) == 1
	_result_timer = 3.4 if show_longer else 1.65
	_spawn_debris(mask.global_position + mask.size * 0.5, rcol, 24)
	_add_popup(Vector2(600, 190), "+%s₮" % Palette.fmt_num(float(res["cash"])), Palette.GOLD)

func _dismiss_result(force_spawn: bool = false) -> void:
	if _result_panel.visible or force_spawn:
		_result_panel.visible = false
		_result_timer = 0.0
		mask.spawn_parcel(int(GameState.data.get("selected_tier", 0)))

func _on_audit_started(audit: Dictionary) -> void:
	if audit["id"] == "smoke_leak":
		_smoke_puffs.clear()
		for _i in range(18):
			_smoke_puffs.append({
				"pos": Vector2(_rng.randf_range(340, 860), _rng.randf_range(170, 520)),
				"vel": Vector2(_rng.randf_range(-18, 18), _rng.randf_range(-12, 12)),
				"r": _rng.randf_range(42, 74),
				"alpha": 0.78,
			})

func _spawn_debris(gpos: Vector2, col: Color, count: int) -> void:
	var lp := gpos - global_position
	for _i in range(count):
		_particles.append({
			"pos": lp + Vector2(_rng.randf_range(-8, 8), _rng.randf_range(-8, 8)),
			"vel": Vector2(_rng.randf_range(-180, 180), _rng.randf_range(-240, -60)),
			"size": _rng.randf_range(5.0, 10.0),
			"col": col if _rng.randf() > 0.2 else col.lightened(0.25),
			"life": _rng.randf_range(0.45, 0.9),
			"max": 0.9,
		})

func _add_popup(lpos: Vector2, txt: String, col: Color) -> void:
	_popups.append({"pos": lpos, "text": txt, "col": col, "life": 1.1, "max": 1.1})

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var speed := mm.position.distance_to(_last_mouse)
		_last_mouse = mm.position
		# Взмах курсора разгоняет дым (Smoke Leak incident!)
		if not _smoke_puffs.is_empty() and speed > 8.0:
			for puff in _smoke_puffs:
				var d := mm.position.distance_to(puff["pos"])
				if d < float(puff["r"]) + 40.0:
					puff["alpha"] = float(puff["alpha"]) - 0.14
					puff["vel"] = (puff["pos"] - mm.position).normalized() * 140.0
	elif event is InputEventMouseButton and event.pressed and _result_panel.visible:
		_dismiss_result()

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if GameState.is_paused():
		queue_redraw()
		return
	_t += dt
	# 2.5D мягкий параллакс за курсором
	var vp := get_viewport_rect().size
	var mp := get_local_mouse_position()
	var target_px := Vector2(clampf((mp.x / maxf(1.0, vp.x) - 0.5) * 2.0, -1.0, 1.0), clampf((mp.y / maxf(1.0, vp.y) - 0.5) * 2.0, -1.0, 1.0))
	_parallax = _parallax.lerp(target_px, dt * 4.5)

	if _result_timer > 0.0:
		_result_timer -= dt
		if _result_timer <= 0.0:
			_dismiss_result()

	# Пыль в свете лампы
	for d in _dust:
		var dp: Vector2 = d["pos"]
		dp.y -= float(d["spd"]) * dt
		dp.x += sin(_t + dp.y * 0.02) * 8.0 * dt
		if dp.y < 52.0:
			dp.y = 660.0
			dp.x = _rng.randf_range(80, 1200)
		d["pos"] = dp

	# Лёгкий дымок из кружки кофе
	if _rng.randf() < 0.08:
		_ambient_smoke.append({
			"pos": Vector2(118 + _rng.randf_range(-6, 6), 368),
			"vy": _rng.randf_range(16.0, 28.0),
			"sz": _rng.randf_range(8.0, 14.0),
			"life": 1.6,
		})
	var sm_keep: Array = []
	for s in _ambient_smoke:
		s["life"] = float(s["life"]) - dt
		var sp: Vector2 = s["pos"]
		sp.y -= float(s["vy"]) * dt
		sp.x += sin(_t * 2.5 + sp.y * 0.05) * 14.0 * dt
		s["pos"] = sp
		if float(s["life"]) > 0.0:
			sm_keep.append(s)
	_ambient_smoke = sm_keep

	# Частицы-обрывки
	var p_keep: Array = []
	for p in _particles:
		p["life"] = float(p["life"]) - dt
		var vel: Vector2 = p["vel"]
		vel.y += 640.0 * dt
		var pos: Vector2 = p["pos"] + vel * dt
		if pos.y > 620.0:
			pos.y = 620.0
			vel.y *= -0.35
			vel.x *= 0.7
		p["pos"] = pos
		p["vel"] = vel
		if float(p["life"]) > 0.0:
			p_keep.append(p)
	_particles = p_keep

	# Всплывашки
	var pop_keep: Array = []
	for po in _popups:
		po["life"] = float(po["life"]) - dt
		po["pos"] = (po["pos"] as Vector2) + Vector2(0, -34.0 * dt)
		if float(po["life"]) > 0.0:
			pop_keep.append(po)
	_popups = pop_keep

	# Инцидент «Утечка дыма»
	if not GameState.active_audit.is_empty() and GameState.active_audit["id"] == "smoke_leak":
		if _smoke_puffs.size() < 12 and _rng.randf() < 0.03:
			_smoke_puffs.append({
				"pos": Vector2(_rng.randf_range(340, 860), _rng.randf_range(170, 520)),
				"vel": Vector2(_rng.randf_range(-16, 16), _rng.randf_range(-10, 10)),
				"r": _rng.randf_range(44, 72),
				"alpha": 0.75,
			})
		var cyc := int(GameState.stats.get("cyclone", 0.0))
		var sk: Array = []
		for pf in _smoke_puffs:
			var v: Vector2 = pf["vel"]
			pf["pos"] = (pf["pos"] as Vector2) + v * dt
			pf["vel"] = v * 0.96
			if cyc > 0:
				pf["alpha"] = float(pf["alpha"]) - 0.16 * cyc * dt
			if float(pf["alpha"]) > 0.05:
				sk.append(pf)
		_smoke_puffs = sk
	else:
		_smoke_puffs.clear()

	# Комбо + аудит HUD
	_combo_lbl.text = (Loc.tf("hud_combo", [GameState.combo]) if GameState.combo > 1.05 else "")
	if not GameState.active_audit.is_empty():
		var au := GameState.active_audit
		_audit_lbl.visible = true
		_directive_lbl.visible = false
		_audit_lbl.text = "%s · %s" % [
			Loc.tf("audit_banner", [Loc.pick(au["name_ru"], au["name_en"])]),
			Loc.tf("audit_timer", [int(ceil(float(au["left"])))]),
		]
	else:
		_audit_lbl.visible = false
		_directive_lbl.visible = true
		_directive_lbl.text = _get_directive_text()
	_update_hint_text()
	queue_redraw()

func _get_directive_text() -> String:
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	if bool(GameState.data.get("vault_unlocked", false)):
		return Loc.t("dir_breach_vault")
	if opened_n == 0:
		return Loc.t("dir_first_pack")
	if opened_n <= 2 and float(GameState.data.get("ash", 0.0)) < 12.0 and int(GameState.data.get("shred_queue", 0)) > 0:
		return Loc.t("dir_first_shred")
	if GameState.data["tree"].size() <= 1 and GameState.has_affordable_upgrade():
		return Loc.t("dir_buy_upgrade")
	var ms: Dictionary = GameState.get_next_milestone()
	var key: String = String(ms["label_key"])
	var cur_s: String = Palette.fmt_num(float(ms["cur"]))
	match key:
		"ms_t2": return Loc.tf("dir_to_tier2", [cur_s])
		"ms_t3": return Loc.tf("dir_to_tier3", [cur_s])
		"ms_777": return Loc.tf("dir_to_777", [cur_s])
		"ms_krsk": return Loc.tf("dir_to_krsk", [cur_s])
		_: return Loc.tf("dir_to_vault", [Palette.fmt_num(float(GameState.data.get("lifetime_tugriki", 0.0)))])

func _update_hint_text() -> void:
	if not _smoke_puffs.is_empty():
		_hint_lbl.text = Loc.t("desk_smoke_hint")
	elif mask != null and not mask.is_open and not mask.seal_broken and int(GameState.data.get("opened_count", 0)) < 3:
		_hint_lbl.text = Loc.t("desk_hint_seal")
	elif mask != null and not mask.is_open and mask.tier == 1:
		_hint_lbl.text = Loc.t("desk_hint_scratcher")
	else:
		_hint_lbl.text = Loc.tf("desk_hint_count", [int(GameState.data.get("opened_count", 0))])

func _refresh() -> void:
	var cur := int(GameState.data.get("selected_tier", 0))
	var max_t := int(GameState.stats.get("max_tier", 0))
	var pdef := DataRegistry.get_parcel(cur)
	_tier_lbl.text = "%s\n%s" % [Loc.tf("tier_label", [cur + 1]), Loc.pick(pdef["name_ru"], pdef["name_en"])]
	_tier_prev.disabled = cur <= 0
	_tier_next.disabled = cur >= max_t
	var next_tier_nodes: Array = ["", "tier_2", "tier_3", "tier_4", "tier_5", "tier_6"]
	if max_t >= 5:
		_tier_hint_lbl.text = Loc.t("tier_maxed_lbl")
		_tier_hint_lbl.add_theme_color_override("font_color", Palette.CYAN)
	else:
		var next_id: String = String(next_tier_nodes[max_t + 1])
		var ndef: Dictionary = DataRegistry.get_node_def(next_id)
		if GameState.can_buy_node(next_id):
			_tier_hint_lbl.text = Loc.t("tier_ready_tree")
			_tier_hint_lbl.add_theme_color_override("font_color", Palette.TOXIC)
		else:
			var ncost: float = float(ndef.get("base", 0.0))
			_tier_hint_lbl.text = Loc.tf("tier_locked_cost", [Palette.fmt_num(ncost)])
			_tier_hint_lbl.add_theme_color_override("font_color", Palette.MUTED)
	var cam_open: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "curator_eye" and bool(GameState.active_audit["curator_open"])
	var has_rcpt: bool = GameState.pending_gold_receipts > 0
	var is_jam: bool = GameState.shred_jam_clicks > 0
	if cam_open:
		_stamp_btn.text = Loc.t("stamp_cam")
		Palette.style_button(_stamp_btn, Palette.RED, Palette.GOLD, Palette.WHITE, 12, true)
	elif has_rcpt:
		_stamp_btn.text = Loc.tf("stamp_receipt", [GameState.pending_gold_receipts])
		Palette.style_button(_stamp_btn, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 12, true)
	elif is_jam:
		_stamp_btn.text = Loc.t("stamp_jam")
		Palette.style_button(_stamp_btn, Palette.BURN_DK, Palette.GOLD, Palette.WHITE, 12, true)
	else:
		_stamp_btn.text = Loc.t("stamp_idle")
		Palette.style_button(_stamp_btn, Palette.CONCRETE_DK, Palette.STEEL, Palette.MUTED, 11, true)
	_vault_btn.visible = bool(GameState.data.get("vault_unlocked", false))
	_vault_btn.text = Loc.t("desk_open_vault")
	_directive_lbl.text = _get_directive_text()
	_update_hint_text()
	if int(GameState.data.get("opened_count", 0)) == 0 and _result_panel.visible:
		_dismiss_result(true)

func _draw() -> void:
	var w := maxf(1280.0, size.x)
	var h := maxf(720.0, size.y)
	var px_wall := _parallax * -10.0
	var px_desk := _parallax * -4.0

	# 1. Задняя бетонная стена подсобки (2.5D параллакс!)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	var wall_y := 52.0 + px_wall.y * 0.4
	draw_rect(Rect2(-20 + px_wall.x, wall_y, w + 40, 290), Palette.CONCRETE_DK)
	# Плиты бетона
	for bx in range(-20, 1340, 160):
		draw_rect(Rect2(bx + px_wall.x, wall_y, 2, 290), Palette.BG_ROOM)
	draw_rect(Rect2(-20 + px_wall.x, wall_y + 150, w + 40, 3), Palette.BG_ROOM)
	# Полка с флаконами «Дым'ОК» слева на стене
	var sh_x := 896.0 + px_wall.x
	var sh_y := 112.0 + px_wall.y * 0.4
	draw_rect(Rect2(sh_x, sh_y + 22, 168, 6), Palette.DESK_DK)
	draw_rect(Rect2(sh_x, sh_y + 22, 168, 6), Palette.INK, false, 2.0)
	var bottle_cols: Array = [Palette.MAGENTA, Palette.CYAN, Palette.TOXIC, Palette.GOLD, Palette.RED_LT]
	for bi in range(5):
		var bx0 := sh_x + 14.0 + bi * 30.0
		draw_rect(Rect2(bx0, sh_y + 2, 14, 20), bottle_cols[bi])
		draw_rect(Rect2(bx0 + 3, sh_y - 4, 8, 6), Palette.PAPER_LT)
		draw_rect(Rect2(bx0, sh_y + 2, 14, 20), Palette.INK, false, 1.5)
	# Неоновая полоска (криво повешена)
	var neon_on: bool = (int(_t * 6.0) % 17) != 0
	var neon_col := Palette.AMBER if neon_on else Palette.GOLD_DK
	draw_rect(Rect2(44 + px_wall.x, 96 + px_wall.y * 0.4, 152, 4), neon_col)
	# Трафарет на стене
	draw_string(Palette.get_title_font(), Vector2(44 + px_wall.x, 128 + px_wall.y * 0.4), "ДЫМ'ОК // 156", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.32, 0.38, 0.46, 0.65))
	draw_string(Palette.get_ui_font(), Vector2(44 + px_wall.x, 154 + px_wall.y * 0.4), Loc.t("desk_header"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.NICOTINE_DK)
	# Вентрешётка под потолком
	draw_rect(Rect2(550 + px_wall.x, 62 + px_wall.y * 0.3, 180, 38), Palette.INK)
	for gx in range(560, 720, 16):
		draw_rect(Rect2(gx + px_wall.x, 66 + px_wall.y * 0.3, 6, 30), Palette.STEEL_DK)

	# 2. 2.5D стол в перспективе (задняя кромка → плоскость → толстый передний торец)
	var desk_top := 142.0 + px_desk.y * 0.4
	draw_rect(Rect2(-16 + px_desk.x, desk_top, w + 32, 476), Palette.DESK)
	for wy in range(int(desk_top) + 28, 610, 44):
		draw_rect(Rect2(-16 + px_desk.x, wy, w + 32, 2), Color(0.08, 0.04, 0.02, 0.16))
	draw_rect(Rect2(-16 + px_desk.x, desk_top, w + 32, 8), Palette.DESK_LT)
	draw_rect(Rect2(-16 + px_desk.x, 618 + px_desk.y * 0.4, w + 32, 34), Palette.DESK_DK)
	draw_rect(Rect2(-16 + px_desk.x, 618 + px_desk.y * 0.4, w + 32, 4), Palette.DESK_EDGE)
	draw_rect(Rect2(-16 + px_desk.x, 652 + px_desk.y * 0.4, w + 32, 70), Palette.INK)
	# Тёплый отблеск из-под плитки (намёк на шахту n02/n08)
	var vent_glow := 0.14 + sin(_t * 2.2) * 0.05
	draw_rect(Rect2(60 + px_desk.x, 662 + px_desk.y * 0.4, 210, 10), Color(1.0, 0.48, 0.20, vent_glow))
	draw_line(Vector2(118 + px_desk.x, 668 + px_desk.y * 0.4), Vector2(180 + px_desk.x, 694 + px_desk.y * 0.4), Color(0.05, 0.03, 0.04, 0.8), 2.0)

	# Рабочий коврик для резки (под маской!)
	var mat_r := Rect2(334 + px_desk.x * 0.5, 184, 532, 348)
	draw_rect(Rect2(mat_r.position + Vector2(6, 6), mat_r.size), Color(0, 0, 0, 0.55))
	draw_rect(mat_r, Palette.MAT)
	draw_rect(mat_r, Palette.MAT_LT, false, 3.0)
	for mx in range(int(mat_r.position.x) + 32, int(mat_r.end.x), 32):
		draw_rect(Rect2(mx, mat_r.position.y + 8, 1, mat_r.size.y - 16), Palette.MAT_DK)
	for my in range(int(mat_r.position.y) + 32, int(mat_r.end.y), 32):
		draw_rect(Rect2(mat_r.position.x + 8, my, mat_r.size.x - 16, 1), Palette.MAT_DK)

	# Подложка под селектор партии для контраста на дереве
	draw_rect(Rect2(36, 188, 280, 86), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(36, 188, 280, 86), Palette.BG_ROOM)
	draw_rect(Rect2(36, 188, 280, 86), Palette.STEEL, false, 2.0)

	# 3. Стопка «следующих посылок» слева (2.5D)
	var pdef := DataRegistry.get_parcel(int(GameState.data.get("selected_tier", 0)))
	var sc := Color(String(pdef["col_mid"]))
	var sc_dk := Color(String(pdef["col_dk"]))
	for i in range(3):
		var sx := 74.0 + i * 5.0
		var sy := 290.0 - i * 10.0
		draw_rect(Rect2(sx + 6, sy + 6, 196, 48), Color(0, 0, 0, 0.45))
		draw_rect(Rect2(sx, sy, 196, 42), sc if i == 2 else sc_dk)
		draw_rect(Rect2(sx, sy + 42, 196, 8), sc_dk.darkened(0.35))
		draw_rect(Rect2(sx, sy, 196, 50), Palette.INK, false, 2.0)
	draw_string(Palette.get_ui_font(), Vector2(88, 300), Loc.t("desk_next") + " " + Loc.tf("tier_label", [int(GameState.data.get("selected_tier", 0)) + 1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Palette.INK)

	# Кружка кофе (слева, с дымком!)
	draw_rect(Rect2(96, 386, 46, 50), Palette.INK)
	draw_rect(Rect2(99, 389, 40, 44), Palette.PAPER)
	draw_rect(Rect2(138, 398, 12, 22), Palette.PAPER, false, 4.0)
	draw_rect(Rect2(101, 391, 36, 10), Palette.RUST_DK)
	draw_string(Palette.get_ui_font(), Vector2(104, 422), "ККТ", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.RED_DK)
	for s in _ambient_smoke:
		var a := clampf(float(s["life"]) / 1.6, 0.0, 0.45)
		var sz := float(s["sz"])
		draw_rect(Rect2((s["pos"] as Vector2) - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), Color(0.85, 0.85, 0.92, a))

	# Пепельница рядом с кружкой
	draw_rect(Rect2(174, 412, 72, 28), Palette.INK)
	draw_rect(Rect2(177, 415, 66, 22), Palette.STEEL_DK)
	draw_rect(Rect2(186, 418, 48, 12), Palette.SMOKE)
	draw_rect(Rect2(204, 416, 18, 4), Palette.PAPER_LT)
	draw_rect(Rect2(222, 416, 4, 4), Palette.BURN)

	# 4. Висящая лампа + тёплое световое пятно (атмосфера!)
	var lamp_x := 600.0 + sin(_t * 0.8) * 6.0 + px_wall.x * 0.5
	draw_rect(Rect2(lamp_x - 2, 0, 4, 58), Palette.INK)
	draw_colored_polygon(PackedVector2Array([
		Vector2(lamp_x - 36, 72), Vector2(lamp_x + 36, 72),
		Vector2(lamp_x + 410, 620), Vector2(lamp_x - 410, 620)
	]), Palette.LAMP_WARM)
	draw_rect(Rect2(lamp_x - 44, 56, 88, 16), Palette.GOLD_DK)
	draw_rect(Rect2(lamp_x - 44, 56, 88, 16), Palette.INK, false, 2.0)
	draw_rect(Rect2(lamp_x - 16, 70, 32, 6), Palette.GOLD)

	# Пылинки
	for d in _dust:
		var sz := float(d["sz"])
		draw_rect(Rect2(d["pos"], Vector2(sz, sz)), Color(1.0, 0.92, 0.72, 0.35))

	# 5. Глаз Куратора при инциденте curator_eye
	if not GameState.active_audit.is_empty() and GameState.active_audit["id"] == "curator_eye":
		var open_amt := 1.0 if bool(GameState.active_audit["curator_open"]) else 0.1
		var eye_tex := PixelArt.get_eye_sprite(open_amt)
		draw_texture_rect(eye_tex, Rect2(576, 62, 128, 72), false)

	# 6. Инцидент «Утечка дыма» поверх стола
	for pf in _smoke_puffs:
		var r := float(pf["r"])
		var a := float(pf["alpha"])
		var p: Vector2 = pf["pos"]
		draw_rect(Rect2(p - Vector2(r, r * 0.65), Vector2(r * 2.0, r * 1.3)), Color(0.28, 0.24, 0.36, a))
		draw_rect(Rect2(p - Vector2(r * 0.6, r * 0.8), Vector2(r * 1.2, r * 0.9)), Color(0.45, 0.40, 0.56, a * 0.8))

	# 7. Физические пиксельные крошки
	for p in _particles:
		var a := clampf(float(p["life"]) / float(p["max"]), 0.0, 1.0)
		var sz := float(p["size"])
		var col: Color = p["col"]
		draw_rect(Rect2((p["pos"] as Vector2) - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), Color(col.r, col.g, col.b, a))

	# 8. Всплывающие цифры
	var f := Palette.get_title_font()
	for po in _popups:
		var a := clampf(float(po["life"]) / float(po["max"]), 0.0, 1.0)
		var c: Color = po["col"]
		var pp: Vector2 = po["pos"]
		draw_string(f, pp + Vector2(2, 2), String(po["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, a))
		draw_string(f, pp, String(po["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(c.r, c.g, c.b, a))

	# 9. Активные баффы 777 / КРСК прямо над шредером
	if not GameState.active_buffs.is_empty():
		var bx := 950.0
		var by := 134.0
		var ui_f := Palette.get_ui_font()
		for bk in GameState.active_buffs.keys():
			var bkey := String(bk)
			var sec := int(ceil(float(GameState.active_buffs[bk])))
			var lbl_txt := ""
			var bcol := Palette.GOLD
			if bkey == "krsk_surge":
				lbl_txt = Loc.tf("buff_surge", [sec])
				bcol = Palette.AMBER
			elif bkey == "veil":
				lbl_txt = "VEIL ×3 %ds" % sec
				bcol = Palette.MAGENTA
			elif bkey == "surge":
				lbl_txt = "SURGE %ds" % sec
				bcol = Palette.CYAN
			elif bkey == "hot":
				lbl_txt = "HOT ×2.5 %ds" % sec
				bcol = Palette.BURN
			elif bkey == "magnet":
				lbl_txt = "MAGNET %ds" % sec
				bcol = Palette.TOXIC
			else:
				lbl_txt = "%s %ds" % [bkey.to_upper(), sec]
			draw_rect(Rect2(bx, by, 132, 22), Palette.BG_ROOM)
			draw_rect(Rect2(bx, by, 132, 22), bcol, false, 2.0)
			draw_string(ui_f, Vector2(bx + 6, by + 16), lbl_txt, HORIZONTAL_ALIGNMENT_LEFT, 120, 11, bcol)
			bx += 138.0
			if bx > 1180.0:
				bx = 950.0
				by -= 26.0

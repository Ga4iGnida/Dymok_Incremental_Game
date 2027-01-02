class_name DeskStation
extends Control

signal request_ending
signal request_open_tree(node_id: String)
signal request_open_krsk
signal request_open_pending_perk

const ROOM_EARLY_PATH := "res://assets/art/desk_room_early.png"
const ROOM_LATE_PATH := "res://assets/art/desk_room_late.png"

var mask: MaskCanvas
var shredder: ShredderStation
var helpers: DeskHelpers
var _fx_layer: Control
var _room_early_tex: Texture2D = null
var _room_late_tex: Texture2D = null
var _particles: Array = []
var _popups: Array = []
var _smoke_puffs: Array = []
var _dust: Array = []
var _receipts: Array = []
var _receipt_lbl: Label
var _last_result_data: Dictionary = {}
var _bar_bg: ColorRect
var _parallax: Vector2 = Vector2.ZERO
var _result_panel: PanelContainer
var _result_icon: TextureRect
var _result_title: Label
var _result_meta: Label
var _result_desc: Label
var _result_note_lbl: Label
var _result_next_btn: Button
var _result_pending_new: bool = false
var _dup_next_timer: float = 0.0
var _tier_lbl: Label
var _tier_hint_lbl: Label
var _tier_prev: Button
var _tier_next: Button
var _pct_bar: ProgressBar
var _pct_lbl: Label
var _combo_lbl: Label
var _combo_bar: ProgressBar
var _peel_btn: Button
var _mat_action_btn: Button
var _fan_btn: Button
var _writeoff_btn: Button
var _stamp_btn: Button
var _crew_btn: Button
var _protocol_btn: Button
var _vault_btn: Button
var _pending_perk_btn: Button
var _loto_bar: HBoxContainer
var _loto_cashout_btn: Button
var _loto_risk_btn: Button
var _hint_lbl: Label
var _audit_lbl: Label
var _directive_lbl: Label
var _directive_bg: ColorRect
var _sel_panel: PanelContainer
var _last_mouse: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(ROOM_EARLY_PATH):
		_room_early_tex = load(ROOM_EARLY_PATH) as Texture2D
	if ResourceLoader.exists(ROOM_LATE_PATH):
		_room_late_tex = load(ROOM_LATE_PATH) as Texture2D
	for _i in range(24):
		_dust.append({
			"pos": Vector2(_rng.randf_range(260, 960), _rng.randf_range(70, 580)),
			"spd": _rng.randf_range(8.0, 20.0),
			"sz": 2.0 if _rng.randf() > 0.35 else 3.0,
		})
	_build_scene()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_refresh()
	)
	GameState.parcel_opened.connect(_on_parcel_opened)
	GameState.auto_dup_batch.connect(_push_belt_receipt)
	GameState.audit_started.connect(_on_audit_started)
	GameState.run_replaced.connect(_reset_run_view)
	_refresh()

func _build_scene() -> void:
	_directive_bg = ColorRect.new()
	_directive_bg.position = Vector2(310, 62)
	_directive_bg.size = Vector2(580, 32)
	_directive_bg.color = Color(0.03, 0.04, 0.07, 0.80)
	_directive_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_directive_bg)

	_directive_lbl = Label.new()
	_directive_lbl.position = Vector2(316, 64)
	_directive_lbl.size = Vector2(568, 28)
	_directive_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_directive_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Palette.style_label(_directive_lbl, Palette.GOLD, 13)
	add_child(_directive_lbl)

	_audit_lbl = Label.new()
	_audit_lbl.position = Vector2(316, 64)
	_audit_lbl.size = Vector2(568, 28)
	_audit_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_audit_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_audit_lbl.visible = false
	Palette.style_label(_audit_lbl, Palette.RED_LT, 13, true)
	add_child(_audit_lbl)

	_bar_bg = ColorRect.new()
	_bar_bg.position = Vector2(352, 138)
	_bar_bg.size = Vector2(494, 28)
	_bar_bg.color = Color(0.03, 0.04, 0.07, 0.78)
	_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_bg.visible = false
	add_child(_bar_bg)

	_pct_bar = ProgressBar.new()
	_pct_bar.position = Vector2(360, 145)
	_pct_bar.size = Vector2(280, 14)
	_pct_bar.min_value = 0.0
	_pct_bar.max_value = 100.0
	_pct_bar.show_percentage = false
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Palette.BG_DEEP
	pb_bg.border_color = Palette.STEEL_LT
	pb_bg.set_border_width_all(1)
	var pb_fg := StyleBoxFlat.new()
	pb_fg.bg_color = Palette.TOXIC
	_pct_bar.add_theme_stylebox_override("background", pb_bg)
	_pct_bar.add_theme_stylebox_override("fill", pb_fg)
	_pct_bar.visible = false
	add_child(_pct_bar)

	_pct_lbl = Label.new()
	_pct_lbl.position = Vector2(646, 141)
	_pct_lbl.size = Vector2(52, 22)
	Palette.style_label(_pct_lbl, Palette.TOXIC, 13, false)
	_pct_lbl.text = "0%"
	_pct_lbl.visible = false
	add_child(_pct_lbl)

	_combo_lbl = Label.new()
	_combo_lbl.position = Vector2(704, 141)
	_combo_lbl.size = Vector2(56, 22)
	_combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Palette.style_label(_combo_lbl, Palette.GOLD, 13, true)
	add_child(_combo_lbl)

	# Combo decay timer bar (G2!)
	_combo_bar = ProgressBar.new()
	_combo_bar.position = Vector2(768, 147)
	_combo_bar.size = Vector2(66, 10)
	_combo_bar.min_value = 0.0
	_combo_bar.max_value = 100.0
	_combo_bar.show_percentage = false
	var cbg := StyleBoxFlat.new()
	cbg.bg_color = Palette.BG_DEEP
	var cfg := StyleBoxFlat.new()
	cfg.bg_color = Palette.GOLD
	_combo_bar.add_theme_stylebox_override("background", cbg)
	_combo_bar.add_theme_stylebox_override("fill", cfg)
	_combo_bar.visible = false
	add_child(_combo_bar)

	mask = MaskCanvas.new()
	mask.position = Vector2(360, 198)
	mask.mask_opened.connect(_handle_mask_opened)
	mask.debris_emitted.connect(_spawn_debris)
	mask.seal_popped.connect(func(gp):
		_add_popup(gp - global_position + Vector2(0, -18), Loc.t("desk_seal"), Palette.GOLD)
	)
	mask.progress_changed.connect(func(pct):
		var show_p: bool = pct > 0.005
		if _pct_bar != null:
			_pct_bar.value = pct * 100.0
			_pct_bar.visible = show_p
		if _pct_lbl != null:
			_pct_lbl.text = "%d%%" % int(round(pct * 100.0))
			_pct_lbl.visible = show_p
		if _bar_bg != null:
			_bar_bg.visible = show_p
	)
	mask.scratcher_choice_ready.connect(func():
		if _loto_bar != null and mask.tier == 1:
			_loto_bar.visible = true
			_loto_cashout_btn.grab_focus()
	)
	mask.latch_released.connect(func(_side):
		_add_popup(Vector2(600, 274), Loc.t("desk_latch_released"), Palette.CYAN)
	)
	mask.material_action_changed.connect(func(label_key: String):
		if _mat_action_btn != null:
			var clip_active: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "clip_jam" and not bool(GameState.active_audit.get("clip_pulled", false))
			_mat_action_btn.visible = (label_key != "" and not clip_active)
			if label_key != "":
				_mat_action_btn.text = Loc.t(label_key)
	)
	add_child(mask)

	shredder = ShredderStation.new()
	shredder.position = Vector2(952, 206)
	shredder.ash_popped.connect(func(gp, amt):
		_add_popup(gp - global_position, "+%s♦" % Palette.fmt_num(amt), Palette.TOXIC)
	)
	add_child(shredder)

	helpers = DeskHelpers.new()
	helpers.mask = mask
	helpers.helper_chomped.connect(func(gp, col): _spawn_debris(gp, col, 2))
	helpers.intern_slammed.connect(func(gp):
		_spawn_debris(gp, Palette.BURN, 12)
		_add_popup(gp - global_position + Vector2(0, -16), "BAM!", Palette.BURN)
	)
	add_child(helpers)

	# P2 Scratcher safe cashout vs risk 3rd window choice (G1)
	_loto_bar = HBoxContainer.new()
	_loto_bar.position = Vector2(390, 520)
	_loto_bar.size = Vector2(420, 34)
	_loto_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_loto_bar.add_theme_constant_override("separation", 12)
	_loto_bar.visible = false
	add_child(_loto_bar)

	_loto_cashout_btn = Button.new()
	_loto_cashout_btn.custom_minimum_size = Vector2(190, 34)
	Palette.style_button(_loto_cashout_btn, Palette.TOXIC_DK, Palette.GOLD, Palette.WHITE, 12)
	_loto_cashout_btn.pressed.connect(func():
		_loto_bar.visible = false
		mask.cashout_scratcher_safe()
	)
	_loto_bar.add_child(_loto_cashout_btn)

	_loto_risk_btn = Button.new()
	_loto_risk_btn.custom_minimum_size = Vector2(190, 34)
	Palette.style_button(_loto_risk_btn, Palette.CONCRETE, Palette.AMBER, Palette.WHITE, 12)
	_loto_risk_btn.pressed.connect(func():
		_loto_bar.visible = false
		mask.confirm_scratcher_risk()
	)
	_loto_bar.add_child(_loto_risk_btn)
	_loto_cashout_btn.focus_neighbor_right = _loto_risk_btn.get_path()
	_loto_risk_btn.focus_neighbor_left = _loto_cashout_btn.get_path()

	_peel_btn = Button.new()
	_peel_btn.position = Vector2(468, 528)
	_peel_btn.size = Vector2(264, 34)
	Palette.style_button(_peel_btn, Palette.MAT, Palette.GOLD, Palette.WHITE, 12)
	add_child(_peel_btn)

	_mat_action_btn = Button.new()
	_mat_action_btn.position = Vector2(36, 434)
	_mat_action_btn.size = Vector2(280, 38)
	_mat_action_btn.clip_text = true
	_mat_action_btn.visible = false
	Palette.style_button(_mat_action_btn, Palette.TOXIC_DK, Palette.GOLD, Palette.WHITE, 11, true)
	_mat_action_btn.pressed.connect(func(): mask.trigger_material_action())
	add_child(_mat_action_btn)

	_fan_btn = Button.new()
	_fan_btn.position = Vector2(36, 480)
	_fan_btn.size = Vector2(280, 38)
	_fan_btn.clip_text = true
	_fan_btn.visible = false
	Palette.style_button(_fan_btn, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 11, true)
	_fan_btn.pressed.connect(func():
		var cnt: int = GameState.use_exhaust_fan()
		if cnt > 0:
			for pf in _smoke_puffs:
				pf["alpha"] = maxf(0.0, float(pf["alpha"]) - 0.55)
	)
	add_child(_fan_btn)

	_writeoff_btn = Button.new()
	_writeoff_btn.position = Vector2(36, 480)
	_writeoff_btn.size = Vector2(280, 36)
	_writeoff_btn.clip_text = true
	_writeoff_btn.visible = false
	Palette.style_button(_writeoff_btn, Palette.CONCRETE, Palette.GOLD, Palette.PAPER_LT, 11)
	_writeoff_btn.pressed.connect(func(): GameState.writeoff_gold_receipt())
	add_child(_writeoff_btn)

	_pending_perk_btn = Button.new()
	_pending_perk_btn.position = Vector2(36, 526)
	_pending_perk_btn.size = Vector2(280, 38)
	_pending_perk_btn.clip_text = true
	_pending_perk_btn.visible = false
	Palette.style_button(_pending_perk_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 11, true)
	_pending_perk_btn.pressed.connect(func(): request_open_pending_perk.emit())
	add_child(_pending_perk_btn)

	_hint_lbl = Label.new()
	_hint_lbl.position = Vector2(310, 566)
	_hint_lbl.size = Vector2(580, 24)
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_hint_lbl, Palette.PAPER_LT, 13)
	add_child(_hint_lbl)

	_receipt_lbl = Label.new()
	_receipt_lbl.position = Vector2(320, 600)
	_receipt_lbl.size = Vector2(560, 72)
	_receipt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_receipt_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_receipt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Palette.style_label(_receipt_lbl, Palette.NICOTINE_LT, 12)
	add_child(_receipt_lbl)

	_sel_panel = PanelContainer.new()
	_sel_panel.position = Vector2(36, 174)
	_sel_panel.size = Vector2(280, 86)
	_sel_panel.add_theme_stylebox_override("panel", Palette.make_panel(Color(0.05, 0.06, 0.10, 0.80), Palette.STEEL_LT, 6, 4))
	add_child(_sel_panel)

	var sel_v := VBoxContainer.new()
	sel_v.add_theme_constant_override("separation", 4)
	_sel_panel.add_child(sel_v)

	var sel_row := HBoxContainer.new()
	sel_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sel_row.add_theme_constant_override("separation", 6)
	sel_v.add_child(sel_row)

	_tier_prev = Button.new()
	_tier_prev.custom_minimum_size = Vector2(38, 36)
	Palette.style_button(_tier_prev, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 14, true)
	_tier_prev.text = "<"
	_tier_prev.pressed.connect(func(): _change_tier(-1))
	sel_row.add_child(_tier_prev)

	_tier_lbl = Label.new()
	_tier_lbl.custom_minimum_size = Vector2(168, 42)
	_tier_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tier_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tier_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_tier_lbl, Palette.NICOTINE_LT, 13)
	sel_row.add_child(_tier_lbl)

	_tier_next = Button.new()
	_tier_next.custom_minimum_size = Vector2(38, 36)
	Palette.style_button(_tier_next, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 14, true)
	_tier_next.text = ">"
	_tier_next.pressed.connect(func(): _change_tier(1))
	sel_row.add_child(_tier_next)

	_tier_hint_lbl = Label.new()
	_tier_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_tier_hint_lbl, Palette.GOLD, 11)
	sel_v.add_child(_tier_hint_lbl)

	_stamp_btn = Button.new()
	_stamp_btn.position = Vector2(36, 282)
	_stamp_btn.size = Vector2(280, 44)
	_stamp_btn.clip_text = true
	Palette.style_button(_stamp_btn, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 11, true)
	_stamp_btn.pressed.connect(func():
		GameState.stamp_action()
		_add_popup(Vector2(176, 268), Loc.pick("ШТАМП!", "STAMP!"), Palette.GOLD)
	)
	add_child(_stamp_btn)

	_crew_btn = Button.new()
	_crew_btn.position = Vector2(36, 336)
	_crew_btn.size = Vector2(280, 34)
	_crew_btn.clip_text = true
	_crew_btn.visible = false
	Palette.style_button(_crew_btn, Palette.CONCRETE, Palette.TOXIC, Palette.WHITE, 11)
	_crew_btn.pressed.connect(func(): GameState.toggle_helper_mode())
	add_child(_crew_btn)

	_protocol_btn = Button.new()
	_protocol_btn.position = Vector2(36, 380)
	_protocol_btn.size = Vector2(280, 42)
	_protocol_btn.clip_text = true
	_protocol_btn.visible = false
	Palette.style_button(_protocol_btn, Palette.RUST, Palette.CYAN, Palette.WHITE, 11, true)
	_protocol_btn.pressed.connect(func():
		var pstage: int = int(GameState.data.get("protocol_stage", 0))
		if pstage == 1:
			request_open_krsk.emit()
		elif pstage == 2:
			GameState.raise_crate_001()
	)
	add_child(_protocol_btn)

	_vault_btn = Button.new()
	_vault_btn.position = Vector2(36, 380)
	_vault_btn.size = Vector2(280, 44)
	_vault_btn.clip_text = true
	_vault_btn.visible = false
	Palette.style_button(_vault_btn, Palette.CYAN_DK, Palette.WHITE, Palette.WHITE, 12, true)
	_vault_btn.pressed.connect(func(): request_ending.emit())
	add_child(_vault_btn)

	_fx_layer = Control.new()
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx_layer)
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.draw.connect(_draw_fx_overlay)

	_result_panel = PanelContainer.new()
	_result_panel.position = Vector2(380, 206)
	_result_panel.size = Vector2(440, 286)
	_result_panel.visible = false
	_result_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_result_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.GOLD, 14, 8))
	add_child(_result_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	_result_panel.add_child(rv)

	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 12)
	rv.add_child(rh)

	_result_icon = TextureRect.new()
	_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_icon.custom_minimum_size = Vector2(136, 136)
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_result_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rh.add_child(_result_icon)

	var rmeta_box := VBoxContainer.new()
	rmeta_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rh.add_child(rmeta_box)

	_result_title = Label.new()
	_result_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_result_title, Palette.GOLD, 17)
	rmeta_box.add_child(_result_title)

	_result_meta = Label.new()
	Palette.style_label(_result_meta, Palette.TOXIC, 13)
	rmeta_box.add_child(_result_meta)

	_result_desc = Label.new()
	_result_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_desc.custom_minimum_size = Vector2(400, 68)
	Palette.style_label(_result_desc, Palette.PAPER_LT, 14)
	rv.add_child(_result_desc)

	_result_note_lbl = Label.new()
	_result_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_note_lbl.visible = false
	Palette.style_label(_result_note_lbl, Palette.MAGENTA, 12)
	rv.add_child(_result_note_lbl)

	_result_next_btn = Button.new()
	_result_next_btn.custom_minimum_size = Vector2(0, 40)
	Palette.style_button(_result_next_btn, Palette.MAT, Palette.GOLD, Palette.WHITE, 13, true)
	_result_next_btn.pressed.connect(func(): _dismiss_result(true))
	rv.add_child(_result_next_btn)

	# Single-owner parcel init: NEVER reroll on Title! Only bind read-only if a saved parcel exists.
	if not GameState.current_parcel.is_empty():
		mask.restore_or_spawn(int(GameState.data.get("selected_tier", 0)))

func ensure_parcel_ready() -> void:
	if mask != null:
		mask.restore_or_spawn(int(GameState.data.get("selected_tier", 0)))

func _reset_run_view() -> void:
	_smoke_puffs.clear()
	_particles.clear()
	_popups.clear()
	_receipts.clear()
	_receipt_lbl.text = ""
	_loto_bar.visible = false
	_dup_next_timer = 0.0
	_result_panel.visible = false
	_last_result_data.clear()
	_result_pending_new = false
	GameState.combo_paused = false
	GameState.pop_pause_reason("reading")
	if not GameState.current_parcel.is_empty():
		mask.restore_or_spawn(int(GameState.data.get("selected_tier", 0)))
	elif GameState.in_game:
		mask.spawn_parcel(int(GameState.data.get("selected_tier", 0)))

func is_result_open() -> bool:
	return _result_panel != null and _result_panel.visible

func dismiss_result_if_open() -> bool:
	if is_result_open():
		_dismiss_result(true)
		return true
	return false

func _change_tier(dir: int) -> void:
	var max_t: int = int(GameState.stats.get("max_tier", 0))
	var cur: int = int(GameState.data.get("selected_tier", 0))
	var nxt: int = clampi(cur + dir, 0, max_t)
	if nxt != cur:
		GameState.data["selected_tier"] = nxt
		AudioSynth.play("coin", 0.9 + nxt * 0.08, -7.0)
		if mask != null and mask.has_progress():
			# U10: Do NOT wipe/reset an already-started parcel! Queue selected tier for next delivery.
			_refresh()
			return
		GameState.current_parcel = {}
		GameState.data["current_parcel"] = {}
		_loto_bar.visible = false
		_dismiss_result(true)
		_refresh()

func _handle_mask_opened(tier: int, seal_broken: bool, match3: bool, is_golden: bool, safe_cashout_mult: float = 0.0) -> void:
	_loto_bar.visible = false
	var src: String = "coop" if (mask != null and mask.helper_assisted) else "human"
	GameState.open_parcel(tier, seal_broken, match3, is_golden, safe_cashout_mult, src)

func _push_belt_receipt(count: int, cash: float, ash: float) -> void:
	_receipts.push_front({"kind": "belt", "count": count, "cash": cash, "ash": ash})
	if _receipts.size() > 3:
		_receipts.resize(3)
	_render_receipts()

func _push_dup_receipt(obj: Dictionary, cash: float, ash: float) -> void:
	_receipts.push_front({"kind": "dup", "obj": obj, "cash": cash, "ash": ash})
	if _receipts.size() > 3:
		_receipts.resize(3)
	_render_receipts()

func _render_receipts() -> void:
	if _receipt_lbl == null:
		return
	var lines: Array = []
	for entry in _receipts:
		if typeof(entry) != TYPE_DICTIONARY:
			lines.append(String(entry))
			continue
		if String(entry.get("kind", "")) == "belt":
			lines.append(Loc.tf("belt_dup_line", [int(entry["count"]), Palette.fmt_num(float(entry["cash"])), Palette.fmt_num(float(entry["ash"]))]))
		elif String(entry.get("kind", "")) == "dup":
			var o: Dictionary = entry["obj"]
			lines.append(Loc.tf("desk_receipt_dup", [Loc.pick(String(o["name_ru"]), String(o["name_en"])), Palette.fmt_num(float(entry["cash"])), Palette.fmt_num(float(entry["ash"]))]))
	_receipt_lbl.text = "\n".join(lines)

func handle_key(keycode: int) -> bool:
	if not visible or GameState.is_paused() or is_result_open():
		return false
	if keycode == KEY_R:
		var clip_active: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "clip_jam" and not bool(GameState.active_audit.get("clip_pulled", false))
		if clip_active:
			return GameState.pull_paperclip_safe()
		if _mat_action_btn != null and _mat_action_btn.visible:
			return mask.trigger_material_action()
		return false
	if keycode == KEY_F:
		if not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "smoke_leak":
			var cnt: int = GameState.use_exhaust_fan()
			if cnt > 0:
				for pf in _smoke_puffs:
					pf["alpha"] = maxf(0.0, float(pf["alpha"]) - 0.55)
				return true
		return false
	if keycode == KEY_X:
		return GameState.writeoff_gold_receipt()
	return false

func _on_parcel_opened(res: Dictionary) -> void:
	var obj: Dictionary = res["obj"]
	var rarity: String = String(res["rarity"])
	var rcol: Color = Palette.RARITY_COLOR.get(rarity, Palette.TOXIC)
	var is_new: bool = bool(res["is_new"])
	var note_dict: Dictionary = res.get("note", {})
	var show_card: bool = is_new or not note_dict.is_empty()

	_spawn_debris(mask.global_position + mask.size * 0.5, rcol, 18)
	_add_popup(Vector2(540, 214), "+%s₮" % Palette.fmt_num(float(res["cash"])), Palette.GOLD)

	if show_card:
		_last_result_data = res.duplicate(true)
		_result_pending_new = true
		_render_result_card()
		_result_panel.visible = true
		if is_visible_in_tree():
			GameState.combo_paused = true
			GameState.push_pause_reason("reading")
			_result_next_btn.grab_focus()
	else:
		_push_dup_receipt(obj, float(res["cash"]), float(res["ash"]))
		_dup_next_timer = 0.35

func _render_result_card() -> void:
	if _last_result_data.is_empty():
		return
	var res: Dictionary = _last_result_data
	var obj: Dictionary = res["obj"]
	var rarity: String = String(res["rarity"])
	var rcol: Color = Palette.RARITY_COLOR.get(rarity, Palette.TOXIC)
	var is_new: bool = bool(res["is_new"])
	var note_dict: Dictionary = res.get("note", {})
	_result_icon.texture = PixelArt.get_object_art(obj)
	var badge: String = Loc.t("class_" + rarity)
	if is_new:
		badge += " · " + Loc.t("new_entry")
	_result_title.text = "%s — %s" % [DataRegistry.format_code(String(obj["code"])), Loc.pick(String(obj["name_ru"]), String(obj["name_en"]))]
	_result_title.add_theme_color_override("font_color", rcol)
	var bonus: String = ""
	if bool(res["match3"]):
		bonus = " · " + Loc.t("desk_match3")
	if bool(res.get("golden", false)):
		bonus += Loc.t("desk_gold_bonus")
	if bool(obj.get("clue", false)):
		bonus += " · " + Loc.t("desk_clue_tag")
	_result_meta.text = "[%s]  +%s₮  +%s♦%s" % [badge, Palette.fmt_num(float(res["cash"])), Palette.fmt_num(float(res["ash"])), bonus]
	var rx: Dictionary = DataRegistry.get_object_reaction(String(obj["id"]))
	var rx_txt: String = Loc.pick(String(rx.get("ru", "")), String(rx.get("en", "")))
	_result_desc.text = Loc.pick(String(obj["desc_ru"]), String(obj["desc_en"])) + (("\n" + rx_txt) if rx_txt != "" else "")
	if not note_dict.is_empty():
		var raw_nt: String = Loc.pick(String(note_dict["title_ru"]), String(note_dict["title_en"])).replace("ЗАПИСКА #", "№").replace("NOTE #", "#").replace("ЗАПИСКА ", "№").replace("NOTE ", "#")
		_result_note_lbl.text = "★ " + raw_nt + " — " + Loc.t("desk_in_logs")
		_result_note_lbl.visible = true
	else:
		_result_note_lbl.visible = false
	_result_next_btn.text = Loc.t("desk_result_next")
	_result_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, rcol, 14, 8))

func _dismiss_result(force_spawn: bool = false) -> void:
	if _result_panel.visible or force_spawn:
		_result_panel.visible = false
		_last_result_data.clear()
		_result_pending_new = false
		_loto_bar.visible = false
		GameState.combo_paused = false
		GameState.pop_pause_reason("reading")
		_dup_next_timer = 0.0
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
	var lp: Vector2 = gpos - global_position
	var spawn_n: int = mini(count, 4) if GameState.is_reduced_motion() else mini(count, 16)
	var mat: int = int(DataRegistry.get_parcel(mask.tier if mask != null else 0).get("material", 0))
	for _i in range(spawn_n):
		# Fine material-dependent specks instead of chunky white squares
		var w_sz: float = _rng.randf_range(2.5, 5.2)
		var h_sz: float = w_sz
		var p_col: Color = col
		if mat == 0 or mat == 4: # kraft / archive paper flecks
			w_sz = _rng.randf_range(3.0, 5.5)
			h_sz = _rng.randf_range(1.8, 3.2)
			p_col = col.darkened(_rng.randf_range(0.05, 0.25))
		elif mat == 1: # foil metallic glints
			w_sz = _rng.randf_range(2.0, 4.0)
			h_sz = _rng.randf_range(1.5, 2.5)
			p_col = col.lightened(_rng.randf_range(0.15, 0.38))
		elif mat == 2: # twine fiber dashes
			w_sz = _rng.randf_range(4.0, 6.5)
			h_sz = 1.6
			p_col = col.darkened(_rng.randf_range(0.0, 0.2))
		elif mat == 3 or mat == 5: # tin / steel sparks
			w_sz = _rng.randf_range(2.0, 3.6)
			h_sz = w_sz
			p_col = Color(1.0, 0.88, 0.52) if _rng.randf() > 0.45 else col.lightened(0.28)
		_particles.append({
			"pos": lp + Vector2(_rng.randf_range(-8, 8), _rng.randf_range(-8, 8)),
			"vel": Vector2(_rng.randf_range(-165, 165), _rng.randf_range(-210, -50)),
			"size": w_sz,
			"h": h_sz,
			"col": p_col,
			"life": _rng.randf_range(0.32, 0.68),
			"max": 0.68,
		})

func _add_popup(lpos: Vector2, txt: String, col: Color) -> void:
	_popups.append({"pos": lpos, "text": txt, "col": col, "life": 1.1, "max": 1.1})

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var speed: float = mm.position.distance_to(_last_mouse)
		_last_mouse = mm.position
		if not _smoke_puffs.is_empty() and speed > 8.0:
			for puff in _smoke_puffs:
				var d: float = mm.position.distance_to(puff["pos"])
				if d < float(puff["r"]) + 40.0:
					puff["alpha"] = float(puff["alpha"]) - 0.14
					puff["vel"] = (puff["pos"] - mm.position).normalized() * 140.0

func _process(delta: float) -> void:
	if not visible:
		return
	var dt: float = minf(delta, 0.05)
	if GameState.is_paused():
		queue_redraw()
		if _fx_layer != null:
			_fx_layer.queue_redraw()
		return
	_t += dt
	if GameState.is_reduced_motion():
		_parallax = Vector2.ZERO
	else:
		var vp: Vector2 = get_viewport_rect().size
		var mp: Vector2 = get_local_mouse_position()
		var target_px := Vector2(clampf((mp.x / maxf(1.0, vp.x) - 0.5) * 2.0, -1.0, 1.0), clampf((mp.y / maxf(1.0, vp.y) - 0.5) * 2.0, -1.0, 1.0))
		_parallax = _parallax.lerp(target_px, dt * 4.0)

	if not is_result_open() and GameState.in_game and visible and mask != null and not mask.is_open:
		var peel_held: bool = Input.is_key_pressed(KEY_E) or (_peel_btn != null and _peel_btn.button_pressed)
		if peel_held:
			mask.keyboard_scratch_step(dt)

	if _dup_next_timer > 0.0:
		_dup_next_timer -= dt
		if _dup_next_timer <= 0.0 and not _result_panel.visible:
			mask.spawn_parcel(int(GameState.data.get("selected_tier", 0)))

	if not GameState.is_reduced_motion():
		for d in _dust:
			var dp: Vector2 = d["pos"]
			dp.y -= float(d["spd"]) * dt
			dp.x += sin(_t + dp.y * 0.02) * 6.0 * dt
			if dp.y < 60.0:
				dp.y = 580.0
				dp.x = _rng.randf_range(260, 960)
			d["pos"] = dp

	var p_keep: Array = []
	for p in _particles:
		p["life"] = float(p["life"]) - dt
		var vel: Vector2 = p["vel"]
		vel.y += 640.0 * dt
		var pos: Vector2 = p["pos"] + vel * dt
		if pos.y > 600.0:
			pos.y = 600.0
			vel.y *= -0.35
			vel.x *= 0.7
		p["pos"] = pos
		p["vel"] = vel
		if float(p["life"]) > 0.0:
			p_keep.append(p)
	_particles = p_keep

	var pop_keep: Array = []
	for po in _popups:
		po["life"] = float(po["life"]) - dt
		po["pos"] = (po["pos"] as Vector2) + Vector2(0, -34.0 * dt)
		if float(po["life"]) > 0.0:
			pop_keep.append(po)
	_popups = pop_keep

	if not GameState.active_audit.is_empty() and GameState.active_audit["id"] == "smoke_leak":
		if _smoke_puffs.size() < 12 and _rng.randf() < 0.03:
			_smoke_puffs.append({
				"pos": Vector2(_rng.randf_range(340, 860), _rng.randf_range(170, 520)),
				"vel": Vector2(_rng.randf_range(-16, 16), _rng.randf_range(-10, 10)),
				"r": _rng.randf_range(44, 72),
				"alpha": 0.75,
			})
		var cyc: int = int(GameState.stats.get("cyclone", 0.0))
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

	# Combo readout + decay arc bar (G2)
	var show_combo: bool = GameState.combo > 1.05
	_combo_lbl.text = (Loc.tf("hud_combo", [GameState.combo]) if show_combo else "")
	_combo_bar.visible = show_combo
	if show_combo:
		var keep_max: float = maxf(0.1, float(GameState.stats.get("combo_keep", 2.4)))
		_combo_bar.value = clampf(GameState.combo_timer / keep_max * 100.0, 0.0, 100.0)

	if not GameState.active_audit.is_empty():
		var au: Dictionary = GameState.active_audit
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
	if _fx_layer != null:
		_fx_layer.queue_redraw()

func _get_directive_text() -> String:
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	if bool(GameState.data.get("vault_unlocked", false)):
		return Loc.t("dir_breach_vault")
	var pstage: int = int(GameState.data.get("protocol_stage", 0))
	if pstage == 1:
		return Loc.t("dir_answer_krsk")
	if pstage == 2:
		return Loc.t("dir_raise_001")
	if opened_n == 0:
		return Loc.t("dir_first_pack")
	if opened_n <= 2 and float(GameState.data.get("ash", 0.0)) < 12.0 and int(GameState.data.get("shred_queue", 0)) > 0:
		return Loc.t("dir_first_shred")
	var g: Dictionary = GameState.get_next_goal_info()
	var mode_txt: String = Loc.t("desk_goal_turn") if bool(g["is_lifetime"]) else Loc.t("desk_goal_till")
	var cur_s: String = Palette.fmt_num(float(g["cur"]))
	if String(g.get("missing_req_id", "")) == "d_rad1":
		return Loc.tf("dir_to_rad1", [Palette.fmt_num(float(GameState.data.get("tugriki", 0.0))), Loc.t("desk_goal_till")])
	match String(g["label_key"]):
		"ms_t2": return Loc.tf("dir_to_tier2_ex", [cur_s, mode_txt])
		"ms_t3": return Loc.tf("dir_to_tier3", [cur_s])
		"ms_777": return Loc.tf("dir_to_777", [cur_s])
		"ms_t4": return Loc.tf("dir_to_tier4", [cur_s, mode_txt])
		"ms_t5": return Loc.tf("dir_to_tier5", [cur_s, mode_txt])
		"ms_krsk": return Loc.tf("dir_to_krsk", [cur_s])
		"ms_t6": return Loc.tf("dir_to_tier6", [cur_s, mode_txt])
		_: return Loc.tf("dir_to_vault", [Palette.fmt_num(float(GameState.data.get("lifetime_tugriki", 0.0)))])

func _update_hint_text() -> void:
	if mask != null and not mask.is_open and bool(GameState.current_parcel.get("is_l_folder", false)) and not bool(GameState.data.get("l_folder_reconciled", false)):
		_hint_lbl.text = Loc.t("desk_l_folder_tag")
	elif not _smoke_puffs.is_empty():
		_hint_lbl.text = Loc.t("desk_smoke_hint")
	elif mask != null and not mask.is_open and not mask.seal_broken and int(GameState.data.get("opened_count", 0)) < 3:
		_hint_lbl.text = Loc.t("desk_seal_cue")
	elif mask != null and not mask.is_open and mask.tier == 1:
		_hint_lbl.text = Loc.t("desk_hint_scratcher")
	else:
		_hint_lbl.text = Loc.tf("desk_hint_count", [int(GameState.data.get("opened_count", 0))])

func _get_late_blend() -> float:
	if bool(GameState.data.get("vault_unlocked", false)) or GameState.is_krsk_unlocked():
		return 1.0
	var max_t: int = int(GameState.stats.get("max_tier", 0))
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	if max_t >= 3 or opened_n >= 400:
		return 0.75
	if max_t >= 2 or GameState.is_slot_unlocked():
		return 0.45
	return 0.0

func _refresh() -> void:
	var cur: int = int(GameState.data.get("selected_tier", 0))
	var shown_tier: int = mask.tier if (mask != null and mask.has_progress()) else cur
	var max_t: int = int(GameState.stats.get("max_tier", 0))
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	var pdef: Dictionary = DataRegistry.get_parcel(shown_tier)
	_tier_lbl.text = "%s\n%s" % [Loc.tf("tier_label", [shown_tier + 1]), Loc.pick(pdef["name_ru"], pdef["name_en"])]
	_tier_prev.disabled = cur <= 0
	_tier_next.disabled = cur >= max_t
	_peel_btn.text = Loc.t("desk_peel_btn")
	_loto_cashout_btn.text = Loc.t("desk_cashout_loto")
	_loto_risk_btn.text = Loc.t("desk_risk_loto")

	# Progressive contextual reveal: clean focused desk at 0 opened!
	var show_shred: bool = (opened_n >= 1) or int(GameState.data.get("shred_queue", 0)) > 0
	shredder.visible = show_shred
	_sel_panel.visible = (opened_n >= 1) or (max_t > 0)
	var show_prog: bool = (opened_n >= 1) or (mask != null and mask.cleared_cells > 0)
	_pct_bar.visible = show_prog
	_pct_lbl.visible = show_prog
	if _bar_bg != null:
		_bar_bg.visible = show_prog
	var emergency: bool = (not GameState.active_audit.is_empty()) or (GameState.pending_gold_receipts > 0) or (GameState.shred_jam_clicks > 0)
	_stamp_btn.visible = (opened_n >= 3) or emergency

	var has_crew: bool = int(GameState.stats.get("beetle", 0.0)) > 0 or int(GameState.stats.get("intern", 0.0)) > 0
	_crew_btn.visible = has_crew
	_crew_btn.text = Loc.t("desk_crew_auto") if GameState.get_helper_mode() == "auto_dups" else Loc.t("desk_crew_seals")

	var next_tier_nodes: Array = ["", "tier_2", "tier_3", "tier_4", "tier_5", "tier_6"]
	if mask != null and mask.has_progress() and mask.tier != cur:
		_tier_hint_lbl.text = Loc.tf("desk_next_batch_queued", [cur + 1])
		_tier_hint_lbl.add_theme_color_override("font_color", Palette.CYAN)
	elif max_t >= 5:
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
		Palette.style_button(_stamp_btn, Palette.CONCRETE_DK, Palette.STEEL, Palette.MUTED, 10, true)

	# N1: Two-step NSK <-> KRSK Co-op Protocol before Crate #001 rises
	var pstage: int = int(GameState.data.get("protocol_stage", 0))
	var vault_open: bool = bool(GameState.data.get("vault_unlocked", false))
	if not vault_open and pstage == 1:
		_protocol_btn.visible = true
		_protocol_btn.text = Loc.t("desk_go_krsk_btn")
		Palette.style_button(_protocol_btn, Palette.CYAN_DK, Palette.GOLD, Palette.WHITE, 11, true)
	elif not vault_open and pstage == 2:
		_protocol_btn.visible = true
		_protocol_btn.text = Loc.t("desk_raise_001_btn")
		Palette.style_button(_protocol_btn, Palette.TOXIC_DK, Palette.GOLD, Palette.WHITE, 11, true)
	else:
		_protocol_btn.visible = false
	_vault_btn.visible = vault_open
	_vault_btn.text = Loc.t("desk_open_vault")
	if _pending_perk_btn != null:
		var pp_n: int = GameState.pending_perk_choices.size()
		_pending_perk_btn.visible = (pp_n > 0)
		if pp_n > 0:
			_pending_perk_btn.text = Loc.tf("desk_pending_perk_btn", [pp_n])
	var is_smoke: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "smoke_leak"
	_fan_btn.visible = is_smoke
	if is_smoke:
		_fan_btn.text = Loc.tf("desk_fan_btn", [maxi(0, int(round((1.0 - float(GameState.active_audit.get("smoke_cleared", 0)) * 0.35) * 100.0)))])
	var is_kkt_open: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "kkt_audit" and GameState.pending_gold_receipts > 0
	_writeoff_btn.visible = is_kkt_open and not is_smoke
	_writeoff_btn.text = Loc.t("kkt_writeoff_btn")
	_directive_lbl.text = _get_directive_text()
	_update_hint_text()
	_render_receipts()
	if _result_panel.visible and not _last_result_data.is_empty():
		_render_result_card()
	if _mat_action_btn != null and mask != null:
		var clip_active2: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "clip_jam" and not bool(GameState.active_audit.get("clip_pulled", false))
		var mk: String = mask.get_material_action_key()
		_mat_action_btn.visible = (mk != "" and not clip_active2)
		if mk != "":
			_mat_action_btn.text = Loc.t(mk)
	if opened_n == 0 and _result_panel.visible:
		_dismiss_result(true)

func _draw() -> void:
	var w: float = maxf(1280.0, size.x)
	var h: float = maxf(720.0, size.y)
	var px_off: Vector2 = _parallax * -6.0
	var bg_rect := Rect2(-8.0 + px_off.x, 42.0 + px_off.y * 0.4, w + 16.0, h - 34.0)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	if _room_early_tex != null:
		draw_texture_rect(_room_early_tex, bg_rect, false)
	var late_t: float = _get_late_blend()
	if _room_late_tex != null and late_t > 0.01:
		draw_texture_rect(_room_late_tex, bg_rect, false, Color(1.0, 1.0, 1.0, late_t))
	# A2: Subtle desk-lamp light response tinted by active parcel state
	var lamp_col := Color(1.0, 0.80, 0.44, 0.08)
	if mask != null:
		if mask.is_golden:
			lamp_col = Color(1.0, 0.86, 0.34, 0.16)
		elif int(GameState.data.get("protocol_stage", 0)) >= 1 or mask.tier >= 5:
			lamp_col = Color(0.31, 0.85, 0.91, 0.13)
		elif mask.tier == 4:
			lamp_col = Color(0.75, 0.56, 0.92, 0.10)
		elif mask.tier == 2:
			lamp_col = Color(0.95, 0.48, 0.28, 0.11)
	draw_circle(Vector2(600, 354), 248.0, lamp_col)
	draw_circle(Vector2(600, 354), 165.0, Color(lamp_col.r, lamp_col.g, lamp_col.b, lamp_col.a * 0.7))
	if not GameState.is_reduced_motion():
		for d in _dust:
			var sz: float = float(d["sz"])
			draw_rect(Rect2(d["pos"], Vector2(sz, sz)), Color(1.0, 0.92, 0.72, 0.28))

func _draw_fx_overlay() -> void:
	if not GameState.active_audit.is_empty() and GameState.active_audit["id"] == "curator_eye":
		var open_amt: float = 1.0 if bool(GameState.active_audit["curator_open"]) else 0.1
		var eye_tex: Texture2D = PixelArt.get_eye_sprite(open_amt)
		_fx_layer.draw_texture_rect(eye_tex, Rect2(576, 98, 128, 72), false)
	for pf in _smoke_puffs:
		var r: float = float(pf["r"])
		var a: float = float(pf["alpha"])
		var p: Vector2 = pf["pos"]
		_fx_layer.draw_rect(Rect2(p - Vector2(r, r * 0.65), Vector2(r * 2.0, r * 1.3)), Color(0.28, 0.24, 0.36, a))
		_fx_layer.draw_rect(Rect2(p - Vector2(r * 0.6, r * 0.8), Vector2(r * 1.2, r * 0.9)), Color(0.45, 0.40, 0.56, a * 0.8))
	for p in _particles:
		var a: float = clampf(float(p["life"]) / float(p["max"]), 0.0, 1.0) * 0.88
		var sz_w: float = float(p["size"])
		var sz_h: float = float(p.get("h", sz_w))
		var col: Color = p["col"]
		_fx_layer.draw_rect(Rect2((p["pos"] as Vector2) - Vector2(sz_w * 0.5, sz_h * 0.5), Vector2(sz_w, sz_h)), Color(col.r, col.g, col.b, a))
	var f: Font = Palette.get_title_font()
	for po in _popups:
		var a: float = clampf(float(po["life"]) / float(po["max"]), 0.0, 1.0)
		var c: Color = po["col"]
		var pp: Vector2 = po["pos"]
		_fx_layer.draw_string(f, pp + Vector2(2, 2), String(po["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, a))
		_fx_layer.draw_string(f, pp, String(po["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(c.r, c.g, c.b, a))
	if not GameState.active_buffs.is_empty():
		var bx: float = 952.0
		var by: float = 132.0
		var ui_f: Font = Palette.get_ui_font()
		for bk in GameState.active_buffs.keys():
			var bkey: String = String(bk)
			var sec: int = int(ceil(float(GameState.active_buffs[bk])))
			var lbl_txt: String = ""
			var bcol: Color = Palette.GOLD
			if bkey == "krsk_surge":
				lbl_txt = Loc.tf("buff_surge", [sec])
				bcol = Palette.AMBER
			elif bkey == "veil":
				lbl_txt = Loc.tf("buff_veil", [sec])
				bcol = Palette.MAGENTA
			elif bkey == "surge":
				lbl_txt = Loc.tf("buff_surge_lbl", [sec])
				bcol = Palette.CYAN
			elif bkey == "hot":
				lbl_txt = Loc.tf("buff_hot", [sec])
				bcol = Palette.BURN
			elif bkey == "magnet":
				lbl_txt = Loc.tf("buff_magnet", [sec])
				bcol = Palette.TOXIC
			else:
				lbl_txt = "%s %ds" % [bkey.to_upper(), sec]
			_fx_layer.draw_rect(Rect2(bx, by, 134, 22), Palette.BG_ROOM)
			_fx_layer.draw_rect(Rect2(bx, by, 134, 22), bcol, false, 2.0)
			_fx_layer.draw_string(ui_f, Vector2(bx + 6, by + 16), lbl_txt, HORIZONTAL_ALIGNMENT_LEFT, 122, 11, bcol)
			by += 26.0
			bx += 140.0
			if bx > 1180.0:
				bx = 952.0
				by -= 26.0

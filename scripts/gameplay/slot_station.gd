class_name SlotStation
extends Control

signal request_open_tree(node_id: String)

const SLOT_ROOM_PATH := "res://assets/art/slot_room.png"
const SLOT_CAB_PATH := "res://assets/art/slot_cabinet.png"

var _room_tex: Texture2D = null
var _cab_tex: Texture2D = null
var _sym_tex: Array[Texture2D] = []
var _reels: Array = [0, 1, 5]
var _target_reels: Array = [0, 1, 5]
var _pending_msg: String = ""
var _spinning: bool = false
var _use_token: bool = true
var _high_roller: bool = false
var _reel_timers: Array = [0.0, 0.0, 0.0]
var _tick_cd: float = 0.0
var _lever_anim: float = 0.0
var _win_glint: float = 0.0
var _msg_lbl: Label
var _stats_lbl: Label
var _buffs_lbl: Label
var _keys_hint: Label
var _btn_spin: Button
var _btn_cur: Button
var _btn_stake: Button
var _btn_tok: Button # Alias for legacy smoke test compatibility
var _lock_panel: PanelContainer
var _lock_lbl: Label
var _lock_why: Label
var _lock_bar: ProgressBar
var _lock_prog_lbl: Label
var _lock_tree_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(SLOT_ROOM_PATH):
		_room_tex = load(SLOT_ROOM_PATH) as Texture2D
	if ResourceLoader.exists(SLOT_CAB_PATH):
		_cab_tex = load(SLOT_CAB_PATH) as Texture2D
	for i in range(6):
		var sp: String = "res://assets/art/slot_syms/sym_%d.png" % i
		_sym_tex.append(load(sp) as Texture2D if ResourceLoader.exists(sp) else null)
	_build_ui()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_refresh()
	)
	GameState.run_replaced.connect(_reset_run_view)
	_refresh()

func _build_ui() -> void:
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(0, 68)
	title.size = Vector2(1280, 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(title, Palette.GOLD, 22, true)
	add_child(title)

	_lock_panel = PanelContainer.new()
	_lock_panel.position = Vector2(260, 190)
	_lock_panel.size = Vector2(760, 320)
	_lock_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.BURN, 22, 6))
	add_child(_lock_panel)

	var lv := VBoxContainer.new()
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_theme_constant_override("separation", 14)
	_lock_panel.add_child(lv)

	_lock_lbl = Label.new()
	_lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lock_lbl, Palette.BURN, 17, true)
	lv.add_child(_lock_lbl)

	_lock_why = Label.new()
	_lock_why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_lock_why, Palette.PAPER_LT, 15)
	lv.add_child(_lock_why)

	_lock_bar = ProgressBar.new()
	_lock_bar.custom_minimum_size = Vector2(560, 20)
	_lock_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_lock_bar.min_value = 0.0
	_lock_bar.max_value = 100.0
	_lock_bar.show_percentage = false
	var lbg := StyleBoxFlat.new()
	lbg.bg_color = Palette.BG_DEEP
	lbg.border_color = Palette.STEEL_LT
	lbg.set_border_width_all(2)
	var lfg := StyleBoxFlat.new()
	lfg.bg_color = Palette.GOLD
	_lock_bar.add_theme_stylebox_override("background", lbg)
	_lock_bar.add_theme_stylebox_override("fill", lfg)
	lv.add_child(_lock_bar)

	_lock_prog_lbl = Label.new()
	_lock_prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_lock_prog_lbl, Palette.GOLD, 14)
	lv.add_child(_lock_prog_lbl)

	_lock_tree_btn = Button.new()
	_lock_tree_btn.custom_minimum_size = Vector2(300, 44)
	_lock_tree_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Palette.style_button(_lock_tree_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 13, true)
	_lock_tree_btn.pressed.connect(func(): request_open_tree.emit("unlock_slot"))
	lv.add_child(_lock_tree_btn)

	_msg_lbl = Label.new()
	_msg_lbl.position = Vector2(240, 548)
	_msg_lbl.size = Vector2(800, 26)
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_msg_lbl, Palette.GOLD, 16)
	add_child(_msg_lbl)

	# ONE prominent Spin / Pull Lever CTA + 2 clean toggles (U9) — grounded below cabinet!
	_btn_cur = Button.new()
	_btn_cur.position = Vector2(180, 578)
	_btn_cur.size = Vector2(236, 42)
	_btn_cur.clip_text = true
	Palette.style_button(_btn_cur, Palette.CONCRETE, Palette.TOXIC, Palette.WHITE, 12)
	_btn_cur.pressed.connect(func():
		_use_token = not _use_token
		AudioSynth.play("tab", 1.0, -10.0)
		_refresh()
	)
	add_child(_btn_cur)

	_btn_spin = Button.new()
	_btn_spin.position = Vector2(432, 574)
	_btn_spin.size = Vector2(416, 48)
	_btn_spin.clip_text = true
	Palette.style_button(_btn_spin, Palette.RUST, Palette.GOLD, Palette.WHITE, 12, true)
	_btn_spin.pressed.connect(func(): _start_spin(_use_token, _high_roller))
	add_child(_btn_spin)
	_btn_tok = _btn_spin

	_btn_stake = Button.new()
	_btn_stake.position = Vector2(864, 578)
	_btn_stake.size = Vector2(236, 42)
	_btn_stake.clip_text = true
	Palette.style_button(_btn_stake, Palette.CONCRETE, Palette.AMBER, Palette.WHITE, 12)
	_btn_stake.pressed.connect(func():
		_high_roller = not _high_roller
		AudioSynth.play("tab", 1.08, -10.0)
		_refresh()
	)
	add_child(_btn_stake)

	_keys_hint = Label.new()
	_keys_hint.position = Vector2(200, 626)
	_keys_hint.size = Vector2(880, 20)
	_keys_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_keys_hint, Palette.NICOTINE_LT, 12)
	add_child(_keys_hint)

	_buffs_lbl = Label.new()
	_buffs_lbl.position = Vector2(200, 646)
	_buffs_lbl.size = Vector2(880, 24)
	_buffs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_buffs_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_buffs_lbl, Palette.CYAN, 13)
	add_child(_buffs_lbl)

	_stats_lbl = Label.new()
	_stats_lbl.position = Vector2(200, 672)
	_stats_lbl.size = Vector2(880, 24)
	_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_stats_lbl, Palette.MUTED, 13)
	add_child(_stats_lbl)

func _reset_run_view() -> void:
	_spinning = false
	_pending_msg = ""
	_reel_timers = [0.0, 0.0, 0.0]
	_lever_anim = 0.0
	_msg_lbl.text = ""
	_refresh()
	queue_redraw()

func handle_key(keycode: int) -> bool:
	if not visible or not GameState.is_slot_unlocked() or GameState.is_paused():
		return false
	if keycode == KEY_Q:
		_use_token = not _use_token
		_refresh()
		return true
	if keycode == KEY_W:
		_high_roller = not _high_roller
		_refresh()
		return true
	if keycode == KEY_ENTER or keycode == KEY_KP_ENTER:
		_start_spin(_use_token, _high_roller)
		return true
	return false

func _start_spin(use_token: bool, high_roller: bool = false) -> void:
	if _spinning or not GameState.is_slot_unlocked() or GameState.is_paused():
		return
	var commit: Dictionary = GameState.commit_slot_spin(use_token, high_roller)
	if not bool(commit.get("ok", false)):
		return
	_target_reels = (commit["reels"] as Array).duplicate()
	_pending_msg = String(commit["msg"])
	_spinning = true
	_lever_anim = 1.0
	_reel_timers = [0.60, 1.05, 1.50]
	_msg_lbl.text = Loc.t("slot_spinning")
	AudioSynth.play("stamp", 1.1, -5.0)
	_refresh()

func _finish_animation() -> void:
	_spinning = false
	_reels = _target_reels.duplicate()
	_reel_timers = [0.0, 0.0, 0.0]
	_msg_lbl.text = _pending_msg
	if _reels[0] == _reels[1] or _reels[1] == _reels[2] or _reels[0] == _reels[2]:
		_win_glint = 1.2
	_pending_msg = ""
	_refresh()

func _gui_input(event: InputEvent) -> void:
	if _spinning and event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_finish_animation()
		return
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		# Painted physical pull-lever on the right side of the cabinet is directly clickable!
		var lever_r := Rect2(360.0 + 454.0, 104.0 + 110.0, 74.0, 210.0)
		if GameState.is_slot_unlocked() and lever_r.has_point((event as InputEventMouseButton).position):
			_start_spin(_use_token, _high_roller)

func _process(delta: float) -> void:
	if not visible and not _spinning:
		return
	var dt: float = minf(delta, 0.05)
	if GameState.is_paused():
		return
	if _lever_anim > 0.0:
		_lever_anim = maxf(0.0, _lever_anim - dt * 2.5)
	if _win_glint > 0.0:
		_win_glint = maxf(0.0, _win_glint - dt)
	if _spinning:
		var any: bool = false
		for i in range(3):
			if float(_reel_timers[i]) > 0.0:
				any = true
				_reel_timers[i] = float(_reel_timers[i]) - dt
				if float(_reel_timers[i]) <= 0.0:
					_reels[i] = int(_target_reels[i])
					AudioSynth.play("stamp", 0.9 + i * 0.14, -6.0)
		_tick_cd -= dt
		if _tick_cd <= 0.0:
			_tick_cd = 0.07
			for i in range(3):
				if float(_reel_timers[i]) > 0.0:
					_reels[i] = (int(_reels[i]) + 1) % DataRegistry.SLOT_SYMBOLS.size()
			AudioSynth.play("slot_tick", 1.0, -11.0)
		if not any:
			_finish_animation()
	if GameState.is_slot_unlocked():
		_update_buffs_text()
	queue_redraw()

func _update_buffs_text() -> void:
	if GameState.active_buffs.is_empty():
		_buffs_lbl.text = Loc.t("slot_buffs") + " " + Loc.t("slot_no_buffs")
		return
	var parts: Array = []
	for k in GameState.active_buffs.keys():
		var sec: int = int(ceil(float(GameState.active_buffs[k])))
		var bkey: String = String(k)
		if bkey == "krsk_surge":
			parts.append(Loc.tf("buff_surge", [sec]))
		else:
			parts.append(Loc.tf("slot_buff_" + bkey, [sec]))
	_buffs_lbl.text = Loc.t("slot_buffs") + "  " + " · ".join(parts)

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("slot_title")
	var unlocked: bool = GameState.is_slot_unlocked()
	_lock_panel.visible = not unlocked
	_lock_lbl.text = Loc.t("slot_locked_msg")
	_lock_why.text = Loc.t("slot_why")
	_lock_tree_btn.text = Loc.t("btn_open_in_tree")
	var lt_cash: float = float(GameState.data.get("lifetime_tugriki", 0.0))
	_lock_bar.value = clampf(lt_cash / DataRegistry.SLOT_UNLOCK_COST * 100.0, 0.0, 100.0)
	_lock_prog_lbl.text = Loc.tf("lock_progress", [Palette.fmt_num(lt_cash), Palette.fmt_num(DataRegistry.SLOT_UNLOCK_COST)])
	for c in [_msg_lbl, _btn_cur, _btn_spin, _btn_stake, _keys_hint, _buffs_lbl, _stats_lbl]:
		c.visible = unlocked
	if unlocked:
		var info: Dictionary = GameState.get_slot_payout_info(_high_roller)
		var tok: int = int(GameState.data.get("tokens_777", 0))
		_btn_cur.text = Loc.tf("slot_cur_tok", [tok]) if _use_token else Loc.t("slot_cur_cash")
		_btn_stake.text = Loc.t("slot_stake_3x") if _high_roller else Loc.t("slot_stake_1x")
		var cost_lbl: String = Loc.tf("slot_tok_short", [int(info["cost_tok"])]) if _use_token else ("%s₮" % Palette.fmt_num(float(info["cost_cash"])))
		_btn_spin.text = Loc.tf("slot_pull_lever", [cost_lbl])
		var can_afford: bool = (tok >= int(info["cost_tok"])) if _use_token else (float(GameState.data.get("tugriki", 0.0)) >= float(info["cost_cash"]))
		_btn_spin.disabled = _spinning or not can_afford
		_keys_hint.text = Loc.t("slot_keys_hint")
		_stats_lbl.text = Loc.tf("slot_stats", [int(GameState.data["slot_spins"]), int(GameState.data["slot_jackpots"])])
		_update_buffs_text()
	queue_redraw()

func _draw() -> void:
	var w: float = maxf(1280.0, size.x)
	var h: float = maxf(720.0, size.y)
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	if _room_tex != null:
		draw_texture_rect(_room_tex, Rect2(0, 44, w, h - 44.0), false)
	if not GameState.is_slot_unlocked():
		return

	# Painterly illustrated burgundy-brass 2.5D cabinet (A6) grounded firmly on the wooden counter!
	var shake_y: float = sin(_lever_anim * PI) * 4.0 if (_lever_anim > 0.0 and not GameState.is_reduced_motion()) else 0.0
	var cx: float = 360.0
	var cy: float = 104.0 + shake_y
	var cw: float = 520.0
	var ch: float = 466.0
	# Layered grounded contact shadow directly beneath both brass cabinet feet
	draw_rect(Rect2(cx + 8.0, 554.0, cw - 60.0, 20.0), Color(0.02, 0.01, 0.01, 0.48))
	draw_rect(Rect2(cx + 22.0, 558.0, 118.0, 12.0), Color(0.01, 0.01, 0.01, 0.72))
	draw_rect(Rect2(cx + 306.0, 558.0, 118.0, 12.0), Color(0.01, 0.01, 0.01, 0.72))
	if _cab_tex != null:
		draw_texture_rect(_cab_tex, Rect2(cx, cy, cw, ch), false)
	# 3 reel symbols rendered ON TOP of the opaque dark bays with a subtle smoked-glass glaze
	var bay_rects := [
		Rect2(cx + 67.0, cy + 151.0, 99.0, 129.0),
		Rect2(cx + 187.0, cy + 151.0, 101.0, 129.0),
		Rect2(cx + 312.0, cy + 151.0, 98.0, 129.0),
	]
	for i in range(3):
		var br: Rect2 = bay_rects[i]
		draw_rect(br, Color(0.06, 0.07, 0.09, 0.90))
		var is_reel_moving: bool = _spinning and float(_reel_timers[i]) > 0.0
		var roll_off: float = 0.0
		if is_reel_moving and not GameState.is_reduced_motion():
			roll_off = sin(Time.get_ticks_msec() * 0.032 + float(i) * 1.9) * 16.0
			for bs in range(3):
				var bx_s: float = br.position.x + 16.0 + float(bs) * 32.0
				draw_rect(Rect2(bx_s, br.position.y + 8.0, 6.0, br.size.y - 16.0), Color(1.0, 0.90, 0.58, 0.09))
		var s_idx: int = clampi(int(_reels[i]), 0, 5)
		if _sym_tex.size() > s_idx and _sym_tex[s_idx] != null:
			var sz: float = 82.0
			draw_texture_rect(_sym_tex[s_idx], Rect2(br.position.x + (br.size.x - sz) * 0.5, br.position.y + (br.size.y - sz) * 0.5 + roll_off, sz, sz), false)
		# Crisp payline + recessed smoked-glass top/bottom shading + faint glass highlight
		draw_rect(Rect2(br.position.x, br.position.y, br.size.x, 14.0), Color(0.0, 0.0, 0.0, 0.36))
		draw_rect(Rect2(br.position.x, br.position.y + br.size.y - 14.0, br.size.x, 14.0), Color(0.0, 0.0, 0.0, 0.42))
		draw_rect(Rect2(br.position.x, br.position.y + br.size.y * 0.5, br.size.x, 1.5), Color(1.0, 0.85, 0.45, 0.24))
		draw_rect(Rect2(br.position.x + 6.0, br.position.y + 8.0, 14.0, 3.0), Color(1.0, 0.96, 0.88, 0.14))
		draw_rect(br, Color(0.18, 0.13, 0.08, 0.65), false, 2.0)
	# A6: Animated physical brass pull-lever deflection + tray win glint
	var reduced: bool = GameState.is_reduced_motion()
	var lever_base := Vector2(cx + 462.0, cy + 258.0)
	var lever_drop: float = _lever_anim * 68.0
	var knob_pos := Vector2(cx + 485.0, cy + 152.0 + lever_drop)
	if _lever_anim > 0.02:
		draw_line(lever_base, knob_pos, Palette.INK, 9.0)
		draw_line(lever_base, knob_pos, Palette.GOLD, 5.0)
		draw_circle(knob_pos, 15.0, Palette.RED_DK)
		draw_circle(knob_pos + Vector2(-3, -3), 9.0, Palette.RED_LT)
	elif not _spinning and not reduced:
		var pulse_a: float = 0.16 + 0.14 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005))
		draw_arc(knob_pos, 22.0, 0.0, TAU, 18, Color(1.0, 0.86, 0.45, pulse_a), 2.0)
	if _win_glint > 0.0:
		var ga: float = clampf(_win_glint / 1.2, 0.0, 1.0) * 0.45
		draw_rect(Rect2(cx + 120.0, cy + 372.0, 240.0, 38.0), Color(1.0, 0.86, 0.36, ga))

	# Unplugged hint badge tucked cleanly beside right base (callback to Note #09)
	draw_string(Palette.get_ui_font(), Vector2(cx + 448.0, 536.0), Loc.t("slot_unplugged_tag"), HORIZONTAL_ALIGNMENT_LEFT, 140, 12, Palette.AMBER)

	# Dynamic localized paytable + currency explanation card on left
	var info: Dictionary = GameState.get_slot_payout_info(_high_roller)
	var leg_r := Rect2(26, 138, 304, 286)
	draw_rect(leg_r, Color(0.05, 0.06, 0.10, 0.88))
	draw_rect(leg_r, Palette.GOLD_DK, false, 2.0)
	var ui_f: Font = Palette.get_ui_font()
	var fs13: int = Palette.scaled_fs(13, 1.18)
	var fs11: int = Palette.scaled_fs(11, 1.18)
	draw_string(Palette.get_title_font(), Vector2(40, 168), Loc.t("slot_legend_title"), HORIZONTAL_ALIGNMENT_LEFT, 276, 13, Palette.GOLD)
	draw_string(ui_f, Vector2(40, 200), Loc.tf("slot_leg_777_full", [int(info["veil_s"])]), HORIZONTAL_ALIGNMENT_LEFT, 276, fs13, Palette.MAGENTA)
	draw_string(ui_f, Vector2(40, 224), Loc.t("slot_leg_veil_desc"), HORIZONTAL_ALIGNMENT_LEFT, 276, fs11, Palette.PAPER_LT)
	draw_string(ui_f, Vector2(40, 256), Loc.t("slot_leg_tug"), HORIZONTAL_ALIGNMENT_LEFT, 276, fs13, Palette.GOLD)
	draw_string(ui_f, Vector2(40, 286), Loc.t("slot_leg_ash"), HORIZONTAL_ALIGNMENT_LEFT, 276, fs13, Palette.TOXIC)
	draw_string(ui_f, Vector2(40, 316), Loc.tf("slot_leg_tri_pair", [int(info["triple_hot_s"]), int(info["pair_hot_s"])]), HORIZONTAL_ALIGNMENT_LEFT, 276, fs13, Palette.CYAN)
	draw_string(ui_f, Vector2(40, 352), Loc.t("slot_leg_currencies"), HORIZONTAL_ALIGNMENT_LEFT, 276, fs11, Palette.NICOTINE_LT)
	draw_string(ui_f, Vector2(40, 386), "DYM'OK · 777 · ×%d" % (3 if _high_roller else 1), HORIZONTAL_ALIGNMENT_LEFT, 276, Palette.scaled_fs(12, 1.18), Palette.MUTED)

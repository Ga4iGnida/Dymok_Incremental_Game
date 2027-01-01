class_name SlotStation
extends Control

signal request_open_tree(node_id: String)

var _reels: Array = [0, 1, 5]
var _spinning: bool = false
var _reel_timers: Array = [0.0, 0.0, 0.0]
var _tick_cd: float = 0.0
var _lever_anim: float = 0.0
var _locked_bet: float = 0.0
var _locked_high: bool = false
var _msg_lbl: Label
var _stats_lbl: Label
var _buffs_lbl: Label
var _btn_tok: Button
var _btn_cash: Button
var _btn_hi_tok: Button
var _btn_hi_cash: Button
var _high_hint: Label
var _lock_panel: PanelContainer
var _lock_lbl: Label
var _lock_why: Label
var _lock_bar: ProgressBar
var _lock_prog_lbl: Label
var _lock_tree_btn: Button
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.run_replaced.connect(_reset_run_view)
	_refresh()

func _build_ui() -> void:
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(0, 74)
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
	_msg_lbl.position = Vector2(220, 444)
	_msg_lbl.size = Vector2(840, 34)
	_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_msg_lbl, Palette.WHITE, 18)
	add_child(_msg_lbl)

	_btn_tok = Button.new()
	_btn_tok.position = Vector2(290, 488)
	_btn_tok.size = Vector2(340, 44)
	Palette.style_button(_btn_tok, Palette.TOXIC_DK, Palette.TOXIC, Palette.WHITE, 13)
	_btn_tok.pressed.connect(func(): _start_spin(true, false))
	add_child(_btn_tok)

	_btn_cash = Button.new()
	_btn_cash.position = Vector2(650, 488)
	_btn_cash.size = Vector2(340, 44)
	Palette.style_button(_btn_cash, Palette.RUST, Palette.GOLD, Palette.WHITE, 13)
	_btn_cash.pressed.connect(func(): _start_spin(false, false))
	add_child(_btn_cash)

	_btn_hi_tok = Button.new()
	_btn_hi_tok.position = Vector2(290, 538)
	_btn_hi_tok.size = Vector2(340, 36)
	Palette.style_button(_btn_hi_tok, Palette.MAGENTA_DK, Palette.MAGENTA, Palette.WHITE, 12)
	_btn_hi_tok.pressed.connect(func(): _start_spin(true, true))
	add_child(_btn_hi_tok)

	_btn_hi_cash = Button.new()
	_btn_hi_cash.position = Vector2(650, 538)
	_btn_hi_cash.size = Vector2(340, 36)
	Palette.style_button(_btn_hi_cash, Palette.RED_DK, Palette.AMBER, Palette.WHITE, 12)
	_btn_hi_cash.pressed.connect(func(): _start_spin(false, true))
	add_child(_btn_hi_cash)

	_high_hint = Label.new()
	_high_hint.position = Vector2(200, 580)
	_high_hint.size = Vector2(880, 22)
	_high_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_high_hint, Palette.NICOTINE, 13)
	add_child(_high_hint)

	_buffs_lbl = Label.new()
	_buffs_lbl.position = Vector2(200, 608)
	_buffs_lbl.size = Vector2(880, 38)
	_buffs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_buffs_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_buffs_lbl, Palette.CYAN, 15)
	add_child(_buffs_lbl)

	_stats_lbl = Label.new()
	_stats_lbl.position = Vector2(200, 654)
	_stats_lbl.size = Vector2(880, 26)
	_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_stats_lbl, Palette.MUTED, 14)
	add_child(_stats_lbl)

func _reset_run_view() -> void:
	_spinning = false
	_locked_bet = 0.0
	_locked_high = false
	_reel_timers = [0.0, 0.0, 0.0]
	_lever_anim = 0.0
	_msg_lbl.text = ""
	_refresh()
	queue_redraw()

func _start_spin(use_token: bool, high_roller: bool = false) -> void:
	if _spinning or not GameState.is_slot_unlocked() or GameState.is_paused():
		return
	var tok_cost: int = 2 if high_roller else 1
	var cost_mult: float = 3.0 if high_roller else 1.0
	if use_token:
		if int(GameState.data["tokens_777"]) < tok_cost:
			AudioSynth.play("error", 1.0, -7.0)
			return
		GameState.data["tokens_777"] = int(GameState.data["tokens_777"]) - tok_cost
		_locked_bet = GameState.spin_slot_cost() * cost_mult
	else:
		var cost: float = GameState.spin_slot_cost() * cost_mult
		if float(GameState.data["tugriki"]) < cost:
			AudioSynth.play("error", 1.0, -7.0)
			return
		GameState.data["tugriki"] = float(GameState.data["tugriki"]) - cost
		_locked_bet = cost
	_locked_high = high_roller
	_spinning = true
	_lever_anim = 1.0
	_reel_timers = [0.65, 1.10, 1.60]
	_msg_lbl.text = Loc.t("slot_spinning")
	AudioSynth.play("stamp", 1.1, -5.0)
	_refresh()

func _roll_weighted() -> int:
	var luck := float(GameState.stats.get("slot_luck", 0.0))
	var w := [24.0, 22.0, 16.0, 14.0, 12.0, 7.0 + luck * 14.0]
	var total := 0.0
	for v in w:
		total += float(v)
	var r := _rng.randf() * total
	for i in range(w.size()):
		r -= float(w[i])
		if r <= 0.0:
			return i
	return 0

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if GameState.is_paused():
		return
	if _lever_anim > 0.0:
		_lever_anim = maxf(0.0, _lever_anim - dt * 2.5)
	if _spinning:
		var any := false
		for i in range(3):
			if float(_reel_timers[i]) > 0.0:
				any = true
				_reel_timers[i] = float(_reel_timers[i]) - dt
				if float(_reel_timers[i]) <= 0.0:
					_reels[i] = _roll_weighted()
					# Подкрутка удачи: небольшой шанс дотянуть тройку/пару
					if i == 2 and _reels[0] == _reels[1] and _rng.randf() < (0.08 + float(GameState.stats.get("slot_luck", 0.0)) * 0.14):
						_reels[2] = _reels[0]
					AudioSynth.play("stamp", 0.9 + i * 0.14, -6.0)
		_tick_cd -= dt
		if _tick_cd <= 0.0:
			_tick_cd = 0.07
			for i in range(3):
				if float(_reel_timers[i]) > 0.0:
					_reels[i] = (int(_reels[i]) + 1) % DataRegistry.SLOT_SYMBOLS.size()
			AudioSynth.play("slot_tick", 1.0, -11.0)
		if not any:
			_spinning = false
			var res := GameState.resolve_slot_spin(_reels, _locked_bet, _locked_high)
			_msg_lbl.text = String(res["msg"])
			_refresh()
	if GameState.is_slot_unlocked():
		_update_buffs_text()
	queue_redraw()

func _update_buffs_text() -> void:
	if GameState.active_buffs.is_empty():
		_buffs_lbl.text = Loc.t("slot_buffs") + " " + Loc.t("slot_no_buffs")
		return
	var parts: Array = []
	for k in GameState.active_buffs.keys():
		var sec := int(ceil(float(GameState.active_buffs[k])))
		var bkey := String(k)
		if bkey == "krsk_surge":
			parts.append(Loc.tf("buff_surge", [sec]))
		else:
			parts.append(Loc.tf("slot_buff_" + bkey, [sec]))
	_buffs_lbl.text = Loc.t("slot_buffs") + "  " + " · ".join(parts)

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("slot_title")
	var unlocked := GameState.is_slot_unlocked()
	_lock_panel.visible = not unlocked
	_lock_lbl.text = Loc.t("slot_locked_msg")
	_lock_why.text = Loc.t("slot_why")
	_lock_tree_btn.text = Loc.t("btn_open_in_tree")
	var lt_cash: float = float(GameState.data.get("lifetime_tugriki", 0.0))
	_lock_bar.value = clampf(lt_cash / DataRegistry.SLOT_UNLOCK_COST * 100.0, 0.0, 100.0)
	_lock_prog_lbl.text = Loc.tf("lock_progress", [Palette.fmt_num(lt_cash), Palette.fmt_num(DataRegistry.SLOT_UNLOCK_COST)])
	_msg_lbl.visible = unlocked
	_btn_tok.visible = unlocked
	_btn_cash.visible = unlocked
	_btn_hi_tok.visible = unlocked
	_btn_hi_cash.visible = unlocked
	_high_hint.visible = unlocked
	_buffs_lbl.visible = unlocked
	_stats_lbl.visible = unlocked
	if unlocked:
		var tok := int(GameState.data.get("tokens_777", 0))
		_btn_tok.text = Loc.tf("slot_spin_token", [tok])
		_btn_tok.disabled = _spinning or tok <= 0
		var cost := GameState.spin_slot_cost()
		_btn_cash.text = Loc.tf("slot_spin_cash", [Palette.fmt_num(cost)])
		_btn_cash.disabled = _spinning or float(GameState.data.get("tugriki", 0.0)) < cost
		_btn_hi_tok.text = Loc.t("slot_high_tok")
		_btn_hi_tok.disabled = _spinning or tok < 2
		_btn_hi_cash.text = Loc.tf("slot_high_cash", [Palette.fmt_num(cost * 3.0)])
		_btn_hi_cash.disabled = _spinning or float(GameState.data.get("tugriki", 0.0)) < cost * 3.0
		_high_hint.text = Loc.t("slot_high_hint")
		_stats_lbl.text = Loc.tf("slot_stats", [int(GameState.data["slot_spins"]), int(GameState.data["slot_jackpots"])])
		_update_buffs_text()
	queue_redraw()

func _draw() -> void:
	var w := maxf(1280.0, size.x)
	var h := maxf(720.0, size.y)
	# Фон подсобки с кирпичными швами и деревянной стойкой
	draw_rect(Rect2(0, 0, w, h), Palette.BG_DEEP)
	draw_rect(Rect2(0, 52, w, 404), Palette.SMOKE_DK.darkened(0.32))
	for sx in range(0, int(w) + 160, 160):
		draw_rect(Rect2(sx, 52, 2, 404), Palette.BG_ROOM)
	for sy in range(132, 452, 96):
		draw_rect(Rect2(0, sy, w, 2), Palette.BG_ROOM)
	# Тёплый ореол за автоматом + фактура стойки
	draw_rect(Rect2(300, 96, 620, 356), Color(1.0, 0.56, 0.18, 0.08))
	draw_rect(Rect2(0, 456, w, 264), Palette.DESK_DK)
	for wy in range(490, 720, 48):
		draw_rect(Rect2(0, wy, w, 2), Color(0.08, 0.04, 0.02, 0.18))
	draw_rect(Rect2(0, 456, w, 8), Palette.DESK_LT)
	if not GameState.is_slot_unlocked():
		return
	# 2.5D корпус автомата «ДЫМ'ОК-777»
	var cx := 330.0
	var cy := 124.0
	var cw := 560.0
	var ch := 304.0
	draw_rect(Rect2(cx + 18, cy + 18, cw, ch), Color(0, 0, 0, 0.72))
	draw_rect(Rect2(cx + cw, cy + 12, 24, ch - 12), Palette.RED_DK.darkened(0.35))
	draw_rect(Rect2(cx + cw + 20, cy + 12, 4, ch - 12), Palette.INK)
	draw_rect(Rect2(cx, cy, cw, ch), Palette.RED_DK)
	draw_rect(Rect2(cx + 12, cy + 12, cw - 24, ch - 24), Palette.CONCRETE_DK)
	draw_rect(Rect2(cx, cy, cw, ch), Palette.INK, false, 4.0)

	# Лампочки по периметру
	var phase := int(Time.get_ticks_msec() / 160)
	for i in range(11):
		var lx := cx + 26.0 + i * 50.0
		var lit := (i + phase) % 2 == 0
		draw_rect(Rect2(lx, cy + 18, 12, 12), Palette.GOLD if lit else Palette.GOLD_DK)
		draw_rect(Rect2(lx, cy + ch - 30, 12, 12), Palette.GOLD if not lit else Palette.GOLD_DK)

	# 3 окна барабанов
	var f := Palette.get_title_font()
	for i in range(3):
		var rx := cx + 48.0 + i * 164.0
		var ry := cy + 72.0
		draw_rect(Rect2(rx - 4, ry - 4, 144, 168), Palette.INK)
		draw_rect(Rect2(rx, ry, 136, 160), Palette.BG_ROOM)
		draw_rect(Rect2(rx, ry, 136, 160), Palette.STEEL_LT, false, 3.0)
		var sym: Dictionary = DataRegistry.SLOT_SYMBOLS[int(_reels[i])]
		var scol := Color(String(sym["col"]))
		draw_string(f, Vector2(rx + 42, ry + 104), String(sym["label"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 56, scol)
		# Горизонтальная линия выигрыша
		draw_rect(Rect2(rx, ry + 79, 136, 2), Color(1, 0.82, 0.3, 0.28))

	# Рычаг справа
	var lx0 := cx + cw + 14.0
	var ly_pivot := cy + 210.0
	var ly_knob := cy + 92.0 + _lever_anim * 130.0
	draw_rect(Rect2(lx0, minf(ly_knob, ly_pivot), 12, absf(ly_pivot - ly_knob) + 12), Palette.STEEL_LT)
	draw_rect(Rect2(lx0 - 12, ly_knob - 18, 36, 36), Palette.RED)
	draw_rect(Rect2(lx0 - 12, ly_knob - 18, 36, 36), Palette.INK, false, 3.0)
	draw_rect(Rect2(lx0 - 4, ly_knob - 12, 10, 10), Palette.RED_LT)

	# Выдернутая вилка питания (отсылка к записке #09!)
	var ui_f := Palette.get_ui_font()
	var cord_x := cx + cw + 24.0
	var cord_y := cy + ch - 46.0
	draw_line(Vector2(cord_x, cord_y), Vector2(cord_x + 48.0, cord_y + 24.0), Palette.INK, 7.0)
	draw_line(Vector2(cord_x + 48.0, cord_y + 24.0), Vector2(cord_x + 76.0, cord_y + 62.0), Palette.INK, 7.0)
	draw_line(Vector2(cord_x, cord_y), Vector2(cord_x + 48.0, cord_y + 24.0), Palette.STEEL_LT, 3.0)
	draw_line(Vector2(cord_x + 48.0, cord_y + 24.0), Vector2(cord_x + 76.0, cord_y + 62.0), Palette.STEEL_LT, 3.0)
	draw_rect(Rect2(cord_x + 68.0, cord_y + 60.0, 22, 18), Palette.STEEL_LT)
	draw_rect(Rect2(cord_x + 68.0, cord_y + 60.0, 22, 18), Palette.INK, false, 2.0)
	draw_rect(Rect2(cord_x + 72.0, cord_y + 78.0, 4, 9), Palette.PAPER_LT)
	draw_rect(Rect2(cord_x + 82.0, cord_y + 78.0, 4, 9), Palette.PAPER_LT)
	draw_string(ui_f, Vector2(cord_x + 16.0, cord_y + 104.0), Loc.t("slot_unplugged_tag"), HORIZONTAL_ALIGNMENT_LEFT, 160, 13, Palette.AMBER)

	# Компактная таблица выплат слева от автомата
	var leg_r := Rect2(34, 152, 268, 224)
	draw_rect(leg_r, Palette.BG_ROOM)
	draw_rect(leg_r, Palette.GOLD_DK, false, 2.0)
	draw_string(Palette.get_title_font(), Vector2(48, 180), Loc.t("slot_legend_title"), HORIZONTAL_ALIGNMENT_LEFT, 240, 13, Palette.GOLD)
	draw_string(ui_f, Vector2(48, 214), Loc.t("slot_leg_777"), HORIZONTAL_ALIGNMENT_LEFT, 244, 14, Palette.MAGENTA)
	draw_string(ui_f, Vector2(48, 246), Loc.t("slot_leg_tug"), HORIZONTAL_ALIGNMENT_LEFT, 244, 14, Palette.GOLD)
	draw_string(ui_f, Vector2(48, 278), Loc.t("slot_leg_ash"), HORIZONTAL_ALIGNMENT_LEFT, 244, 14, Palette.TOXIC)
	draw_string(ui_f, Vector2(48, 310), Loc.t("slot_leg_buff"), HORIZONTAL_ALIGNMENT_LEFT, 244, 14, Palette.CYAN)
	draw_string(ui_f, Vector2(48, 348), "DYM'OK · 777", HORIZONTAL_ALIGNMENT_LEFT, 244, 13, Palette.MUTED)

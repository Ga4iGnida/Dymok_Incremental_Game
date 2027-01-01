class_name ShredderStation
extends Control

signal ash_popped(global_pos: Vector2, amount: float)

var _roller_phase: float = 0.0
var _strips: Array = [] # {"x", "y", "vy", "col", "h"}
var _feed_btn: Button
var _auto_btn: Button
var _heat_bar: ProgressBar
var _queue_lbl: Label
var _jam_btn: Button
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	custom_minimum_size = Vector2(270, 420)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_controls()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	_refresh()

func _build_controls() -> void:
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(18, 18)
	title.size = Vector2(234, 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(title, Palette.GOLD, 13, true)
	add_child(title)

	_queue_lbl = Label.new()
	_queue_lbl.position = Vector2(20, 48)
	_queue_lbl.size = Vector2(230, 22)
	_queue_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_queue_lbl, Palette.PAPER_LT, 14)
	add_child(_queue_lbl)

	_heat_bar = ProgressBar.new()
	_heat_bar.position = Vector2(26, 294)
	_heat_bar.size = Vector2(218, 18)
	_heat_bar.min_value = 0.0
	_heat_bar.max_value = 100.0
	_heat_bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Palette.BG_DEEP
	bg.border_color = Palette.STEEL_LT
	bg.set_border_width_all(2)
	var fg := StyleBoxFlat.new()
	fg.bg_color = Palette.BURN
	_heat_bar.add_theme_stylebox_override("background", bg)
	_heat_bar.add_theme_stylebox_override("fill", fg)
	add_child(_heat_bar)

	_feed_btn = Button.new()
	_feed_btn.position = Vector2(24, 326)
	_feed_btn.size = Vector2(222, 38)
	Palette.style_button(_feed_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 14)
	_feed_btn.pressed.connect(_on_feed_pressed)
	add_child(_feed_btn)

	_jam_btn = Button.new()
	_jam_btn.position = Vector2(24, 152)
	_jam_btn.size = Vector2(222, 54)
	_jam_btn.visible = false
	Palette.style_button(_jam_btn, Palette.RED, Palette.GOLD, Palette.WHITE, 15, true)
	_jam_btn.pressed.connect(_on_unjam_pressed)
	add_child(_jam_btn)

	_auto_btn = Button.new()
	_auto_btn.position = Vector2(24, 372)
	_auto_btn.size = Vector2(222, 30)
	Palette.style_button(_auto_btn, Palette.CONCRETE, Palette.STEEL_LT, Palette.TOXIC, 12)
	_auto_btn.pressed.connect(func():
		GameState.data["shred_auto"] = not bool(GameState.data["shred_auto"])
		AudioSynth.play("coin", 0.9, -9.0)
		_refresh()
	)
	add_child(_auto_btn)

func _on_feed_pressed() -> void:
	if GameState.shred_jam_clicks > 0:
		_on_unjam_pressed()
		return
	var gained := GameState.process_shred_item(false)
	if gained > 0.0:
		_spawn_strips(6, Palette.PAPER_LT)
		ash_popped.emit(global_position + Vector2(135, 220), gained)
	else:
		AudioSynth.play("error", 1.1, -9.0)

func _on_unjam_pressed() -> void:
	var burst := GameState.slam_unjam()
	if burst > 0.0:
		_spawn_strips(18, Palette.TOXIC)
		ash_popped.emit(global_position + Vector2(135, 190), burst)
	_refresh()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mp := (event as InputEventMouseButton).position
		if GameState.shred_jam_clicks > 0 and Rect2(22, 100, 226, 70).has_point(mp):
			_on_unjam_pressed()

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	if not GameState.in_game or GameState.is_paused():
		return
	var cooling := (9.5 + float(GameState.stats.get("cyclone", 0.0)) * 5.0)
	if GameState.shred_jam_clicks <= 0:
		GameState.data["shred_heat"] = maxf(0.0, float(GameState.data["shred_heat"]) - cooling * dt)
		# Автоподача
		if bool(GameState.data["shred_auto"]) and int(GameState.data["shred_queue"]) > 0:
			var speed := float(GameState.stats.get("shred_speed", 1.0))
			if GameState.active_buffs.has("hot") or GameState.active_buffs.has("veil"):
				speed *= 2.0
			GameState.shred_progress += dt * (0.45 * speed)
			_roller_phase += dt * (8.0 * speed)
			if GameState.shred_progress >= 1.0:
				GameState.shred_progress -= 1.0
				var g := GameState.process_shred_item(true)
				if g > 0.0:
					_spawn_strips(5, Palette.PAPER)
					ash_popped.emit(global_position + Vector2(135, 240), g)
	# Анимация полосок бумаги
	var keep: Array = []
	for s in _strips:
		s["y"] = float(s["y"]) + float(s["vy"]) * dt
		if float(s["y"]) < 285.0:
			keep.append(s)
	_strips = keep
	_heat_bar.value = float(GameState.data["shred_heat"])
	queue_redraw()

func _spawn_strips(count: int, col: Color) -> void:
	for _i in range(count):
		_strips.append({
			"x": _rng.randf_range(48.0, 218.0),
			"y": _rng.randf_range(160.0, 178.0),
			"vy": _rng.randf_range(95.0, 165.0),
			"h": _rng.randf_range(10.0, 20.0),
			"col": col if _rng.randf() > 0.25 else Palette.TOXIC,
		})

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("shred_title")
	var q := int(GameState.data.get("shred_queue", 0))
	var batch: int = maxi(1, int(GameState.stats.get("shred_batch", 1.0)))
	var batch_txt: String = Loc.tf("shred_batch_lbl", [batch]) if batch > 1 else ""
	_queue_lbl.text = (Loc.tf("shred_queue", [q]) if q > 0 else Loc.t("shred_empty")) + batch_txt
	_feed_btn.text = Loc.tf("shred_feed", [q])
	_feed_btn.disabled = q <= 0 and GameState.shred_jam_clicks <= 0
	_auto_btn.text = Loc.t("shred_auto_on") if bool(GameState.data.get("shred_auto", true)) else Loc.t("shred_auto_off")
	var jammed := GameState.shred_jam_clicks > 0
	_jam_btn.visible = jammed
	if jammed:
		_jam_btn.text = Loc.tf("shred_jam", [GameState.shred_jam_clicks])
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	# 2.5D тень + боковая грань корпуса шредера
	draw_rect(Rect2(12, 12, w, h), Color(0.01, 0.02, 0.03, 0.72))
	draw_rect(Rect2(w, 8, 12, h - 8), Palette.INK)
	draw_rect(Rect2(w, 10, 9, h - 12), Palette.STEEL_DK.darkened(0.3))
	# Корпус
	draw_rect(Rect2(0, 0, w, h), Palette.STEEL_DK)
	draw_rect(Rect2(6, 6, w - 12, h - 12), Palette.CONCRETE)
	draw_rect(Rect2(0, 0, w, h), Palette.INK, false, 3.0)
	# Декоративные заклёпки
	for pt in [Vector2(10, 10), Vector2(w - 14, 10), Vector2(10, h - 14), Vector2(w - 14, h - 14)]:
		draw_rect(Rect2(pt, Vector2(4, 4)), Palette.STEEL_LT)

	# LED-индикаторы
	var jammed := GameState.shred_jam_clicks > 0
	draw_rect(Rect2(24, 80, 10, 10), Palette.RED if jammed else Palette.TOXIC)
	draw_rect(Rect2(24, 80, 10, 10), Palette.INK, false, 2.0)
	var heat := float(GameState.data.get("shred_heat", 0.0))
	draw_rect(Rect2(40, 80, 10, 10), Palette.BURN if heat > 65.0 else Palette.GOLD_DK)
	draw_rect(Rect2(40, 80, 10, 10), Palette.INK, false, 2.0)
	var hz := " x1.5!" if (heat >= 55.0 and heat < 99.0 and not jammed) else ""
	draw_string(Palette.get_ui_font(), Vector2(58, 90), Loc.t("shred_heat") + ": %d%%%s" % [int(heat), hz], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Palette.TOXIC if hz != "" else Palette.MUTED)

	# Приёмный зев + зубцы валов
	draw_rect(Rect2(26, 106, 218, 52), Palette.INK)
	var tooth_off := int(_roller_phase * 4.0) % 16
	for tx in range(30, 238, 16):
		var px := tx + (tooth_off - 8)
		if px >= 28 and px <= 232:
			draw_rect(Rect2(px, 114, 10, 14), Palette.STEEL_LT)
			draw_rect(Rect2(px, 134, 10, 14), Palette.STEEL)
	# Стеклянное окно корзины внизу
	draw_rect(Rect2(26, 168, 218, 116), Palette.BG_DEEP)
	draw_rect(Rect2(26, 168, 218, 116), Palette.STEEL, false, 2.0)
	# Слой накопленного пепла
	var q_ratio := clampf(float(GameState.data.get("shred_queue", 0)) / 24.0, 0.0, 1.0)
	var ash_h := 14.0 + q_ratio * 28.0
	draw_rect(Rect2(28, 282 - ash_h, 214, ash_h), Palette.SMOKE)
	draw_rect(Rect2(28, 282 - ash_h, 214, 4), Palette.TOXIC_DK)
	# Летящие полоски
	for s in _strips:
		draw_rect(Rect2(float(s["x"]), float(s["y"]), 5, float(s["h"])), s["col"])
	# Скобки горячей зоны 55–89% на шкале ЖАРА (x1.5 Золы!)
	var hz_x0: float = _heat_bar.position.x + _heat_bar.size.x * 0.55
	var hz_x1: float = _heat_bar.position.x + _heat_bar.size.x * 0.89
	var hz_y: float = _heat_bar.position.y - 3.0
	draw_rect(Rect2(hz_x0, hz_y, hz_x1 - hz_x0, 2.0), Palette.TOXIC)
	draw_rect(Rect2(hz_x0, hz_y, 2.0, _heat_bar.size.y + 6.0), Palette.TOXIC)
	draw_rect(Rect2(hz_x1 - 2.0, hz_y, 2.0, _heat_bar.size.y + 6.0), Palette.TOXIC)
	draw_string(Palette.get_ui_font(), Vector2(hz_x0 + 20.0, hz_y - 3.0), "×1.5", HORIZONTAL_ALIGNMENT_LEFT, 48, 11, Palette.TOXIC)
	# Краткая подсказка состояния прямо в корзине
	var q: int = int(GameState.data.get("shred_queue", 0))
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	var is_kkt: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "kkt_audit" and GameState.pending_gold_receipts > 0
	var b_hint: String = ""
	var b_col: Color = Palette.MUTED
	if is_kkt:
		b_hint = Loc.t("shred_paused_kkt")
		b_col = Palette.GOLD
	elif q == 0 and opened_n < 6:
		b_hint = Loc.t("shred_hint_empty")
	elif not jammed and heat < 55.0:
		b_hint = Loc.t("shred_hint_hot")
		b_col = Palette.TOXIC
	if b_hint != "":
		draw_string(Palette.get_ui_font(), Vector2(34, 224), b_hint, HORIZONTAL_ALIGNMENT_CENTER, 202, 12, b_col)
	# Красная пульсация при зажоре
	if jammed and int(Time.get_ticks_msec() / 180) % 2 == 0:
		draw_rect(Rect2(4, 4, w - 8, h - 8), Color(1.0, 0.25, 0.25, 0.28))

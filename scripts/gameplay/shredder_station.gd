class_name ShredderStation
extends Control

signal ash_popped(global_pos: Vector2, amount: float)

const SHREDDER_TEX_PATH := "res://assets/art/shredder_mk2.png"

var _body_tex: Texture2D = null
var _roller_phase: float = 0.0
var _strips: Array = []
var _feed_btn: Button
var _auto_btn: Button
var _heat_bar: ProgressBar
var _queue_lbl: Label
var _jam_btn: Button
var _clip_btn: Button
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	custom_minimum_size = Vector2(280, 420)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists(SHREDDER_TEX_PATH):
		_body_tex = load(SHREDDER_TEX_PATH) as Texture2D
	_build_controls()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	_refresh()

func _build_controls() -> void:
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(10, 6)
	title.size = Vector2(260, 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(title, Palette.GOLD, 12, true)
	add_child(title)

	_queue_lbl = Label.new()
	_queue_lbl.position = Vector2(10, 32)
	_queue_lbl.size = Vector2(260, 22)
	_queue_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Palette.style_label(_queue_lbl, Palette.PAPER_LT, 13)
	add_child(_queue_lbl)

	_heat_bar = ProgressBar.new()
	_heat_bar.position = Vector2(24, 304)
	_heat_bar.size = Vector2(232, 16)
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
	_feed_btn.position = Vector2(20, 332)
	_feed_btn.size = Vector2(240, 38)
	_feed_btn.clip_text = true
	Palette.style_button(_feed_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 14)
	_feed_btn.pressed.connect(_on_feed_pressed)
	add_child(_feed_btn)

	_jam_btn = Button.new()
	_jam_btn.position = Vector2(24, 152)
	_jam_btn.size = Vector2(232, 54)
	_jam_btn.visible = false
	Palette.style_button(_jam_btn, Palette.RED, Palette.GOLD, Palette.WHITE, 14, true)
	_jam_btn.pressed.connect(_on_unjam_pressed)
	add_child(_jam_btn)

	_clip_btn = Button.new()
	_clip_btn.position = Vector2(24, 198)
	_clip_btn.size = Vector2(232, 30)
	_clip_btn.clip_text = true
	_clip_btn.visible = false
	Palette.style_button(_clip_btn, Color(0.18, 0.09, 0.02, 0.94), Palette.AMBER, Palette.AMBER, 11, true)
	_clip_btn.pressed.connect(func():
		GameState.pull_paperclip_safe()
		_refresh()
	)
	add_child(_clip_btn)

	_auto_btn = Button.new()
	_auto_btn.position = Vector2(20, 376)
	_auto_btn.size = Vector2(240, 30)
	_auto_btn.clip_text = true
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
	var gained: float = GameState.process_shred_item(false)
	if gained > 0.0:
		_spawn_strips(6, Palette.PAPER_LT)
		ash_popped.emit(global_position + Vector2(140, 210), gained)
	else:
		AudioSynth.play("error", 1.1, -9.0)

func _on_unjam_pressed() -> void:
	var burst: float = GameState.slam_unjam()
	if burst > 0.0:
		_spawn_strips(18, Palette.TOXIC)
		ash_popped.emit(global_position + Vector2(140, 190), burst)
	_refresh()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mp: Vector2 = (event as InputEventMouseButton).position
		if GameState.shred_jam_clicks > 0 and Rect2(20, 100, 240, 90).has_point(mp):
			_on_unjam_pressed()

func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	if not GameState.in_game or GameState.is_paused():
		return
	var cooling: float = (9.5 + float(GameState.stats.get("cyclone", 0.0)) * 5.0)
	if GameState.shred_jam_clicks <= 0:
		GameState.data["shred_heat"] = maxf(0.0, float(GameState.data["shred_heat"]) - cooling * dt)
		if bool(GameState.data["shred_auto"]) and int(GameState.data["shred_queue"]) > 0:
			var speed: float = float(GameState.stats.get("shred_speed", 1.0))
			if GameState.active_buffs.has("hot") or GameState.active_buffs.has("veil"):
				speed *= 2.0
			GameState.shred_progress += dt * (0.45 * speed)
			_roller_phase += dt * (8.0 * speed)
			if GameState.shred_progress >= 1.0:
				GameState.shred_progress -= 1.0
				var g: float = GameState.process_shred_item(true)
				if g > 0.0:
					_spawn_strips(5, Palette.PAPER)
					ash_popped.emit(global_position + Vector2(140, 230), g)
	var keep: Array = []
	for s in _strips:
		s["y"] = float(s["y"]) + float(s["vy"]) * dt
		if float(s["y"]) < 252.0:
			keep.append(s)
	_strips = keep
	_heat_bar.value = float(GameState.data["shred_heat"])
	queue_redraw()

func _spawn_strips(count: int, col: Color) -> void:
	for _i in range(count):
		_strips.append({
			"x": _rng.randf_range(54.0, 180.0),
			"y": _rng.randf_range(168.0, 186.0),
			"vy": _rng.randf_range(85.0, 150.0),
			"h": _rng.randf_range(8.0, 16.0),
			"col": col if _rng.randf() > 0.25 else Palette.TOXIC,
		})

func _refresh() -> void:
	var title := get_node_or_null("Title") as Label
	if title != null:
		title.text = Loc.t("shred_title")
	var q: int = int(GameState.data.get("shred_queue", 0))
	var batch: int = maxi(1, int(GameState.stats.get("shred_batch", 1.0)))
	var batch_txt: String = Loc.tf("shred_batch_lbl", [batch]) if batch > 1 else ""
	_queue_lbl.text = (Loc.tf("shred_queue", [q]) if q > 0 else Loc.t("shred_empty")) + batch_txt
	_feed_btn.text = Loc.tf("shred_feed", [q])
	_feed_btn.disabled = q <= 0 and GameState.shred_jam_clicks <= 0
	Palette.style_button(_feed_btn, Palette.RUST, Palette.GOLD, Palette.WHITE, 13)
	_auto_btn.text = Loc.t("shred_auto_on") if bool(GameState.data.get("shred_auto", true)) else Loc.t("shred_auto_off")
	Palette.style_button(_auto_btn, Palette.CONCRETE, Palette.STEEL_LT, Palette.TOXIC, 11)
	var jammed: bool = GameState.shred_jam_clicks > 0
	_jam_btn.visible = jammed
	if jammed:
		_jam_btn.text = Loc.tf("shred_jam", [GameState.shred_jam_clicks])
	if _clip_btn != null:
		var is_kkt: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "kkt_audit" and GameState.pending_gold_receipts > 0
		var is_clip: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "clip_jam" and not bool(GameState.active_audit.get("clip_pulled", false))
		_clip_btn.visible = is_clip and not is_kkt
		_clip_btn.text = Loc.t("clip_pull_btn")
	# Subtle quiet presence before first parcel is opened (02 progressive clarity)
	var opened_n: int = int(GameState.data.get("opened_count", 0))
	modulate = Color(0.68, 0.72, 0.78, 0.88) if opened_n == 0 else Color(1.0, 1.0, 1.0, 1.0)
	queue_redraw()

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	# Soft grounded desk shadow under machine
	draw_rect(Rect2(24, 272, 232, 24), Color(0.02, 0.02, 0.03, 0.55))
	# Crisp dark header backing strip for readability over room wall
	draw_rect(Rect2(8, 2, w - 16, 54), Color(0.04, 0.05, 0.08, 0.72))
	draw_rect(Rect2(8, 2, w - 16, 54), Palette.STEEL_DK, false, 2.0)

	if _body_tex != null:
		# Composite illustrated 2.5D steel shredder sprite!
		draw_texture_rect(_body_tex, Rect2(26, 62, 228, 232), false)
	else:
		draw_rect(Rect2(16, 64, w - 32, 226), Palette.STEEL_DK)
		draw_rect(Rect2(16, 64, w - 32, 226), Palette.INK, false, 3.0)

	# Dynamic falling paper strips inside viewing window
	for s in _strips:
		draw_rect(Rect2(float(s["x"]), float(s["y"]), 5, float(s["h"])), s["col"])

	var jammed: bool = GameState.shred_jam_clicks > 0
	var heat: float = float(GameState.data.get("shred_heat", 0.0))
	var sprev: Dictionary = GameState.get_shred_preview()
	var hz: String = " ×1.5!" if bool(sprev["in_hot_zone"]) else (" !" if bool(sprev["overheat_warn"]) else "")
	var h_col: Color = Palette.RED_LT if bool(sprev["overheat_warn"]) else (Palette.TOXIC if bool(sprev["in_hot_zone"]) else Palette.PAPER_LT)
	draw_rect(Rect2(20, 281, 240, 18), Color(0.04, 0.05, 0.08, 0.84))
	draw_string(Palette.get_ui_font(), Vector2(26, 295), Loc.t("shred_heat") + ": %d%%%s" % [int(heat), hz], HORIZONTAL_ALIGNMENT_LEFT, 120, 11, h_col)
	if int(GameState.data.get("shred_queue", 0)) > 0 and not jammed:
		draw_string(Palette.get_ui_font(), Vector2(146, 295), "→%d%% +%s♦" % [int(sprev["next_heat"]), Palette.fmt_num(float(sprev["est_ash"]))], HORIZONTAL_ALIGNMENT_RIGHT, 108, 10, Palette.MUTED)

	# Hot zone bracket [55, 90) matching GameState exact threshold! (G3)
	var hz_x0: float = _heat_bar.position.x + _heat_bar.size.x * 0.55
	var hz_x1: float = _heat_bar.position.x + _heat_bar.size.x * 0.90
	var hz_y: float = _heat_bar.position.y - 3.0
	draw_rect(Rect2(hz_x0, hz_y, hz_x1 - hz_x0, 2.0), Palette.TOXIC)
	draw_rect(Rect2(hz_x0, hz_y, 2.0, _heat_bar.size.y + 6.0), Palette.TOXIC)
	draw_rect(Rect2(hz_x1 - 2.0, hz_y, 2.0, _heat_bar.size.y + 6.0), Palette.TOXIC)

	var is_kkt: bool = not GameState.active_audit.is_empty() and String(GameState.active_audit["id"]) == "kkt_audit" and GameState.pending_gold_receipts > 0
	if is_kkt:
		draw_rect(Rect2(24, 198, 232, 28), Color(0.28, 0.04, 0.04, 0.92))
		draw_rect(Rect2(24, 198, 232, 28), Palette.RED_LT, false, 2.0)
		draw_string(Palette.get_ui_font(), Vector2(26, 217), Loc.t("desk_gold_receipt_warn"), HORIZONTAL_ALIGNMENT_CENTER, 228, 12, Palette.GOLD)

	if jammed and not GameState.is_reduced_motion() and int(Time.get_ticks_msec() / 180) % 2 == 0:
		draw_rect(Rect2(20, 62, w - 40, 232), Color(1.0, 0.25, 0.25, 0.24))

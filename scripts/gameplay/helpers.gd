class_name DeskHelpers
extends Control

signal helper_chomped(global_pos: Vector2, col: Color)
signal intern_slammed(global_pos: Vector2)

var mask: MaskCanvas
var _beetles: Array = [] # {"pos", "target", "cd"}
var _intern_timer: float = 4.0
var _intern_flash: float = 0.0
var _intern_target_pos: Vector2 = Vector2(600, 320)
var _drone_phase: float = 0.0
var _anim_t: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	if not GameState.in_game or GameState.is_paused() or mask == null:
		return
	var dt := minf(delta, 0.05)
	_anim_t += dt
	var spd := float(GameState.stats.get("helper_spd", 1.0))

	# Синхронизация числа пепельных жуков
	var want_b: int = int(GameState.stats.get("beetle", 0.0))
	while _beetles.size() < want_b:
		var start_cell: Vector2 = mask.find_uncleared_cell_outside_seal()
		_beetles.append({
			"pos": mask.position + start_cell * MaskCanvas.CELL_PX,
			"target": start_cell,
			"cd": 0.35,
		})
	if _beetles.size() > want_b:
		_beetles.resize(want_b)

	# Движение жуков по маске (не перекрывают пломбу — A5; ждут выбор риска на П2!)
	for b in _beetles:
		if mask.is_open or mask.awaiting_scratcher_choice:
			continue
		var tgt_px: Vector2 = mask.position + (b["target"] as Vector2) * MaskCanvas.CELL_PX
		var cur: Vector2 = b["pos"]
		var diff: Vector2 = tgt_px - cur
		if diff.length() > 10.0:
			b["pos"] = cur + diff.normalized() * (68.0 * spd * dt)
		else:
			b["cd"] = float(b["cd"]) - dt * spd
			if float(b["cd"]) <= 0.0:
				b["cd"] = 0.42
				var gp: Vector2 = b["target"]
				var dmg: int = mask.scratch_circle(gp.x, gp.y, 2.8, maxi(1, int(GameState.get_scratch_power() * 0.7)), true)
				if dmg > 0:
					helper_chomped.emit(global_position + cur, Palette.TOXIC)
				b["target"] = mask.find_uncleared_cell_outside_seal()

	# Рука стажёра: срывает пломбы + пинает зажор
	var intern_lv := int(GameState.stats.get("intern", 0.0))
	if intern_lv > 0:
		_intern_timer -= dt * spd * (1.0 + (intern_lv - 1) * 0.35)
		if _intern_timer <= 0.0:
			_intern_timer = 5.5
			_intern_flash = 0.45
			if GameState.shred_jam_clicks > 0:
				_intern_target_pos = Vector2(1080, 350)
				GameState.slam_unjam()
			elif not mask.is_open and not mask.awaiting_scratcher_choice and not mask.seal_broken and GameState.get_helper_mode() != "preserve_seals":
				_intern_target_pos = mask.position + Vector2(mask.seal_center.x, mask.seal_center.y) * MaskCanvas.CELL_PX
				mask.break_seal_by_helper()
				intern_slammed.emit(_intern_target_pos)
			elif not mask.is_open and not mask.awaiting_scratcher_choice:
				var c: Vector2 = mask.find_uncleared_cell_outside_seal()
				_intern_target_pos = mask.position + c * MaskCanvas.CELL_PX
				mask.scratch_circle(c.x, c.y, 5.2, GameState.get_scratch_power(), true)
				intern_slammed.emit(_intern_target_pos)
	if _intern_flash > 0.0:
		_intern_flash = maxf(0.0, _intern_flash - dt)

	# Дрон Циклон-04
	if int(GameState.stats.get("cyclone", 0.0)) > 0:
		_drone_phase += dt * 1.4 * spd

	queue_redraw()

func _draw() -> void:
	if mask == null:
		return
	var frame := int(_anim_t * 6.0) % 2
	var beetle_tex := PixelArt.get_beetle_frame(frame)
	for b in _beetles:
		var p: Vector2 = b["pos"]
		draw_rect(Rect2(p - Vector2(10, -8), Vector2(20, 6)), Color(0, 0, 0, 0.45))
		draw_texture_rect(beetle_tex, Rect2(p - Vector2(18, 15), Vector2(36, 30)), false)

	# Рука стажёра (бьёт точно в фактическую цель: пломба или зажор шредера! A5)
	if _intern_flash > 0.0:
		var y_off: float = (1.0 - _intern_flash / 0.45) * 32.0
		var hand_tex: Texture2D = PixelArt.get_intern_hand_texture()
		if hand_tex != null:
			draw_texture_rect(hand_tex, Rect2(_intern_target_pos.x - 36.0, _intern_target_pos.y - 94.0 + y_off, 72, 96), false)
		else:
			draw_rect(Rect2(_intern_target_pos.x - 26, _intern_target_pos.y - 104 + y_off, 52, 68), Palette.RUST_LT)
			draw_rect(Rect2(_intern_target_pos.x - 32, _intern_target_pos.y - 40 + y_off, 64, 24), Palette.PAPER)

	# Дрон Циклон-04
	if int(GameState.stats.get("cyclone", 0.0)) > 0:
		var dp := Vector2(820.0 + sin(_drone_phase) * 44.0, 182.0 + cos(_drone_phase * 2.0) * 10.0)
		draw_rect(Rect2(dp + Vector2(-14, 28), Vector2(28, 6)), Color(0, 0, 0, 0.35))
		draw_texture_rect(PixelArt.get_drone_frame(frame), Rect2(dp - Vector2(24, 20), Vector2(48, 40)), false)

class_name GameHUD
extends PanelContainer

signal tab_selected(tab_id: String)

var _cur_tab: String = "desk"
var _lbl_cash: Label
var _lbl_ash: Label
var _lbl_mist: Label
var _lbl_shift: Label
var _goal_bar: ProgressBar
var _goal_lbl: Label
var _tab_btns: Dictionary = {}
var _btn_lang: Button
var _btn_mute: Button
var _btn_pause: Button
var _cctv_btn: Button

func _ready() -> void:
	position = Vector2(0, 0)
	size = Vector2(1280, 52)
	clip_contents = true
	add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.STEEL, 6, 0))
	_build()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_refresh()
	)
	GameState.pause_changed.connect(func(_p: bool): _refresh())
	_refresh()

func _style_hud_btn(btn: Button, bg: Color, border: Color, text_col: Color, font_size: int, use_title_font: bool = false) -> void:
	Palette.style_button(btn, bg, border, text_col, font_size, use_title_font, 1.18)
	for sn in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := btn.get_theme_stylebox(sn) as StyleBoxFlat
		if sb != null:
			sb.content_margin_left = 6
			sb.content_margin_right = 6
			sb.content_margin_top = 4
			sb.content_margin_bottom = 4

func _build() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	add_child(h)

	_lbl_cash = Label.new()
	_lbl_cash.custom_minimum_size = Vector2.ZERO
	Palette.style_label(_lbl_cash, Palette.GOLD, 14, false, 1.18)
	h.add_child(_lbl_cash)

	_lbl_ash = Label.new()
	_lbl_ash.custom_minimum_size = Vector2.ZERO
	Palette.style_label(_lbl_ash, Palette.TOXIC, 14, false, 1.18)
	h.add_child(_lbl_ash)

	_lbl_mist = Label.new()
	_lbl_mist.custom_minimum_size = Vector2.ZERO
	Palette.style_label(_lbl_mist, Palette.CYAN, 14, false, 1.18)
	_lbl_mist.visible = false
	h.add_child(_lbl_mist)

	_cctv_btn = Button.new()
	_cctv_btn.custom_minimum_size = Vector2(0, 32)
	_cctv_btn.visible = false
	_style_hud_btn(_cctv_btn, Palette.RED_DK, Palette.GOLD, Palette.WHITE, 11, true)
	_cctv_btn.pressed.connect(func(): GameState.stamp_action())
	h.add_child(_cctv_btn)

	_lbl_shift = Label.new()
	_lbl_shift.custom_minimum_size = Vector2.ZERO
	Palette.style_label(_lbl_shift, Palette.PAPER_LT, 13, false, 1.18)
	h.add_child(_lbl_shift)

	_goal_bar = ProgressBar.new()
	_goal_bar.custom_minimum_size = Vector2(72, 14)
	_goal_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_goal_bar.min_value = 0.0
	_goal_bar.max_value = 100.0
	_goal_bar.show_percentage = false
	var gb := StyleBoxFlat.new()
	gb.bg_color = Palette.BG_DEEP
	gb.border_color = Palette.CYAN_DK
	gb.set_border_width_all(1)
	var gf := StyleBoxFlat.new()
	gf.bg_color = Palette.CYAN
	_goal_bar.add_theme_stylebox_override("background", gb)
	_goal_bar.add_theme_stylebox_override("fill", gf)
	h.add_child(_goal_bar)

	_goal_lbl = Label.new()
	_goal_lbl.custom_minimum_size = Vector2.ZERO
	Palette.style_label(_goal_lbl, Palette.CYAN, 12, false, 1.18)
	h.add_child(_goal_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)

	for tid in ["desk", "777", "krsk", "tree", "catalog", "settings"]:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 34)
		btn.pressed.connect(func():
			set_active_tab(tid)
			tab_selected.emit(tid)
		)
		h.add_child(btn)
		_tab_btns[tid] = btn

	_btn_lang = Button.new()
	_btn_lang.custom_minimum_size = Vector2(36, 34)
	_style_hud_btn(_btn_lang, Palette.CONCRETE, Palette.NICOTINE, Palette.WHITE, 11)
	_btn_lang.pressed.connect(func(): GameState.toggle_lang())
	h.add_child(_btn_lang)

	_btn_mute = Button.new()
	_btn_mute.custom_minimum_size = Vector2(0, 34)
	_style_hud_btn(_btn_mute, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 11)
	_btn_mute.pressed.connect(func(): GameState.toggle_mute())
	h.add_child(_btn_mute)

	_btn_pause = Button.new()
	_btn_pause.custom_minimum_size = Vector2(34, 34)
	_style_hud_btn(_btn_pause, Palette.CONCRETE, Palette.AMBER, Palette.WHITE, 12, true)
	_btn_pause.pressed.connect(func(): GameState.toggle_pause())
	h.add_child(_btn_pause)

func set_active_tab(tid: String) -> void:
	_cur_tab = tid
	_refresh()

func _process(_delta: float) -> void:
	if not GameState.in_game:
		return
	var s := int(GameState.data.get("shift", 1))
	var rem := int(ceil(maxf(0.0, DataRegistry.SHIFT_DURATION - float(GameState.data.get("shift_time", 0.0)))))
	_lbl_shift.text = Loc.tf("hud_shift_timer", [Loc.tf("hud_shift", [s]), rem])
	_lbl_cash.text = "₮ %s" % Palette.fmt_num(float(GameState.data.get("tugriki", 0.0)))
	_lbl_ash.text = "♦ %s" % Palette.fmt_num(float(GameState.data.get("ash", 0.0)))
	var krsk_open: bool = GameState.is_krsk_unlocked()
	_lbl_mist.visible = krsk_open
	if krsk_open:
		_lbl_mist.text = "≈ %s" % Palette.fmt_num(float(GameState.data.get("mist", 0.0)))
	var eye_open: bool = false
	if _cctv_btn != null:
		var eye: Dictionary = GameState.active_audit
		eye_open = not eye.is_empty() and String(eye.get("id", "")) == "curator_eye" and bool(eye.get("curator_open", false))
		_cctv_btn.visible = eye_open
		if eye_open:
			_cctv_btn.text = Loc.t("hud_cctv_alert")
			var blink: bool = int(Time.get_ticks_msec() / 220) % 2 == 0
			_style_hud_btn(_cctv_btn, Palette.RED_LT if blink else Palette.RED_DK, Palette.GOLD, Palette.WHITE, 11, true)
	var ms: Dictionary = GameState.get_next_goal_info()
	var pct: float = float(ms["pct"])
	_goal_bar.value = pct
	_goal_bar.visible = (Palette.font_scale < 1.20) and (not eye_open)
	if Palette.font_scale >= 1.40 and eye_open and krsk_open:
		_goal_lbl.visible = false
	elif Palette.font_scale >= 1.20 or eye_open:
		_goal_lbl.visible = true
		_goal_lbl.text = "%d%%" % int(pct)
	else:
		_goal_lbl.visible = true
		_goal_lbl.text = "%s · %d%%" % [Loc.t(String(ms["label_key"])), int(pct)]

func _refresh() -> void:
	var labels := {
		"desk": Loc.t("tab_desk"),
		"777": Loc.t("tab_777"),
		"krsk": Loc.t("tab_krsk"),
		"tree": Loc.t("tab_tree"),
		"catalog": Loc.t("tab_catalog"),
		"settings": Loc.t("tab_settings"),
	}
	for tid in _tab_btns.keys():
		var b := _tab_btns[tid] as Button
		var active: bool = String(tid) == _cur_tab
		var bg := Palette.MAT if active else Palette.CONCRETE
		var brd := Palette.GOLD if active else Palette.STEEL_LT
		var txt: String = String(labels[tid])
		if tid == "777" and not GameState.is_slot_unlocked():
			bg = Palette.BG_DEEP
			txt += " ×"
		elif tid == "krsk" and not GameState.is_krsk_unlocked():
			bg = Palette.BG_DEEP
			txt += " ×"
		elif tid == "tree" and not active and GameState.has_affordable_upgrade():
			brd = Palette.GOLD
			txt += " !"
		elif tid == "catalog" and not active and GameState.unread_notes > 0:
			brd = Palette.MAGENTA
			txt += " +%d" % GameState.unread_notes
		elif tid == "desk" and bool(GameState.data.get("vault_unlocked", false)) and String(GameState.data.get("ending_seen", "")) == "":
			brd = Palette.CYAN
		b.text = txt
		b.tooltip_text = Loc.t("tip_tab_" + String(tid))
		_style_hud_btn(b, bg, brd, Palette.WHITE if active else Palette.PAPER_LT, 12)
	_lbl_cash.tooltip_text = Loc.t("tip_cash")
	_lbl_ash.tooltip_text = Loc.t("tip_ash")
	_lbl_mist.tooltip_text = Loc.t("tip_mist")
	_lbl_shift.tooltip_text = Loc.t("tip_shift")
	_goal_lbl.tooltip_text = Loc.t("tip_goal")
	_btn_lang.text = "RU" if Loc.lang == "ru" else "EN"
	_btn_mute.text = Loc.t("hud_sfx_off" if AudioSynth.muted else "hud_sfx_on")
	_style_hud_btn(_btn_mute, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 11)
	if _btn_pause != null:
		_btn_pause.text = "▶" if GameState.paused else "||"
		_style_hud_btn(_btn_pause, Palette.RUST if GameState.paused else Palette.CONCRETE, Palette.AMBER, Palette.WHITE, 12, true)

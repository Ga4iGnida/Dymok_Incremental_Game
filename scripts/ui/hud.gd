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

func _ready() -> void:
	position = Vector2(0, 0)
	size = Vector2(1280, 52)
	add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.STEEL, 6, 0))
	_build()
	GameState.state_changed.connect(_refresh)
	GameState.lang_changed.connect(_refresh)
	GameState.pause_changed.connect(func(_p: bool): _refresh())
	_refresh()

func _build() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 7)
	add_child(h)

	_lbl_cash = Label.new()
	_lbl_cash.custom_minimum_size = Vector2(106, 0)
	Palette.style_label(_lbl_cash, Palette.GOLD, 15)
	h.add_child(_lbl_cash)

	_lbl_ash = Label.new()
	_lbl_ash.custom_minimum_size = Vector2(86, 0)
	Palette.style_label(_lbl_ash, Palette.TOXIC, 15)
	h.add_child(_lbl_ash)

	_lbl_mist = Label.new()
	_lbl_mist.custom_minimum_size = Vector2(78, 0)
	Palette.style_label(_lbl_mist, Palette.CYAN, 15)
	h.add_child(_lbl_mist)

	_lbl_shift = Label.new()
	_lbl_shift.custom_minimum_size = Vector2(94, 0)
	Palette.style_label(_lbl_shift, Palette.PAPER_LT, 13)
	h.add_child(_lbl_shift)

	_goal_bar = ProgressBar.new()
	_goal_bar.custom_minimum_size = Vector2(92, 14)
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
	_goal_lbl.custom_minimum_size = Vector2(104, 0)
	Palette.style_label(_goal_lbl, Palette.CYAN, 12)
	h.add_child(_goal_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)

	for tid in ["desk", "777", "krsk", "tree", "catalog", "settings"]:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(72, 34)
		btn.pressed.connect(func():
			set_active_tab(tid)
			tab_selected.emit(tid)
		)
		h.add_child(btn)
		_tab_btns[tid] = btn

	_btn_lang = Button.new()
	_btn_lang.custom_minimum_size = Vector2(40, 34)
	Palette.style_button(_btn_lang, Palette.CONCRETE, Palette.NICOTINE, Palette.WHITE, 11)
	_btn_lang.pressed.connect(func(): GameState.toggle_lang())
	h.add_child(_btn_lang)

	_btn_mute = Button.new()
	_btn_mute.custom_minimum_size = Vector2(42, 34)
	Palette.style_button(_btn_mute, Palette.CONCRETE, Palette.STEEL_LT, Palette.WHITE, 11)
	_btn_mute.pressed.connect(func(): GameState.toggle_mute())
	h.add_child(_btn_mute)

	_btn_pause = Button.new()
	_btn_pause.custom_minimum_size = Vector2(36, 34)
	Palette.style_button(_btn_pause, Palette.CONCRETE, Palette.AMBER, Palette.WHITE, 12, true)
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
	_lbl_shift.text = "%s · %ds" % [Loc.tf("hud_shift", [s]), rem]
	_lbl_cash.text = "₮ %s" % Palette.fmt_num(float(GameState.data.get("tugriki", 0.0)))
	_lbl_ash.text = "✦ %s" % Palette.fmt_num(float(GameState.data.get("ash", 0.0)))
	_lbl_mist.text = "◌ %s" % Palette.fmt_num(float(GameState.data.get("mist", 0.0))) if GameState.is_krsk_unlocked() else "◌ --"
	var ms: Dictionary = GameState.get_next_milestone()
	var pct: float = float(ms["pct"])
	_goal_bar.value = pct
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
		Palette.style_button(b, bg, brd, Palette.WHITE if active else Palette.PAPER_LT, 12)
	_btn_lang.text = "RU" if Loc.lang == "ru" else "EN"
	_btn_mute.text = "OFF" if AudioSynth.muted else "SFX"
	if _btn_pause != null:
		_btn_pause.text = "▶" if GameState.paused else "||"
		Palette.style_button(_btn_pause, Palette.RUST if GameState.paused else Palette.CONCRETE, Palette.AMBER, Palette.WHITE, 12, true)

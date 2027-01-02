class_name V2GearView
extends Control

signal request_close

var _selected_id: String = "clamp"
var _panel: PanelContainer
var _title_lbl: Label
var _sub_lbl: Label
var _shelves_box: VBoxContainer
var _prev_img: TextureRect
var _prev_name: Label
var _prev_desc: Label
var _prev_fx: Label
var _prev_bal: Label
var _btn_buy: Button
var _btn_back: Button
var _row_btns: Dictionary = {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	resized.connect(_layout)
	V2State.state_changed.connect(_refresh)
	V2State.settings_changed.connect(_refresh)
	_refresh()
	_layout()
	call_deferred("_layout")

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.09, 0.92)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL, V2Palette.EDGE, 18, 2))
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	var top := HBoxContainer.new()
	v.add_child(top)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	V2Palette.style_label(_title_lbl, V2Palette.AMBER, "header", true)
	top.add_child(_title_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(116, 44)
	_btn_back.pressed.connect(func(): request_close.emit())
	top.add_child(_btn_back)

	_sub_lbl = Label.new()
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_sub_lbl, V2Palette.PAPER_MUTED, "small")
	v.add_child(_sub_lbl)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	v.add_child(split)

	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_stretch_ratio = 1.45
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(sc)

	_shelves_box = VBoxContainer.new()
	_shelves_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shelves_box.add_theme_constant_override("separation", 8)
	sc.add_child(_shelves_box)

	var prev := PanelContainer.new()
	prev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev.add_theme_stylebox_override("panel", V2Palette.make_panel(V2Palette.PANEL_DK, V2Palette.EDGE, 14, 2))
	split.add_child(prev)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	prev.add_child(pv)

	_prev_img = TextureRect.new()
	_prev_img.custom_minimum_size = Vector2(84, 68)
	_prev_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prev_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prev_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pv.add_child(_prev_img)

	_prev_name = Label.new()
	_prev_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_name, V2Palette.AMBER, "header", true)
	pv.add_child(_prev_name)

	_prev_desc = Label.new()
	_prev_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_desc, V2Palette.PAPER, "small")
	pv.add_child(_prev_desc)

	_prev_fx = Label.new()
	_prev_fx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_fx, V2Palette.CYAN, "small", true)
	pv.add_child(_prev_fx)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(sp)

	_prev_bal = Label.new()
	_prev_bal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	V2Palette.style_label(_prev_bal, V2Palette.PAPER_MUTED, "small")
	pv.add_child(_prev_bal)

	_btn_buy = Button.new()
	_btn_buy.custom_minimum_size = Vector2(0, 50)
	_btn_buy.name = "BtnBuyGear"
	_btn_buy.pressed.connect(func():
		V2State.buy_gear(_selected_id)
		_refresh()
	)
	pv.add_child(_btn_buy)

func _lock_reason(gid: String) -> String:
	var def: Dictionary = V2Catalog.GEAR_DEFS[gid]
	var req: String = String(def["req"])
	if req != "" and not V2State.has_gear(req):
		return V2Loc.tf("gear_req_fmt", [V2Loc.t("gear_" + req + "_name")])
	var flag_req: String = String(def.get("flag", ""))
	if flag_req == "verified_017" and not bool((V2State.profile.get("flags", {}) as Dictionary).get("verified_017", false)):
		return V2Loc.t("gear_req_017")
	return ""

func _refresh() -> void:
	if _title_lbl == null:
		return
	_title_lbl.text = V2Loc.t("gear_title")
	_sub_lbl.text = V2Loc.t("gear_sub")
	_btn_back.text = V2Loc.t("btn_back")
	V2Palette.style_button(_btn_back, "ghost", "small")

	for ch in _shelves_box.get_children():
		_shelves_box.remove_child(ch)
		ch.queue_free()
	_row_btns.clear()

	var cash: int = V2State.get_cash()
	var shelves := [
		["root", ["clamp"]],
		["inspection", ["loupe", "copier", "stand"]],
		["flow", ["feeder", "cart", "splitter"]],
		["link", ["frame", "return_run", "dispatcher"]],
	]
	for sh in shelves:
		var sh_id: String = String(sh[0])
		var sh_lbl := Label.new()
		sh_lbl.text = V2Loc.t("shelf_" + sh_id)
		V2Palette.style_label(sh_lbl, V2Palette.CYAN if sh_id == "link" else V2Palette.AMBER, "small", true)
		_shelves_box.add_child(sh_lbl)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_shelves_box.add_child(row)
		for gid_v in sh[1]:
			var gid: String = String(gid_v)
			var def: Dictionary = V2Catalog.GEAR_DEFS[gid]
			var cost: int = int(def["cost"])
			var owned: bool = V2State.has_gear(gid)
			var reason: String = _lock_reason(gid)
			var st_txt: String = V2Loc.t("gear_owned") if owned else (reason if reason != "" else V2Palette.fmt_rub(cost))
			var b := Button.new()
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 52)
			b.clip_text = true
			b.text = "%s\n%s" % [V2Loc.t("gear_" + gid + "_name"), st_txt]
			var variant := "tab_active" if gid == _selected_id else ("accent" if owned else ("ghost" if reason != "" else "secondary"))
			V2Palette.style_button(b, variant, "small", gid == _selected_id)
			b.pressed.connect(func():
				_selected_id = gid
				V2Audio.play("ui_click")
				_refresh()
			)
			row.add_child(b)
			_row_btns[gid] = b

	var sdef: Dictionary = V2Catalog.GEAR_DEFS[_selected_id]
	var prop_path: String = String(sdef.get("prop", ""))
	if ResourceLoader.exists(prop_path):
		_prev_img.texture = load(prop_path) as Texture2D
	var scost: int = int(sdef["cost"])
	var sowned: bool = V2State.has_gear(_selected_id)
	var sreason: String = _lock_reason(_selected_id)
	_prev_name.text = V2Loc.t("gear_" + _selected_id + "_name")
	_prev_desc.text = V2Loc.t("gear_" + _selected_id + "_desc")
	_prev_fx.text = V2Loc.t("gear_" + _selected_id + "_fx")
	if sowned:
		_prev_bal.text = V2Loc.t("gear_owned")
		_btn_buy.text = V2Loc.t("gear_owned")
		_btn_buy.disabled = true
	elif sreason != "":
		_prev_bal.text = sreason
		_btn_buy.text = sreason
		_btn_buy.disabled = true
	elif cash < scost:
		_prev_bal.text = V2Loc.tf("gear_short", [V2Palette.fmt_rub(scost - cash)])
		_btn_buy.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(scost)])
		_btn_buy.disabled = true
	else:
		_prev_bal.text = V2Loc.tf("gear_after_bal", [V2Palette.fmt_rub(cash - scost)])
		_btn_buy.text = V2Loc.tf("gear_buy_btn", [V2Palette.fmt_rub(scost)])
		_btn_buy.disabled = false
	V2Palette.style_button(_btn_buy, "primary", "small", true)
	V2Palette.reapply_fonts_recursive(self)

func _layout() -> void:
	var vs: Vector2 = size if (size.x >= 100.0 and size.y >= 100.0) else get_viewport_rect().size
	var pw: float = minf(vs.x - 24.0, 1140.0)
	var ph: float = minf(vs.y - 24.0, 680.0)
	_panel.position = Vector2(maxf(8.0, round((vs.x - pw) * 0.5)), maxf(8.0, round((vs.y - ph) * 0.5)))
	_panel.size = Vector2(maxf(320.0, pw), maxf(260.0, ph))

func focus_initial() -> void:
	if _row_btns.has(_selected_id):
		(_row_btns[_selected_id] as Button).grab_focus()

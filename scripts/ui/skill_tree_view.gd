class_name SkillTreeView
extends Control

const NODE_W := 40.0
const NODE_H := 40.0
const SCALE_POS := 1.55

var _pan: Vector2 = Vector2(510, 385)
var _dragging: bool = false
var _drag_last: Vector2 = Vector2.ZERO
var _selected_id: String = "hub_147"
var _info_panel: PanelContainer
var _info_title: Label
var _info_branch: Label
var _info_desc: Label
var _info_cost: Label
var _buy_btn: Button
var _title_lbl: Label
var _hint_lbl: Label
var _center_btn: Button
var _jump_btns: Dictionary = {}

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	GameState.state_changed.connect(_refresh_info)
	GameState.lang_changed.connect(_refresh_info)
	_refresh_info()

func _build_ui() -> void:
	_title_lbl = Label.new()
	_title_lbl.position = Vector2(24, 66)
	_title_lbl.size = Vector2(880, 28)
	Palette.style_label(_title_lbl, Palette.TOXIC, 16, true)
	add_child(_title_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.position = Vector2(24, 96)
	_hint_lbl.size = Vector2(400, 22)
	Palette.style_label(_hint_lbl, Palette.MUTED, 13)
	add_child(_hint_lbl)

	_center_btn = Button.new()
	_center_btn.position = Vector2(840, 66)
	_center_btn.size = Vector2(104, 34)
	Palette.style_button(_center_btn, Palette.CONCRETE, Palette.TOXIC, Palette.WHITE, 12)
	_center_btn.pressed.connect(func():
		_pan = Vector2(490, 380)
		queue_redraw()
	)
	add_child(_center_btn)

	# Быстрые переходы по веткам
	var jump_row := HBoxContainer.new()
	jump_row.position = Vector2(430, 66)
	jump_row.add_theme_constant_override("separation", 6)
	add_child(jump_row)
	var jump_defs := [
		["tree_jump_desk", "d_rad1"],
		["tree_jump_shred", "s_spd"],
		["tree_jump_slot", "unlock_slot"],
		["tree_jump_krsk", "unlock_krsk"],
	]
	for jd in jump_defs:
		var jb := Button.new()
		jb.custom_minimum_size = Vector2(88, 34)
		var target_id: String = String(jd[1])
		Palette.style_button(jb, Palette.CONCRETE_DK, Palette.STEEL_LT, Palette.PAPER_LT, 11)
		jb.pressed.connect(func(): focus_node(target_id))
		jump_row.add_child(jb)
		_jump_btns[String(jd[0])] = jb

	# Инспектор узла справа
	_info_panel = PanelContainer.new()
	_info_panel.position = Vector2(964, 70)
	_info_panel.size = Vector2(292, 346)
	_info_panel.add_theme_stylebox_override("panel", Palette.make_panel(Palette.BG_ROOM, Palette.STEEL_LT, 14, 5))
	add_child(_info_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_info_panel.add_child(v)

	_info_branch = Label.new()
	Palette.style_label(_info_branch, Palette.GOLD, 12, true)
	v.add_child(_info_branch)

	_info_title = Label.new()
	_info_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Palette.style_label(_info_title, Palette.WHITE, 19)
	v.add_child(_info_title)

	_info_desc = Label.new()
	_info_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_desc.custom_minimum_size = Vector2(260, 88)
	Palette.style_label(_info_desc, Palette.PAPER_LT, 15)
	v.add_child(_info_desc)

	_info_cost = Label.new()
	Palette.style_label(_info_cost, Palette.GOLD, 16)
	v.add_child(_info_cost)

	_buy_btn = Button.new()
	_buy_btn.custom_minimum_size = Vector2(0, 44)
	Palette.style_button(_buy_btn, Palette.TOXIC_DK, Palette.TOXIC, Palette.WHITE, 14, true)
	_buy_btn.pressed.connect(func():
		GameState.buy_node(_selected_id)
		queue_redraw()
	)
	v.add_child(_buy_btn)

func focus_node(node_id: String) -> void:
	var def: Dictionary = DataRegistry.get_node_def(node_id)
	if def.is_empty():
		return
	_selected_id = node_id
	_pan = Vector2(470.0 - float(def["x"]) * SCALE_POS, 380.0 - float(def["y"]) * SCALE_POS)
	_pan.x = clampf(_pan.x, 120.0, 920.0)
	_pan.y = clampf(_pan.y, 120.0, 620.0)
	_refresh_info()
	queue_redraw()

func _node_screen_pos(def: Dictionary) -> Vector2:
	return _pan + Vector2(float(def["x"]) * SCALE_POS, float(def["y"]) * SCALE_POS)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var hit := _hit_node(mb.position)
				if hit != "":
					_selected_id = hit
					if GameState.can_buy_node(hit) and mb.double_click:
						GameState.buy_node(hit)
					_refresh_info()
					queue_redraw()
				else:
					_dragging = true
					_drag_last = mb.position
			else:
				_dragging = false
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_pan += mm.position - _drag_last
		_drag_last = mm.position
		_pan.x = clampf(_pan.x, 120.0, 920.0)
		_pan.y = clampf(_pan.y, 120.0, 620.0)
		queue_redraw()

func _hit_node(mp: Vector2) -> String:
	for def in DataRegistry.TREE_NODES:
		var p := _node_screen_pos(def)
		var r := Rect2(p - Vector2(NODE_W * 0.5, NODE_H * 0.5), Vector2(NODE_W, NODE_H))
		if r.has_point(mp):
			return String(def["id"])
	return ""

func _cur_sym(cur: String) -> String:
	if cur == "ash": return "✦"
	if cur == "mist": return "◌"
	return "₮"

func _refresh_info() -> void:
	_title_lbl.text = Loc.t("tree_title")
	_hint_lbl.text = Loc.t("tree_drag_hint")
	_center_btn.text = Loc.t("tree_reset_center")
	for jk in _jump_btns.keys():
		(_jump_btns[jk] as Button).text = Loc.t(String(jk))
	var def := DataRegistry.get_node_def(_selected_id)
	if def.is_empty():
		return
	var tree: Dictionary = GameState.data["tree"]
	var lv := int(tree.get(_selected_id, 0))
	var max_lv := int(def["max_lv"])
	var bcol: Color = Palette.BRANCH_COLOR.get(String(def["branch"]), Palette.TOXIC)
	var bkey := "tree_branch_" + String(def["branch"])
	_info_branch.text = (Loc.t("tree_keystone") if bool(def.get("keystone", false)) else (Loc.t(bkey) if def["branch"] != "hub" else "HUB"))
	_info_branch.add_theme_color_override("font_color", bcol)
	_info_title.text = "%s\n%s" % [Loc.pick(def["name_ru"], def["name_en"]), Loc.tf("tree_lv", [lv, max_lv])]
	_info_desc.text = Loc.pick(def["desc_ru"], def["desc_en"])
	if lv >= max_lv:
		_info_cost.text = Loc.t("tree_maxed")
		_buy_btn.text = Loc.t("tree_maxed")
		_buy_btn.disabled = true
	else:
		var cost := DataRegistry.node_cost(def, lv)
		var cur := String(def["cur"])
		_info_cost.text = "%s %s" % [Palette.fmt_num(cost), _cur_sym(cur)]
		if not GameState.is_node_reachable(_selected_id):
			var missing_names: Array[String] = []
			for rid in def["req"]:
				var rstr := String(rid)
				if int(tree.get(rstr, 0)) <= 0:
					var rdef := DataRegistry.get_node_def(rstr)
					if not rdef.is_empty():
						missing_names.append(Loc.pick(rdef["name_ru"], rdef["name_en"]))
			if not missing_names.is_empty():
				_info_desc.text = Loc.pick(def["desc_ru"], def["desc_en"]) + "\n\n" + Loc.tf("tree_req_prefix", [", ".join(missing_names)])
			_buy_btn.text = Loc.t("tree_locked")
			_buy_btn.disabled = true
		else:
			_buy_btn.text = Loc.t("tree_buy")
			_buy_btn.disabled = not GameState.can_buy_node(_selected_id)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, size.x, size.y), Palette.BG_DEEP)
	# Лёгкая архитектурная сетка
	for gx in range(0, 960, 48):
		draw_rect(Rect2(gx, 52, 1, 668), Color(0.16, 0.22, 0.28, 0.4))
	for gy in range(52, 720, 48):
		draw_rect(Rect2(0, gy, 960, 1), Color(0.16, 0.22, 0.28, 0.4))

	var tree: Dictionary = GameState.data["tree"]
	# Линии связей
	for def in DataRegistry.TREE_NODES:
		var p2 := _node_screen_pos(def)
		var owned := int(tree.get(def["id"], 0)) > 0
		var reach := GameState.is_node_reachable(String(def["id"]))
		for rid in def["req"]:
			var rdef := DataRegistry.get_node_def(String(rid))
			if rdef.is_empty():
				continue
			var p1 := _node_screen_pos(rdef)
			var bcol: Color = Palette.BRANCH_COLOR.get(String(def["branch"]), Palette.STEEL)
			var col := bcol if owned else (bcol.darkened(0.45) if reach else Palette.CONCRETE)
			draw_line(p1, p2, col, 4.0 if owned else 2.0)

	# Узлы
	var f := Palette.get_ui_font()
	for def in DataRegistry.TREE_NODES:
		var nid := String(def["id"])
		var p := _node_screen_pos(def)
		if p.x > 960.0 or p.x < -40.0 or p.y < 30.0 or p.y > 750.0:
			continue
		var lv := int(tree.get(nid, 0))
		var max_lv := int(def["max_lv"])
		var reach := GameState.is_node_reachable(nid)
		var afford := GameState.can_buy_node(nid)
		var bcol: Color = Palette.BRANCH_COLOR.get(String(def["branch"]), Palette.TOXIC)
		var is_kp := bool(def.get("keystone", false))
		var sz := Vector2(46, 46) if is_kp else Vector2(NODE_W, NODE_H)
		var r := Rect2(p - sz * 0.5, sz)
		draw_rect(Rect2(r.position + Vector2(3, 3), r.size), Color(0, 0, 0, 0.72))
		var bg := bcol.darkened(0.55) if lv > 0 else (Palette.CONCRETE if reach else Palette.BG_ROOM)
		var brd := Palette.WHITE if nid == _selected_id else (Palette.GOLD if (is_kp or afford) else (bcol if lv > 0 else Palette.STEEL_DK))
		draw_rect(r, bg)
		draw_rect(r, brd, false, 3.0 if (nid == _selected_id or is_kp) else 2.0)
		var badge := "★" if is_kp else ("%d/%d" % [lv, max_lv])
		draw_string(f, p + Vector2(-14, 5), badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.WHITE if lv > 0 or afford else Palette.MUTED)
		if nid == "hub_147":
			draw_string(f, p + Vector2(-36, 36), "156", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.TOXIC)

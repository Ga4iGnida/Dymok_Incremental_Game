class_name SkillTreeView
extends Control

const NODE_W := 42.0
const NODE_H := 42.0
const SCALE_POS := 1.00
const MAP_POS := Vector2(0, 108)
const MAP_SIZE := Vector2(956, 612)

const SHORT_LABELS_RU := {
	"hub_147": "156",
	"d_rad1": "R+", "d_pow1": "HP+", "d_combo1": "КМБ", "tier_2": "П2", "d_cash1": "₮+",
	"tier_3": "П3", "d_seal1": "ПЛМ", "d_open1": "АВТ", "tier_4": "П4", "d_rad2": "R++",
	"tier_5": "П5", "d_key": "★",
	"a_luck1": "РАР", "a_dup1": "ДУБ", "a_m3": "3×", "a_note1": "ЗАП", "a_tok1": "ЖЕТ",
	"a_cash2": "₮++", "a_luck2": "РАР+", "a_seal_c": "СУР", "a_class": "ЗАП+",
	"tier_6": "П6", "a_fine": "ШТР", "a_key": "★",
	"s_ash1": "♦+", "s_spd1": "ШРД", "s_cool1": "ОХЛ", "s_jam1": "ЗАЖ",
	"unlock_slot": "777", "s_ash2": "♦++", "s_auto_jam": "2×Л", "sl_luck": "7УД",
	"sl_cost": "7СК", "sl_dur": "7ДЛ", "s_mist_sh": "КОТ", "s_key": "★",
	"h_beetle": "ЖУК", "h_intern": "СТЖ", "h_cyclone": "ЦИК", "h_b_spd": "КОФ",
	"unlock_krsk": "КРС", "k_yield1": "ТМН", "k_vent": "КЛП", "k_cross1": "СИН",
	"k_cross2": "КНД", "k_auto_v": "АКЛ", "k_key": "★",
}

const SHORT_LABELS_EN := {
	"hub_147": "156",
	"d_rad1": "R+", "d_pow1": "HP+", "d_combo1": "CMB", "tier_2": "B2", "d_cash1": "₮+",
	"tier_3": "B3", "d_seal1": "SEAL", "d_open1": "AUTO", "tier_4": "B4", "d_rad2": "R++",
	"tier_5": "B5", "d_key": "★",
	"a_luck1": "LUCK", "a_dup1": "DUP", "a_m3": "3×", "a_note1": "NOTE", "a_tok1": "TOK",
	"a_cash2": "₮++", "a_luck2": "RAR+", "a_seal_c": "WAX", "a_class": "LOG+",
	"tier_6": "B6", "a_fine": "FINE", "a_key": "★",
	"s_ash1": "♦+", "s_spd1": "SPD", "s_cool1": "COOL", "s_jam1": "JAM",
	"unlock_slot": "777", "s_ash2": "♦++", "s_auto_jam": "2×B", "sl_luck": "7LCK",
	"sl_cost": "7CST", "sl_dur": "7DUR", "s_mist_sh": "MIST", "s_key": "★",
	"h_beetle": "BUG", "h_intern": "INT", "h_cyclone": "FAN", "h_b_spd": "COF",
	"unlock_krsk": "KRS", "k_yield1": "MST", "k_vent": "VLV", "k_cross1": "SYN",
	"k_cross2": "CND", "k_auto_v": "AVL", "k_key": "★",
}

var _pan: Vector2 = Vector2(478, 306)
var _dragging: bool = false
var _drag_last: Vector2 = Vector2.ZERO
var _selected_id: String = "hub_147"
var _map: Control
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
	GameState.settings_changed.connect(func():
		Palette.reapply_scale_recursive(self)
		_refresh_info()
	)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			var cur_def: Dictionary = DataRegistry.get_node_def(_selected_id)
			var cur_maxed: bool = cur_def.is_empty() or int(GameState.data["tree"].get(_selected_id, 0)) >= int(cur_def.get("max_lv", 1))
			if cur_maxed:
				var pick_id: String = GameState.get_first_actionable_node()
				if pick_id != "":
					focus_node(pick_id)
			_refresh_info()
	)
	_refresh_info()

func _build_ui() -> void:
	# Непрозрачная верхняя панель карты — заголовки и кнопки НИКОГДА не пересекаются с узлами
	var hdr := ColorRect.new()
	hdr.position = Vector2(0, 52)
	hdr.size = Vector2(956, 56)
	hdr.color = Palette.BG_ROOM
	add_child(hdr)

	var hdr_line := ColorRect.new()
	hdr_line.position = Vector2(0, 106)
	hdr_line.size = Vector2(956, 2)
	hdr_line.color = Palette.STEEL_DK
	add_child(hdr_line)

	_title_lbl = Label.new()
	_title_lbl.position = Vector2(18, 60)
	_title_lbl.size = Vector2(490, 24)
	_title_lbl.clip_text = true
	Palette.style_label(_title_lbl, Palette.TOXIC, 13, true)
	add_child(_title_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.position = Vector2(18, 84)
	_hint_lbl.size = Vector2(490, 18)
	Palette.style_label(_hint_lbl, Palette.MUTED, 11)
	add_child(_hint_lbl)

	# Быстрые переходы по веткам + ЦЕНТР в одной ровной строке
	var jump_row := HBoxContainer.new()
	jump_row.position = Vector2(520, 63)
	jump_row.add_theme_constant_override("separation", 6)
	add_child(jump_row)
	var jump_defs := [
		["tree_jump_desk", "d_rad1"],
		["tree_jump_shred", "s_spd1"],
		["tree_jump_slot", "unlock_slot"],
		["tree_jump_krsk", "unlock_krsk"],
	]
	for jd in jump_defs:
		var jb := Button.new()
		jb.custom_minimum_size = Vector2(78, 32)
		jb.clip_text = true
		var target_id: String = String(jd[1])
		Palette.style_button(jb, Palette.CONCRETE_DK, Palette.STEEL_LT, Palette.PAPER_LT, 11)
		jb.pressed.connect(func(): focus_node(target_id))
		jump_row.add_child(jb)
		_jump_btns[String(jd[0])] = jb

	_center_btn = Button.new()
	_center_btn.custom_minimum_size = Vector2(88, 32)
	_center_btn.clip_text = true
	Palette.style_button(_center_btn, Palette.CONCRETE, Palette.TOXIC, Palette.WHITE, 11)
	_center_btn.pressed.connect(func():
		_pan = Vector2(478, 306)
		_map.queue_redraw()
	)
	jump_row.add_child(_center_btn)

	# Обрезанный холст карты под заголовком
	_map = Control.new()
	_map.position = MAP_POS
	_map.size = MAP_SIZE
	_map.clip_contents = true
	_map.mouse_filter = Control.MOUSE_FILTER_STOP
	_map.draw.connect(_draw_map)
	_map.gui_input.connect(_on_map_input)
	add_child(_map)

	# Инспектор узла справа
	_info_panel = PanelContainer.new()
	_info_panel.position = Vector2(964, 62)
	_info_panel.size = Vector2(304, 580)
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
		_map.queue_redraw()
	)
	v.add_child(_buy_btn)

func focus_node(node_id: String) -> void:
	var def: Dictionary = DataRegistry.get_node_def(node_id)
	if def.is_empty():
		return
	_selected_id = node_id
	_pan = Vector2(MAP_SIZE.x * 0.5 - float(def["x"]) * SCALE_POS, MAP_SIZE.y * 0.5 - float(def["y"]) * SCALE_POS)
	_pan.x = clampf(_pan.x, 120.0, 840.0)
	_pan.y = clampf(_pan.y, 80.0, 540.0)
	_refresh_info()
	_map.queue_redraw()

func _node_screen_pos(def: Dictionary) -> Vector2:
	return _pan + Vector2(float(def["x"]) * SCALE_POS, float(def["y"]) * SCALE_POS)

func _on_map_input(event: InputEvent) -> void:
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
					_map.queue_redraw()
				else:
					_dragging = true
					_drag_last = mb.position
			else:
				_dragging = false
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_pan += mm.position - _drag_last
		_drag_last = mm.position
		_pan.x = clampf(_pan.x, 120.0, 840.0)
		_pan.y = clampf(_pan.y, 80.0, 540.0)
		_map.queue_redraw()

func _node_size(def: Dictionary) -> Vector2:
	var base := Vector2(48, 48) if bool(def.get("keystone", false)) else Vector2(NODE_W, NODE_H)
	var mult: float = 1.0 + (clampf(Palette.font_scale, 1.0, 1.5) - 1.0) * 0.35
	return base * mult

func _hit_node(mp: Vector2) -> String:
	for def in DataRegistry.TREE_NODES:
		var p := _node_screen_pos(def)
		var sz := _node_size(def)
		var r := Rect2(p - sz * 0.5, sz)
		if r.has_point(mp):
			return String(def["id"])
	return ""

func _cur_sym(cur: String) -> String:
	if cur == "ash": return "♦"
	if cur == "mist": return "≈"
	return "₮"

func handle_key(k: int) -> bool:
	if not is_visible_in_tree():
		return false
	if k == KEY_ENTER or k == KEY_KP_ENTER:
		if GameState.can_buy_node(_selected_id):
			GameState.buy_node(_selected_id)
			_map.queue_redraw()
			return true
		return false
	var dir := Vector2.ZERO
	if k == KEY_LEFT or k == KEY_A:
		dir = Vector2(-1, 0)
	elif k == KEY_RIGHT or k == KEY_D:
		dir = Vector2(1, 0)
	elif k == KEY_UP or k == KEY_W:
		dir = Vector2(0, -1)
	elif k == KEY_DOWN or k == KEY_S:
		dir = Vector2(0, 1)
	if dir == Vector2.ZERO:
		return false
	var cur_def: Dictionary = DataRegistry.get_node_def(_selected_id)
	if cur_def.is_empty():
		var first_id: String = GameState.get_first_actionable_node()
		if first_id != "":
			focus_node(first_id)
			return true
		return false
	var cur_p := Vector2(float(cur_def["x"]), float(cur_def["y"]))
	var best_id: String = ""
	var best_score: float = 1e9
	for d in DataRegistry.TREE_NODES:
		var nid := String(d["id"])
		if nid == _selected_id:
			continue
		var delta := Vector2(float(d["x"]), float(d["y"])) - cur_p
		var proj := delta.dot(dir)
		if proj <= 8.0:
			continue
		var perp := absf(delta.cross(dir))
		var score := proj + perp * 1.65
		if score < best_score:
			best_score = score
			best_id = nid
	if best_id != "":
		focus_node(best_id)
		return true
	return false

func _refresh_info() -> void:
	_title_lbl.text = Loc.t("tree_title")
	_hint_lbl.text = Loc.t("tree_keys_hint")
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
	var base_desc: String = Loc.pick(def["desc_ru"], def["desc_en"])
	var prev: String = GameState.get_node_effect_preview(_selected_id)
	if prev != "":
		base_desc += "\n\n" + prev
	_info_desc.text = base_desc
	if lv >= max_lv:
		_info_cost.text = Loc.t("tree_cap_reached")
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
				_info_desc.text = base_desc + "\n\n" + Loc.tf("tree_req_prefix", [", ".join(missing_names)])
			_buy_btn.text = Loc.t("tree_locked")
			_buy_btn.disabled = true
		else:
			_buy_btn.text = Loc.t("tree_buy")
			_buy_btn.disabled = not GameState.can_buy_node(_selected_id)
	_map.queue_redraw()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, maxf(1280.0, size.x), maxf(720.0, size.y)), Palette.BG_DEEP)

func _draw_map() -> void:
	var mw := MAP_SIZE.x
	var mh := MAP_SIZE.y
	# Лёгкая архитектурная сетка
	for gx in range(0, int(mw), 48):
		_map.draw_rect(Rect2(gx, 0, 1, mh), Color(0.16, 0.22, 0.28, 0.35))
	for gy in range(0, int(mh), 48):
		_map.draw_rect(Rect2(0, gy, mw, 1), Color(0.16, 0.22, 0.28, 0.35))

	# Водяные знаки 4 веток
	var tf := Palette.get_title_font()
	_map.draw_string(tf, Vector2(20, 44), Loc.t("tree_branch_map_anom"), HORIZONTAL_ALIGNMENT_LEFT, 260, 12, Color(0.92, 0.39, 0.74, 0.32))
	_map.draw_string(tf, Vector2(20, mh - 20), Loc.t("tree_branch_map_desk"), HORIZONTAL_ALIGNMENT_LEFT, 220, 12, Color(1.0, 0.48, 0.17, 0.32))
	_map.draw_string(tf, Vector2(mw - 200, 44), Loc.t("tree_branch_map_slot"), HORIZONTAL_ALIGNMENT_RIGHT, 180, 12, Color(1.0, 0.82, 0.30, 0.32))
	_map.draw_string(tf, Vector2(mw - 200, mh - 20), Loc.t("tree_branch_map_krsk"), HORIZONTAL_ALIGNMENT_RIGHT, 180, 12, Color(0.31, 0.85, 0.91, 0.32))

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
			_map.draw_line(p1, p2, col, 3.5 if owned else 2.0)

	# Узлы
	var f := Palette.get_ui_font()
	for def in DataRegistry.TREE_NODES:
		var nid := String(def["id"])
		var p := _node_screen_pos(def)
		if p.x > mw + 30.0 or p.x < -30.0 or p.y < -30.0 or p.y > mh + 30.0:
			continue
		var lv := int(tree.get(nid, 0))
		var max_lv := int(def["max_lv"])
		var reach := GameState.is_node_reachable(nid)
		var afford := GameState.can_buy_node(nid)
		var bcol: Color = Palette.BRANCH_COLOR.get(String(def["branch"]), Palette.TOXIC)
		var is_kp := bool(def.get("keystone", false))
		var sz := _node_size(def)
		var r := Rect2(p - sz * 0.5, sz)
		_map.draw_rect(Rect2(r.position + Vector2(3, 3), r.size), Color(0, 0, 0, 0.72))
		var maxed := lv >= max_lv
		var bg := bcol.darkened(0.45 if maxed else 0.58) if lv > 0 else (Palette.CONCRETE if reach else Palette.BG_ROOM)
		var brd := Palette.WHITE if nid == _selected_id else (Palette.GOLD if (is_kp or afford) else (bcol if lv > 0 else Palette.STEEL_DK))
		if nid == _selected_id:
			_map.draw_rect(Rect2(r.position - Vector2(3, 3), r.size + Vector2(6, 6)), Color(1, 1, 1, 0.25), false, 2.0)
		_map.draw_rect(r, bg)
		_map.draw_rect(r, brd, false, 3.0 if (nid == _selected_id or is_kp or afford) else 2.0)
		if afford and not maxed:
			_map.draw_rect(Rect2(r.end.x - 7, r.position.y + 3, 5, 5), Palette.GOLD)
		var label_map: Dictionary = SHORT_LABELS_EN if Loc.lang == "en" else SHORT_LABELS_RU
		var tag: String = String(label_map.get(nid, ""))
		var sub: String = "MAX" if maxed else ("%d/%d" % [lv, max_lv])
		if is_kp:
			_map.draw_string(f, p + Vector2(-sz.x * 0.45, 7), "★", HORIZONTAL_ALIGNMENT_CENTER, int(sz.x * 0.9), Palette.scaled_fs(16, 1.35), Palette.GOLD if afford or lv > 0 else Palette.MUTED)
		else:
			# A7: distinct recognizable pixel mini-icons per upgrade effect
			var gly_p := r.position + Vector2(5, 5)
			var eff: Dictionary = def["eff"]
			if eff.has("radius"):
				_map.draw_arc(gly_p + Vector2(3, 3), 2.8, 0.0, TAU, 10, bcol, 1.3)
			elif eff.has("power"):
				_map.draw_line(gly_p + Vector2(4, 0), gly_p + Vector2(1, 3), bcol, 1.5)
				_map.draw_line(gly_p + Vector2(1, 3), gly_p + Vector2(4, 6), bcol, 1.5)
			elif eff.has("unlock_tier"):
				_map.draw_rect(Rect2(gly_p, Vector2(6, 5)), bcol, false, 1.2)
			elif eff.has("shred_speed") or eff.has("shred_batch") or eff.has("shred_cool"):
				_map.draw_rect(Rect2(gly_p, Vector2(2, 5)), bcol)
				_map.draw_rect(Rect2(gly_p + Vector2(4, 0), Vector2(2, 5)), bcol)
			elif eff.has("slot_luck") or eff.has("slot_cost_cut") or eff.has("slot_dur"):
				_map.draw_circle(gly_p + Vector2(3, 3), 2.2, Palette.GOLD)
			elif eff.has("beetle") or eff.has("intern") or eff.has("cyclone"):
				_map.draw_circle(gly_p + Vector2(3, 2), 2.0, bcol)
				_map.draw_line(gly_p + Vector2(0, 5), gly_p + Vector2(6, 5), bcol, 1.2)
			else:
				_map.draw_line(gly_p, gly_p + Vector2(5, 5), bcol, 1.3)
			_map.draw_string(f, p + Vector2(-sz.x * 0.48, -1), tag, HORIZONTAL_ALIGNMENT_CENTER, int(sz.x * 0.96), Palette.scaled_fs(11, 1.28), Palette.WHITE if lv > 0 or afford else (Palette.PAPER_LT if reach else Palette.MUTED))
			_map.draw_string(f, p + Vector2(-sz.x * 0.48, 15), sub, HORIZONTAL_ALIGNMENT_CENTER, int(sz.x * 0.96), Palette.scaled_fs(10, 1.25), Palette.TOXIC if maxed else (Palette.GOLD if afford else Palette.MUTED))

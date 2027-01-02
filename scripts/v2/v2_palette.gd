class_name V2Palette
extends RefCounted

# DYM'OK V2 §10 Exact Palette
const NIGHT := Color("#101820")
const NIGHT_DEEP := Color("#0A0F16")
const PANEL := Color("#131D24")
const PANEL_DK := Color("#0E161C")
const EDGE := Color("#3A525C")
const EDGE_LT := Color("#688892")
const PAPER := Color("#F2E6C9")
const PAPER_MUTED := Color("#C9BFA5")
const INK := Color("#182127")
const AMBER := Color("#FFC565")
const AMBER_DK := Color("#CC8A34")
const CYAN := Color("#78DEC9")
const CYAN_DK := Color("#2C6E6A")
const CORAL := Color("#FF9186")
const CORAL_DK := Color("#A8423E")
const SMOKE := Color("#796D91")
const WHITE := Color("#F7F5EE")

# Unified Typography & Accessibility State (persisted separately in v2_settings.json)
static var font_mode: String = "pixel" # "pixel" | "smooth"
static var ui_scale: float = 1.0       # 1.0 | 1.25 | 1.5
static var high_contrast: bool = false

static var _px_reg: FontFile = null
static var _px_bold: FontFile = null
static var _sm_reg: FontVariation = null
static var _sm_bold: FontVariation = null
static var _ruble_fb: FontVariation = null
static var _ruble_base: FontFile = null

static func release_fonts() -> void:
	if _px_reg != null:
		_px_reg.fallbacks = []
	if _px_bold != null:
		_px_bold.fallbacks = []
	if _sm_reg != null:
		_sm_reg.base_font = null
	if _sm_bold != null:
		_sm_bold.base_font = null
	if _ruble_fb != null:
		_ruble_fb.base_font = null
	_px_reg = null
	_px_bold = null
	_sm_reg = null
	_sm_bold = null
	_ruble_fb = null
	_ruble_base = null

static func _get_ruble_fallback() -> Font:
	# Harmonized pixel-aliased ₽ glyph matched to TerminusTTF digit height & stroke weight
	if _ruble_fb == null:
		_ruble_base = load("res://assets/fonts/GolosText.ttf") as FontFile
		if _ruble_base != null:
			_ruble_base.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			_ruble_base.hinting = TextServer.HINTING_NONE
			_ruble_base.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			var fv := FontVariation.new()
			fv.base_font = _ruble_base
			fv.variation_opentype = {"wght": 520}
			fv.variation_transform = Transform2D(Vector2(0.82, 0.0), Vector2(0.0, 0.84), Vector2.ZERO)
			_ruble_fb = fv
	return _ruble_fb

static func get_font(bold: bool = false, force_mode: String = "") -> Font:
	var mode: String = force_mode if force_mode != "" else font_mode
	if mode == "smooth":
		if _sm_reg == null:
			var base := load("res://assets/fonts/GolosText.ttf") as FontFile
			if base != null:
				base.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
				base.hinting = TextServer.HINTING_NORMAL
				base.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
				var fv_r := FontVariation.new()
				fv_r.base_font = base
				fv_r.variation_opentype = {"wght": 480}
				_sm_reg = fv_r
				var fv_b := FontVariation.new()
				fv_b.base_font = base
				fv_b.variation_opentype = {"wght": 700}
				_sm_bold = fv_b
		return (_sm_bold if bold else _sm_reg) if _sm_reg != null else _get_ruble_fallback()
	if _px_reg == null:
		_px_reg = load("res://assets/fonts/TerminusTTF-4.49.3.ttf") as FontFile
		if _px_reg != null:
			_px_reg.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			_px_reg.hinting = TextServer.HINTING_NONE
			_px_reg.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			var fb := _get_ruble_fallback()
			if fb != null:
				_px_reg.fallbacks = [fb]
	if _px_bold == null:
		_px_bold = load("res://assets/fonts/TerminusTTF-Bold-4.49.3.ttf") as FontFile
		if _px_bold != null:
			_px_bold.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			_px_bold.hinting = TextServer.HINTING_NONE
			_px_bold.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			var fb2 := _get_ruble_fallback()
			if fb2 != null:
				_px_bold.fallbacks = [fb2]
	return (_px_bold if bold else _px_reg) if _px_reg != null else _get_ruble_fallback()

static func size_for(role: String, force_scale: float = -1.0) -> int:
	# §10 Discrete pixel-clean font sizes: body 20/25/30, header 24/30/36, small 16/20/24
	var sc: float = force_scale if force_scale > 0.0 else ui_scale
	var idx: int = 2 if sc >= 1.4 else (1 if sc >= 1.15 else 0)
	match role:
		"title":
			return [32, 36, 40][idx]
		"header":
			return [24, 30, 36][idx]
		"small":
			return [16, 20, 24][idx]
		_:
			return [20, 25, 30][idx]

static func make_panel(bg: Color = PANEL, border: Color = EDGE, pad: int = 12, bw: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg if not high_contrast else NIGHT_DEEP
	s.border_color = border if not high_contrast else PAPER
	s.set_border_width_all(bw)
	s.set_content_margin_all(pad)
	s.anti_aliasing = false
	return s

static func make_btn_box(bg: Color, border: Color, bw: int = 2, pad_x: int = 14, pad_y: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.anti_aliasing = false
	return s

static func make_focus_box(outer: Color = PAPER) -> StyleBoxFlat:
	# §10 Double bright focus contour for crisp keyboard navigation
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.border_color = outer
	s.set_border_width_all(3)
	s.set_expand_margin_all(3)
	s.anti_aliasing = false
	return s

static func style_label(lbl: Label, col: Color = PAPER, role: String = "body", bold: bool = false, force_mode: String = "") -> void:
	lbl.set_meta("_v2_role", role)
	lbl.set_meta("_v2_bold", bold)
	lbl.set_meta("_v2_force_mode", force_mode)
	lbl.add_theme_font_override("font", get_font(bold, force_mode))
	lbl.add_theme_font_size_override("font_size", size_for(role))
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_constant_override("line_spacing", 4)

static func style_button(btn: Button, variant: String = "secondary", role: String = "body", bold: bool = false) -> void:
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.set_meta("_v2_role", role)
	btn.set_meta("_v2_bold", bold)
	btn.set_meta("_v2_variant", variant)
	btn.add_theme_font_override("font", get_font(bold))
	btn.add_theme_font_size_override("font_size", size_for(role))
	var bg := PANEL_DK
	var brd := EDGE_LT
	var fg := PAPER
	var hbg := PANEL.lightened(0.12)
	var hfg := WHITE
	var pbg := NIGHT
	match variant:
		"primary":
			bg = AMBER
			brd = PAPER if high_contrast else INK
			fg = INK
			hbg = AMBER.lightened(0.14)
			hfg = INK
			pbg = AMBER_DK
		"accent":
			bg = CYAN_DK
			brd = CYAN
			fg = WHITE
			hbg = CYAN_DK.lightened(0.16)
			hfg = WHITE
			pbg = NIGHT
		"danger":
			bg = CORAL_DK
			brd = CORAL
			fg = WHITE
			hbg = CORAL_DK.lightened(0.14)
			hfg = WHITE
			pbg = NIGHT
		"tab_active":
			bg = CYAN_DK
			brd = AMBER
			fg = WHITE
			hbg = CYAN_DK.lightened(0.10)
			hfg = WHITE
			pbg = CYAN_DK
		"ghost":
			bg = NIGHT_DEEP
			brd = EDGE
			fg = PAPER_MUTED
			hbg = PANEL
			hfg = PAPER
			pbg = NIGHT
	if high_contrast and variant != "primary":
		bg = NIGHT_DEEP
		brd = PAPER
		fg = WHITE
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", hfg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_focus_color", hfg)
	btn.add_theme_color_override("font_disabled_color", EDGE)
	btn.add_theme_stylebox_override("normal", make_btn_box(bg, brd, 2))
	btn.add_theme_stylebox_override("hover", make_btn_box(hbg, AMBER if variant != "primary" else PAPER, 2))
	btn.add_theme_stylebox_override("pressed", make_btn_box(pbg, CYAN, 2))
	btn.add_theme_stylebox_override("focus", make_focus_box(CYAN if variant == "primary" else AMBER))
	btn.add_theme_stylebox_override("disabled", make_btn_box(NIGHT, EDGE, 1))

static func reapply_fonts_recursive(node: Node) -> void:
	if node == null:
		return
	if node is Label and node.has_meta("_v2_role"):
		var role := String(node.get_meta("_v2_role"))
		var bold := bool(node.get_meta("_v2_bold", false))
		var fm := String(node.get_meta("_v2_force_mode", ""))
		(node as Label).add_theme_font_override("font", get_font(bold, fm))
		(node as Label).add_theme_font_size_override("font_size", size_for(role))
	elif node is Button and node.has_meta("_v2_role"):
		var b := node as Button
		style_button(b, String(b.get_meta("_v2_variant", "secondary")), String(b.get_meta("_v2_role")), bool(b.get_meta("_v2_bold", false)))
	for ch in node.get_children():
		reapply_fonts_recursive(ch)

static func fmt_rub(amount: int) -> String:
	var neg: bool = amount < 0
	var s: String = str(absi(amount))
	var out: String = ""
	var n: int = s.length()
	for i in range(n):
		if i > 0 and (n - i) % 3 == 0:
			out += " "
		out += s[i]
	return ("−" if neg else "") + out + " ₽"

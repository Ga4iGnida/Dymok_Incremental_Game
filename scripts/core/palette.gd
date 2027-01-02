class_name Palette
extends RefCounted

# PC-палитра «ДЫМ'ОК» (уютно-мрачная ночная подсобка 2.5D: тёплая лампа, дым, бетон, яркие находки)
const INK := Color("#070A0E")
const BG_DEEP := Color("#090C12")
const BG_ROOM := Color("#12171F")
const CONCRETE_DK := Color("#1E242E")
const CONCRETE := Color("#2B3442")
const CONCRETE_LT := Color("#414E61")
const STEEL_DK := Color("#262F3B")
const STEEL := Color("#445266")
const STEEL_LT := Color("#74869E")
const DESK_DK := Color("#281A14")
const DESK := Color("#3F2A20")
const DESK_LT := Color("#5F4131")
const DESK_EDGE := Color("#7E5942")
const MAT_DK := Color("#142C2E")
const MAT := Color("#1F4245")
const MAT_LT := Color("#2F6265")

const RUST_DK := Color("#4E2618")
const RUST := Color("#7A422B")
const RUST_LT := Color("#AC6440")
const NICOTINE_DK := Color("#8A7643")
const NICOTINE := Color("#C9B06D")
const NICOTINE_LT := Color("#ECDAA0")
const PAPER_DK := Color("#9E9077")
const PAPER := Color("#CEC1A5")
const PAPER_LT := Color("#EFE5CE")
const FOIL_DK := Color("#5E6B78")
const FOIL := Color("#95A5B4")
const FOIL_LT := Color("#D0DCE6")
const SMOKE_DK := Color("#2B2438")
const SMOKE := Color("#4E4263")
const SMOKE_LT := Color("#82739C")
const LAMP_WARM := Color(1.0, 0.78, 0.42, 0.14)
const LAMP_CORE := Color(1.0, 0.88, 0.62, 0.08)

# Акценты
const TOXIC := Color("#A4FF54")
const TOXIC_DK := Color("#478A19")
const BURN := Color("#FF7A2B")
const BURN_DK := Color("#9C3C09")
const GOLD := Color("#FFD24D")
const AMBER := Color("#FFAE34")
const GOLD_DK := Color("#9E6E10")
const RED := Color("#E04343")
const RED_DK := Color("#781A1A")
const RED_LT := Color("#FF7C7C")
const CYAN := Color("#4FD8E8")
const CYAN_DK := Color("#1A6E7A")
const MAGENTA := Color("#EC64BC")
const MAGENTA_DK := Color("#7C225E")
const WHITE := Color("#F7F9FC")
const MUTED := Color("#8C9BAE")

const RARITY_COLOR := {
	"safe": Color("#A4FF54"),
	"euclid": Color("#FFD24D"),
	"keter": Color("#FF7A2B"),
	"thaumiel": Color("#4FD8E8"),
	"redacted": Color("#EC64BC"),
}

const BRANCH_COLOR := {
	"desk": Color("#FF7A2B"),
	"anomaly": Color("#EC64BC"),
	"shred_slot": Color("#FFD24D"),
	"krsk_auto": Color("#4FD8E8"),
	"hub": Color("#A4FF54"),
}

static var _font_ui: Font = null
static var _font_title: FontFile = null
static var font_scale: float = 1.0

static func get_ui_font() -> Font:
	if _font_ui == null:
		var base_f := load("res://assets/fonts/GolosText.ttf") as FontFile
		if base_f != null:
			base_f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
			base_f.hinting = TextServer.HINTING_NORMAL
			base_f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
			var fb := get_title_font()
			if fb != null:
				base_f.fallbacks = [fb]
			var fv := FontVariation.new()
			fv.base_font = base_f
			fv.variation_opentype = {"wght": 560}
			_font_ui = fv
		else:
			_font_ui = get_title_font()
	return _font_ui

static func get_title_font() -> FontFile:
	if _font_title == null:
		_font_title = load("res://assets/fonts/PressStart2P-Regular.ttf") as FontFile
		if _font_title != null:
			_font_title.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			_font_title.hinting = TextServer.HINTING_NONE
			_font_title.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	return _font_title

static func make_panel(bg: Color = CONCRETE_DK, border: Color = STEEL_LT, pad: int = 10, shadow: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_content_margin_all(pad)
	s.shadow_color = Color(0.02, 0.03, 0.05, 0.88)
	s.shadow_size = 0
	s.shadow_offset = Vector2(shadow, shadow)
	s.anti_aliasing = false
	return s

static func make_btn_style(bg: Color, border: Color, shadow: int = 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	s.shadow_color = Color(0.02, 0.03, 0.05, 0.9)
	s.shadow_size = 0
	s.shadow_offset = Vector2(shadow, shadow)
	s.anti_aliasing = false
	return s

static func make_focus_style(border: Color = CYAN, shadow: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	s.border_color = border
	s.set_border_width_all(3)
	s.set_expand_margin_all(2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	s.shadow_color = Color(0.0, 0.0, 0.0, 0.0)
	s.shadow_size = shadow
	s.anti_aliasing = false
	return s

static func scaled_fs(base: int, cap: float = 1.50) -> int:
	return maxi(9, int(round(float(base) * clampf(font_scale, 1.0, cap))))

static func reapply_scale_recursive(node: Node) -> void:
	if node == null:
		return
	if node is Button and node.has_meta("_base_fs"):
		var bfs: int = int(node.get_meta("_base_fs"))
		var bcap: float = float(node.get_meta("_fs_cap", 1.50))
		(node as Button).add_theme_font_size_override("font_size", scaled_fs(bfs, bcap))
	elif node is Label and node.has_meta("_base_fs"):
		var lfs: int = int(node.get_meta("_base_fs"))
		var lcap: float = float(node.get_meta("_fs_cap", 1.50))
		(node as Label).add_theme_font_size_override("font_size", scaled_fs(lfs, lcap))
	elif node is TextEdit:
		(node as TextEdit).add_theme_font_size_override("font_size", scaled_fs(13, 1.35))
	for ch in node.get_children():
		reapply_scale_recursive(ch)

static func style_button(btn: Button, bg: Color = CONCRETE, border: Color = STEEL_LT, text_col: Color = PAPER_LT, font_size: int = 14, use_title_font: bool = false, fs_cap: float = 1.50) -> void:
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.set_meta("_base_fs", font_size)
	btn.set_meta("_fs_cap", fs_cap)
	btn.add_theme_font_override("font", get_title_font() if use_title_font else get_ui_font())
	btn.add_theme_font_size_override("font_size", scaled_fs(font_size, fs_cap))
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", WHITE)
	btn.add_theme_color_override("font_pressed_color", GOLD)
	btn.add_theme_color_override("font_focus_color", WHITE)
	btn.add_theme_color_override("font_disabled_color", STEEL)
	btn.add_theme_stylebox_override("normal", make_btn_style(bg, border, 3))
	btn.add_theme_stylebox_override("hover", make_btn_style(bg.lightened(0.14), WHITE, 3))
	btn.add_theme_stylebox_override("pressed", make_btn_style(bg.darkened(0.2), GOLD, 1))
	btn.add_theme_stylebox_override("focus", make_focus_style(CYAN))
	btn.add_theme_stylebox_override("disabled", make_btn_style(BG_ROOM, CONCRETE, 0))

static func style_label(lbl: Label, col: Color = PAPER_LT, font_size: int = 15, use_title_font: bool = false, fs_cap: float = 1.50) -> void:
	lbl.set_meta("_base_fs", font_size)
	lbl.set_meta("_fs_cap", fs_cap)
	lbl.add_theme_font_override("font", get_title_font() if use_title_font else get_ui_font())
	lbl.add_theme_font_size_override("font_size", scaled_fs(font_size, fs_cap))
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.05, 0.72))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)

static func style_rtl(rtl: RichTextLabel, col: Color = PAPER_LT, font_size: int = 14) -> void:
	rtl.add_theme_font_override("normal_font", get_ui_font())
	rtl.add_theme_font_override("bold_font", get_ui_font())
	rtl.add_theme_font_size_override("normal_font_size", font_size)
	rtl.add_theme_font_size_override("bold_font_size", font_size)
	rtl.add_theme_color_override("default_color", col)
	rtl.add_theme_color_override("font_shadow_color", INK)
	rtl.add_theme_constant_override("shadow_offset_x", 1)
	rtl.add_theme_constant_override("shadow_offset_y", 1)

static func fmt_num(n: float) -> String:
	var neg := n < 0.0
	var v := absf(n)
	var s: String
	if v >= 1_000_000_000.0:
		s = "%.2fB" % (v / 1_000_000_000.0)
	elif v >= 1_000_000.0:
		s = "%.2fM" % (v / 1_000_000.0)
	elif v >= 10_000.0:
		s = "%.1fK" % (v / 1_000.0)
	else:
		s = str(int(floor(v + 0.0001)))
	return ("-" + s) if neg else s

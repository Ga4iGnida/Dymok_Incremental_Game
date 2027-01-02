class_name PixelArt
extends RefCounted

# Процедурная генерация строгих пиксельных спрайтов по VisualStyleGuide.md:
# - плоские заливки 2-3 тона на материал
# - толстый тёмный контур #05090C
# - БЕЗ градиентов, дизеринга и сглаживания.

static var _cache: Dictionary = {}

static func get_object_art(obj: Dictionary) -> Texture2D:
	if obj.is_empty():
		return get_object_icon("coal", "safe")
	var oid: String = String(obj.get("id", ""))
	var key: String = "art_" + oid
	if _cache.has(key):
		return _cache[key]
	if oid != "":
		var path: String = "res://assets/art/items/" + oid + ".png"
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				_cache[key] = tex
				return tex
	var fb: Texture2D = get_object_icon(String(obj.get("icon", "coal")), String(obj.get("rarity", "safe")))
	_cache[key] = fb
	return fb

static func get_intern_hand_texture() -> Texture2D:
	var key: String = "helper_intern_hand"
	if _cache.has(key):
		return _cache[key]
	var p: String = "res://assets/art/helpers/intern_hand.png"
	if ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
		if tex != null:
			_cache[key] = tex
			return tex
	return null

static func get_object_icon(icon_id: String, rarity: String) -> ImageTexture:
	var key := "obj_%s_%s" % [icon_id, rarity]
	if _cache.has(key):
		return _cache[key]
	var accent: Color = Palette.RARITY_COLOR.get(rarity, Palette.TOXIC)
	var dk := accent.darkened(0.45)
	var lt := accent.lightened(0.28)
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	match icon_id:
		"coal":
			_fill_rect(img, 4, 6, 8, 6, Palette.STEEL_DK)
			_fill_rect(img, 5, 5, 6, 6, Palette.CONCRETE_LT)
			_fill_rect(img, 6, 6, 2, 2, Palette.BURN)
			_fill_rect(img, 9, 8, 2, 2, Palette.GOLD)
		"receipt", "paper":
			_fill_rect(img, 4, 2, 8, 12, Palette.PAPER)
			_fill_rect(img, 4, 2, 8, 2, Palette.PAPER_LT)
			_fill_rect(img, 5, 5, 6, 1, Palette.CONCRETE_DK)
			_fill_rect(img, 5, 7, 4, 1, Palette.CONCRETE_DK)
			_fill_rect(img, 5, 9, 5, 2, accent)
		"pod":
			_fill_rect(img, 6, 2, 4, 3, Palette.STEEL_LT)
			_fill_rect(img, 5, 5, 6, 9, Palette.STEEL_DK)
			_fill_rect(img, 6, 6, 4, 7, accent)
			_fill_rect(img, 7, 8, 2, 2, Palette.WHITE)
		"foil":
			_fill_rect(img, 3, 4, 10, 8, Palette.FOIL_DK)
			_fill_rect(img, 4, 5, 8, 6, Palette.FOIL)
			_fill_rect(img, 5, 6, 3, 2, Palette.FOIL_LT)
			_fill_rect(img, 9, 8, 2, 2, accent)
		"juice", "flask":
			_fill_rect(img, 6, 2, 4, 2, Palette.STEEL_LT)
			_fill_rect(img, 5, 4, 6, 2, Palette.STEEL)
			_fill_rect(img, 4, 6, 8, 8, dk)
			_fill_rect(img, 5, 7, 6, 6, accent)
			_fill_rect(img, 6, 8, 2, 4, lt)
		"cup":
			_fill_rect(img, 5, 2, 6, 12, Palette.STEEL)
			_fill_rect(img, 5, 2, 6, 2, Palette.FOIL_LT)
			_fill_rect(img, 5, 6, 6, 5, accent)
			_fill_rect(img, 7, 7, 2, 3, Palette.WHITE)
		"stamp":
			_fill_rect(img, 6, 2, 4, 6, Palette.RUST_LT)
			_fill_rect(img, 4, 8, 8, 3, Palette.RUST_DK)
			_fill_rect(img, 3, 11, 10, 3, accent)
		"ash":
			_fill_rect(img, 3, 9, 10, 5, Palette.STEEL_DK)
			_fill_rect(img, 4, 7, 8, 4, Palette.CONCRETE_LT)
			_fill_rect(img, 5, 6, 6, 2, accent)
			_fill_rect(img, 7, 5, 2, 2, lt)
		"card", "ticket":
			_fill_rect(img, 2, 4, 12, 8, Palette.NICOTINE_DK)
			_fill_rect(img, 3, 5, 10, 6, Palette.NICOTINE)
			_fill_rect(img, 4, 6, 3, 4, accent)
			_fill_rect(img, 8, 7, 4, 2, Palette.INK)
		"coil":
			_fill_rect(img, 4, 4, 8, 8, Palette.STEEL_DK)
			_fill_rect(img, 5, 5, 6, 2, Palette.FOIL_LT)
			_fill_rect(img, 5, 8, 6, 2, accent)
		"tin":
			_fill_rect(img, 2, 5, 12, 7, Palette.STEEL_DK)
			_fill_rect(img, 3, 6, 10, 5, Palette.STEEL_LT)
			_fill_rect(img, 4, 7, 8, 3, accent)
			_fill_rect(img, 5, 4, 3, 2, Palette.GOLD)
		"chair":
			_fill_rect(img, 4, 2, 2, 12, Palette.STEEL_LT)
			_fill_rect(img, 4, 7, 8, 2, accent)
			_fill_rect(img, 10, 9, 2, 5, Palette.STEEL_LT)
			_fill_rect(img, 4, 3, 7, 2, dk)
		"vhs":
			_fill_rect(img, 2, 4, 12, 8, Palette.CONCRETE_DK)
			_fill_rect(img, 4, 6, 3, 3, Palette.WHITE)
			_fill_rect(img, 9, 6, 3, 3, Palette.WHITE)
			_fill_rect(img, 5, 10, 6, 2, accent)
		"smoke", "fog":
			_fill_rect(img, 4, 7, 8, 5, Palette.SMOKE)
			_fill_rect(img, 3, 5, 5, 4, Palette.SMOKE_LT)
			_fill_rect(img, 7, 3, 5, 5, accent)
			_fill_rect(img, 8, 4, 2, 2, lt)
		"box":
			_fill_rect(img, 3, 4, 10, 9, Palette.RUST_DK)
			_fill_rect(img, 4, 5, 8, 7, Palette.RUST)
			_fill_rect(img, 3, 7, 10, 2, accent)
			_fill_rect(img, 7, 4, 2, 9, Palette.GOLD)
		"mask":
			_fill_rect(img, 3, 3, 10, 10, Palette.PAPER)
			_fill_rect(img, 5, 6, 2, 2, Palette.INK)
			_fill_rect(img, 9, 6, 2, 2, Palette.INK)
			_fill_rect(img, 5, 10, 6, 2, accent)
		"key":
			_fill_rect(img, 3, 5, 5, 5, accent)
			_fill_rect(img, 4, 6, 3, 3, Palette.INK)
			_fill_rect(img, 8, 7, 6, 2, accent)
			_fill_rect(img, 11, 9, 2, 3, lt)
		"beetle":
			_fill_rect(img, 5, 5, 6, 7, dk)
			_fill_rect(img, 6, 6, 4, 5, accent)
			_fill_rect(img, 3, 6, 2, 1, Palette.WHITE)
			_fill_rect(img, 11, 6, 2, 1, Palette.WHITE)
			_fill_rect(img, 3, 9, 2, 1, Palette.WHITE)
			_fill_rect(img, 11, 9, 2, 1, Palette.WHITE)
		"skull":
			_fill_rect(img, 4, 3, 8, 7, Palette.PAPER_LT)
			_fill_rect(img, 5, 10, 6, 3, Palette.PAPER)
			_fill_rect(img, 5, 6, 2, 2, accent)
			_fill_rect(img, 9, 6, 2, 2, accent)
			_fill_rect(img, 7, 9, 2, 2, Palette.INK)
		"eye", "eye_god":
			_fill_rect(img, 2, 6, 12, 4, Palette.WHITE)
			_fill_rect(img, 4, 4, 8, 8, Palette.WHITE)
			_fill_rect(img, 6, 5, 4, 6, accent)
			_fill_rect(img, 7, 6, 2, 4, Palette.INK)
			if icon_id == "eye_god":
				_fill_rect(img, 7, 1, 2, 2, Palette.GOLD)
				_fill_rect(img, 7, 13, 2, 2, Palette.GOLD)
		"hammer":
			_fill_rect(img, 3, 3, 10, 4, accent)
			_fill_rect(img, 7, 7, 2, 7, Palette.RUST_LT)
			_fill_rect(img, 4, 4, 3, 2, lt)
		"fire":
			_fill_rect(img, 5, 6, 6, 7, Palette.BURN)
			_fill_rect(img, 6, 3, 4, 6, Palette.BURN)
			_fill_rect(img, 6, 8, 4, 4, Palette.GOLD)
			_fill_rect(img, 7, 9, 2, 2, Palette.WHITE)
		"monitor":
			_fill_rect(img, 2, 3, 12, 8, Palette.STEEL_LT)
			_fill_rect(img, 3, 4, 10, 6, Palette.INK)
			_fill_rect(img, 4, 6, 8, 2, accent)
			_fill_rect(img, 6, 11, 4, 2, Palette.STEEL_DK)
		"slot":
			_fill_rect(img, 3, 3, 9, 10, Palette.RED)
			_fill_rect(img, 4, 5, 7, 4, Palette.WHITE)
			_fill_rect(img, 5, 6, 2, 2, Palette.GOLD)
			_fill_rect(img, 8, 6, 2, 2, Palette.GOLD)
			_fill_rect(img, 12, 6, 2, 4, Palette.GOLD)
		"lock":
			_fill_rect(img, 5, 3, 6, 4, Palette.STEEL_LT)
			_fill_rect(img, 6, 4, 4, 3, Color(0, 0, 0, 0))
			_fill_rect(img, 3, 7, 10, 7, accent)
			_fill_rect(img, 7, 9, 2, 3, Palette.INK)
		"shred":
			_fill_rect(img, 3, 4, 10, 8, Palette.STEEL)
			_fill_rect(img, 4, 5, 8, 2, Palette.INK)
			_fill_rect(img, 5, 8, 2, 4, Palette.PAPER_LT)
			_fill_rect(img, 9, 8, 2, 4, accent)
		"prism", "portal":
			_fill_rect(img, 7, 2, 2, 12, accent)
			_fill_rect(img, 4, 5, 8, 6, dk)
			_fill_rect(img, 5, 6, 6, 4, accent)
			_fill_rect(img, 6, 7, 4, 2, Palette.WHITE)
		"coin":
			_fill_rect(img, 4, 4, 8, 8, Palette.GOLD_DK)
			_fill_rect(img, 5, 5, 6, 6, Palette.GOLD)
			_fill_rect(img, 6, 6, 2, 4, Palette.WHITE)
		"filter":
			_fill_rect(img, 3, 3, 10, 10, Palette.MAT)
			_fill_rect(img, 5, 5, 6, 6, accent)
			_fill_rect(img, 7, 7, 2, 2, Palette.INK)
		"bell", "crown":
			_fill_rect(img, 3, 9, 10, 4, Palette.GOLD)
			_fill_rect(img, 4, 5, 8, 5, accent)
			_fill_rect(img, 7, 3, 2, 2, Palette.WHITE)
		"cable":
			_fill_rect(img, 2, 7, 12, 2, Palette.STEEL_LT)
			_fill_rect(img, 2, 5, 3, 6, accent)
			_fill_rect(img, 11, 5, 3, 6, Palette.CYAN)
		"glitch":
			_fill_rect(img, 3, 3, 10, 10, Palette.INK)
			_fill_rect(img, 2, 4, 8, 2, Palette.MAGENTA)
			_fill_rect(img, 6, 7, 8, 2, Palette.CYAN)
			_fill_rect(img, 4, 10, 7, 2, Palette.TOXIC)
		"heart":
			_fill_rect(img, 3, 5, 4, 4, accent)
			_fill_rect(img, 9, 5, 4, 4, accent)
			_fill_rect(img, 4, 7, 8, 4, accent)
			_fill_rect(img, 6, 11, 4, 2, dk)
		_:
			_fill_rect(img, 4, 4, 8, 8, accent)
			_fill_rect(img, 6, 6, 4, 4, Palette.WHITE)
	_apply_outline(img, Palette.INK)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_silhouette(icon_id: String, rarity: String) -> ImageTexture:
	var key := "sil_%s_%s" % [icon_id, rarity]
	if _cache.has(key):
		return _cache[key]
	var src := get_object_icon(icon_id, rarity).get_image()
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y in range(16):
		for x in range(16):
			var c := src.get_pixel(x, y)
			if c.a > 0.5:
				img.set_pixel(x, y, Palette.CONCRETE_DK if c != Palette.INK else Palette.INK)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_beetle_frame(frame: int) -> Texture2D:
	var fidx: int = clampi(frame, 0, 1)
	var key: String = "beetle_tex_%d" % fidx
	if _cache.has(key):
		return _cache[key]
	var p: String = "res://assets/art/helpers/beetle_%d.png" % fidx
	if ResourceLoader.exists(p):
		var t := load(p) as Texture2D
		if t != null:
			_cache[key] = t
			return t
	var img := Image.create_empty(12, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_fill_rect(img, 3, 3, 6, 4, Palette.CONCRETE_LT)
	_fill_rect(img, 4, 4, 4, 2, Palette.TOXIC)
	_fill_rect(img, 8, 4, 1, 1, Palette.RED_LT)
	var lo := 1 if frame == 0 else 2
	_fill_rect(img, 3, 7, 1, lo, Palette.PAPER)
	_fill_rect(img, 6, 7, 1, 3 - lo, Palette.PAPER)
	_fill_rect(img, 8, 7, 1, lo, Palette.PAPER)
	_apply_outline(img, Palette.INK)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_drone_frame(frame: int) -> Texture2D:
	var fidx: int = clampi(frame, 0, 1)
	var key: String = "drone_tex_%d" % fidx
	if _cache.has(key):
		return _cache[key]
	var p: String = "res://assets/art/helpers/drone_%d.png" % fidx
	if ResourceLoader.exists(p):
		var t := load(p) as Texture2D
		if t != null:
			_cache[key] = t
			return t
	var img := Image.create_empty(14, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_fill_rect(img, 3, 4, 8, 5, Palette.MAT_LT)
	_fill_rect(img, 4, 5, 6, 3, Palette.CYAN)
	if frame == 0:
		_fill_rect(img, 1, 2, 12, 1, Palette.FOIL_LT)
	else:
		_fill_rect(img, 4, 2, 6, 1, Palette.FOIL_LT)
	_fill_rect(img, 6, 9, 2, 2, Palette.GOLD if frame == 0 else Palette.BURN)
	_apply_outline(img, Palette.INK)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func get_eye_sprite(open_amt: float) -> ImageTexture:
	var key := "curator_eye_%d" % int(clampf(open_amt, 0.0, 1.0) * 4.0)
	if _cache.has(key):
		return _cache[key]
	var img := Image.create_empty(32, 18, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var h := int(round(2.0 + open_amt * 10.0))
	var y0 := 9 - h / 2
	_fill_rect(img, 4, y0, 24, h, Palette.PAPER_LT if open_amt > 0.2 else Palette.RED_DK)
	if open_amt > 0.3:
		_fill_rect(img, 12, y0 + 1, 8, maxi(2, h - 2), Palette.RED)
		_fill_rect(img, 14, y0 + 2, 4, maxi(2, h - 4), Palette.INK)
		_fill_rect(img, 14, y0 + 2, 1, 1, Palette.WHITE)
	_apply_outline(img, Palette.INK)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex

static func _fill_rect(img: Image, x0: int, y0: int, w: int, h: int, col: Color) -> void:
	for y in range(maxi(0, y0), mini(img.get_height(), y0 + h)):
		for x in range(maxi(0, x0), mini(img.get_width(), x0 + w)):
			img.set_pixel(x, y, col)

static func _apply_outline(img: Image, col: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var copy := img.duplicate() as Image
	for y in range(h):
		for x in range(w):
			if copy.get_pixel(x, y).a > 0.1:
				continue
			var hit := false
			for off in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var o: Vector2i = off
				var nx: int = x + o.x
				var ny: int = y + o.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h:
					if copy.get_pixel(nx, ny).a > 0.1:
						hit = true
						break
			if hit:
				img.set_pixel(x, y, col)

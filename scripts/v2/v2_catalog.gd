class_name V2Catalog
extends RefCounted

# DYM'OK V2 P2b Catalog — Physical Pack Categories, Per-Category XP/Levels, Deterministic RNG,
# Variable Receipts (C), Streamlined Gear (7 upgrades), and Дело 39/40 Story Collection.

const PACK_ORDER := ["L", "F", "P", "C"]

const PACK_DEFS := {
	"L": {
		"cost": 30, "unlock_cat": "", "unlock_lv": 0, "unlock_cash": 0,
		"min_v": 10, "max_v": 65, "dud_chance": 0.24, "rare_chance": 0.14,
		"dud_min": 10, "dud_max": 18, "com_min": 28, "com_max": 44, "rare_min": 55, "rare_max": 68,
		"stack_sprite": "res://assets/v2/stack_L.png",
		"story_ids": ["004"],
	},
	"F": {
		"cost": 90, "unlock_cat": "L", "unlock_lv": 2, "unlock_cash": 120,
		"min_v": 25, "max_v": 190, "dud_chance": 0.28, "rare_chance": 0.16,
		"dud_min": 25, "dud_max": 48, "com_min": 85, "com_max": 130, "rare_min": 155, "rare_max": 195,
		"stack_sprite": "res://assets/v2/stack_F.png",
		"story_ids": ["006", "010", "019", "032"],
	},
	"P": {
		"cost": 240, "unlock_cat": "F", "unlock_lv": 2, "unlock_cash": 350,
		"min_v": 70, "max_v": 520, "dud_chance": 0.26, "rare_chance": 0.18,
		"dud_min": 70, "dud_max": 135, "com_min": 230, "com_max": 345, "rare_min": 410, "rare_max": 520,
		"stack_sprite": "res://assets/v2/stack_P.png",
		"story_ids": ["012", "013", "016", "022"],
	},
	"C": {
		"cost": 550, "unlock_cat": "P", "unlock_lv": 2, "unlock_cash": 800,
		"min_v": 180, "max_v": 1250, "dud_chance": 0.25, "rare_chance": 0.20,
		"dud_min": 180, "dud_max": 330, "com_min": 520, "com_max": 810, "rare_min": 960, "rare_max": 1250,
		"stack_sprite": "res://assets/v2/stack_C.png",
		"story_ids": ["003", "017", "026"],
	},
}

const GEAR_ORDER := ["clamp", "auto_opener", "auto_speed", "rack", "loupe", "copier", "seal_kit"]

const GEAR_DEFS := {
	"clamp": {"cost": 60, "req": "", "prop": "res://assets/v2/prop_clamp.png"},
	"auto_opener": {"cost": 180, "req": "", "prop": "res://assets/v2/prop_auto_opener.png"},
	"auto_speed": {"cost": 420, "req": "auto_opener", "prop": "res://assets/v2/prop_feeder.png"},
	"rack": {"cost": 260, "req": "", "prop": "res://assets/v2/prop_cart.png"},
	"loupe": {"cost": 220, "req": "", "prop": "res://assets/v2/prop_loupe.png"},
	"copier": {"cost": 480, "req": "loupe", "prop": "res://assets/v2/prop_copier.png"},
	"seal_kit": {"cost": 650, "req": "loupe", "prop": "res://assets/v2/prop_stand.png"},
}

const ITEMS := {
	"005": {
		"id": "005", "cat": "L", "sprite": "res://assets/v2/item_005_foil.png",
		"ru": "005 · Мятая фольга №7", "en": "005 · Crumpled Foil #7",
		"note_ru": "По акту списали целый рулон. Вернули одну крышку.",
		"note_en": "Ledger wrote off a full roll. Returned one bowl cap.",
	},
	"clean_pack": {
		"id": "clean_pack", "cat": "L", "sprite": "res://assets/v2/item_clean_bundle.png",
		"ru": "Обычный возврат", "en": "Routine return",
		"note_ru": "Целые расходники с витрины.",
		"note_en": "Intact consumables from the shelf.",
	},
	"dud": {
		"id": "dud", "cat": "L", "sprite": "res://assets/v2/item_dud_trash.png",
		"ru": "Брак / пустышка", "en": "Damaged / dud",
		"note_ru": "Помято или списано в утиль. Не отбило закупку.",
		"note_en": "Crushed or scrapped. Did not cover purchase cost.",
	},
	"004": {
		"id": "004", "cat": "L", "sprite": "res://assets/v2/item_004_pod.png",
		"ru": "004 · Подик «Сам тянет»", "en": "004 · Self-Pull Pod",
		"note_ru": "Пакет втягивается под два стука за стеной.",
		"note_en": "Sleeve inhales when something knocks twice.",
	},
	"006": {
		"id": "006", "cat": "F", "sprite": "res://assets/v2/item_006_bottle.png",
		"ru": "006 · «Слеза КРСК»", "en": "006 · KRSK Tear Bottle",
		"note_ru": "Под защитной полосой проступил код Взлётки.",
		"note_en": "Vzletka sender code showed under the foil.",
	},
	"010": {
		"id": "010", "cat": "F", "sprite": "res://assets/v2/item_010_card.png",
		"ru": "010 · «Подгон из КБ»", "en": "010 · Night Discount Card",
		"note_ru": "Скидка пробита в 03:17 после закрытия.",
		"note_en": "Promo punched at 03:17 after closing.",
	},
	"019": {
		"id": "019", "cat": "F", "sprite": "res://assets/v2/item_019_badge.png",
		"ru": "019 · Бейдж «Стажёр»", "en": "019 · Trainee Badge",
		"note_ru": "Имена меняются, табельный №11 — тот же.",
		"note_en": "Names change; staff ID #11 stays identical.",
	},
	"032": {
		"id": "032", "cat": "F", "sprite": "res://assets/v2/item_032_coin.png",
		"ru": "032 · Тугрик-перевёртыш", "en": "032 · Double-Face Coin",
		"note_ru": "Одна царапина на обеих сторонах.",
		"note_en": "Identical scratch across both faces.",
	},
	"012": {
		"id": "012", "cat": "P", "sprite": "res://assets/v2/item_012_can.png",
		"ru": "012 · Банка «2007»", "en": "012 · Tin Can 2007",
		"note_ru": "Вмятина полумесяцем и двойной обжим пломбы.",
		"note_en": "Crescent dent and re-crimped lead seal.",
	},
	"013": {
		"id": "013", "cat": "P", "sprite": "res://assets/v2/item_013_stool.png",
		"ru": "013 · Стул «Бийская сталь»", "en": "013 · Biysk Steel Stool",
		"note_ru": "Метка ремонтника Т. на ножке.",
		"note_en": "Tech T.'s stamp etched on the leg.",
	},
	"016": {
		"id": "016", "cat": "P", "sprite": "res://assets/v2/item_016_box.png",
		"ru": "016 · «Не лезь»", "en": "016 · Do Not Open Box",
		"note_ru": "Внутри слышен счёт, ведомость пуста.",
		"note_en": "Counting echoes inside; manifest is blank.",
	},
	"022": {
		"id": "022", "cat": "P", "sprite": "res://assets/v2/item_022_kkt.png",
		"ru": "022 · «Смерть ККТ»", "en": "022 · Dead KKT Terminal",
		"note_ru": "Печатает приветствие ещё до включения.",
		"note_en": "Prints a greeting before power-on.",
	},
	"003": {
		"id": "003", "cat": "C", "sprite": "res://assets/v2/item_003_receipt.png",
		"ru": "003 · Чек −404 ₽", "en": "003 · Receipt −404 ₽",
		"note_ru": "Строка 03:17 не списывается с кассы.",
		"note_en": "The 03:17 refund never leaves the drawer.",
	},
	"017": {
		"id": "017", "cat": "C", "sprite": "res://assets/v2/item_017_receipt_pair.png",
		"ru": "017 · Квитанция «Красный 45»", "en": "017 · Krasny 45 Receipt",
		"note_ru": "Дубль №017 на 33 087 ₽ с подписью Л.",
		"note_en": "Duplicate #017 for 33 087 ₽ signed by L.",
	},
	"026": {
		"id": "026", "cat": "C", "sprite": "res://assets/v2/item_026_spool.png",
		"ru": "026 · Лента с НДС на душу", "en": "026 · Tax-on-Soul Spool",
		"note_ru": "Один и тот же почерк закрыл оба чека.",
		"note_en": "The same handwriting signed both copies.",
	},
}

const C_POOL_RU := ["Уголь 1кг", "Фольга 10м", "Чаша глина", "Мундштуки", "Жижа Мята", "Щипцы", "Калауд", "Силикон", "Сетка", "Пружина"]
const C_POOL_EN := ["Coal 1kg", "Foil 10m", "Clay bowl", "Mouth tips", "Mint juice", "Tongs", "HMD", "Hose", "Mesh", "Spring"]

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, ITEMS["clean_pack"])

static func get_item_sprite(item_id: String) -> String:
	return String(get_item(item_id).get("sprite", "res://assets/v2/item_clean_bundle.png"))

static func category_mult(lv: int) -> float:
	return 1.0 + maxf(0.0, float(lv - 1)) * 0.30

static func xp_for_next_level(lv: int) -> int:
	return 30 + (lv - 1) * 20

static func get_display_range(cat: String, lv: int) -> Vector2i:
	var d: Dictionary = PACK_DEFS.get(cat, PACK_DEFS["L"])
	var m: float = category_mult(lv)
	return Vector2i(int(round(int(d["min_v"]) * m)), int(round(int(d["max_v"]) * m)))

static func get_expected_value(cat: String, lv: int, has_loupe: bool = false) -> int:
	var d: Dictionary = PACK_DEFS.get(cat, PACK_DEFS["L"])
	var m: float = category_mult(lv)
	var dud_p: float = maxf(0.06, float(d["dud_chance"]) - (lv - 1) * 0.03)
	var rare_p: float = minf(0.45, float(d["rare_chance"]) + (lv - 1) * 0.04 + (0.08 if has_loupe else 0.0))
	var com_p: float = maxf(0.10, 1.0 - dud_p - rare_p)
	var dud_avg: float = (float(d["dud_min"]) + float(d["dud_max"])) * 0.5
	var com_avg: float = (float(d["com_min"]) + float(d["com_max"])) * 0.5
	var rare_avg: float = (float(d["rare_min"]) + float(d["rare_max"])) * 0.5
	return int(round((dud_p * dud_avg + com_p * com_avg + rare_p * rare_avg) * m))

static func roll_pack(pack_id: int, cat: String, lv: int, seed_val: int, has_loupe: bool, collection: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var d: Dictionary = PACK_DEFS.get(cat, PACK_DEFS["L"])
	var m: float = category_mult(lv)
	var dud_p: float = maxf(0.06, float(d["dud_chance"]) - (lv - 1) * 0.03)
	var rare_p: float = minf(0.45, float(d["rare_chance"]) + (lv - 1) * 0.04 + (0.08 if has_loupe else 0.0))

	var roll: float = rng.randf()
	var rarity: String = "common"
	var raw_val: int = 0
	var item_id: String = "clean_pack"
	if roll < dud_p:
		rarity = "dud"
		raw_val = rng.randi_range(int(d["dud_min"]), int(d["dud_max"]))
		item_id = "dud"
	elif roll > 1.0 - rare_p:
		rarity = "rare"
		raw_val = rng.randi_range(int(d["rare_min"]), int(d["rare_max"]))
		# Inject undiscovered story find for Дело 39/40 naturally without capping regular play!
		var sids: Array = d.get("story_ids", [])
		for sid in sids:
			if not collection.has(sid):
				item_id = String(sid)
				rarity = "story"
				break
		if item_id == "clean_pack" and not sids.is_empty():
			item_id = String(sids[rng.randi_range(0, sids.size() - 1)])
	else:
		raw_val = rng.randi_range(int(d["com_min"]), int(d["com_max"]))
		if cat == "F":
			item_id = ["006", "010", "019", "032"][rng.randi_range(0, 3)]
		elif cat == "P":
			item_id = ["012", "013", "016", "022"][rng.randi_range(0, 3)]
		elif cat == "C":
			item_id = ["003", "017", "026"][rng.randi_range(0, 2)]

	var base_value: int = maxi(5, int(round(raw_val * m)))
	var pack := {
		"pack_id": "pk_%s_%d" % [cat, pack_id],
		"cat": cat,
		"lv": lv,
		"seed": seed_val,
		"cost": int(d["cost"]),
		"rarity": rarity,
		"item_id": item_id,
		"base_value": base_value,
		"state": "OPENING",
		"is_rescue": false,
		"is_tutorial": false,
		"mistake_made": false,
		"tag_torn": false,
		"rough_tear_roll": rng.randf() < 0.40,
		"quality_mult": 1.0,
		"final_payout": base_value,
		"net_profit": base_value - int(d["cost"]),
	}

	if cat == "F":
		var ztypes: Array = ["target", "neutral", "trap"]
		# Deterministic Fisher-Yates shuffle
		for i in range(ztypes.size() - 1, 0, -1):
			var j: int = rng.randi_range(0, i)
			var tmp = ztypes[i]
			ztypes[i] = ztypes[j]
			ztypes[j] = tmp
		pack["f_zones"] = ztypes
		pack["f_scratched"] = [false, false, false]
		pack["f_target_idx"] = ztypes.find("target")
	elif cat == "P":
		var code_num: int = rng.randi_range(10, 98)
		var correct_idx: int = rng.randi_range(0, 2)
		var opts: Array = []
		while opts.size() < 3:
			var cand: String = str(code_num if opts.size() == correct_idx else rng.randi_range(10, 98))
			if cand in opts:
				continue
			opts.append(cand)
		pack["p_seal_left"] = "ПР-%d" % code_num
		pack["p_seal_options"] = opts
		pack["p_seal_correct_idx"] = correct_idx
		pack["p_recrimped"] = (rng.randf() < 0.55)
		pack["p_photographed"] = false
		pack["p_seal_ok"] = false
	elif cat == "C":
		var dup_idx: int = rng.randi_range(0, 3)
		var dup_hh: int = rng.randi_range(0, 4)
		var dup_mm: int = rng.randi_range(10, 58)
		var dup_amt: int = rng.randi_range(180, 980) * 10 + 7
		var dup_num: int = rng.randi_range(101, 899)
		var left_ru: Array = []
		var right_ru: Array = []
		var left_en: Array = []
		var right_en: Array = []
		for r in range(4):
			if r == dup_idx:
				var line_ru: String = "%02d:%02d · №%d · %d ₽" % [dup_hh, dup_mm, dup_num, dup_amt]
				var line_en: String = "%02d:%02d · #%d · %d ₽" % [dup_hh, dup_mm, dup_num, dup_amt]
				left_ru.append(line_ru); right_ru.append(line_ru)
				left_en.append(line_en); right_en.append(line_en)
			else:
				var il: int = (r * 3 + rng.randi_range(0, 2)) % C_POOL_RU.size()
				var ir: int = (il + 1 + rng.randi_range(0, 3)) % C_POOL_RU.size()
				var al: int = rng.randi_range(15, 79) * 10
				var ar: int = al + rng.randi_range(2, 15) * 10
				var ml: int = rng.randi_range(10, 55)
				var mr: int = (ml + 17) % 58
				left_ru.append("0%d:%02d · %s · %d ₽" % [r, ml, C_POOL_RU[il], al])
				right_ru.append("0%d:%02d · %s · %d ₽" % [r, mr, C_POOL_RU[ir], ar])
				left_en.append("0%d:%02d · %s · %d ₽" % [r, ml, C_POOL_EN[il], al])
				right_en.append("0%d:%02d · %s · %d ₽" % [r, mr, C_POOL_EN[ir], ar])
		pack["c_dup_idx"] = dup_idx
		pack["c_left_ru"] = left_ru
		pack["c_right_ru"] = right_ru
		pack["c_left_en"] = left_en
		pack["c_right_en"] = right_en
		pack["c_match_ok"] = false
	return pack

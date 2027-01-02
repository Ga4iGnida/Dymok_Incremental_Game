class_name V2Catalog
extends RefCounted

# DYM'OK V2 P2 Data Catalog — Grounded §4 / §8 items, notes, 3-shelf gear, orders, and 39-unit finite manifest.

const GEAR_ORDER := ["clamp", "loupe", "copier", "stand", "feeder", "cart", "splitter", "frame", "return_run", "dispatcher"]

const GEAR_DEFS := {
	"clamp": {"cost": 40, "req": "", "flag": "", "shelf": "root", "tier": 0, "prop": "res://assets/v2/prop_clamp.png"},
	"loupe": {"cost": 200, "req": "clamp", "flag": "", "shelf": "inspection", "tier": 1, "prop": "res://assets/v2/prop_loupe.png"},
	"copier": {"cost": 480, "req": "loupe", "flag": "", "shelf": "inspection", "tier": 2, "prop": "res://assets/v2/prop_copier.png"},
	"stand": {"cost": 960, "req": "copier", "flag": "", "shelf": "inspection", "tier": 3, "prop": "res://assets/v2/prop_stand.png"},
	"feeder": {"cost": 240, "req": "clamp", "flag": "", "shelf": "flow", "tier": 1, "prop": "res://assets/v2/prop_feeder.png"},
	"cart": {"cost": 600, "req": "feeder", "flag": "", "shelf": "flow", "tier": 2, "prop": "res://assets/v2/prop_cart.png"},
	"splitter": {"cost": 1200, "req": "cart", "flag": "", "shelf": "flow", "tier": 3, "prop": "res://assets/v2/prop_splitter.png"},
	"frame": {"cost": 240, "req": "clamp", "flag": "verified_017", "shelf": "link", "tier": 1, "prop": "res://assets/v2/prop_frame.png"},
	"return_run": {"cost": 560, "req": "frame", "flag": "", "shelf": "link", "tier": 2, "prop": "res://assets/v2/prop_cart.png"},
	"dispatcher": {"cost": 1120, "req": "return_run", "flag": "", "shelf": "link", "tier": 3, "prop": "res://assets/v2/prop_stand.png"},
}

const ITEMS := {
	"005": {
		"id": "005", "carrier": "L", "sprite": "res://assets/v2/item_005_foil.png",
		"ru": "005 · Мятая фольга №7", "en": "005 · Crumpled Foil #7",
		"source_ru": "Возврат с витрины · 1 шт", "source_en": "Display return · 1 unit",
		"decl_ru": "Заявлено: целый рулон фольги", "decl_en": "Declared: full foil roll",
		"found_ru": "Нашли: вырезанная крышка на чашку", "found_en": "Found: punched bowl cap cutout",
		"note_ru": "По акту списали целый рулон. Вернули одну крышку.",
		"note_en": "Ledger wrote off a full roll. Returned one bowl cap.",
	},
	"clean_pack": {
		"id": "clean_pack", "carrier": "L", "sprite": "res://assets/v2/item_clean_bundle.png",
		"ru": "Расходники · 3 места", "en": "Consumables · 3 units",
		"source_ru": "Тележка НСК · 3 шт", "source_en": "NSK Cart · 3 units",
		"decl_ru": "Заявлено: 3 возврата с витрины", "decl_en": "Declared: 3 display returns",
		"found_ru": "Нашли: товар цел, бирка на месте", "found_en": "Found: goods intact, tag clean",
		"note_ru": "Обычная пачка. Зажим и сменщик берут её без пауз.",
		"note_en": "Routine 3-pack. Clamp and shift-mate clear it cleanly.",
	},
	"004": {
		"id": "004", "carrier": "L", "sprite": "res://assets/v2/item_004_pod.png",
		"ru": "004 · Подик «Сам тянет»", "en": "004 · Self-Pull Pod",
		"source_ru": "Пакет брака · 3 шт", "source_en": "Defect sleeve · 3 units",
		"decl_ru": "Заявлено: списанные картриджи", "decl_en": "Declared: written-off pods",
		"found_ru": "Нашли: пакет втягивается под два стука", "found_en": "Found: sleeve inhales on twin knock",
		"note_ru": "Длинный шов сохраняет метку партии.",
		"note_en": "Long seam preserves the batch tag.",
	},
	"006": {
		"id": "006", "carrier": "F", "sprite": "res://assets/v2/item_006_bottle.png",
		"ru": "006 · «Слеза КРСК»", "en": "006 · KRSK Tear Bottle",
		"source_ru": "Короб со Взлётки · 3 шт", "source_en": "Vzletka box · 3 units",
		"decl_ru": "Заявлено: партия НСК-14", "decl_en": "Declared: NSK-14 batch",
		"found_ru": "Нашли: под защитной полосой код Взлётки", "found_en": "Found: Vzletka sender code under foil",
		"note_ru": "Второй город проступает прямо под защитным полем.",
		"note_en": "The second city shows right under the scratch window.",
		"target_field": "A",
		"field_a_ru": "Отпр: КРСК-45", "field_a_en": "From: KRSK-45",
		"field_b_ru": "Цена: 650 ₽", "field_b_en": "Price: 650 ₽",
	},
	"010": {
		"id": "010", "carrier": "F", "sprite": "res://assets/v2/item_010_card.png",
		"ru": "010 · «Подгон из КБ»", "en": "010 · Night Discount Card",
		"source_ru": "Забытые скидки · 3 шт", "source_en": "Lost promos · 3 units",
		"decl_ru": "Заявлено: дневная акция", "decl_en": "Declared: daytime promo",
		"found_ru": "Нашли: скидка пробита в 03:17 после закрытия", "found_en": "Found: promo punched at 03:17 after close",
		"note_ru": "Время под правым полем не сходится с журналом.",
		"note_en": "The shift timestamp under the right field contradicts the log.",
		"target_field": "B",
		"field_a_ru": "Партия: П-09", "field_a_en": "Batch: P-09",
		"field_b_ru": "Скидка: 03:17", "field_b_en": "Time: 03:17",
	},
	"019": {
		"id": "019", "carrier": "F", "sprite": "res://assets/v2/item_019_badge.png",
		"ru": "019 · Бейдж «Стажёр»", "en": "019 · Trainee Badge",
		"source_ru": "Конверт кадров · 3 шт", "source_en": "HR envelope · 3 units",
		"decl_ru": "Заявлено: новый сменщик", "decl_en": "Declared: new shift-mate",
		"found_ru": "Нашли: имя новое, табельный №11 — тот же", "found_en": "Found: new name, staff ID #11 unchanged",
		"note_ru": "Имена меняются каждую неделю, номер один.",
		"note_en": "Names rotate weekly; the staff number never changes.",
		"target_field": "A",
		"field_a_ru": "Таб. №11 (дубль)", "field_a_en": "ID #11 (dup)",
		"field_b_ru": "Смена: ночь", "field_b_en": "Shift: night",
	},
	"032": {
		"id": "032", "carrier": "F", "sprite": "res://assets/v2/item_032_coin.png",
		"ru": "032 · Тугрик-перевёртыш", "en": "032 · Double-Face Coin",
		"source_ru": "Капсула с ценником · 3 шт", "source_en": "Tagged capsule · 3 units",
		"decl_ru": "Заявлено: сувенир с витрины", "decl_en": "Declared: display souvenir",
		"found_ru": "Нашли: одна царапина на обеих сторонах", "found_en": "Found: identical scratch on both faces",
		"note_ru": "В жетоны 777 не принимается — просто странная находка.",
		"note_en": "Not valid as a 777 token — just a strange desk find.",
		"target_field": "B",
		"field_a_ru": "Код: СТ-2", "field_a_en": "Code: ST-2",
		"field_b_ru": "След: 2 стороны", "field_b_en": "Mark: both sides",
	},
	"012": {
		"id": "012", "carrier": "P", "sprite": "res://assets/v2/item_012_can.png",
		"ru": "012 · Банка «2007»", "en": "012 · Tin Can 2007",
		"source_ru": "Пломбированный короб · 3 шт", "source_en": "Sealed crate · 3 units",
		"decl_ru": "Заявлено: старый остаток НСК", "decl_en": "Declared: old NSK stock",
		"found_ru": "Нашли: вмятина полумесяцем и двойной обжим", "found_en": "Found: crescent dent & re-crimped seal",
		"note_ru": "Та же банка светилась на старой записи камеры.",
		"note_en": "The same dent shows up on the old camera tape.",
		"seal_left": "СК-07",
		"seal_options": ["14", "07", "29"],
		"seal_correct_idx": 1,
		"recrimped": true,
	},
	"013": {
		"id": "013", "carrier": "P", "sprite": "res://assets/v2/item_013_stool.png",
		"ru": "013 · Стул «Бийская сталь»", "en": "013 · Biysk Steel Stool",
		"source_ru": "Обрешётка мебели · 3 шт", "source_en": "Furniture crate · 3 units",
		"decl_ru": "Заявлено: списанная мебель", "decl_en": "Declared: scrapped furniture",
		"found_ru": "Нашли: метка ремонтника Т. на ножке", "found_en": "Found: tech T.'s stamp on the leg",
		"note_ru": "Т. помнит, кто варил люк в подсобке.",
		"note_en": "Tech T. remembers who welded the backroom hatch.",
		"seal_left": "ТМ-3",
		"seal_options": ["3А", "9Б", "1В"],
		"seal_correct_idx": 0,
		"recrimped": false,
	},
	"016": {
		"id": "016", "carrier": "P", "sprite": "res://assets/v2/item_016_box.png",
		"ru": "016 · «Не лезь»", "en": "016 · Do Not Open Box",
		"source_ru": "Короб сборщиков А. · 3 шт", "source_en": "Collector crate A. · 3 units",
		"decl_ru": "Заявлено: пустая ведомость", "decl_en": "Declared: empty manifest",
		"found_ru": "Нашли: внутри счёт, пломба переобжата", "found_en": "Found: counting inside, re-crimped lead",
		"note_ru": "Без фото пломбы этот обжим никто не докажет.",
		"note_en": "Without a photo, nobody can prove it was re-crimped.",
		"seal_left": "АЛ-8",
		"seal_options": ["04", "16", "88"],
		"seal_correct_idx": 1,
		"recrimped": true,
	},
	"022": {
		"id": "022", "carrier": "P", "sprite": "res://assets/v2/item_022_kkt.png",
		"ru": "022 · «Смерть ККТ»", "en": "022 · Dead KKT Terminal",
		"source_ru": "Возврат сервиса · 3 шт", "source_en": "Service return · 3 units",
		"decl_ru": "Заявлено: сгорел блок питания", "decl_en": "Declared: dead PSU",
		"found_ru": "Нашли: печатает приветствие до включения", "found_en": "Found: prints greeting before power-on",
		"note_ru": "Серийник совпадает со старой будкой.",
		"note_en": "Serial matches the old kiosk.",
		"seal_left": "КК-2",
		"seal_options": ["09", "22", "45"],
		"seal_correct_idx": 1,
		"recrimped": true,
	},
	"003": {
		"id": "003", "carrier": "C", "sprite": "res://assets/v2/item_003_receipt.png",
		"ru": "003 · Чек −404 ₽", "en": "003 · Receipt −404 ₽",
		"source_ru": "Лента НСК · 3 шт", "source_en": "NSK tape · 3 units",
		"decl_ru": "Заявлено: закрытый возврат", "decl_en": "Declared: closed return",
		"found_ru": "Нашли: повторяется строка −404 ₽ в 03:17", "found_en": "Found: repeated −404 ₽ line at 03:17",
		"note_ru": "Сумма на бумаге не списывается с кассы.",
		"note_en": "The printed refund never leaves the drawer.",
		"dup_idx": 1,
		"hdr_l_ru": "Касса НСК", "hdr_l_en": "NSK Register",
		"hdr_r_ru": "Возврат", "hdr_r_en": "Return Copy",
		"left_ru": ["01:12 · Уголь · 420 ₽", "03:17 · −404 ₽ · НСК", "03:45 · Чаша · 590 ₽", "04:10 · Щипцы · 390 ₽"],
		"right_ru": ["01:40 · Фольга · 310 ₽", "03:17 · −404 ₽ · НСК", "03:58 · Колба · 990 ₽", "04:24 · Мята · 650 ₽"],
		"left_en": ["01:12 · Coal · 420 ₽", "03:17 · −404 ₽ · NSK", "03:45 · Bowl · 590 ₽", "04:10 · Tongs · 390 ₽"],
		"right_en": ["01:40 · Foil · 310 ₽", "03:17 · −404 ₽ · NSK", "03:58 · Flask · 990 ₽", "04:24 · Mint · 650 ₽"],
	},
	"017": {
		"id": "017", "carrier": "C", "sprite": "res://assets/v2/item_017_receipt_pair.png",
		"ru": "017 · Квитанция «Красный 45»", "en": "017 · Krasny 45 Receipt",
		"source_ru": "Папка Л. · 3 шт", "source_en": "L.'s folder · 3 units",
		"decl_ru": "Заявлено: одна закрытая продажа", "decl_en": "Declared: single closed sale",
		"found_ru": "Нашли: дубль №017 на 33 087 ₽", "found_en": "Found: duplicate #017 for 33 087 ₽",
		"note_ru": "Открывает полку «Связь» и звонок второй точке.",
		"note_en": "Unlocks the Link shelf and the call to the second shop.",
		"dup_idx": 2,
		"hdr_l_ru": "Касса НСК", "hdr_l_en": "NSK Register",
		"hdr_r_ru": "Копия · Красный 45", "hdr_r_en": "Copy · Krasny 45",
		"left_ru": ["01:05 · Уголь 1кг · 420 ₽", "02:18 · Мундштуки · 180 ₽", "03:17 · №017 · 33 087 ₽", "04:02 · Жижа Мята · 650 ₽"],
		"right_ru": ["01:22 · Щипцы · 390 ₽", "02:41 · Фольга 10м · 310 ₽", "03:17 · №017 · 33 087 ₽", "04:19 · Чаша глина · 590 ₽"],
		"left_en": ["01:05 · Coal 1kg · 420 ₽", "02:18 · Tips · 180 ₽", "03:17 · #017 · 33 087 ₽", "04:02 · Mint Juice · 650 ₽"],
		"right_en": ["01:22 · Tongs · 390 ₽", "02:41 · Foil 10m · 310 ₽", "03:17 · #017 · 33 087 ₽", "04:19 · Clay bowl · 590 ₽"],
	},
	"026": {
		"id": "026", "carrier": "C", "sprite": "res://assets/v2/item_026_spool.png",
		"ru": "026 · Лента с НДС на душу", "en": "026 · Tax-on-Soul Spool",
		"source_ru": "Шпуля терминала · 3 шт", "source_en": "Terminal spool · 3 units",
		"decl_ru": "Заявлено: клиентская копия", "decl_en": "Declared: customer copy",
		"found_ru": "Нашли: повтор подписи сменщика", "found_en": "Found: duplicate shift-mate signature",
		"note_ru": "Один и тот же почерк закрыл оба чека.",
		"note_en": "The same handwriting signed both receipts.",
		"dup_idx": 3,
		"hdr_l_ru": "Шпуля НСК", "hdr_l_en": "NSK Spool",
		"hdr_r_ru": "Копия архива", "hdr_r_en": "Archive Copy",
		"left_ru": ["00:41 · Уголь · 420 ₽", "01:55 · Сетка · 150 ₽", "02:30 · Калауд · 890 ₽", "04:12 · Подпись Л. · 0 ₽"],
		"right_ru": ["00:58 · Мята · 650 ₽", "02:04 · Пружина · 220 ₽", "03:02 · Силикон · 450 ₽", "04:12 · Подпись Л. · 0 ₽"],
		"left_en": ["00:41 · Coal · 420 ₽", "01:55 · Mesh · 150 ₽", "02:30 · HMD · 890 ₽", "04:12 · Signed L. · 0 ₽"],
		"right_en": ["00:58 · Mint · 650 ₽", "02:04 · Spring · 220 ₽", "03:02 · Hose · 450 ₽", "04:12 · Signed L. · 0 ₽"],
	},
}

const NOTES := {
	"n01": {"src_ru": "Накладная · 23:14", "src_en": "Manifest · 23:14", "ru": "Белая «Газель» сдала 39 мест вместо 40. Водитель махнул рукой и уехал в снег.", "en": "The white Gazelle dropped 39 of 40 units. The driver waved and vanished into the snow."},
	"n02": {"src_ru": "Бирка · поле Ф", "src_en": "Tag · field F", "ru": "Под защитным слоем попадаются чужие адреса. Сдирать оба поля без копира — терять премию.", "en": "Foreign addresses hide under scratch foil. Peeling both fields without a Copier drops the bonus."},
	"n03": {"src_ru": "Фото пломбы · П", "src_en": "Seal photo · P", "ru": "Пломба переобжата вручную. Снимок до вскрытия фиксирует следы, даже если короб пустой.", "en": "The seal was re-crimped by hand. Shooting it before opening keeps proof even if the box is empty."},
	"n04": {"src_ru": "Лоток тары · шредер", "src_en": "Carton tray · shredder", "ru": "На шве пустой коробки мелькнула вторая метка. Шредер режет только тару после чека.", "en": "A second mark flashed inside an empty carton seam. The shredder only eats posted empties."},
	"n05": {"src_ru": "Линия · первый проход", "src_en": "Line · first pass", "ru": "Сменщик берёт чистые тройки, пока ты держишь спорные места. На исключениях линия встаёт.", "en": "Shift-mate clears clean 3-packs while you handle disputes. Exceptions pause the line."},
	"n06": {"src_ru": "Банка 012 · архив", "src_en": "Can 012 · archive", "ru": "Вмятина полумесяцем на крышке совпадает с кадром старого регистратора.", "en": "The crescent dent on the lid matches the frame from the old recorder."},
	"n07": {"src_ru": "Стул 013 · ремонт Т.", "src_en": "Stool 013 · tech T.", "ru": "На ножке выбито «Т.». По словам сменщиков, он ставил люк под столом.", "en": "Stamped 'T.' on the leg. Shift-mates say he welded the hatch beneath the counter."},
	"n08": {"src_ru": "Квитанция 017 · Л.", "src_en": "Receipt 017 · L.", "ru": "«На Красном опять тридцать три тысячи. Стажёр второй день, он столько на калькуляторе не видел».", "en": "“Krasny hit thirty-three thousand again. The trainee couldn't type that on a calculator.”"},
	"n09": {"src_ru": "Жетоны 777", "src_en": "777 Tokens", "ru": "После двух закрытых заказов в лоток выпал жетон от отключённого автомата. За рубли не продаётся.", "en": "After two closed orders, a token dropped from the unplugged machine. Not for sale in rubles."},
}

const ORDER_TEMPLATES := {
	"showcase": {"kind": "showcase", "target": 6, "reward": 160, "ru": "Витрина · %d / %d обычных мест", "en": "Showcase · %d / %d clean units"},
	"returns": {"kind": "returns", "target": 2, "reward": 160, "ru": "Возврат · %d / %d ручных сверок", "en": "Returns · %d / %d manual checks"},
	"archive": {"kind": "archive", "target": 1, "reward": 160, "ru": "Архив · %d / %d сверка чеков", "en": "Archive · %d / %d receipt check"},
}

static func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, ITEMS["clean_pack"])

static func get_item_sprite(item_id: String) -> String:
	return String(get_item(item_id).get("sprite", "res://assets/v2/item_clean_bundle.png"))

static func make_batch(seq: int, item_id: String, units: int = 3, is_clean: bool = false, bonus: int = 80) -> Dictionary:
	var it: Dictionary = get_item(item_id)
	var carrier: String = String(it.get("carrier", "L"))
	return {
		"batch_id": "b_%s_%d" % [item_id, seq],
		"item_id": item_id,
		"carrier": carrier,
		"kind": "item_005" if item_id == "005" else ("clean_3" if is_clean else item_id),
		"state": "AVAILABLE",
		"units": units,
		"base_rub": units * 40,
		"bonus_rub": 0 if is_clean else bonus,
		"is_clean": is_clean,
		"open_mode": "",
		"f_peeled_a": false,
		"f_peeled_b": false,
		"p_seal_matched": false,
		"p_photographed": false,
		"tag_compromised": false,
		"from_tray": false,
	}

static func build_night1_queue(bonus: int = 80) -> Array:
	# Total = 38 units (+ 1 unit for opening 005 = EXACTLY 39 finite manifest units!)
	var plan := [
		["clean_pack", 3, true],
		["006", 3, false],
		["clean_pack", 3, true],
		["012", 3, false],
		["017", 3, false], # Unique story receipt 017 — appears ONCE in Night 1!
		["clean_pack", 3, true],
		["010", 3, false],
		["004", 3, false],
		["013", 3, false],
		["003", 3, false],
		["clean_pack", 3, true],
		["019", 3, false],
		["016", 2, false], # 12*3 + 2 = 38 (+ 005 = 39!)
	]
	var q: Array = []
	var seq: int = 10
	for row in plan:
		q.append(make_batch(seq, String(row[0]), int(row[1]), bool(row[2]), bonus))
		seq += 1
	return q

static func build_reload_queue(route: String, start_seq: int, bonus: int = 80, has_return_run: bool = false) -> Array:
	# Free 12-unit reload (+3 clean bonus with return_run) — NEVER duplicates 017!
	var seq: int = start_seq
	var q: Array = []
	var plan: Array = []
	match route:
		"returns":
			plan = [["010", 3, false], ["022", 3, false], ["032", 3, false], ["clean_pack", 3, true]]
		"archive":
			plan = [["026", 3, false], ["003", 3, false], ["019", 3, false], ["clean_pack", 3, true]]
		_:
			plan = [["clean_pack", 3, true], ["clean_pack", 3, true], ["004", 3, false], ["006", 3, false]]
	if has_return_run:
		plan.append(["clean_pack", 3, true])
	for row in plan:
		q.append(make_batch(seq, String(row[0]), int(row[1]), bool(row[2]), bonus))
		seq += 1
	return q

static func make_order(seq: int, kind: String) -> Dictionary:
	var t: Dictionary = ORDER_TEMPLATES.get(kind, ORDER_TEMPLATES["showcase"])
	return {
		"order_id": "ord_%s_%d" % [kind, seq],
		"kind": kind,
		"progress": 0,
		"target": int(t["target"]),
		"reward": int(t["reward"]),
	}

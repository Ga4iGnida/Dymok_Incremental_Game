class_name V2Catalog
extends RefCounted

# DYM'OK V2 P2b Catalog — Physical Pack Categories, Per-Category XP/Levels, Deterministic RNG,
# Variable Receipts (C), Streamlined Gear (7 upgrades), and Дело 39/40 Story Collection.

const PACK_ORDER := ["L", "F", "P", "C", "K", "S"]
const CORE_CLUES := ["005", "012", "014", "017", "023", "035", "037", "040"]

const PACK_DEFS := {
	"L": {
		"cost": 30, "unlock_cat": "", "unlock_lv": 0, "unlock_cash": 0,
		"min_v": 10, "max_v": 65, "dud_chance": 0.24, "rare_chance": 0.14,
		"dud_min": 10, "dud_max": 18, "com_min": 28, "com_max": 44, "rare_min": 55, "rare_max": 68,
		"stack_sprite": "res://assets/v2/stack_L.png",
		"story_ids": ["004", "007", "011", "015", "021", "025", "033", "036"],
	},
	"F": {
		"cost": 90, "unlock_cat": "L", "unlock_lv": 2, "unlock_cash": 120,
		"min_v": 25, "max_v": 190, "dud_chance": 0.28, "rare_chance": 0.16,
		"dud_min": 25, "dud_max": 48, "com_min": 85, "com_max": 130, "rare_min": 155, "rare_max": 195,
		"stack_sprite": "res://assets/v2/stack_F.png",
		"story_ids": ["006", "010", "018", "019", "032", "039"],
	},
	"P": {
		"cost": 240, "unlock_cat": "F", "unlock_lv": 2, "unlock_cash": 350,
		"min_v": 70, "max_v": 520, "dud_chance": 0.26, "rare_chance": 0.18,
		"dud_min": 70, "dud_max": 135, "com_min": 230, "com_max": 345, "rare_min": 410, "rare_max": 520,
		"stack_sprite": "res://assets/v2/stack_P.png",
		"story_ids": ["012", "013", "016", "022", "028", "031", "038"],
	},
	"C": {
		"cost": 550, "unlock_cat": "P", "unlock_lv": 2, "unlock_cash": 800,
		"min_v": 180, "max_v": 1250, "dud_chance": 0.25, "rare_chance": 0.20,
		"dud_min": 180, "dud_max": 330, "com_min": 520, "com_max": 810, "rare_min": 960, "rare_max": 1250,
		"stack_sprite": "res://assets/v2/stack_C.png",
		"story_ids": ["017", "003", "026"],
	},
	"K": {
		"cost": 380, "unlock_cat": "P", "unlock_lv": 2, "unlock_cash": 550,
		"min_v": 110, "max_v": 840, "dud_chance": 0.25, "rare_chance": 0.20,
		"dud_min": 110, "dud_max": 210, "com_min": 360, "com_max": 560, "rare_min": 660, "rare_max": 840,
		"stack_sprite": "res://assets/v2/stack_K.png",
		"story_ids": ["014", "023", "002", "008", "009", "024", "027", "030", "034"],
	},
	"S": {
		"cost": 700, "unlock_cat": "C", "unlock_lv": 2, "unlock_cash": 1100, "requires_krsk": true,
		"min_v": 240, "max_v": 1620, "dud_chance": 0.22, "rare_chance": 0.22,
		"dud_min": 240, "dud_max": 430, "com_min": 680, "com_max": 1050, "rare_min": 1250, "rare_max": 1620,
		"stack_sprite": "res://assets/v2/stack_S.png",
		"story_ids": ["035", "037", "020", "029"],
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
	"014": {
		"id": "014", "cat": "K", "sprite": "res://assets/v2/item_014_vhs.png",
		"ru": "014 · Кассета «Ночной обход»", "en": "014 · Night Walk VHS",
		"note_ru": "Запись 23:14: у двери стояла та же «Газель» с номером Взлётки.",
		"note_en": "23:14 tape: the same Gazelle with Vzletka plates waited by the door.",
	},
	"023": {
		"id": "023", "cat": "K", "sprite": "res://assets/v2/item_023_cctv.png",
		"ru": "023 · Камера «Немировича»", "en": "023 · Nemirovicha CCTV",
		"note_ru": "В кадре 03:17 люк в полу дышит синим паром за минуту до чека.",
		"note_en": "At 03:17 the floor hatch exhales blue vapor a minute before the receipt.",
	},
	"035": {
		"id": "035", "cat": "S", "sprite": "res://assets/v2/item_035_cable.png",
		"ru": "035 · Коаксиал НСК-КРСК", "en": "035 · NSK-KRSK Coaxial Cable",
		"note_ru": "На оплётке царапина-памятка сигнала люка: короткий, потом длинный (• —).",
		"note_en": "Scratched on the jacket: hatch knock code — short, then long (• —).",
	},
	"037": {
		"id": "037", "cat": "S", "sprite": "res://assets/v2/item_037_price.png",
		"ru": "037 · Прайс-лист 1998", "en": "037 · 1998 Price Sheet",
		"note_ru": "Снизу вписана строка: «Короб 001 не вскрывать без обеих подписей».",
		"note_en": "Handwritten footer: 'Crate 001 stays sealed without both signatures.'",
	},
	"040": {
		"id": "040", "cat": "KRSK", "sprite": "res://assets/v2/item_040_hatch.png",
		"ru": "040 · Люк №156 (открыт)", "en": "040 · Hatch #156 (Synced)",
		"note_ru": "Совместный сигнал • — снял засов между НСК и Взлёткой.",
		"note_en": "Shared signal • — released the latch between NSK and Vzletka.",
	},
	"001": {
		"id": "001", "cat": "KRSK", "sprite": "res://assets/v2/item_001_crate.png",
		"ru": "001 · Короб-кальян 1998", "en": "001 · Shared Twin-Branch Crate",
		"note_ru": "Самодельная магистраль с двумя выходами. Оформить финал A или B.",
		"note_en": "Two seals, one old shortage, and zero accidental handoffs.",
	},
	"002": {
		"id": "002", "cat": "K", "sprite": "res://assets/v2/item_002.png",
		"ru": "002 · Вечный уголь", "en": "002 · Endless Coal",
		"note_ru": "На дне отпечатался узор горячей плитки подсобки.",
		"note_en": "Bottom carries the hot tile pattern from the backroom floor.",
	},
	"007": {
		"id": "007", "cat": "L", "sprite": "res://assets/v2/item_007.png",
		"ru": "007 · Энергос «ПГВГВ»", "en": "007 · PGVGV Energy Can",
		"note_ru": "На донышке ключами выцарапано время пересменки: 03:17.",
		"note_en": "Shift-swap time 03:17 scratched into the aluminum base.",
	},
	"008": {
		"id": "008", "cat": "K", "sprite": "res://assets/v2/item_008.png",
		"ru": "008 · Штамп «ПОХУЙ»", "en": "008 · Zero-Care Stamp",
		"note_ru": "Два оттиска с одним сколом — тот же угол, что на старом акте.",
		"note_en": "Two impressions share the exact same chipped corner as the old act.",
	},
	"009": {
		"id": "009", "cat": "K", "sprite": "res://assets/v2/item_009.png",
		"ru": "009 · Пепельница-крыса", "en": "009 · Rat Ashtray",
		"note_ru": "Под ковриком остался след и одна недостающая монета.",
		"note_en": "Left a soot print under the mat and one missing coin.",
	},
	"011": {
		"id": "011", "cat": "L", "sprite": "res://assets/v2/item_011.png",
		"ru": "011 · Испарик «На честном слове»", "en": "011 · Wish-and-Wire Coil",
		"note_ru": "Копоть снаружи, контрольная нить внутри цела.",
		"note_en": "Soot on the casing, yet the test wire inside is intact.",
	},
	"015": {
		"id": "015", "cat": "L", "sprite": "res://assets/v2/item_015.png",
		"ru": "015 · Клубок с Обского", "en": "015 · Ob Reservoir Tangle",
		"note_ru": "Волокна медленно тянутся к решётке вытяжки.",
		"note_en": "Fibers slowly curl toward the exhaust vent.",
	},
	"018": {
		"id": "018", "cat": "F", "sprite": "res://assets/v2/item_018.png",
		"ru": "018 · Палёный джекпот", "en": "018 · Burnt Jackpot Ticket",
		"note_ru": "Под золотым слоем три нуля. Табло поздравляет, касса молчит.",
		"note_en": "Three zeroes under the gold foil. Cabinet cheers; register stays silent.",
	},
	"020": {
		"id": "020", "cat": "S", "sprite": "res://assets/v2/item_020.png",
		"ru": "020 · Ключ от туалета КРСК", "en": "020 · KRSK Restroom Key",
		"note_ru": "Бирка со Взлётки, профиль замка наш — с Немировича.",
		"note_en": "Vzletka tag, yet the teeth match our Nemirovicha lock.",
	},
	"021": {
		"id": "021", "cat": "L", "sprite": "res://assets/v2/item_021.png",
		"ru": "021 · Смоляной жук", "en": "021 · Resin Beetle",
		"note_ru": "В прокусе виден второй слой наклейки. Метка старого завоза.",
		"note_en": "A second label layer shows inside the bite mark.",
	},
	"024": {
		"id": "024", "cat": "K", "sprite": "res://assets/v2/item_024.png",
		"ru": "024 · Штамп «Дон Жирлионе»", "en": "024 · Don Zhirlione Seal",
		"note_ru": "В гравировке ревизора Р.М. пропущена точка после М.",
		"note_en": "Auditor R.M.'s brass seal is missing the second period.",
	},
	"025": {
		"id": "025", "cat": "L", "sprite": "res://assets/v2/item_025.png",
		"ru": "025 · «Крикет-66»", "en": "025 · Cricket-66 Lighter",
		"note_ru": "Угол объяснительной обгорел, а дата отпуска цела.",
		"note_en": "The memo corner charred, leaving only the vacation date readable.",
	},
	"027": {
		"id": "027", "cat": "K", "sprite": "res://assets/v2/item_027.png",
		"ru": "027 · Рычаг «Ещё разик»", "en": "027 · One-More-Pull Lever",
		"note_ru": "Списан в 2019-м. Свежий билет вышел уже после снятия.",
		"note_en": "Retired in 2019. A fresh ticket printed long after removal.",
	},
	"028": {
		"id": "028", "cat": "P", "sprite": "res://assets/v2/item_028.png",
		"ru": "028 · Замок с «ДуюДыма»", "en": "028 · Rival-Shop Padlock",
		"note_ru": "На дужке царапина «списано на бой», но замок закрывает чужую тару.",
		"note_en": "Engraved 'scrapped', yet it still locks rival crates.",
	},
	"029": {
		"id": "029", "cat": "S", "sprite": "res://assets/v2/item_029.png",
		"ru": "029 · «Енисей-0»", "en": "029 · Yenisei-0 Can",
		"note_ru": "На донышке предупреждение со Взлётки: не сверять в одиночку.",
		"note_en": "Vzletka warning on the rim: never audit alone.",
	},
	"030": {
		"id": "030", "cat": "K", "sprite": "res://assets/v2/item_030.png",
		"ru": "030 · Зуб Шредера-альфа", "en": "030 · Shredder-Alpha Tooth",
		"note_ru": "Скол совпадает с вырезом на картоне из старых возвратов.",
		"note_en": "Chip matches the notch cut into old return cartons.",
	},
	"031": {
		"id": "031", "cat": "P", "sprite": "res://assets/v2/item_031.png",
		"ru": "031 · Колба «Туман-1»", "en": "031 · Fog-1 Flask",
		"note_ru": "Внутри конденсат ложится ровным контуром подпольной трубы.",
		"note_en": "Condensation outlines the exact curve of the subfloor pipe.",
	},
	"033": {
		"id": "033", "cat": "L", "sprite": "res://assets/v2/item_033.png",
		"ru": "033 · Фильтр «Циклон-04»", "en": "033 · Cyclone-04 Filter",
		"note_ru": "На ткани пыль сразу с двух точек — НСК и Красноярска.",
		"note_en": "Mesh holds dust from both NSK and Krasnoyarsk rooms.",
	},
	"034": {
		"id": "034", "cat": "K", "sprite": "res://assets/v2/item_034.png",
		"ru": "034 · Звонок закрытия", "en": "034 · Closing Bell",
		"note_ru": "Дважды звенит без батарейки ровно перед приходом дубля.",
		"note_en": "Rings twice without a battery right before a duplicate arrives.",
	},
	"036": {
		"id": "036", "cat": "L", "sprite": "res://assets/v2/item_036.png",
		"ru": "036 · Спрей «Забей»", "en": "036 · Forget-It Spray",
		"note_ru": "На этикетке стёрто только время 03:00 перед ночной пересменкой.",
		"note_en": "Only the 03:00 timestamp was scrubbed off the label.",
	},
	"038": {
		"id": "038", "cat": "P", "sprite": "res://assets/v2/item_038.png",
		"ru": "038 · Чёрный картридж «0»", "en": "038 · Black Cartridge 0",
		"note_ru": "Два стука за стеной обрываются, когда его ставят на коврик.",
		"note_en": "The twin knocks stop whenever this sits on the cutting mat.",
	},
	"039": {
		"id": "039", "cat": "F", "sprite": "res://assets/v2/item_039.png",
		"ru": "039 · Кепка первой смены", "en": "039 · First-Shift Cap",
		"note_ru": "Название точки на бирке старше самой точки на два года.",
		"note_en": "The stitched shop name predates the lease by two years.",
	},
}

const ALL_ITEM_IDS := [
	"001", "002", "003", "004", "005", "006", "007", "008", "009", "010",
	"011", "012", "013", "014", "015", "016", "017", "018", "019", "020",
	"021", "022", "023", "024", "025", "026", "027", "028", "029", "030",
	"031", "032", "033", "034", "035", "036", "037", "038", "039", "040",
]

const NOTE_ORDER := [
	"n01", "n02", "n03", "n04", "n05", "n06", "n07", "n08", "n09",
	"n10", "n11", "n12", "n13", "n14", "n15", "n16", "n17", "n18",
]

const NOTES := {
	"n01": {"src_ru": "Акт приёмки", "src_en": "Intake act", "fact_ru": "Уехала Газель, осталась одна крышка.", "fact_en": "Gazelle left; only one cap returned.", "ru": "«Водитель сказал: распишись за рулон, разберёмся утром. Утром у него уже другой маршрут.»", "en": "'Driver said sign for the roll and sort it at dawn. By dawn he had another route.'", "hint_ru": "Найди 005 (старт).", "hint_en": "Find 005 (starter)."},
	"n02": {"src_ru": "Пол подсобки", "src_en": "Backroom floor", "fact_ru": "Плитка греется без трубы отопления.", "fact_en": "Tile stays warm with no heating pipe.", "ru": "«Кто-то ставит кружку прямо на шов люка — чай не остывает до шести утра.»", "en": "'Someone parks their mug right on the hatch seam — stays hot till six.'", "hint_ru": "Найди 002 или 011.", "hint_en": "Find 002 or 011."},
	"n03": {"src_ru": "Чужой замок", "src_en": "Rival padlock", "fact_ru": "Пломба не совпадает с накладной.", "fact_en": "Seal does not match manifest.", "ru": "«На коробке печать конкурента, но внутри наш шрифт 2007 года.»", "en": "'Rival stamp outside, our 2007 stencil inside.'", "hint_ru": "Открой первый Пломб. ящик (П).", "hint_en": "Open first Sealed Crate (P)."},
	"n04": {"src_ru": "Картонный архив", "src_en": "Cardboard archive", "fact_ru": "Банка 2007 совпадает с кадром.", "fact_en": "2007 tin matches the tape frame.", "ru": "«Вмятина полумесяцем на крышке — не брак, по ней помечали возвраты между точками.»", "en": "'The crescent dent is not damage — it marked branch transfers.'", "hint_ru": "Найди 012 (П).", "hint_en": "Find 012 (P)."},
	"n05": {"src_ru": "Памятка Р.М.", "src_en": "R.M. memo", "fact_ru": "Второй оттиск без точки.", "fact_en": "Second stamp lacks a dot.", "ru": "«Если видишь печать ревизора без второй точки — сфотографируй до вскрытия.»", "en": "'If the auditor seal misses its second period, shoot a photo first.'", "hint_ru": "Открой первый Кофр (К).", "hint_en": "Open first Tech Case (K)."},
	"n06": {"src_ru": "Холодильник", "src_en": "Breakroom fridge", "fact_ru": "Отметка 03:17 повторяется.", "fact_en": "03:17 mark keeps recurring.", "ru": "«Энергос из холодильника пахнет дымом с Взлётки, хотя склад в трёх тысячах километров.»", "en": "'Fridge energy can smells like Vzletka smoke from two cities away.'", "hint_ru": "Найди 007 или 015.", "hint_en": "Find 007 or 015."},
	"n07": {"src_ru": "Бирки-скретч", "src_en": "Foil tags", "fact_ru": "Под слоем двойная маркировка.", "fact_en": "Double labeling under the foil.", "ru": "«Сдирать сразу две зоны нельзя — тогда не докажешь, что подмену сделали до тебя.»", "en": "'Never scratch two zones blindly or you lose proof of tampering.'", "hint_ru": "Открой первую Бирку (Ф).", "hint_en": "Open first Foil Tag (F)."},
	"n08": {"src_ru": "Записка Т.", "src_en": "Tech T. note", "fact_ru": "Т. помнит старый засов.", "fact_en": "T. remembers the old latch.", "ru": "«На ножке стула моя метка. Понадобится ключ от люка — не крути в одиночку.»", "en": "'My mark is on the stool leg. Do not turn the hatch wrench alone.'", "hint_ru": "Найди 013 (П).", "hint_en": "Find 013 (P)."},
	"n09": {"src_ru": "Автомат 777", "src_en": "777 cabinet", "fact_ru": "Барабан тянет только жетоны.", "fact_en": "Reels take tokens only.", "ru": "«Кабель выдернут в 2019-м, но за жетон смены он всё ещё выдаёт талон.»", "en": "'Unplugged back in 2019, still prints shift vouchers for tokens.'", "hint_ru": "Загляни в 777 или найди 027.", "hint_en": "Use 777 once or find 027."},
	"n10": {"src_ru": "Письмо Л.", "src_en": "L. message", "fact_ru": "33 087 ₽ прошли дважды.", "fact_en": "33 087 ₽ billed twice.", "ru": "«На Красном опять тридцать три тысячи. Стажёр второй день, он столько на калькуляторе не видел.»", "en": "'Krasny shows thirty-three grand again. Trainee has never seen that on a register.'", "hint_ru": "Найди 017 (Ч).", "hint_en": "Find 017 (C)."},
	"n11": {"src_ru": "Синий оттиск", "src_en": "Blue stamp", "fact_ru": "Код Взлётки под ценой.", "fact_en": "Vzletka code beneath price.", "ru": "«Не путай две монеты с одной царапиной — в кассу идёт только одна.»", "en": "'Two faces, one scratch — only one hits the drawer.'", "hint_ru": "Найди 006 или 032.", "hint_en": "Find 006 or 032."},
	"n12": {"src_ru": "Архив камеры", "src_en": "CCTV archive", "fact_ru": "Люк дышит до печати чека.", "fact_en": "Hatch exhales before receipt.", "ru": "«За минуту до 03:17 из-под пола выходит пар. Потом касса сама пробивает дубль.»", "en": "'Blue vapor rises a minute before 03:17. Then the register prints itself.'", "hint_ru": "Найди 023 (К).", "hint_en": "Find 023 (K)."},
	"n13": {"src_ru": "Ответ Взлётки", "src_en": "Vzletka reply", "fact_ru": "Обе точки видят одну сумму.", "fact_en": "Both shops share one total.", "ru": "«Мы подтвердили ваши 33 087 ₽. Открывайте канал переброса — пачки теперь проверяем вдвоём.»", "en": "'We confirmed your 33 087 ₽. Dispatch line is live — verify together.'", "hint_ru": "Подтверди 017 в КРСК.", "hint_en": "Verify 017 in KRSK."},
	"n14": {"src_ru": "Конденсат", "src_en": "Condensation", "fact_ru": "Сигнал • — на оплётке.", "fact_en": "Knock code • — on jacket.", "ru": "«На коаксиале царапина: короткий, потом длинный. Наберёте вдвоём — засов отойдёт.»", "en": "'Coax jacket reads short, then long. Tap it together and the bolt releases.'", "hint_ru": "Найди 031 или 035.", "hint_en": "Find 031 or 035."},
	"n15": {"src_ru": "Прайс 1998", "src_en": "1998 price list", "fact_ru": "Одна единица: «вдох».", "fact_en": "Unit reads 'one breath'.", "ru": "«В самом низу чужим почерком: короб 001 не вскрывать без обеих подписей.»", "en": "'Footer reads: crate 001 stays sealed without both signatures.'", "hint_ru": "Найди 037 (С).", "hint_en": "Find 037 (S)."},
	"n16": {"src_ru": "Подъём 001", "src_en": "001 lift", "fact_ru": "Короб на прилавке.", "fact_en": "Crate on counter.", "ru": "«Тяжёлый, но без мистики внутри — только две старые печати и одна общая недостача.»", "en": "'Heavy, yet plain inside — two old seals and one shared shortage.'", "hint_ru": "Подними короб 001 в КРСК.", "hint_en": "Lift crate 001 in KRSK."},
	"n17": {"src_ru": "План «42М»", "src_en": "42M memo", "fact_ru": "Абсурдный план допуска.", "fact_en": "Absurd ad memo.", "ru": "«Офис прислал план продаж на сорок два миллиона тугриков. Все посмеялись и закрыли папку.»", "en": "'HQ mailed a 42-million-tugrik quota. Everyone laughed and shelved it.'", "hint_ru": "Выбери свидетеля и найди 037.", "hint_en": "Pick witness & find 037."},
	"n18": {"src_ru": "Утренняя смена", "src_en": "Morning log", "fact_ru": "Первая ночь закрыта.", "fact_en": "First night closed.", "ru": "«Рассвет встал над Немировича. Какую подпись ты поставил — ту и увидят днём.»", "en": "'Dawn broke over Nemirovicha. Whichever signature you left greets the day shift.'", "hint_ru": "Дойди до финала A или B.", "hint_en": "Reach Ending A or B."},
}

const META_BRANCHES := ["rev", "brig", "link"]
const META_ORDER := ["rev_1", "rev_2", "rev_3", "brig_1", "brig_2", "brig_3", "link_1", "link_2", "link_3"]

const META_NODES := {
	"rev_1": {"branch": "rev", "tier": 1, "cost": 1, "req": "", "seal": "res://assets/v2/seal_rev.png"},
	"rev_2": {"branch": "rev", "tier": 2, "cost": 2, "req": "rev_1", "seal": "res://assets/v2/seal_rev.png"},
	"rev_3": {"branch": "rev", "tier": 3, "cost": 3, "req": "rev_2", "seal": "res://assets/v2/seal_rev.png", "contract": "zero_writeoff"},
	"brig_1": {"branch": "brig", "tier": 1, "cost": 1, "req": "", "seal": "res://assets/v2/seal_brig.png"},
	"brig_2": {"branch": "brig", "tier": 2, "cost": 2, "req": "brig_1", "seal": "res://assets/v2/seal_brig.png"},
	"brig_3": {"branch": "brig", "tier": 3, "cost": 3, "req": "brig_2", "seal": "res://assets/v2/seal_brig.png", "contract": "hands_free"},
	"link_1": {"branch": "link", "tier": 1, "cost": 1, "req": "", "seal": "res://assets/v2/seal_link.png"},
	"link_2": {"branch": "link", "tier": 2, "cost": 2, "req": "link_1", "seal": "res://assets/v2/seal_link.png"},
	"link_3": {"branch": "link", "tier": 3, "cost": 3, "req": "link_2", "seal": "res://assets/v2/seal_link.png", "contract": "one_line"},
}

const CONTRACT_ORDER := ["zero_writeoff", "hands_free", "one_line"]
const CONTRACTS := {
	"zero_writeoff": {"node": "rev_3"},
	"hands_free": {"node": "brig_3"},
	"one_line": {"node": "link_3"},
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

static func is_story_id_eligible(sid: String, story_ctx: Dictionary, collection: Dictionary) -> bool:
	var krsk_ver: bool = bool(story_ctx.get("krsk_017_verified", false))
	var witness: String = String(story_ctx.get("witness", ""))
	if sid == "040" or sid == "001":
		return false
	if sid == "023":
		return krsk_ver
	if sid == "035":
		return witness != ""
	if sid == "037":
		return collection.has("023") or collection.has("035")
	return true

static func roll_pack(pack_id: int, cat: String, lv: int, seed_val: int, has_loupe: bool, collection: Dictionary, extra_rare_bonus: float = 0.0, story_ctx: Dictionary = {}) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var d: Dictionary = PACK_DEFS.get(cat, PACK_DEFS["L"])
	var m: float = category_mult(lv)
	var dud_p: float = maxf(0.06, float(d["dud_chance"]) - (lv - 1) * 0.03)
	var rare_p: float = minf(0.65, float(d["rare_chance"]) + (lv - 1) * 0.04 + (0.08 if has_loupe else 0.0) + extra_rare_bonus)
	var cat_opened: int = int(story_ctx.get("cat_opened", 0))
	var ordered_id: String = String(story_ctx.get("ordered_item_id", ""))

	# Prioritize core story clues over flavor finds so natural play advances smoothly
	var eligible_core: String = ""
	var eligible_flavor: String = ""
	for sid_v in d.get("story_ids", []):
		var sid: String = String(sid_v)
		if not collection.has(sid) and is_story_id_eligible(sid, story_ctx, collection):
			if sid in CORE_CLUES and eligible_core == "":
				eligible_core = sid
			elif eligible_flavor == "":
				eligible_flavor = sid

	var target_ordered: bool = false
	if ordered_id != "" and not collection.has(ordered_id) and ordered_id != "001" and ordered_id != "040":
		if ITEMS.has(ordered_id) and String(ITEMS[ordered_id].get("cat", "")) == cat:
			if is_story_id_eligible(ordered_id, story_ctx, collection):
				target_ordered = true

	var roll: float = rng.randf()
	var rarity: String = "common"
	var raw_val: int = 0
	var item_id: String = "clean_pack"
	var eligible_story: String = eligible_core if eligible_core != "" else eligible_flavor
	var pity_hit: bool = (eligible_core != "" and (cat_opened >= 1 or extra_rare_bonus > 0.0))
	if pity_hit:
		rarity = "story"
		item_id = eligible_core
		raw_val = rng.randi_range(int(d["rare_min"]), int(d["rare_max"]))
	elif target_ordered:
		rarity = "rare"
		item_id = ordered_id
		raw_val = rng.randi_range(int(d["com_min"]), int(d["rare_max"]))
	elif roll < dud_p:
		rarity = "dud"
		raw_val = rng.randi_range(int(d["dud_min"]), int(d["dud_max"]))
		item_id = "dud"
	elif roll > 1.0 - rare_p:
		rarity = "rare"
		raw_val = rng.randi_range(int(d["rare_min"]), int(d["rare_max"]))
		if eligible_story != "":
			item_id = eligible_story
			rarity = "story" if eligible_story in CORE_CLUES else "rare"
		else:
			var fallbacks: Array = []
			for sv in d.get("story_ids", []):
				if is_story_id_eligible(String(sv), story_ctx, collection):
					fallbacks.append(String(sv))
			if not fallbacks.is_empty():
				item_id = String(fallbacks[rng.randi_range(0, fallbacks.size() - 1)])
	else:
		raw_val = rng.randi_range(int(d["com_min"]), int(d["com_max"]))
		if eligible_flavor != "" and rng.randf() < 0.35:
			item_id = eligible_flavor
		elif cat == "F":
			item_id = ["006", "010", "018", "019", "032", "039"][rng.randi_range(0, 5)]
		elif cat == "P":
			item_id = ["012", "013", "016", "022", "028", "031", "038"][rng.randi_range(0, 6)]
		elif cat == "C":
			item_id = ["003", "017", "026"][rng.randi_range(0, 2)]
		elif cat == "K":
			item_id = "014" if not is_story_id_eligible("023", story_ctx, collection) else ["002", "008", "009", "014", "023", "024", "027", "030", "034"][rng.randi_range(0, 8)]
		elif cat == "S":
			item_id = "035" if not is_story_id_eligible("037", story_ctx, collection) else ["020", "029", "035", "037"][rng.randi_range(0, 3)]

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
	elif cat == "K":
		var mark_id: int = rng.randi_range(10, 95)
		var wrong_id: int = mark_id + rng.randi_range(1, 9)
		if wrong_id > 99: wrong_id = mark_id - 3
		var k_correct: int = rng.randi_range(0, 1)
		var m_opts: Array = ["№%d" % mark_id, "№%d" % wrong_id] if k_correct == 0 else ["№%d" % wrong_id, "№%d" % mark_id]
		pack["k_latches"] = [false, false]
		pack["k_rot"] = rng.randi_range(1, 3)
		pack["k_target_rot"] = 0
		pack["k_case_mark"] = "№%d" % mark_id
		pack["k_mark_options"] = m_opts
		pack["k_mark_correct"] = k_correct
	elif cat == "S":
		var beat0: int = rng.randi_range(0, 1)
		var beat1: int = rng.randi_range(0, 1)
		var owner_correct: int = rng.randi_range(0, 1) # 0=NSK, 1=KRSK
		var code_num: int = rng.randi_range(104, 899)
		var nsk_tag: String = "НСК-%d%s" % [code_num, "!" if owner_correct == 0 else ""]
		var krsk_tag: String = "КРСК-%d%s" % [code_num, "!" if owner_correct == 1 else ""]
		pack["s_nsk_tag"] = nsk_tag
		pack["s_krsk_tag"] = krsk_tag
		pack["s_target_pattern"] = [beat0, beat1]
		pack["s_entered"] = []
		pack["s_owner_correct"] = owner_correct
	return pack

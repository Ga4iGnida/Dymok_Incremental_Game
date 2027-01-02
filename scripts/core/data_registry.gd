class_name DataRegistry
extends RefCounted

# Откалибровано под живое прохождение 90–120 мин (цель 14M ₮, ~1,600+ вскрытий)
const GOAL_CLEARANCE := 42_000_000.0
const SLOT_UNLOCK_COST := 55_000.0
const KRSK_UNLOCK_COST := 2_400_000.0
const SHIFT_DURATION := 75.0

static func format_code(code: String) -> String:
	return code.replace("ЛОТ-", "LOT-") if Loc.lang == "en" else code

# 6 партий посылок (оригинальный сеттинг «Дым'ОК»: НСК Немировича, 156 <-> КРСК Взлётка)
const PARCELS := [
	{
		"id": "envelope",
		"tier": 0,
		"name_ru": "Конверт «Ок Опт»",
		"name_en": "Ok Opt Envelope",
		"material": 0,
		"hp": 1,
		"open_pct": 0.72,
		"base_cash": 8.0,
		"base_ash": 2.5,
		"seal_radius": 7,
		"weights": {"safe": 85, "euclid": 13, "keter": 2, "thaumiel": 0, "redacted": 0},
		"note_chance": 0.005,
		"req_node": "",
		"col_dk": "#9A8D73", "col_mid": "#C9BC9E", "col_lt": "#EAE0C8",
		"seal_col": "#D63C3C",
	},
	{
		"id": "scratch_ticket",
		"tier": 1,
		"name_ru": "Скретч «ДЫМ-ЛОТО»",
		"name_en": "DYM-LOTO Scratcher",
		"material": 1,
		"hp": 1,
		"open_pct": 0.74,
		"base_cash": 14.0,
		"base_ash": 6.0,
		"seal_radius": 6,
		"weights": {"safe": 62, "euclid": 29, "keter": 8, "thaumiel": 1, "redacted": 0},
		"note_chance": 0.007,
		"req_node": "tier_2",
		"col_dk": "#59646E", "col_mid": "#98A6B0", "col_lt": "#C8D4DC",
		"seal_col": "#FFD24D",
		"is_scratcher": true,
	},
	{
		"id": "wax_pack",
		"tier": 2,
		"name_ru": "Сургучный пакет",
		"name_en": "Wax-Sealed Pack",
		"material": 2,
		"hp": 2,
		"open_pct": 0.75,
		"base_cash": 24.0,
		"base_ash": 14.0,
		"seal_radius": 10,
		"weights": {"safe": 42, "euclid": 37, "keter": 16, "thaumiel": 4, "redacted": 1},
		"note_chance": 0.010,
		"req_node": "tier_3",
		"col_dk": "#4E2618", "col_mid": "#7A422B", "col_lt": "#A8603C",
		"seal_col": "#D63C3C",
	},
	{
		"id": "sardine_tin",
		"tier": 3,
		"name_ru": "Жестянка «ЖИЖА?»",
		"name_en": "Mystery Juice Tin",
		"material": 3,
		"hp": 2,
		"open_pct": 0.76,
		"base_cash": 45.0,
		"base_ash": 34.0,
		"seal_radius": 9,
		"weights": {"safe": 24, "euclid": 38, "keter": 26, "thaumiel": 9, "redacted": 3},
		"note_chance": 0.014,
		"req_node": "tier_4",
		"col_dk": "#2A323A", "col_mid": "#4A5661", "col_lt": "#788692",
		"seal_col": "#A4FF54",
	},
	{
		"id": "redacted_dossier",
		"tier": 4,
		"name_ru": "Папка «НЕ ВСКРЫВАТЬ»",
		"name_en": "Folder 'DO NOT OPEN'",
		"material": 4,
		"hp": 3,
		"open_pct": 0.78,
		"base_cash": 88.0,
		"base_ash": 82.0,
		"seal_radius": 11,
		"weights": {"safe": 10, "euclid": 28, "keter": 35, "thaumiel": 19, "redacted": 8},
		"note_chance": 0.022,
		"req_node": "tier_5",
		"col_dk": "#11151B", "col_mid": "#262E35", "col_lt": "#455059",
		"seal_col": "#E85DB5",
	},
	{
		"id": "vault_001",
		"tier": 5,
		"name_ru": "Ремкомплект шахты",
		"name_en": "Shaft Repair Kit",
		"material": 5,
		"hp": 4,
		"open_pct": 0.80,
		"base_cash": 175.0,
		"base_ash": 210.0,
		"seal_radius": 13,
		"weights": {"safe": 0, "euclid": 16, "keter": 34, "thaumiel": 32, "redacted": 18},
		"note_chance": 0.036,
		"req_node": "tier_6",
		"col_dk": "#223038", "col_mid": "#3E525E", "col_lt": "#6A858E",
		"seal_col": "#4FD8E8",
	},
]

# 40 странных находок «Дым'ОК» (своя вселенная, НИКАКИХ SCP-кодов!)
# Внутренние ключи rarity сохранены (safe/euclid/keter/thaumiel/redacted -> БЫТОВУХА/С БРАЧКОМ/ЧЕРТОВЩИНА/СТАРЫЙ ПРИВОЗ/ЗАПРЕЩЁНКА)
const OBJECTS := [
	# БЫТОВУХА (10)
	{"id":"dym_002","code":"ЛОТ-002","rarity":"safe","icon":"coal","val":1.0,"ash":1.0,
		"name_ru":"Вечный уголь","name_en":"Immortal Coal",
		"desc_ru":"Не тухнет уже четвёртый год. На нём греют дошики, жгут акты и однажды подкурили проверяющего.","desc_en":"Hasn't died in four years. Used for ramen, burning fines, and once lighting an auditor's tie."},
	{"id":"dym_003","code":"ЛОТ-003","rarity":"safe","icon":"receipt","val":1.1,"ash":1.2,
		"name_ru":"Чек на −404 ₽","name_en":"Receipt for -404 ₽",
		"desc_ru":"Выбит на ККТ в 03:17. Пытаешься вернуть — касса матом шлёт обратно на Немировича, 156.","desc_en":"Printed at 03:17. Try to refund it and the register curses you back to Nemirovicha 156."},
	{"id":"dym_004","code":"ЛОТ-004","rarity":"safe","icon":"pod","val":1.0,"ash":0.9,
		"name_ru":"Подик «Сам тянет»","name_en":"Self-Hitting Pod",
		"desc_ru":"Тихо пыхает в коробке и вздыхает, как продавец в конце 14-часовой смены.","desc_en":"Takes quiet puffs inside the crate and sighs like a clerk at hour fourteen."},
	{"id":"dym_005","code":"ЛОТ-005","rarity":"safe","icon":"foil","val":1.2,"ash":1.1,
		"name_ru":"Мятая фольга №7","name_en":"Crumpled Foil #7",
		"desc_ru":"Всегда ровно на одну чашу меньше, чем надо. Кто её жуёт в подсобке — хуй пойми.","desc_en":"Always one bowl short of what you need. God knows who's chewing it out back."},
	{"id":"dym_006","code":"ЛОТ-006","rarity":"safe","icon":"juice","val":1.1,"ash":1.0,
		"name_ru":"Жижа «Слеза КРСК»","name_en":"KRSK Tear E-Liquid",
		"desc_ru":"Вкус — мокрый асфальт, мандарин и режим «чёрного неба». Заходит подозрительно хорошо.","desc_en":"Tastes like wet asphalt, tangerine, and smog alerts. Hits weirdly hard."},
	{"id":"dym_007","code":"ЛОТ-007","rarity":"safe","icon":"cup","val":0.9,"ash":1.3,
		"name_ru":"Энергос «ПГВГВ»","name_en":"PGVGV Energy Can",
		"desc_ru":"Состав стёрт ключами. После глотка хочется вынести стулом дверь и закрыть отчёт.","desc_en":"Ingredients scratched off. One sip makes you want to slam a chair and finish the ledger."},
	{"id":"dym_008","code":"ЛОТ-008","rarity":"safe","icon":"stamp","val":1.2,"ash":1.4,
		"name_ru":"Штамп «ПОХУЙ»","name_en":"'WHATEVER' Stamp",
		"desc_ru":"Ставит жирный синий оттиск на любую жалобу, штраф и даже на лоб наглого курьера.","desc_en":"Leaves thick blue relief on complaints, fines, and occasionally rude couriers."},
	{"id":"dym_009","code":"ЛОТ-009","rarity":"safe","icon":"ash","val":1.0,"ash":1.6,
		"name_ru":"Пепельница-крыса","name_en":"Thief Ashtray",
		"desc_ru":"Тихо пиздит мелочь с прилавка и прячет под коврик. Отдаст только перед сдачей кассы.","desc_en":"Quietly steals loose change off the counter and hides it until close."},
	{"id":"dym_010","code":"ЛОТ-010","rarity":"safe","icon":"card","val":1.3,"ash":1.0,
		"name_ru":"Карта «Подгон из КБ»","name_en":"KB Hookup Card",
		"desc_ru":"Рисует несуществующую скидку 99% на пиво после 23:00. Кассир делает вид, что ослеп.","desc_en":"Rings up a fake 99% beer discount past 23:00. Clerk suddenly goes legally blind."},
	{"id":"dym_011","code":"ЛОТ-011","rarity":"safe","icon":"coil","val":1.15,"ash":1.2,
		"name_ru":"Испарик «На честном слове»","name_en":"Mystery Burnt Coil",
		"desc_ru":"На вид уголь в ноль, но парит идеально — пока не зайдёт старший смены.","desc_en":"Looks completely torched yet hits like new until the shift lead walks in."},

	# С БРАЧКОМ (10)
	{"id":"dym_012","code":"ЛОТ-012","rarity":"euclid","icon":"tin","val":2.2,"ash":2.0,"clue":true,
		"name_ru":"Банка вкуса «2007»","name_en":"Tin of Flavor '2007'",
		"desc_ru":"Пахнет дешёвым блейзером и пиздежом под подъездом. Выбивает скупую слезу.","desc_en":"Smells like cheap alcopop and terrible courtyard decisions. Pure nostalgia."},
	{"id":"dym_013","code":"ЛОТ-013","rarity":"euclid","icon":"chair","val":2.4,"ash":2.1,
		"name_ru":"Стул «Бийская сталь»","name_en":"Biysk Steel Chair",
		"desc_ru":"На ножке нацарапано «Т.». Не гнётся, сам поворачивается к тому, кто пиздит в накладной.","desc_en":"Scratched 'T.' on the leg. Unbendable; pivots toward whoever lied on the invoice."},
	{"id":"dym_014","code":"ЛОТ-014","rarity":"euclid","icon":"vhs","val":2.1,"ash":2.6,"clue":true,
		"name_ru":"Кассета «Смена 13»","name_en":"Tape 'Shift 13'",
		"desc_ru":"Старая запись с камеры над кассой. На 02:44 ты сам себе передаёшь коробку из подсобки.","desc_en":"Old register CCTV tape. At 02:44 you hand yourself a crate from behind the curtain."},
	{"id":"dym_015","code":"ЛОТ-015","rarity":"euclid","icon":"smoke","val":2.3,"ash":2.4,
		"name_ru":"Клубок с Обского","name_en":"Ob River Fog Ball",
		"desc_ru":"Сворачивается в шарик и обиженно уползает под холодильник, если никто не дует.","desc_en":"Curls into a sulking ball under the fridge whenever nobody's vaping nearby."},
	{"id":"dym_016","code":"ЛОТ-016","rarity":"euclid","icon":"box","val":2.5,"ash":2.2,
		"name_ru":"Коробка «Не лезь»","name_en":"'Keep Out' Box",
		"desc_ru":"Изнутри слышно, как кто-то считает тугрики и кроет матом сборщиков. Метка «А.».","desc_en":"Someone inside counts tugriki and curses warehouse idiots. Marked 'A.'."},
	{"id":"dym_017","code":"ЛОТ-017","rarity":"euclid","icon":"paper","val":2.0,"ash":3.0,"clue":true,
		"name_ru":"Накладная «Красный 45»","name_en":"Invoice 'Red 45'",
		"desc_ru":"Итоговая сумма вечно возвращается к 33 087 ₽. Править бесполезно. Подпись «Л.».","desc_en":"Total always snaps back to 33,087 ₽. Editing does nothing. Signed 'L.'."},
	{"id":"dym_018","code":"ЛОТ-018","rarity":"euclid","icon":"ticket","val":2.6,"ash":1.9,
		"name_ru":"Паленый джекпот","name_en":"Bootleg Jackpot Slip",
		"desc_ru":"Орёт «ПОБЕДА!» голосом маршрутчика, даже когда под фольгой три ебучих нуля.","desc_en":"Screams 'WINNER!' like a raspy bus driver even on three dead zeros."},
	{"id":"dym_019","code":"ЛОТ-019","rarity":"euclid","icon":"mask","val":2.2,"ash":2.3,
		"name_ru":"Бейдж «Стажёр»","name_en":"Intern Name Badge",
		"desc_ru":"Имя на пластике меняется каждую минуту. Кто наденет — забывает пин от терминала.","desc_en":"Name changes every minute. Put it on and forget the card terminal PIN instantly."},
	{"id":"dym_020","code":"ЛОТ-020","rarity":"euclid","icon":"key","val":2.3,"ash":2.5,
		"name_ru":"Ключ от туалета КРСК","name_en":"KRSK Restroom Key",
		"desc_ru":"Открывает не сортир, а подсобку на Немировича, 156. Хуёвый, зато бесплатный телепорт.","desc_en":"Unlocks the NSK stockroom instead of the toilet. Ugly shortcut, beats a train ticket."},
	{"id":"dym_021","code":"ЛОТ-021","rarity":"euclid","icon":"beetle","val":2.5,"ash":2.7,
		"name_ru":"Смоляной жук","name_en":"Tar Beetle",
		"desc_ru":"Живёт в картоне и жрёт старые акцизы. Накормишь нормально — выплюнет жирный чек.","desc_en":"Lives in cardboard and chews expired tax bands. Feed it well, it spits profit."},

	# ЧЕРТОВЩИНА (9)
	{"id":"dym_022","code":"ЛОТ-022","rarity":"keter","icon":"skull","val":4.8,"ash":4.5,
		"name_ru":"Жижа «Смерть ККТ»","name_en":"'KKT Killer' Juice",
		"desc_ru":"Открываешь флакон — касса перезагружается и пишет на ленте «ЕБАТЬ ПРИВЕТ».","desc_en":"Pop the cap, the register reboots and prints 'HELLO FUCKER' on the receipt."},
	{"id":"dym_023","code":"ЛОТ-023","rarity":"keter","icon":"eye","val":5.2,"ash":4.8,"clue":true,
		"name_ru":"Камера-сирота","name_en":"Orphan Duct Cam",
		"desc_ru":"Провод обрезан кусачками лет пять назад, но красный огонёк всё равно смотрит за кассой.","desc_en":"Cable snipped five years ago, yet the red LED still blinks straight at the till."},
	{"id":"dym_024","code":"ЛОТ-024","rarity":"keter","icon":"hammer","val":5.0,"ash":5.2,
		"name_ru":"Штамп «Дон Жирлионе»","name_en":"Don Zhirlione Stamp",
		"desc_ru":"Шлёпает сам по ночам: штраф 5% тому, кто громко вздыхает у сейфа. Гравировка «Р.М.».","desc_en":"Slams by itself at night: fines anyone sighing too loud near the safe. Marked 'R.M.'."},
	{"id":"dym_025","code":"ЛОТ-025","rarity":"keter","icon":"fire","val":5.5,"ash":4.6,
		"name_ru":"Зажигалка «Крикет-66»","name_en":"Rogue Lighter #66",
		"desc_ru":"Палит любую объяснительную за секунду, но заявление на отпуск не берёт вообще.","desc_en":"Torches excuse letters in a blink, refuses to light a vacation request."},
	{"id":"dym_026","code":"ЛОТ-026","rarity":"keter","icon":"monitor","val":5.1,"ash":5.5,
		"name_ru":"Лента с НДС на душу","name_en":"Endless Soul Tape",
		"desc_ru":"Вылезает из терминала, пока не стукнешь кулаком. Подпись покупателя — твоим почерком.","desc_en":"Feeds out until you punch the POS. Buyer signature is deadass your handwriting."},
	{"id":"dym_027","code":"ЛОТ-027","rarity":"keter","icon":"slot","val":5.8,"ash":5.0,
		"name_ru":"Рычаг «Ещё разик»","name_en":"'One More Pull' Lever",
		"desc_ru":"Оторван от автомата в 2019-м. Берёшь в руку — сразу тянет отыграться на последние.","desc_en":"Torn off a machine in 2019. Grip it and swear on your rent you're about to hit."},
	{"id":"dym_028","code":"ЛОТ-028","rarity":"keter","icon":"lock","val":5.3,"ash":5.4,
		"name_ru":"Замок с «ДуюДыма»","name_en":"DuyuDym Padlock",
		"desc_ru":"Болгарка не берёт, зато сам щёлкает от фразы «Да похуй, спишем на бой».","desc_en":"Grinder-proof, pops right open if you mutter 'fuck it, write it off as breakage'."},
	{"id":"dym_029","code":"ЛОТ-029","rarity":"keter","icon":"fog","val":5.6,"ash":5.8,
		"name_ru":"Банка «Енисей-0»","name_en":"Can 'Yenisei-0'",
		"desc_ru":"Пар из неё пахнет железом и шипит: «Не открывай люк на Взлётке, мудак».","desc_en":"Mist smells like iron and hisses: 'Leave the Vzlyotka hatch alone, dumbass.'"},
	{"id":"dym_030","code":"ЛОТ-030","rarity":"keter","icon":"shred","val":5.4,"ash":6.2,
		"name_ru":"Зуб Шредера-альфа","name_en":"Shredder Alpha Tooth",
		"desc_ru":"Перемалывает бетон, акты и чужую надежду. Стажёр сунул палец — стал «старшим смены».","desc_en":"Chews concrete and receipts. An intern poked it and got promoted to night lead."},

	# СТАРЫЙ ПРИВОЗ (6)
	{"id":"dym_031","code":"ЛОТ-031","rarity":"thaumiel","icon":"prism","val":11.0,"ash":10.0,
		"name_ru":"Колба «Туман-1»","name_en":"Mist Flask #1",
		"desc_ru":"Собирает густой дым прямо из трубы. Байка сменщика: «на Арвито просят за три цены» (факт. цена — в чеке).","desc_en":"Bottles thick fog straight from the pipe. Clerk's rumor: 'listed 3x on Arvito' (actual payout on receipt)."},
	{"id":"dym_032","code":"ЛОТ-032","rarity":"thaumiel","icon":"coin","val":12.5,"ash":9.5,
		"name_ru":"Тугрик-перевёртыш","name_en":"Double-Face Tugrik",
		"desc_ru":"Две половинки одной монеты с общей царапиной. Байка сменщика про «вылетают два» — в кассе просто двойной оттиск.","desc_en":"Two halves of one coin sharing a scratch. Clerk myth says 'outputs two' — really just leaves a double stamp."},
	{"id":"dym_033","code":"ЛОТ-033","rarity":"thaumiel","icon":"filter","val":10.5,"ash":12.0,
		"name_ru":"Фильтр «Циклон-04»","name_en":"Filter 'Cyclone-04'",
		"desc_ru":"Вытягивает даже косяки прошлого квартала. Работает тише пьяного охранника.","desc_en":"Sucks up even last quarter's screw-ups. Quieter than a snoring guard."},
	{"id":"dym_034","code":"ЛОТ-034","rarity":"thaumiel","icon":"bell","val":11.8,"ash":11.0,
		"name_ru":"Звонок закрытия","name_en":"Closing Bell",
		"desc_ru":"Один звон — все мутные клиенты вежливо съёбывают за пять минут до закрытия.","desc_en":"One ring and every sketchy customer politely fucks off before closing."},
	{"id":"dym_035","code":"ЛОТ-035","rarity":"thaumiel","icon":"cable","val":12.0,"ash":12.5,"clue":true,
		"name_ru":"Кабель НСК—КРСК","name_en":"NSK—KRSK Coax",
		"desc_ru":"Старый кусок провода 98-го года. Тянет связь между двумя кассами без интернета.","desc_en":"1998 coax cable linking both registers across 800 km with zero Wi-Fi."},
	{"id":"dym_036","code":"ЛОТ-036","rarity":"thaumiel","icon":"flask","val":13.0,"ash":11.5,
		"name_ru":"Спрей «Забей хуй»","name_en":"'Forget It' Mint Spray",
		"desc_ru":"Освежает дыхание и помогает забыть, что ты вообще увидел под плиткой в 03:00.","desc_en":"Freshens breath and helps you unsee whatever blinked under the tile at 03:00."},

	# ЗАПРЕЩЁНКА (5)
	{"id":"dym_037","code":"ЛОТ-037","rarity":"redacted","icon":"glitch","val":24.0,"ash":22.0,"clue":true,
		"name_ru":"Прайс от 1998 года","name_en":"1998 Price Sheet",
		"desc_ru":"Каждая позиция стоит «ОДИН ВДОХ». Внизу стоит печать ещё не открытого «Дым'ОК».","desc_en":"Every item costs 'ONE BREATH'. Stamped by a shop that didn't even exist yet."},
	{"id":"dym_038","code":"ЛОТ-038","rarity":"redacted","icon":"heart","val":28.0,"ash":25.0,
		"name_ru":"Чёрный картридж «0»","name_en":"Black Cartridge '0'",
		"desc_ru":"Внутри не глицерин, а тишина из трубы. Не парь эту хуйню, брат, просто положи.","desc_en":"No VG inside — just dead silence from the duct. Don't vape this, idiot."},
	{"id":"dym_039","code":"ЛОТ-039","rarity":"redacted","icon":"crown","val":30.0,"ash":28.0,
		"name_ru":"Кепка первой смены","name_en":"First-Shift Cap",
		"desc_ru":"Надеваешь — и в башке шепчет: «Открой ещё одну точку. Им нужен дым».","desc_en":"Put it on and it whispers: 'Open one more location. They need the smoke.'"},
	{"id":"dym_040","code":"ЛОТ-040","rarity":"redacted","icon":"portal","val":32.0,"ash":30.0,"clue":true,
		"name_ru":"Люк №156","name_en":"Hatch Door #156",
		"desc_ru":"С обратной стороны нацарапаны все сменщики с 2016 года. Твоё имя уже внизу.","desc_en":"Every night clerk since 2016 is scratched on the back. Yours is already wet."},
	{"id":"dym_001","code":"ЛОТ-001","rarity":"redacted","icon":"eye_god","val":60.0,"ash":55.0,"clue":true,
		"name_ru":"КОРОБ-КАЛЬЯН 1998","name_en":"1998 HOOKAH-CRATE",
		"desc_ru":"Самодельная хрень, с которой началась вся сеть. Выдохнула НСК с КРСК — и попросила углей.","desc_en":"The janky box that started the whole chain. Exhaled two cities and asked for coals."},
]

# 18 оригинальных записок-накладных (история «Дым'ОК»: Газель -> Подвал -> ДЫМ'ОК-777 -> КРСК -> Короб 1998)
const NOTES := [
	{"id":"n01","title_ru":"ЗАПИСКА #01 · 23:14","title_en":"NOTE #01 · 23:14",
		"ru":"23:14. Белая «Газель» без номеров скинула 40 коробок у крыльца Немировича, 156 и ушла в дым. На листе одно слово: «переброс». Нахуя я согласился на ночь.","en":"23:14. Plate-less white van dropped 40 crates at Nemirovicha 156 and rolled into fog. Slip just says 'transfer'. Why did I take nights."},
	{"id":"n02","title_ru":"ЗАПИСКА #02 · ПОД ПЛИТКОЙ","title_en":"NOTE #02 · HOT TILE",
		"ru":"На улице −36°C, а плитка в подсобке горячая, как жопа на сковородке. Из щели тянет сладким виноградом и старой сваркой. Дворовый кот свалил в форточку.","en":"It's -36°C outside and the stockroom tile is burning hot. Cracks smell like grape vape and bad welds. The stray cat bailed out the window."},
	{"id":"n03","title_ru":"ЗАПИСКА #03 · ДУЮДЫМ?","title_en":"NOTE #03 · DUYUDYM?",
		"ru":"Сначала подумал — подлянка от «ДуюДыма» или пранк с Арвито. Пробил накладную по базе: таких партий ни у кого нет. Даже у «Ок Опт».","en":"Figured it was a DuyuDym prank or some Arvito scam. Checked every warehouse ledger: zero record of these crates. Not even at Ok Opt."},
	{"id":"n04","title_ru":"ЗАПИСКА #04 · ШРЕДЕР","title_en":"NOTE #04 · SHREDDER",
		"ru":"Чем больше левых чеков и актов жрёт «Дым-Утиль МК-II», тем тише гудит пол. Зола от них реально кормит все фильтры и подсобку.","en":"The more junk receipts Smoke-Shred MK-II eats, the quieter the floor hums. This ash genuinely powers the whole backroom."},
	{"id":"n05","title_ru":"ЗАПИСКА #05 · ПРАВИЛО Р.М.","title_en":"NOTE #05 · RULE R.M.",
		"ru":"На стене маркером от Р.М.: «Кто сунет золотой чек в шредер — ловит штраф по статье без разговоров. Дон Жирлионе видит даже ночью».","en":"Sharpie note from R.M.: 'Shred a gold receipt and eat a statutory fine on sight. Don Zhirlione watches even past midnight.'"},
	{"id":"n06","title_ru":"ЗАПИСКА #06 · ПГВГВ","title_en":"NOTE #06 · PGVGV",
		"ru":"В старом шкафу нашли договор аренды со штампом «ПГВГВ». На обороте четыре вмятины от стула и надпись: «Т. здесь всё разнесла, отстаньте».","en":"Found an old lease stamped 'PGVGV'. Back side has four steel-chair dents and 'T. wrecked this place, leave her alone'."},
	{"id":"n07","title_ru":"ЗАПИСКА #07 · ЖУКИ","title_en":"NOTE #07 · BEETLES",
		"ru":"Пепельный жук не таракан. Это спрессованная пыль с акцизов, которая научилась ползать. Грызёт фольгу лучше стажёра и зарплату не просит.","en":"Ash Beetle isn't a roach. It's compressed dust off old tax bands that learned to walk. Chews foil faster than interns for zero pay."},
	{"id":"n08","title_ru":"ЗАПИСКА #08 · КРИВОЙ РЕМОНТ","title_en":"NOTE #08 · BAD WELD",
		"ru":"Нашли чертёж вентиляции: монтажник пять лет назад делал всё «на отъебись» и забыл заглушить старую шахту под прилавком. Теперь из неё лезет дым.","en":"Found the duct blueprint: builder slapped it together half-assed five years back and left the old pit shaft open under the counter."},
	{"id":"n09","title_ru":"ЗАПИСКА #09 · БЕЗ РОЗЕТКИ","title_en":"NOTE #09 · UNPLUGGED",
		"ru":"Автомат «ДЫМ'ОК-777» вообще не воткнут в сеть! Ж. трижды проверял кабель. Но стоит закинуть золы — барабаны крутятся и шепчут «ещё разок».","en":"DYM'OK-777 isn't even plugged into the wall! J. checked the cord three times. Still spins off pure ash and whispers 'one more pull'."},
	{"id":"n10","title_ru":"ЗАПИСКА #10 · КРАСНЫЙ 45","title_en":"NOTE #10 · RED 45",
		"ru":"По тетради Л., ровно в полночь с Красного 45 пропадает 33 087 ₽, а у нас под прилавком падает свежая жестянка со вкусом «2007».","en":"L.'s notebook says 33,087 ₽ vanishes from Red 45 every midnight — right when a fresh Tin of '2007' clunks under our counter."},
	{"id":"n11","title_ru":"ЗАПИСКА #11 · ПОХУЙ","title_en":"NOTE #11 · WHATEVER",
		"ru":"Короткая запись от А.: «Коробка открылась, дым назвал меня по имени. Я закрыл крышку и пошёл спать до 12. Работает заебись».","en":"Note from A.: 'Box popped, smoke called me by name. Shut the lid, slept till noon. Works like magic.'"},
	{"id":"n12","title_ru":"ЗАПИСКА #12 · КАМЕРА","title_en":"NOTE #12 · OFFICE CAM",
		"ru":"Красная лампочка над дверью мигает сама. Офис потом спрашивает: «Почему у вас в 03:00 на камере фиолетовый туман?» — «Пар, шеф, новый вкус!»","en":"Red LED above the door blinks on its own. Next day HQ asks why CCTV showed purple fog at 03:00. 'Just a new flavor test, boss!'"},
	{"id":"n13","title_ru":"ЗАПИСКА #13 · ВЗЛЁТКА","title_en":"NOTE #13 · VZLYOTKA",
		"ru":"По старому кабелю 98-го года ответил ночной сменщик из Красноярска: «Брат, у нас из пола тоже туман хуярит. Сбрасывай клапан, пока не рвануло!»","en":"Over the '98 coax, the KRSK night clerk answered: 'Bro, fog's blasting from our floor too. Vent the valve before it pops!'"},
	{"id":"n14","title_ru":"ЗАПИСКА #14 · ТУМАН","title_en":"NOTE #14 · MIST",
		"ru":"Красноярский туман пахнет грозой, тайгой и горячим углём. Капаешь на фольгу — сама слазит со звоном, а выручка растёт в разы.","en":"KRSK mist smells like pine storms and hot coals. One drop melts foil right off the ticket and juices the whole till."},
	{"id":"n15","title_ru":"ЗАПИСКА #15 · ЛАРЁК 98","title_en":"NOTE #15 · KIOSK '98",
		"ru":"Оказывается, до «Дым'ОК» на этом месте стоял ночной ларёк 90-х, где впервые собрали кривую дымовую установку и забыли её выключить.","en":"Turns out a 90s kiosk stood here first. Some genius welded together a janky smoke rig and never turned it off."},
	{"id":"n16","title_ru":"ЗАПИСКА #16 · ЯЩИК №001","title_en":"NOTE #16 · CRATE #001",
		"ru":"Короб «Партия №001» вообще не приезжал на «Газели». Его вытолкнуло снизу сквозь линолеум — прямо на твоё рабочее место.","en":"Crate #001 never arrived on the van. The shaft pushed it straight up through the linoleum beneath your desk."},
	{"id":"n17","title_ru":"ЗАПИСКА #17 · ПЛАН 42M","title_en":"NOTE #17 · 42M GOAL",
		"ru":"До рассвета осталось добить план 42 000 000 ₮. Потом выбор простой: молча заварить люк — или устроить легендарный стрим на YourTube и Арвито.","en":"Hit 42,000,000 ₮ before dawn. Then pick: weld the hatch shut quietly — or launch a legendary YourTube + Arvito meltdown."},
	{"id":"n18","title_ru":"ЗАПИСКА #18 · ПОД УТРО","title_en":"NOTE #18 · DAWN",
		"ru":"Смена закрывается, выпей воды и выдохни. «Дым'ОК» всё равно не спит: кто-то же должен держать клапан между НСК и КРСК.","en":"Shift's wrapping up — drink some water and breathe. Dym'Ok never truly sleeps: somebody has to keep venting NSK and KRSK."},
]

# 48 узлов Схемы Подсобки от центра Немировича, 156
const TREE_NODES := [
	# HUB (1)
	{"id":"hub_147","branch":"hub","x":0,"y":0,"req":[],"max_lv":1,"cur":"tugriki","base":0,"grow":1.0,
		"name_ru":"НЕМИРОВИЧА, 156","name_en":"NEMIROVICHA 156","desc_ru":"Точка входа. Касса открыта.","desc_en":"Entry point. Register online.","eff":{}},

	# BRANCH 1: DESK / HANDS (12)
	{"id":"d_rad1","branch":"desk","x":-56,"y":0,"req":["hub_147"],"max_lv":5,"cur":"tugriki","base":25,"grow":2.4,
		"name_ru":"Широкий ноготь","name_en":"Wide Thumb","desc_ru":"+1 радиус скретча","desc_en":"+1 scratch radius","eff":{"radius":1.0}},
	{"id":"d_pow1","branch":"desk","x":-56,"y":-44,"req":["hub_147"],"max_lv":4,"cur":"tugriki","base":45,"grow":3.0,
		"name_ru":"Канц. нож","name_en":"Boxcutter","desc_ru":"+1 сила снятия слоя (HP)","desc_en":"+1 scrape power (HP)","eff":{"power":1.0}},
	{"id":"d_combo1","branch":"desk","x":-112,"y":0,"req":["d_rad1"],"max_lv":4,"cur":"tugriki","base":140,"grow":2.6,
		"name_ru":"Не отпускай","name_en":"Hold Rhythm","desc_ru":"+0.4с удержание комбо","desc_en":"+0.4s combo decay","eff":{"combo_keep":0.4}},
	{"id":"tier_2","branch":"desk","x":-112,"y":44,"req":["d_rad1"],"max_lv":1,"cur":"tugriki","base":600,"grow":1.0,
		"name_ru":"ПАРТИЯ 2: ДЫМ-ЛОТО","name_en":"BATCH 2: SCRATCHER","desc_ru":"Открывает фольгу и 3-в-ряд","desc_en":"Unlocks foil & 3-match","eff":{"unlock_tier":1}},
	{"id":"d_cash1","branch":"desk","x":-112,"y":-44,"req":["d_pow1"],"max_lv":5,"cur":"tugriki","base":520,"grow":3.0,
		"name_ru":"Наценка x1.25","name_en":"Markup x1.25","desc_ru":"+25% Тугриков с вскрытия","desc_en":"+25% tugriki payout","eff":{"cash_pct":0.25}},
	{"id":"tier_3","branch":"desk","x":-168,"y":44,"req":["tier_2"],"max_lv":1,"cur":"tugriki","base":4500,"grow":1.0,
		"name_ru":"ПАРТИЯ 3: СУРГУЧ","name_en":"BATCH 3: WAX PACK","desc_ru":"Открывает сургучные пакеты","desc_en":"Unlocks wax packs","eff":{"unlock_tier":2}},
	{"id":"d_seal1","branch":"desk","x":-168,"y":0,"req":["d_combo1"],"max_lv":3,"cur":"ash","base":120,"grow":2.9,
		"name_ru":"Срыв пломбы","name_en":"Seal Ripper","desc_ru":"+25% радиус взрыва пломбы","desc_en":"+25% seal blast radius","eff":{"seal_bonus":0.25}},
	{"id":"d_open1","branch":"desk","x":-168,"y":-44,"req":["d_cash1"],"max_lv":4,"cur":"tugriki","base":3400,"grow":3.1,
		"name_ru":"Быстрый врыв","name_en":"Snap Breach","desc_ru":"-3% порог авто-вскрытия","desc_en":"-3% auto-open threshold","eff":{"open_cut":0.03}},
	{"id":"tier_4","branch":"desk","x":-224,"y":44,"req":["tier_3"],"max_lv":1,"cur":"tugriki","base":48000,"grow":1.0,
		"name_ru":"ПАРТИЯ 4: ЖЕСТЯНКА","name_en":"BATCH 4: JUICE TIN","desc_ru":"Открывает банки «ЖИЖА?»","desc_en":"Unlocks mystery tins","eff":{"unlock_tier":3}},
	{"id":"d_rad2","branch":"desk","x":-224,"y":0,"req":["d_seal1"],"max_lv":4,"cur":"ash","base":520,"grow":3.1,
		"name_ru":"Термошпатель","name_en":"Heat Scraper","desc_ru":"+1.5 радиус и +20% ₮","desc_en":"+1.5 radius & +20% ₮","eff":{"radius":1.5,"cash_pct":0.20}},
	{"id":"tier_5","branch":"desk","x":-280,"y":44,"req":["tier_4"],"max_lv":1,"cur":"tugriki","base":280000,"grow":1.0,
		"name_ru":"ПАРТИЯ 5: ПАПКИ","name_en":"BATCH 5: FOLDERS","desc_ru":"Открывает папки «Не вскрывать»","desc_en":"Unlocks sealed folders","eff":{"unlock_tier":4}},
	{"id":"d_key","branch":"desk","x":-280,"y":-24,"req":["d_rad2","d_open1"],"max_lv":1,"cur":"ash","base":3600,"grow":1.0,"keystone":true,
		"name_ru":"★ БИЙСКАЯ РУКА","name_en":"★ BIYSK SWIPE","desc_ru":"Скретч ×2 мощь и +40% ₮, комбо чуть короче","desc_en":"2× scrape & +40% ₮, tighter combo","eff":{"kp_biysk":1.0,"cash_pct":0.40}},

	# BRANCH 2: WEIRD / LUCK (12)
	{"id":"a_luck1","branch":"anomaly","x":0,"y":-48,"req":["hub_147"],"max_lv":5,"cur":"ash","base":18,"grow":2.5,
		"name_ru":"Везучий нос","name_en":"Lucky Sniffer","desc_ru":"+18% шанс редких находок","desc_en":"+18% rarer drop weight","eff":{"luck":0.18}},
	{"id":"a_dup1","branch":"anomaly","x":56,"y":-48,"req":["hub_147"],"max_lv":4,"cur":"ash","base":26,"grow":2.6,
		"name_ru":"Оценка дублей","name_en":"Dup Appraisal","desc_ru":"+25% Тугриков с дублей","desc_en":"+25% dup tugriki","eff":{"dup_pct":0.25}},
	{"id":"a_m3","branch":"anomaly","x":-56,"y":-92,"req":["a_luck1"],"max_lv":3,"cur":"tugriki","base":420,"grow":3.0,
		"name_ru":"Подкрутка 3-в-ряд","name_en":"Rigged 3-Match","desc_ru":"+12% шанс линии на скретче","desc_en":"+12% scratch match chance","eff":{"match3_chance":0.12}},
	{"id":"a_note1","branch":"anomaly","x":0,"y":-96,"req":["a_luck1"],"max_lv":4,"cur":"ash","base":60,"grow":2.7,
		"name_ru":"Острый глаз","name_en":"Archive Eye","desc_ru":"+0.4% шанс записки","desc_en":"+0.4% secret note chance","eff":{"note_bonus":0.004}},
	{"id":"a_tok1","branch":"anomaly","x":56,"y":-96,"req":["a_dup1"],"max_lv":4,"cur":"ash","base":85,"grow":2.9,
		"name_ru":"Карман жетонов","name_en":"Token Pocket","desc_ru":"+4% шанс жетона 777 с пака","desc_en":"+4% 777 token per pack","eff":{"token_chance":0.04}},
	{"id":"a_cash2","branch":"anomaly","x":-56,"y":-140,"req":["a_m3"],"max_lv":5,"cur":"tugriki","base":2200,"grow":2.7,
		"name_ru":"Наценка КРСК","name_en":"KRSK Markup","desc_ru":"+30% Тугриков со всех партий","desc_en":"+30% all tugriki","eff":{"cash_pct":0.30}},
	{"id":"a_luck2","branch":"anomaly","x":0,"y":-144,"req":["a_note1"],"max_lv":5,"cur":"ash","base":240,"grow":2.9,
		"name_ru":"Фольга удачи","name_en":"Lucky Foil","desc_ru":"+28% шанс редких находок","desc_en":"+28% rarer drop odds","eff":{"luck":0.28}},
	{"id":"a_seal_c","branch":"anomaly","x":56,"y":-144,"req":["a_tok1"],"max_lv":4,"cur":"tugriki","base":3800,"grow":2.9,
		"name_ru":"Золотой сургуч","name_en":"Golden Wax","desc_ru":"+35% бонус за срыв пломбы","desc_en":"+35% seal payout bonus","eff":{"seal_cash":0.35}},
	{"id":"a_class","branch":"anomaly","x":-56,"y":-188,"req":["a_cash2"],"max_lv":3,"cur":"mist","base":16,"grow":3.0,
		"name_ru":"Чуйка на запрет","name_en":"Bootleg Nose","desc_ru":"+45% шанс Запрещёнки","desc_en":"+45% Bootleg chance","eff":{"luck":0.45}},
	{"id":"tier_6","branch":"anomaly","x":0,"y":-192,"req":["tier_5","a_luck2"],"max_lv":1,"cur":"tugriki","base":3800000,"grow":1.0,
		"name_ru":"ПАРТИЯ 6: ШАХТА","name_en":"BATCH 6: REPAIR KIT","desc_ru":"Открывает ремкомплекты шахты","desc_en":"Unlocks shaft repair kits","eff":{"unlock_tier":5}},
	{"id":"a_fine","branch":"anomaly","x":56,"y":-188,"req":["a_seal_c"],"max_lv":3,"cur":"mist","base":28,"grow":2.9,
		"name_ru":"Отмазка Р.М.","name_en":"R.M. Waiver","desc_ru":"Штрафы на ЧП -28%","desc_en":"Incident fines -28%","eff":{"fine_cut":0.28}},
	{"id":"a_key","branch":"anomaly","x":0,"y":-240,"req":["a_class","tier_6"],"max_lv":1,"cur":"mist","base":140,"grow":1.0,"keystone":true,
		"name_ru":"★ ТЁМНЫЙ ОПТ","name_en":"★ DARK WHOLESALE","desc_ru":"+80% шанс редких, ×1.4 к цене чертовщины+","desc_en":"+80% luck, ×1.4 Haunted+ value","eff":{"kp_dark":1.0,"luck":0.80}},

	# BRANCH 3: SHREDDER / SLOT 777 (12)
	{"id":"s_ash1","branch":"shred_slot","x":56,"y":0,"req":["hub_147"],"max_lv":5,"cur":"tugriki","base":36,"grow":2.4,
		"name_ru":"Острые зубцы","name_en":"Sharp Teeth","desc_ru":"+30% Золы со шредера","desc_en":"+30% shredder ash","eff":{"ash_pct":0.30}},
	{"id":"s_spd1","branch":"shred_slot","x":56,"y":44,"req":["hub_147"],"max_lv":4,"cur":"ash","base":24,"grow":2.6,
		"name_ru":"Турбо-вал","name_en":"Turbo Roller","desc_ru":"+30% скорость помола","desc_en":"+30% shred speed","eff":{"shred_speed":0.30}},
	{"id":"s_cool1","branch":"shred_slot","x":112,"y":44,"req":["s_spd1"],"max_lv":4,"cur":"ash","base":48,"grow":2.7,
		"name_ru":"Обдув углей","name_en":"Coal Fan","desc_ru":"-20% нагрев шредера","desc_en":"-20% shredder heat","eff":{"shred_cool":0.20}},
	{"id":"s_jam1","branch":"shred_slot","x":112,"y":0,"req":["s_ash1"],"max_lv":4,"cur":"ash","base":56,"grow":2.7,
		"name_ru":"Пинок по зажору","name_en":"Jam Kick","desc_ru":"+45% Золы за прочистку","desc_en":"+45% unjam ash burst","eff":{"jam_bonus":0.45}},
	{"id":"unlock_slot","branch":"shred_slot","x":112,"y":-44,"req":["s_ash1"],"max_lv":1,"cur":"tugriki","base":55000,"grow":1.0,
		"name_ru":"ПОДСОБКА 777","name_en":"BACKROOM 777","desc_ru":"Открывает автомат «ДЫМ'ОК-777»","desc_en":"Unlocks DYM'OK-777 slots","eff":{"unlock_slot":1}},
	{"id":"s_ash2","branch":"shred_slot","x":168,"y":0,"req":["s_jam1"],"max_lv":5,"cur":"tugriki","base":6800,"grow":2.9,
		"name_ru":"Макулатура+","name_en":"Scrap Exam+","desc_ru":"+40% Золы со всех паков","desc_en":"+40% ash from packs","eff":{"ash_pct":0.40}},
	{"id":"s_auto_jam","branch":"shred_slot","x":168,"y":44,"req":["s_cool1"],"max_lv":3,"cur":"ash","base":420,"grow":3.0,
		"name_ru":"Двойной лоток","name_en":"Twin Chute","desc_ru":"+1 лист за цикл и +25% темп","desc_en":"+1 sheet/cycle & +25% spd","eff":{"shred_batch":1.0,"shred_speed":0.25}},
	{"id":"sl_luck","branch":"shred_slot","x":168,"y":-44,"req":["unlock_slot"],"max_lv":4,"cur":"ash","base":460,"grow":2.9,
		"name_ru":"Подпилка 777","name_en":"Rigged Reels","desc_ru":"+0.06 к удаче барабанов 777","desc_en":"+0.06 to 777 reel luck","eff":{"slot_luck":0.06}},
	{"id":"sl_cost","branch":"shred_slot","x":224,"y":-44,"req":["sl_luck"],"max_lv":4,"cur":"tugriki","base":52000,"grow":3.0,
		"name_ru":"Дешёвый рычаг","name_en":"Cheap Lever","desc_ru":"-10% цена крутки 777","desc_en":"-10% 777 spin cost","eff":{"slot_cost_cut":0.10}},
	{"id":"sl_dur","branch":"shred_slot","x":224,"y":0,"req":["s_ash2"],"max_lv":4,"cur":"ash","base":960,"grow":2.9,
		"name_ru":"Длинный дым","name_en":"Long Veil","desc_ru":"+30% длительность разгонов 777","desc_en":"+30% 777 boost duration","eff":{"slot_dur":0.30}},
	{"id":"s_mist_sh","branch":"shred_slot","x":224,"y":44,"req":["s_auto_jam"],"max_lv":3,"cur":"mist","base":24,"grow":2.9,
		"name_ru":"Зольный котёл","name_en":"Ash Boiler","desc_ru":"+50% ♦ и туман со шредера","desc_en":"+50% ♦ & shred mist","eff":{"ash_pct":0.50,"shred_mist":0.3}},
	{"id":"s_key","branch":"shred_slot","x":280,"y":0,"req":["sl_dur","s_mist_sh"],"max_lv":1,"cur":"ash","base":4800,"grow":1.0,"keystone":true,
		"name_ru":"★ ДОН ЖИРЛИОНЕ","name_en":"★ DON ZHIRLIONE","desc_ru":"Зажор даёт ×2.5 Золы, +12% 777 джекпот","desc_en":"Jams pay 2.5× Ash, +12% 777 luck","eff":{"kp_don":1.0,"jam_bonus":1.5,"slot_luck":0.12}},

	# BRANCH 4: KRSK / HELPERS (11)
	{"id":"h_beetle","branch":"krsk_auto","x":0,"y":48,"req":["hub_147"],"max_lv":5,"cur":"ash","base":26,"grow":2.6,
		"name_ru":"Пепельный Жук","name_en":"Ash Beetle","desc_ru":"Ползает и грызёт обёртку сам","desc_en":"Crawls & chews the wrap","eff":{"beetle":1.0}},
	{"id":"h_intern","branch":"krsk_auto","x":-56,"y":92,"req":["h_beetle"],"max_lv":4,"cur":"tugriki","base":560,"grow":3.0,
		"name_ru":"Рука Стажёра","name_en":"Intern Hand","desc_ru":"Рвёт пломбы и пинает шредер","desc_en":"Rips seals & kicks jams","eff":{"intern":1.0}},
	{"id":"h_cyclone","branch":"krsk_auto","x":56,"y":92,"req":["h_beetle"],"max_lv":4,"cur":"ash","base":160,"grow":2.9,
		"name_ru":"Вытяжка ЦИКЛОН","name_en":"CYCLONE-04 Fan","desc_ru":"Охлаждает шредер и гонит дым","desc_en":"Cools shred & clears fog","eff":{"cyclone":1.0}},
	{"id":"h_b_spd","branch":"krsk_auto","x":-56,"y":140,"req":["h_intern"],"max_lv":4,"cur":"ash","base":280,"grow":2.8,
		"name_ru":"Кофе помощникам","name_en":"Helper Espresso","desc_ru":"+30% скорость помощников","desc_en":"+30% helper speed","eff":{"helper_spd":0.30}},
	{"id":"unlock_krsk","branch":"krsk_auto","x":0,"y":96,"req":["h_beetle"],"max_lv":1,"cur":"tugriki","base":2400000,"grow":1.0,
		"name_ru":"КАНАЛ КРСК","name_en":"KRSK CONDUIT","desc_ru":"Пробивает трубу на Красноярск","desc_en":"Opens Krasnoyarsk branch","eff":{"unlock_krsk":1}},
	{"id":"k_yield1","branch":"krsk_auto","x":0,"y":144,"req":["unlock_krsk"],"max_lv":5,"cur":"tugriki","base":3200000,"grow":2.6,
		"name_ru":"Труба через Обь","name_en":"Siberia Pipe","desc_ru":"+40% добыча Тумана в КРСК","desc_en":"+40% KRSK mist yield","eff":{"mist_pct":0.40}},
	{"id":"k_vent","branch":"krsk_auto","x":56,"y":140,"req":["unlock_krsk","h_cyclone"],"max_lv":4,"cur":"ash","base":960,"grow":2.8,
		"name_ru":"Анти-тяга","name_en":"Auto-Baffle","desc_ru":"-20% рост тяги КРСК","desc_en":"-20% KRSK pressure gain","eff":{"krsk_slow":0.20}},
	{"id":"k_cross1","branch":"krsk_auto","x":-56,"y":188,"req":["k_yield1","h_b_spd"],"max_lv":4,"cur":"mist","base":18,"grow":2.7,
		"name_ru":"Обмен НСК—КРСК","name_en":"Cross-City Sync","desc_ru":"+35% ₮ и ♦ от синхрона","desc_en":"+35% ₮ & ♦ synergy","eff":{"cash_pct":0.35,"ash_pct":0.35}},
	{"id":"k_cross2","branch":"krsk_auto","x":56,"y":188,"req":["k_yield1","k_vent"],"max_lv":4,"cur":"mist","base":26,"grow":2.8,
		"name_ru":"Холодный конденсат","name_en":"Cold Condense","desc_ru":"+50% Тумана со сброса","desc_en":"+50% manual condense","eff":{"mist_pct":0.50}},
	{"id":"k_auto_v","branch":"krsk_auto","x":0,"y":192,"req":["k_yield1"],"max_lv":3,"cur":"mist","base":34,"grow":2.9,
		"name_ru":"Авто-клапан КРСК","name_en":"Auto-Valve KRSK","desc_ru":"Автосброс: 88%→82%→76% (+туман)","desc_en":"Auto-vent: 88%→82%→76% (+mist)","eff":{"krsk_auto":1.0}},
	{"id":"k_key","branch":"krsk_auto","x":0,"y":240,"req":["k_cross1","k_cross2","k_auto_v"],"max_lv":1,"cur":"mist","base":160,"grow":1.0,"keystone":true,
		"name_ru":"★ ЕДИНАЯ СЕТЬ","name_en":"★ UNIFIED CHAIN","desc_ru":"Помощники ×2, весь Туман ×1.75","desc_en":"Helpers ×2, total Mist ×1.75","eff":{"kp_chain":1.0}},
]

# 12 приёмов за пережитое Ночное ЧП
const PERKS := [
	{"id":"p_nail","name_ru":"Двойной ноготь","name_en":"Twin Thumbnail","desc_ru":"+35% Тугриков с каждого пака","desc_en":"+35% tugriki per pack","eff":{"cash_pct":0.35}},
	{"id":"p_ash","name_ru":"Жадный шредер","name_en":"Greedy Shredder","desc_ru":"+40% Золы отовсюду","desc_en":"+40% ash everywhere","eff":{"ash_pct":0.40}},
	{"id":"p_luck","name_ru":"Везучий штамп","name_en":"Lucky Stamp","desc_ru":"+30% шанс редких находок","desc_en":"+30% rarer drop odds","eff":{"luck":0.30}},
	{"id":"p_coffee","name_ru":"Ночной кофе","name_en":"Shift Espresso","desc_ru":"+1 радиус скретча и +0.5с комбо","desc_en":"+1 radius & +0.5s combo","eff":{"radius":1.0,"combo_keep":0.5}},
	{"id":"p_bugs","name_ru":"Злая моль","name_en":"Rabid Moths","desc_ru":"+50% скорость всей смены","desc_en":"+50% crew speed","eff":{"helper_spd":0.50}},
	{"id":"p_jam","name_ru":"Скрепочный кайф","name_en":"Clip Euphoria","desc_ru":"+80% Золы за прочистку зажора","desc_en":"+80% unjam ash bonus","eff":{"jam_bonus":0.80}},
	{"id":"p_cool","name_ru":"Сквозняк подсобки","name_en":"Backroom Draft","desc_ru":"-30% нагрев шредера","desc_en":"-30% shredder heat","eff":{"shred_cool":0.30}},
	{"id":"p_tok","name_ru":"Блат в 777","name_en":"777 Hookup","desc_ru":"+6% шанс жетона 777 и +0.15 к удаче 777","desc_en":"+6% token drop & +0.15 reel luck","eff":{"token_chance":0.06,"slot_luck":0.15}},
	{"id":"p_mist","name_ru":"Сибирский мороз","name_en":"Siberian Chill","desc_ru":"+45% добыча Тумана в КРСК","desc_en":"+45% KRSK mist yield","eff":{"mist_pct":0.45}},
	{"id":"p_seal","name_ru":"Тяжёлая лапа","name_en":"Heavy Paw","desc_ru":"+40% награда за срыв пломбы","desc_en":"+40% seal burst reward","eff":{"seal_cash":0.40}},
	{"id":"p_m3","name_ru":"Кривой барабан","name_en":"Crooked Foil","desc_ru":"+18% шанс 3-в-ряд на билетах","desc_en":"+18% 3-match chance","eff":{"match3_chance":0.18}},
	{"id":"p_quiet","name_ru":"Метод А.","name_en":"Method A.","desc_ru":"Штрафы на ЧП -60%, +15% ₮","desc_en":"Incident fines -60%, +15% ₮","eff":{"fine_cut":0.60,"cash_pct":0.15}},
]

# 4 Ночных ЧП (каждые 3 смены)
const AUDITS := [
	{"id":"smoke_leak","name_ru":"СКВОЗНЯК С ДЫМОМ","name_en":"SMOKE BLOWBACK","dur":28.0},
	{"id":"kkt_audit","name_ru":"ЗАВИСЛА ККТ","name_en":"KKT FREEZE","dur":26.0},
	{"id":"clip_jam","name_ru":"СКРЕПОЧНЫЙ ЗАЖОР","name_en":"CLIP JAM","dur":26.0},
	{"id":"curator_eye","name_ru":"КАМЕРА НАД КАССОЙ","name_en":"OFFICE CCTV","dur":30.0},
]

# 6 символов автомата ДЫМ'ОК-777
const SLOT_SYMBOLS := [
	{"id":"tugriki","label":"₮","col":"#FFD24D"},
	{"id":"ash","label":"♦","col":"#A4FF54"},
	{"id":"coal","label":"▲","col":"#FF7A2B"},
	{"id":"eye","label":"★","col":"#E85DB5"},
	{"id":"mist","label":"≈","col":"#4FD8E8"},
	{"id":"seven","label":"7","col":"#FFFFFF"},
]

static func get_parcel(tier: int) -> Dictionary:
	return PARCELS[clampi(tier, 0, PARCELS.size() - 1)]

static func get_node_def(id: String) -> Dictionary:
	for n in TREE_NODES:
		if n["id"] == id:
			return n
	return {}

static func get_object_def(id: String) -> Dictionary:
	for o in OBJECTS:
		if o["id"] == id:
			return o
	return {}

static func get_perk_def(id: String) -> Dictionary:
	for p in PERKS:
		if p["id"] == id:
			return p
	return {}

const CONSUMABLE_PERK_IDS := ["c_tokens", "c_ash", "c_surge"]

static func get_consumable_perk_def(id: String) -> Dictionary:
	match id:
		"c_tokens":
			return {
				"id": "c_tokens",
				"name_ru": String(Loc.STRINGS["perk_tok_name"]["ru"]),
				"name_en": String(Loc.STRINGS["perk_tok_name"]["en"]),
				"desc_ru": String(Loc.STRINGS["perk_tok_desc"]["ru"]),
				"desc_en": String(Loc.STRINGS["perk_tok_desc"]["en"]),
				"consumable": true,
			}
		"c_ash":
			return {
				"id": "c_ash",
				"name_ru": String(Loc.STRINGS["perk_ash_name"]["ru"]),
				"name_en": String(Loc.STRINGS["perk_ash_name"]["en"]),
				"desc_ru": String(Loc.STRINGS["perk_ash_desc"]["ru"]),
				"desc_en": String(Loc.STRINGS["perk_ash_desc"]["en"]),
				"consumable": true,
			}
		"c_surge":
			return {
				"id": "c_surge",
				"name_ru": String(Loc.STRINGS["perk_surge_name"]["ru"]),
				"name_en": String(Loc.STRINGS["perk_surge_name"]["en"]),
				"desc_ru": String(Loc.STRINGS["perk_surge_desc"]["ru"]),
				"desc_en": String(Loc.STRINGS["perk_surge_desc"]["en"]),
				"consumable": true,
			}
	return {}

static func get_any_choice_def(id: String) -> Dictionary:
	var p: Dictionary = get_perk_def(id)
	if not p.is_empty():
		return p
	return get_consumable_perk_def(id)

static func get_note_def(id: String) -> Dictionary:
	for n in NOTES:
		if n["id"] == id:
			return n
	return {}

static func node_cost(def: Dictionary, cur_lv: int) -> float:
	if cur_lv <= 0 and float(def["base"]) == 0.0:
		return 0.0
	return round(float(def["base"]) * pow(float(def["grow"]), float(cur_lv)))

# Package 4 (N2): 40 concise, characterful reactions for every find (original Dym'Ok tone, zero SCP)
const OBJECT_REACTIONS := {
	"dym_001": {"ru": "Короб выдыхает тёплый пар двух городов и ждёт твоего решения.", "en": "The crate exhales two cities' fog and waits for your call."},
	"dym_002": {"ru": "Под чашкой остался обугленный круг — ровно под угол короба 001.", "en": "Left a charred ring under the mug — exact match for Crate #001."},
	"dym_003": {"ru": "На обороте проступает наш адрес. Касса вернула бы минус — не трогай.", "en": "Our address bleeds through the back. Don't try refunding this."},
	"dym_004": {"ru": "Тихо шипит, будто отработал 14-часовую смену без перекура.", "en": "Hisses faintly like it just survived a 14-hour shift solo."},
	"dym_005": {"ru": "Ровные дырки по краю — почерк пепельного жука.", "en": "Clean staircase bites along the edge — Ash Beetle signature."},
	"dym_006": {"ru": "Этикетка пахнет мандаринами и красноярским ночным снегом.", "en": "Label smells like tangerines and midnight Krasnoyarsk snow."},
	"dym_007": {"ru": "Угол штампа сходится со старым договором аренды из шкафа.", "en": "Stamp corner matches the old lease tucked in the locker."},
	"dym_008": {"ru": "Синий оттиск «ПОХУЙ» — отдельно от кассового штампа ККТ.", "en": "Blue 'WHATEVER' imprint — definitely not the official KKT stamp."},
	"dym_009": {"ru": "Хвост под ковриком прячет монетку, но кассу не ворует.", "en": "Tucks a decoy coin under the mat without touching your till."},
	"dym_010": {"ru": "Кассир давно зачеркнул 99% — скидка чисто для легенды.", "en": "Clerk crossed out 99% years ago — pure shift-break myth."},
	"dym_011": {"ru": "Живёт до первой проверки старшего. Проверим, кто быстрее.", "en": "Holds up right until the shift lead walks in."},
	"dym_012": {"ru": "★ Улика: скатилась датой 2007 наружу — сверь с накладной №017.", "en": "★ Clue: rolled out showing '2007' — cross-check with Invoice #017."},
	"dym_013": {"ru": "Спинка сама развернулась к столу, где лежит кривой акт.", "en": "Backrest pivoted straight toward the fudged invoice."},
	"dym_014": {"ru": "★ Улика: кадр 02:44 — на обеих руках одинаковый шрам у запястья.", "en": "★ Clue: frame 02:44 — same wrist scar on both sides of the counter."},
	"dym_015": {"ru": "Оставил мокрый след прямо под щелью холодильника.", "en": "Left a damp trail leading straight under the fridge gap."},
	"dym_016": {"ru": "Карандашный счёт оборван на последней засечке от А.", "en": "Pencil tally stops abruptly at A.'s last mark."},
	"dym_017": {"ru": "★ Улика: под копиркой проступает старая сумма 33 087 ₽.", "en": "★ Clue: original 33,087 ₽ bleeds right through the carbon sheet."},
	"dym_018": {"ru": "Три нуля под наклейкой — честный «0» в кассе.", "en": "Three dead zeros under the sticker — honest 0 in the till."},
	"dym_019": {"ru": "Потёртый пластик, фамилии меняются к рассвету.", "en": "Scuffed plastic badge; names shift before dawn."},
	"dym_020": {"ru": "Краска на зубце совпадает с замком нашей подсобки.", "en": "Paint chip on the teeth matches our own backroom latch."},
	"dym_021": {"ru": "Похож на покупного жука, только брюшко в свежей смоле.", "en": "Looks like our helper beetle, freshly glossed in tar."},
	"dym_022": {"ru": "Лента приветствует сменой, но сейф не трогает.", "en": "Tape prints a cheeky hello without touching your save."},
	"dym_023": {"ru": "★ Улика: жилы обрезаны, но на 14-м кадре видна наша рука.", "en": "★ Clue: snipped copper leads, yet frame 14 shows our own hand."},
	"dym_024": {"ru": "Тяжёлая рукоять Р.М. — шлёпает только во время ЧП.", "en": "Heavy R.M. handle — only bites during live audits."},
	"dym_025": {"ru": "Два акта в пепел, заявление на отпуск нетронуто.", "en": "Two excuses torched; vacation form untouched."},
	"dym_026": {"ru": "Росчерк внизу совпадает с первой ночной накладной.", "en": "Signature loop matches the very first waybill."},
	"dym_027": {"ru": "Сломанная резьба 2019-го — на 777 теперь стоит другой болт.", "en": "2019 stripped thread — someone swapped the bolt on 777."},
	"dym_028": {"ru": "Дужка открывается только на старом акте о бое.", "en": "Shackle only pops on the old breakage write-off."},
	"dym_029": {"ru": "Выбита стрелка обратной тяги — работать лучше вдвоём с КРСК.", "en": "Stamped backdraft arrow — definitely a two-city job."},
	"dym_030": {"ru": "На конверте карандашом: «старшему смены».", "en": "Pencil scrawl on the envelope: 'for the shift lead'."},
	"dym_031": {"ru": "Плотный мениск внутри. Реальная цена — только в чеке.", "en": "Dense meniscus inside. Actual payout sits on the receipt."},
	"dym_032": {"ru": "Одна и та же царапина на обеих половинках монеты.", "en": "Same tiny scratch runs across both halves."},
	"dym_033": {"ru": "Складки фильтра чистые — заметно глушит гул пола.", "en": "Clean pleated filter — noticeably softens the floor hum."},
	"dym_034": {"ru": "Кнопка стёрта до металла. Подпись на дне: «06:55».", "en": "Button worn down to brass. Scratched '06:55' underneath."},
	"dym_035": {"ru": "★ Улика: медный коаксиал 1998 года тянет ответ из Взлётки.", "en": "★ Clue: 1998 coax cable still carries Vzlyotka's knock."},
	"dym_036": {"ru": "Оставляет белёсое пятно, но архивную копию не стирает.", "en": "Leaves a pale spot, never erases your archived log."},
	"dym_037": {"ru": "★ Улика: печать совмещается с современной — «ОДИН ВДОХ».", "en": "★ Clue: old stamp aligns with today's — 'ONE BREATH'."},
	"dym_038": {"ru": "Матовая пробка без бликов — на миг замирает тяга в трубе.", "en": "Matte plug with zero glare — briefly silences the duct."},
	"dym_039": {"ru": "На изнанке след снятой нашивки прежней точки.", "en": "Stitch outline of a removed patch from an earlier shop."},
	"dym_040": {"ru": "★ Улика: свежая царапина с твоим номером смены на обороте.", "en": "★ Clue: fresh scratch with your shift number on the back."},
}

# Package 4 (N5): Localized unlock clues for all 18 notes
const NOTE_UNLOCK_HINTS := {
	"n01": {"ru": "Откроется после первой коробки.", "en": "Unlocks after crate #1."},
	"n02": {"ru": "Откроется к 5-й вскрытой коробке.", "en": "Unlocks by crate #5."},
	"n03": {"ru": "Вскрой первую коробку Партии 2 «ДЫМ-ЛОТО».", "en": "Open your first Batch 2 scratcher."},
	"n04": {"ru": "Накопи 18 Золы через шредер.", "en": "Reach 18 Ash using the shredder."},
	"n05": {"ru": "Переживи первую проверку ККТ.", "en": "Encounter the first KKT audit."},
	"n06": {"ru": "Доступно с Партии 2 «ДЫМ-ЛОТО».", "en": "Unlocks once Batch 2 is open."},
	"n07": {"ru": "Найми первого Пепельного жука.", "en": "Hire your first Ash Beetle."},
	"n08": {"ru": "Вскрой первую коробку Партии 3 (Сургуч).", "en": "Open your first Batch 3 wax pack."},
	"n09": {"ru": "Открой автомат «ДЫМ'ОК-777» (55K оборот).", "en": "Unlock DYM'OK-777 (55K turnover)."},
	"n10": {"ru": "Вскрой Партию 4 (Жестянка).", "en": "Open Batch 4 (Mystery Tin)."},
	"n11": {"ru": "Доступно с Партии 3 (Сургуч).", "en": "Unlocks once Batch 3 is open."},
	"n12": {"ru": "Переживи проверку камеры над кассой.", "en": "Encounter the office CCTV audit."},
	"n13": {"ru": "Открой канал КРСК (2.4M оборот).", "en": "Unlock KRSK duct (2.4M turnover)."},
	"n14": {"ru": "Сделай первую конденсацию в КРСК.", "en": "Perform your first KRSK condense."},
	"n15": {"ru": "Вскрой Партию 5 (Папка).", "en": "Open Batch 5 (Security Folder)."},
	"n16": {"ru": "Подними Короб №001 после ответа Взлётки.", "en": "Raise Crate #001 after Vzlyotka responds."},
	"n17": {"ru": "Доберись до 20M оборота (или 42M + Партия 6).", "en": "Reach 20M turnover (or 42M + Batch 6)."},
	"n18": {"ru": "Прими решение по Коробу №001.", "en": "Make your choice on Crate #001."},
}

# Package 4 (N3): 6 concise milestone story beats shown non-blockingly on Desk
const STORY_BEATS := [
	{"id":"beat_van","title_ru":"23:14 · У КРЫЛЬЦА","title_en":"23:14 · DOORSTEP",
		"ru":"Белая «Газель» без номеров сбросила коробки и ушла в мороз. В накладной одно слово: «переброс».","en":"White plate-less van dumped crates and vanished into frost. Slip reads: 'transfer'."},
	{"id":"beat_floor","title_ru":"00:12 · ПОД ПЛИТКОЙ","title_en":"00:12 · HOT TILE",
		"ru":"На улице −36°C, а шов под ногами тёплый и пахнет виноградом. Дворовый кот свалил в форточку.","en":"It's −36°C outside, yet the floor seam glows warm with grape fog. The cat already bailed."},
	{"id":"beat_shred","title_ru":"01:05 · ПЕРВЫЙ ПОМОЛ","title_en":"01:05 · FIRST SHRED",
		"ru":"Шредер проглотил левый чек — и гул в шахте стал тише. Кажется, эта железяка держит подсобку.","en":"The shredder chewed the stray receipt — and the shaft hum dropped. It keeps this room steady."},
	{"id":"beat_777","title_ru":"02:20 · БЕЗ РОЗЕТКИ","title_en":"02:20 · UNPLUGGED",
		"ru":"Вилка «ДЫМ'ОК-777» валяется на полу, но барабаны ожили от золы. Кто-то оставил записку внутри.","en":"777's plug is resting on the floor, yet the reels wake up on pure ash."},
	{"id":"beat_krsk","title_ru":"03:48 · ОТВЕТ ВЗЛЁТКИ","title_en":"03:48 · VZLYOTKA KNOCK",
		"ru":"Два стука по коаксиалу 1998 года. Красноярск на линии: «Брат, держи клапан — у нас то же самое!»","en":"Two knocks on the 1998 coax. Krasnoyarsk is live: 'Hold the valve — same fog here!'"},
	{"id":"beat_001","title_ru":"05:55 · ПОДЪЁМ №001","title_en":"05:55 · CRATE #001",
		"ru":"Линолеум разошёлся сам. На стол встал самодельный Короб-Кальян 1998. Пора решать, как закрыть ночь.","en":"The linoleum parted. The 1998 Hookah-Crate rests on your mat. Time to end this shift."},
]

static func get_object_reaction(id: String) -> Dictionary:
	return OBJECT_REACTIONS.get(id, {"ru": "", "en": ""})

static func get_note_unlock_hint(id: String) -> Dictionary:
	return NOTE_UNLOCK_HINTS.get(id, {"ru": "", "en": ""})

static func get_story_beat(id: String) -> Dictionary:
	for b in STORY_BEATS:
		if String(b["id"]) == id:
			return b
	return {}

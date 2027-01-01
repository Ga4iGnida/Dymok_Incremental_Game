class_name DataRegistry
extends RefCounted

const GOAL_CLEARANCE := 4_500_000.0
const SLOT_UNLOCK_COST := 18_000.0
const KRSK_UNLOCK_COST := 360_000.0
const SHIFT_DURATION := 75.0

# 6 тиров посылок (откалибровано по CI-симуляции под ~90–120 мин первого прохождения)
const PARCELS := [
	{
		"id": "envelope",
		"tier": 0,
		"name_ru": "Конверт «Ок Опт»",
		"name_en": "Ok Opt Envelope",
		"material": 0,
		"hp": 1,
		"open_pct": 0.72,
		"base_cash": 9.0,
		"base_ash": 2.5,
		"seal_radius": 7,
		"weights": {"safe": 85, "euclid": 13, "keter": 2, "thaumiel": 0, "redacted": 0},
		"note_chance": 0.008,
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
		"base_cash": 18.0,
		"base_ash": 6.0,
		"seal_radius": 6,
		"weights": {"safe": 62, "euclid": 29, "keter": 8, "thaumiel": 1, "redacted": 0},
		"note_chance": 0.011,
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
		"base_cash": 30.0,
		"base_ash": 14.0,
		"seal_radius": 10,
		"weights": {"safe": 42, "euclid": 37, "keter": 16, "thaumiel": 4, "redacted": 1},
		"note_chance": 0.016,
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
		"base_cash": 60.0,
		"base_ash": 34.0,
		"seal_radius": 9,
		"weights": {"safe": 24, "euclid": 38, "keter": 26, "thaumiel": 9, "redacted": 3},
		"note_chance": 0.022,
		"req_node": "tier_4",
		"col_dk": "#2A323A", "col_mid": "#4A5661", "col_lt": "#788692",
		"seal_col": "#A4FF54",
	},
	{
		"id": "redacted_dossier",
		"tier": 4,
		"name_ru": "Досье [УДАЛЕНО]",
		"name_en": "Dossier [REDACTED]",
		"material": 4,
		"hp": 3,
		"open_pct": 0.78,
		"base_cash": 125.0,
		"base_ash": 85.0,
		"seal_radius": 11,
		"weights": {"safe": 10, "euclid": 28, "keter": 35, "thaumiel": 19, "redacted": 8},
		"note_chance": 0.036,
		"req_node": "tier_5",
		"col_dk": "#11151B", "col_mid": "#262E35", "col_lt": "#455059",
		"seal_col": "#E85DB5",
	},
	{
		"id": "vault_001",
		"tier": 5,
		"name_ru": "Кейс SCP-DYM-001",
		"name_en": "Crate SCP-DYM-001",
		"material": 5,
		"hp": 4,
		"open_pct": 0.80,
		"base_cash": 320.0,
		"base_ash": 220.0,
		"seal_radius": 13,
		"weights": {"safe": 0, "euclid": 16, "keter": 34, "thaumiel": 32, "redacted": 18},
		"note_chance": 0.06,
		"req_node": "tier_6",
		"col_dk": "#322C3D", "col_mid": "#564C66", "col_lt": "#867A99",
		"seal_col": "#4FD8E8",
	},
]

# 40 объектов SCP-DYM (18+ без цензуры, пасхалки: Немировича 147, Ок Опт, ККТ, ПГВГВ, Бийск, Дон Жирлионе, Красный 45, КБ)
const OBJECTS := [
	# SAFE (10)
	{"id":"dym_002","code":"SCP-DYM-002","rarity":"safe","icon":"coal","val":1.0,"ash":1.0,
		"name_ru":"Вечный уголь","name_en":"Immortal Coal",
		"desc_ru":"Не тухнет уже четвёртый год. На нём разогревают дошики, сжигают штрафы и однажды подкурили ревизора.","desc_en":"Hasn't died in four years. Used for ramen, burning fines, and once lighting the auditor's tie."},
	{"id":"dym_003","code":"SCP-DYM-003","rarity":"safe","icon":"receipt","val":1.1,"ash":1.2,
		"name_ru":"Чек на -404 ₽","name_en":"Receipt for -404 ₽",
		"desc_ru":"Выбит на ККТ в 03:17. Пытаешься вернуть — касса матом шлёт на Немировича, 147.","desc_en":"Printed at 03:17. Try to refund it and the register curses you back to Nemirovicha 147."},
	{"id":"dym_004","code":"SCP-DYM-004","rarity":"safe","icon":"pod","val":1.0,"ash":0.9,
		"name_ru":"Подик «Сосёт сам»","name_en":"Self-Hitting Pod",
		"desc_ru":"Сам делает затяжки в тишине и вздыхает, как продавец в конце 14-часовой смены.","desc_en":"Takes quiet puffs on its own and sighs like a clerk at hour fourteen of a double shift."},
	{"id":"dym_005","code":"SCP-DYM-005","rarity":"safe","icon":"foil","val":1.2,"ash":1.1,
		"name_ru":"Мятая фольга №7","name_en":"Crumpled Foil #7",
		"desc_ru":"Всегда ровно на одну чашу меньше, чем нужно. Кто её грызёт на складе — [УДАЛЕНО].","desc_en":"Always one bowl short of what you need. Whoever's chewing it in storage is [REDACTED]."},
	{"id":"dym_006","code":"SCP-DYM-006","rarity":"safe","icon":"juice","val":1.1,"ash":1.0,
		"name_ru":"Жижа «Слеза КРСК»","name_en":"KRSK Tear E-Liquid",
		"desc_ru":"Вкус — мокрый асфальт, мандарин и режим «чёрного неба». Заходит лучше, чем ожидалось.","desc_en":"Tastes like wet asphalt, tangerine, and black-sky air alerts. Hits weirdly hard."},
	{"id":"dym_007","code":"SCP-DYM-007","rarity":"safe","icon":"cup","val":0.9,"ash":1.3,
		"name_ru":"Энергос «ПГВГВ»","name_en":"PGVGV Energy Can",
		"desc_ru":"На банке состав стёрт. После глотка хочется вынести стулом дверь и закрыть отчёт.","desc_en":"Ingredients scratched off. One sip makes you want to kick down a door with a chair."},
	{"id":"dym_008","code":"SCP-DYM-008","rarity":"safe","icon":"stamp","val":1.2,"ash":1.4,
		"name_ru":"Печать «ПОХУЙ»","name_en":"'WHATEVER' Stamp",
		"desc_ru":"Ставит синий оттиск на любую претензию, штраф и даже на лоб наглого поставщика.","desc_en":"Stamps solid blue relief onto complaints, fines, and occasionally rude couriers."},
	{"id":"dym_009","code":"SCP-DYM-009","rarity":"safe","icon":"ash","val":1.0,"ash":1.6,
		"name_ru":"Пепельница-вор","name_en":"Thief Ashtray",
		"desc_ru":"Тихо пиздит мелочь со стола и складывает её под прилавок. Вернёт только в полночь.","desc_en":"Quietly steals loose change off the counter and hides it until midnight."},
	{"id":"dym_010","code":"SCP-DYM-010","rarity":"safe","icon":"card","val":1.3,"ash":1.0,
		"name_ru":"Карта «Подгон из КБ»","name_en":"KB Hookup Card",
		"desc_ru":"Пробивает несуществующую скидку 99% на пиво. Охрана смотрит сквозь пальцы.","desc_en":"Rings up a fake 99% beer discount. Security pretends to be legally blind."},
	{"id":"dym_011","code":"SCP-DYM-011","rarity":"safe","icon":"coil","val":1.15,"ash":1.2,
		"name_ru":"Испарик Шрёдингера","name_en":"Schrodinger Coil",
		"desc_ru":"Одновременно сгоревший в ноль и идеальный — пока на него не посмотрит старший смены.","desc_en":"Simultaneously burnt to ash and brand new until the shift lead looks at it."},

	# EUCLID (10)
	{"id":"dym_012","code":"SCP-DYM-012","rarity":"euclid","icon":"tin","val":2.2,"ash":2.0,
		"name_ru":"Банка вкуса «2007»","name_en":"Tin of Flavor '2007'",
		"desc_ru":"Пахнет дешёвым блейзером, аськой и пиздежом под подъездом. Вызывает флешбэки.","desc_en":"Smells like cheap alcopop and bad courtyard choices. Induces violent nostalgia."},
	{"id":"dym_013","code":"SCP-DYM-013","rarity":"euclid","icon":"chair","val":2.4,"ash":2.1,
		"name_ru":"Стул Бийской стали","name_en":"Biysk Steel Chair",
		"desc_ru":"Подпись на ножке: «Т.». Не гнётся, сам поворачивается к тому, кто врёт в накладной.","desc_en":"Signed 'T.' on the leg. Unbendable; pivots toward whoever lied on the manifest."},
	{"id":"dym_014","code":"SCP-DYM-014","rarity":"euclid","icon":"vhs","val":2.1,"ash":2.6,
		"name_ru":"Кассета «Смена 13»","name_en":"VHS 'Shift 13'",
		"desc_ru":"Запись с камеры над кассой. На 02:44 ты сам себе передаёшь коробку из-под прилавка.","desc_en":"Register CCTV tape. At 02:44, you hand yourself a crate from behind the counter."},
	{"id":"dym_015","code":"SCP-DYM-015","rarity":"euclid","icon":"smoke","val":2.3,"ash":2.4,
		"name_ru":"Клубок с Обского","name_en":"Ob River Fog Ball",
		"desc_ru":"Скатывается в шар и обиженно уползает под холодильник, если рядом не курить.","desc_en":"Curls into a sulking ball under the fridge whenever nobody's vaping nearby."},
	{"id":"dym_016","code":"SCP-DYM-016","rarity":"euclid","icon":"box","val":2.5,"ash":2.2,
		"name_ru":"Коробка «Не трогать»","name_en":"'Do Not Open' Box",
		"desc_ru":"Внутри слышно, как кто-то считает тугрики и ругает долбоёбов на опте. Инициалы: «А.».","desc_en":"Someone inside keeps counting tugriki and cursing warehouse idiots. Marked 'A.'."},
	{"id":"dym_017","code":"SCP-DYM-017","rarity":"euclid","icon":"paper","val":2.0,"ash":3.0,
		"name_ru":"Накладная «Красный 45»","name_en":"Invoice 'Red 45'",
		"desc_ru":"Сумма на бумаге всегда 33 087 ₽. Попытка исправить вызывает писк терминала. «Л.».","desc_en":"Total always reverts to 33,087 ₽. Editing it makes the terminal shriek. Signed 'L.'."},
	{"id":"dym_018","code":"SCP-DYM-018","rarity":"euclid","icon":"ticket","val":2.6,"ash":1.9,
		"name_ru":"Фальшивый джекпот","name_en":"Bootleg Jackpot Ticket",
		"desc_ru":"Кричит «ПОБЕДА!» голосом хриплого маршрутчика даже когда там три ёбаных нуля.","desc_en":"Screams 'WINNER!' in a raspy bus-driver voice even on three dead zeros."},
	{"id":"dym_019","code":"SCP-DYM-019","rarity":"euclid","icon":"mask","val":2.2,"ash":2.3,
		"name_ru":"Бейдж «Стажёр»","name_en":"Intern Name Badge",
		"desc_ru":"Имя на нём каждую минуту меняется. Кто наденет — забывает пароль от кассы нахуй.","desc_en":"The name flips every minute. Whoever wears it instantly forgets the register PIN."},
	{"id":"dym_020","code":"SCP-DYM-020","rarity":"euclid","icon":"key","val":2.3,"ash":2.5,
		"name_ru":"Ключ от туалета КРСК","name_en":"KRSK Toilet Key",
		"desc_ru":"Открывает дверь не в туалет, а в подсобку на Немировича, 147. Экономия на РЖД.","desc_en":"Unlocks not the restroom, but the stockroom back in NSK. Beats buying train tickets."},
	{"id":"dym_021","code":"SCP-DYM-021","rarity":"euclid","icon":"beetle","val":2.5,"ash":2.7,
		"name_ru":"Смоляной жук","name_en":"Tar Beetle",
		"desc_ru":"Любит картон, печати и просроченные акцизы. Если накормить — отложит жирный чек.","desc_en":"Eats cardboard, stamps, and expired tax bands. Feed it well and it shits profit."},

	# KETER (9)
	{"id":"dym_022","code":"SCP-DYM-022","rarity":"keter","icon":"skull","val":4.8,"ash":4.5,
		"name_ru":"Жижа «Смерть ККТ»","name_en":"'KKT Killer' Juice",
		"desc_ru":"При открытии касса перезагружается, а на экране 5 секунд горит «ЕБАТЬ ПРИВЕТ».","desc_en":"Opening it reboots the POS and flashes 'HELLO FUCKER' for five full seconds."},
	{"id":"dym_023","code":"SCP-DYM-023","rarity":"keter","icon":"eye","val":5.2,"ash":4.8,
		"name_ru":"Глаз из вытяжки","name_en":"Exhaust Duct Eye",
		"desc_ru":"Моргает строго синхронно с ревизором. Один раз подмигнул и списал недостачу.","desc_en":"Blinks in exact sync with auditors. Once winked and magically erased a shortage."},
	{"id":"dym_024","code":"SCP-DYM-024","rarity":"keter","icon":"hammer","val":5.0,"ash":5.2,
		"name_ru":"Штамп «Дон Жирлионе»","name_en":"Don Zhirlione Stamp",
		"desc_ru":"Бьёт сам по ночам: штраф 5% с любого, кто дышит громко рядом с сейфом. «Р.М.».","desc_en":"Slams by itself at night: fines anyone breathing too loud near the safe. 'R.M.'."},
	{"id":"dym_025","code":"SCP-DYM-025","rarity":"keter","icon":"fire","val":5.5,"ash":4.6,
		"name_ru":"Самозажигалка №66","name_en":"Rogue Lighter #66",
		"desc_ru":"Жжёт всё, кроме бумаги с надписью «отпуск». Обычные объяснительные превращает в пепел.","desc_en":"Torches everything except forms labeled 'vacation'. Turns excuses straight into ash."},
	{"id":"dym_026","code":"SCP-DYM-026","rarity":"keter","icon":"monitor","val":5.1,"ash":5.5,
		"name_ru":"Чек на душу (НДС)","name_en":"Soul Receipt (w/ VAT)",
		"desc_ru":"Вылезает бесконечно, пока не нажмёшь отмену. Подпись покупателя — твоим почерком.","desc_en":"Prints forever until you mash cancel. Buyer signature is deadass your handwriting."},
	{"id":"dym_027","code":"SCP-DYM-027","rarity":"keter","icon":"slot","val":5.8,"ash":5.0,
		"name_ru":"Рычаг «Ещё разик»","name_en":"'One More Pull' Lever",
		"desc_ru":"Оторван от автомата в 2019. Кто возьмётся — тянет воздух и клянётся, что щас отыграет.","desc_en":"Torn off a cabinet in 2019. Anyone gripping it pulls thin air swearing they're due."},
	{"id":"dym_028","code":"SCP-DYM-028","rarity":"keter","icon":"lock","val":5.3,"ash":5.4,
		"name_ru":"Замок с опта","name_en":"Depot Padlock",
		"desc_ru":"Не вскрывается болгаркой, но сам открывается на фразу «Да похуй, спишем на бой».","desc_en":"Grinder-proof, yet pops right open if you say 'fuck it, write it off as breakage'."},
	{"id":"dym_029","code":"SCP-DYM-029","rarity":"keter","icon":"fog","val":5.6,"ash":5.8,
		"name_ru":"Банка «Енисей-0»","name_en":"Can 'Yenisei-0'",
		"desc_ru":"Пар из неё пахнет железом и шёпотом: «Не смотри в подвал филиала на Взлётке».","desc_en":"Mist smells like iron and whispers: 'Stay out of the Vzlyotka branch basement'."},
	{"id":"dym_030","code":"SCP-DYM-030","rarity":"keter","icon":"shred","val":5.4,"ash":6.2,
		"name_ru":"Зуб Шредера-альфа","name_en":"Shredder Alpha Tooth",
		"desc_ru":"Прожёвывает бетон и акты проверки. Один стажёр сунул палец — стал «Старшим» с [УДАЛЕНО].","desc_en":"Chews concrete and inspection reports. An intern poked it and got promoted to [REDACTED]."},

	# THAUMIEL (6)
	{"id":"dym_031","code":"SCP-DYM-031","rarity":"thaumiel","icon":"prism","val":11.0,"ash":10.0,
		"name_ru":"Конденсатор «Туман-1»","name_en":"Mist Condenser #1",
		"desc_ru":"Ловит аномальный дым и разливает по флаконам. Себестоимость ноль, маржа ебейшая.","desc_en":"Bottles anomalous fog straight from the rift. Cost zero, margin completely obscene."},
	{"id":"dym_032","code":"SCP-DYM-032","rarity":"thaumiel","icon":"coin","val":12.5,"ash":9.5,
		"name_ru":"Тугрик-палиндром","name_en":"Palindrome Tugrik",
		"desc_ru":"Кидаешь в шредер — из кассы вылетают две копии. Ревизия рыдает, Фонд молчит.","desc_en":"Feed one to the shredder, two pop out the till. Accounting weeps, HQ pretends not to see."},
	{"id":"dym_033","code":"SCP-DYM-033","rarity":"thaumiel","icon":"filter","val":10.5,"ash":12.0,
		"name_ru":"Фильтр «Циклон-04»","name_en":"Filter 'Cyclone-04'",
		"desc_ru":"Засасывает даже косяки прошлого месяца. Работает тише, чем спящий охранник.","desc_en":"Sucks up even last month's screw-ups. Quieter than a snoring night guard."},
	{"id":"dym_034","code":"SCP-DYM-034","rarity":"thaumiel","icon":"bell","val":11.8,"ash":11.0,
		"name_ru":"Звонок закрытия","name_en":"Closing Bell",
		"desc_ru":"Один удар — все призраки покупателей вежливо сваливают до 23:00.","desc_en":"One ring and every ghost customer politely fucks off before 23:00."},
	{"id":"dym_035","code":"SCP-DYM-035","rarity":"thaumiel","icon":"cable","val":12.0,"ash":12.5,
		"name_ru":"Мост НСК↔КРСК","name_en":"NSK↔KRSK Conduit",
		"desc_ru":"Кусок коаксиала из 1998. Соединяет две кассы на расстоянии 800 км без интернета.","desc_en":"1998 coax cable linking two registers across 800 km with zero internet."},
	{"id":"dym_036","code":"SCP-DYM-036","rarity":"thaumiel","icon":"flask","val":13.0,"ash":11.5,
		"name_ru":"Амнезиак «Мята»","name_en":"Mint Amnestic Aerosol",
		"desc_ru":"Убивает лишнюю память и освежает дыхание. Одобрено Советом O5-«Опт».","desc_en":"Wipes inconvenient memories and freshens breath. Approved by O5-'Opt'."},

	# REDACTED (5) — total 41? Let's keep exactly 40! (10+10+9+6+5 = 40!)
	{"id":"dym_037","code":"SCP-DYM-037","rarity":"redacted","icon":"glitch","val":24.0,"ash":22.0,
		"name_ru":"Прайс от 199█ года","name_en":"199█ Price Sheet",
		"desc_ru":"Все позиции стоят «ОДИН ВДОХ». Внизу печать ещё несуществующего ООО «Дым'ОК».","desc_en":"Every item is priced 'ONE BREATH'. Stamped by an LLC that didn't exist yet."},
	{"id":"dym_038","code":"SCP-DYM-038","rarity":"redacted","icon":"heart","val":28.0,"ash":25.0,
		"name_ru":"Чёрный картридж «0»","name_en":"Black Cartridge '0'",
		"desc_ru":"Залит не глицерином, а тишиной из разлома. Не парь это, дебил. Просто не парь.","desc_en":"Not filled with VG, filled with silence from the rift. Do not vape this, dumbass."},
	{"id":"dym_039","code":"SCP-DYM-039","rarity":"redacted","icon":"crown","val":30.0,"ash":28.0,
		"name_ru":"Кепка Куратора","name_en":"Overseer's Cap",
		"desc_ru":"При надевании в голове слышен голос: «Открой ещё одну точку. Им нужен дым».","desc_en":"Wearing it whispers: 'Open one more shop. They need the smoke.'"},
	{"id":"dym_040","code":"SCP-DYM-040","rarity":"redacted","icon":"portal","val":32.0,"ash":30.0,
		"name_ru":"Дверца от сейфа 147","name_en":"Safe Door #147",
		"desc_ru":"С обратной стороны нацарапано 412 имён. Твоё — уже там, но ещё влажное.","desc_en":"412 names scratched on the back. Yours is already there, still faintly damp."},
	{"id":"dym_001","code":"SCP-DYM-001","rarity":"redacted","icon":"eye_god","val":60.0,"ash":55.0,
		"name_ru":"ДРЕВНИЙ КАЛЬЯН","name_en":"THE ANCIENT HOOKAH",
		"desc_ru":"Источник всего пиздеца под НСК и КРСК. Выдохнул пару городов — и попросил ещё углей.","desc_en":"Source of the entire mess beneath NSK and KRSK. Exhaled two cities and asked for coals."},
]

# 18 секретных протоколов-записок (единая история разлома + пасхалки)
const NOTES := [
	{"id":"n01","title_ru":"ПРОТОКОЛ #01 · ПРИЁМКА","title_en":"LOG #01 · INTAKE",
		"ru":"23:04. Фура с «Ок Опт» приехала без водителя. Двигатель холодный, в кузове 40 коробок и запах горелой мяты. Подписал за всех. Нахуя я вообще сюда устроился.","en":"23:04. Ok Opt truck rolled in with no driver. Cold engine, 40 crates, burnt mint smell. Signed for all of it. Why the hell did I take this job."},
	{"id":"n02","title_ru":"ПРОТОКОЛ #02 · ПОД ПОЛОМ","title_en":"LOG #02 · FLOORBOARD",
		"ru":"На Немировича, 147 плитка в подсобке тёплая даже в -38°C. Из щелей тянет не канализацией, а сладким виноградом и старым бетоном. Кот сбежал через форточку.","en":"At Nemirovicha 147 the stockroom tile stays warm at -38°C. Cracks smell like grape vape and old concrete, not sewage. Shop cat bolted out the window."},
	{"id":"n03","title_ru":"ПРОТОКОЛ #03 · ККТ","title_en":"LOG #03 · REGISTER",
		"ru":"Касса сама выбила Z-отчёт за 2031 год. Выручка — минус четыре миллиона. В графе «кассир» написано: [ДАННЫЕ УДАЛЕНЫ].","en":"Register printed a 2031 Z-report by itself. Revenue: minus four million. Cashier line reads: [DATA EXPUNGED]."},
	{"id":"n04","title_ru":"ПРОТОКОЛ #04 · ШРЕДЕР","title_en":"LOG #04 · SHREDDER",
		"ru":"Чем больше бумаг жрёшь в Дым-Утиль МК-II, тем тише гудит пол. Фонд прислал факс: «Не останавливай. Пепел — ваш единственный допуск».","en":"The more junk you feed Smoke-Shred MK-II, the quieter the floor hums. HQ faxed: 'Do not stop. Ash is your only clearance.'"},
	{"id":"n05","title_ru":"ПРОТОКОЛ #05 · РЕВИЗИЯ Р.М.","title_en":"LOG #05 · AUDIT R.M.",
		"ru":"Старая записка от Р.М.: «Кто сунет золотой чек в шредер — ловит штраф по статье без разговоров. Дон Жирлионе следит даже с того света».","en":"Old memo from R.M.: 'Shred a gold receipt and catch a statutory fine on sight. Don Zhirlione watches even past closing.'"},
	{"id":"n06","title_ru":"ПРОТОКОЛ #06 · ПГВГВ","title_en":"LOG #06 · PGVGV",
		"ru":"Нашли старый договор аренды со штампом «ПГВГВ». На обратной стороне следы четырёх ударов стулом и надпись «Т. была здесь, отстаньте».","en":"Found an old lease stamped 'PGVGV'. Back side has four steel-chair dents and 'T. was here, piss off'."},
	{"id":"n07","title_ru":"ПРОТОКОЛ #07 · ЖУК","title_en":"LOG #07 · BEETLE",
		"ru":"Пепельный жук не насекомое. Это спрессованная пыль из старых накладных, которой надоело лежать. Жрёт фольгу быстрее стажёра и не просит аванс.","en":"Ash Beetle isn't a bug. It's compressed dust from old invoices that got sick of sitting still. Chews foil faster than an intern and asks for zero pay."},
	{"id":"n08","title_ru":"ПРОТОКОЛ #08 · КРАСНОЯРСК","title_en":"LOG #08 · KRSK LINK",
		"ru":"Второй филиал в КРСК откликнулся по кабелю 98-го года. Спрашивают: «У вас тоже из склада фиолетовый туман хуярит?» — «Да, брат, жми клапан».","en":"KRSK branch pinged over the '98 coax. They asked: 'Purple fog blasting out of your depot too?' — 'Yeah bro, hit the valve.'"},
	{"id":"n09","title_ru":"ПРОТОКОЛ #09 · 777","title_en":"LOG #09 · 777",
		"ru":"Автомат «ДЫМ'ОК-777» вообще не подключён к розетке. Ж. проверял вилку трижды. Он всё равно крутится и жрёт чужие надежды.","en":"The DYM'OK-777 cabinet isn't even plugged in. J. checked the cord three times. Still spins and eats hope anyway."},
	{"id":"n10","title_ru":"ПРОТОКОЛ #10 · КРАСНЫЙ 45","title_en":"LOG #10 · RED 45",
		"ru":"Аудит Л. показал: 33 087 ₽ недостачи появляются каждую пятницу ровно в 00:00 и исчезают, когда открываешь банку с жижей №012.","en":"L.'s ledger proved 33,087 ₽ goes missing every Friday at 00:00 and reappears the second you pop Tin #012."},
	{"id":"n11","title_ru":"ПРОТОКОЛ #11 · ПОХУИЗМ","title_en":"LOG #11 · APATHY",
		"ru":"Заметка А.: «Я открыл коробку, оттуда вылез дым и назвал меня по имени. Я закрыл коробку и пошёл спать до 12. Работает лучше экзорцизма».","en":"Note from A.: 'Opened a crate, smoke climbed out and called me by name. Closed crate, slept till noon. Beats exorcism.'"},
	{"id":"n12","title_ru":"ПРОТОКОЛ #12 · ГЛАЗ","title_en":"LOG #12 · THE EYE",
		"ru":"Глаз Куратора — не камера. Просто точка на потолке научилась смотреть, когда кто-то пытается сплюсовать себе лишние Тугрики.","en":"The Overseer Eye isn't a camera. The ceiling just learned to stare whenever someone cooks the tugriki ledger."},
	{"id":"n13","title_ru":"ПРОТОКОЛ #13 · ЗАПАСНОЙ","title_en":"LOG #13 · SPARE",
		"ru":"Надпись на стене под стеллажом «Ок Опт»: «Мы не продаём вейпы. Мы просто выпускаем пар, чтобы город не треснул».","en":"Scratched behind the Ok Opt shelf: 'We don't sell vapes. We vent pressure so the city doesn't crack in half.'"},
	{"id":"n14","title_ru":"ПРОТОКОЛ #14 · ТУМАН","title_en":"LOG #14 · MIST",
		"ru":"Эссенция Тумана из Красноярска пахнет грозой и хвойным лесом. Если капнуть на фольгу — скретч сам слазит со звоном.","en":"KRSK Mist Essence smells like storm air and pine. One drop melts foil right off the ticket."},
	{"id":"n15","title_ru":"ПРОТОКОЛ #15 · РЕМОНТ","title_en":"LOG #15 · REPAIR",
		"ru":"Раньше на этом месте стоял ларёк 90-х, до него — гараж, до него — [УДАЛЕНО]. Всё всегда сгорало, но дым оставался.","en":"A 90s kiosk stood here before us. Before that, a garage. Before that, [REDACTED]. Everything burned; the smoke stayed."},
	{"id":"n16","title_ru":"ПРОТОКОЛ #16 · СЕЙФ 147","title_en":"LOG #16 · SAFE 147",
		"ru":"Кейс SCP-DYM-001 не везли с опта. Его подняли из ямы под Немировича в 2016 и просто накрыли линолеумом.","en":"Crate SCP-DYM-001 never came off a truck. They hauled it from a pit under Nemirovicha in 2016 and slapped linoleum over it."},
	{"id":"n17","title_ru":"ПРОТОКОЛ #17 · УЛЬТИМАТУМ","title_en":"LOG #17 · ORDER",
		"ru":"Совет O5 прислал приказ: при достижении квоты 4 500 000 ₮ выбрать — сжечь память города или вывалить весь архив в открытый эфир.","en":"O5 directive: at 4,500,000 ₮ quota, choose — gas the city's memory or dump the whole archive onto the public web."},
	{"id":"n18","title_ru":"ПРОТОКОЛ #18 · ОТ АВТОРА","title_en":"LOG #18 · FINAL",
		"ru":"Если дочитал до сюда — закрой кассу, отдохни, выпей воды. Дымок всё равно не закроется. Кто-то же должен жать клапан.","en":"If you read this far — lock the till, hydrate, rest up. Dym'Ok never truly closes. Somebody has to hit the valve."},
]

# 48 узлов Дерева Допуска от центра Немировича, 147 (x, y в логических единицах сетки дерева)
# cost_cur: "tugriki" | "ash" | "mist"
# effect keys: radius, power, combo_keep, auto_open, cash_mult, ash_mult, luck, seal_bonus, match3_bonus,
#   shred_speed, shred_cool, shred_jam_bonus, auto_shred, unlock_tier, unlock_slot, unlock_krsk,
#   helper_beetle, helper_intern, helper_cyclone, slot_luck, slot_cost_cut, mist_mult, kp_* (keystones)
const TREE_NODES := [
	# HUB (1)
	{"id":"hub_147","branch":"hub","x":0,"y":0,"req":[],"max_lv":1,"cur":"tugriki","base":0,"grow":1.0,
		"name_ru":"НЕМИРОВИЧА, 147","name_en":"NEMIROVICHA 147","desc_ru":"Точка входа. Касса открыта.","desc_en":"Entry point. Register online.","eff":{}},

	# BRANCH 1: DESK / HANDS (12 nodes, LEFT -x)
	{"id":"d_rad1","branch":"desk","x":-56,"y":0,"req":["hub_147"],"max_lv":5,"cur":"tugriki","base":20,"grow":2.2,
		"name_ru":"Широкий ноготь","name_en":"Wide Thumb","desc_ru":"+1 радиус скретча","desc_en":"+1 scratch radius","eff":{"radius":1.0}},
	{"id":"d_pow1","branch":"desk","x":-56,"y":-44,"req":["hub_147"],"max_lv":4,"cur":"tugriki","base":35,"grow":2.8,
		"name_ru":"Канц. нож","name_en":"Boxcutter","desc_ru":"+1 сила снятия слоя (HP)","desc_en":"+1 scrape power (HP)","eff":{"power":1.0}},
	{"id":"d_combo1","branch":"desk","x":-112,"y":0,"req":["d_rad1"],"max_lv":4,"cur":"tugriki","base":110,"grow":2.4,
		"name_ru":"Не отпускай","name_en":"Hold Rhythm","desc_ru":"+0.4с удержание комбо","desc_en":"+0.4s combo decay","eff":{"combo_keep":0.4}},
	{"id":"tier_2","branch":"desk","x":-112,"y":44,"req":["d_rad1"],"max_lv":1,"cur":"tugriki","base":450,"grow":1.0,
		"name_ru":"ТИР 2: ДЫМ-ЛОТО","name_en":"TIER 2: SCRATCHER","desc_ru":"Открывает фольгу и 3-в-ряд","desc_en":"Unlocks foil & 3-match","eff":{"unlock_tier":1}},
	{"id":"d_cash1","branch":"desk","x":-112,"y":-44,"req":["d_pow1"],"max_lv":5,"cur":"tugriki","base":380,"grow":2.8,
		"name_ru":"Наценка x1.25","name_en":"Markup x1.25","desc_ru":"+25% Тугриков с вскрытия","desc_en":"+25% tugriki payout","eff":{"cash_pct":0.25}},
	{"id":"tier_3","branch":"desk","x":-168,"y":44,"req":["tier_2"],"max_lv":1,"cur":"tugriki","base":4200,"grow":1.0,
		"name_ru":"ТИР 3: СУРГУЧ","name_en":"TIER 3: WAX PACK","desc_ru":"Открывает сургучные пакеты","desc_en":"Unlocks wax packs","eff":{"unlock_tier":2}},
	{"id":"d_seal1","branch":"desk","x":-168,"y":0,"req":["d_combo1"],"max_lv":3,"cur":"ash","base":95,"grow":2.8,
		"name_ru":"Срыв пломбы","name_en":"Seal Ripper","desc_ru":"+25% радиус взрыва пломбы","desc_en":"+25% seal blast radius","eff":{"seal_bonus":0.25}},
	{"id":"d_open1","branch":"desk","x":-168,"y":-44,"req":["d_cash1"],"max_lv":4,"cur":"tugriki","base":2800,"grow":3.0,
		"name_ru":"Быстрый врыв","name_en":"Snap Breach","desc_ru":"-3% порог авто-вскрытия","desc_en":"-3% auto-open threshold","eff":{"open_cut":0.03}},
	{"id":"tier_4","branch":"desk","x":-224,"y":44,"req":["tier_3"],"max_lv":1,"cur":"tugriki","base":28000,"grow":1.0,
		"name_ru":"ТИР 4: ЖЕСТЯНКА","name_en":"TIER 4: JUICE TIN","desc_ru":"Открывает банки «ЖИЖА?»","desc_en":"Unlocks mystery tins","eff":{"unlock_tier":3}},
	{"id":"d_rad2","branch":"desk","x":-224,"y":0,"req":["d_seal1"],"max_lv":4,"cur":"ash","base":420,"grow":3.0,
		"name_ru":"Термошпатель","name_en":"Heat Scraper","desc_ru":"+1.5 радиус и +20% ₮","desc_en":"+1.5 radius & +20% ₮","eff":{"radius":1.5,"cash_pct":0.20}},
	{"id":"tier_5","branch":"desk","x":-280,"y":44,"req":["tier_4"],"max_lv":1,"cur":"tugriki","base":140000,"grow":1.0,
		"name_ru":"ТИР 5: ДОСЬЕ","name_en":"TIER 5: DOSSIER","desc_ru":"Открывает досье [УДАЛЕНО]","desc_en":"Unlocks [REDACTED] files","eff":{"unlock_tier":4}},
	{"id":"d_key","branch":"desk","x":-280,"y":-24,"req":["d_rad2","d_open1"],"max_lv":1,"cur":"ash","base":2800,"grow":1.0,"keystone":true,
		"name_ru":"★ БИЙСКАЯ РУКА","name_en":"★ BIYSK SWIPE","desc_ru":"Скретч ×2 мощь и +40% ₮, комбо чуть короче","desc_en":"2× scrape & +40% ₮, tighter combo","eff":{"kp_biysk":1.0,"cash_pct":0.40}},

	# BRANCH 2: ANOMALIES / LUCK (12 nodes, UP -y)
	{"id":"a_luck1","branch":"anomaly","x":0,"y":-48,"req":["hub_147"],"max_lv":5,"cur":"ash","base":14,"grow":2.3,
		"name_ru":"Везучий нос","name_en":"Lucky Sniffer","desc_ru":"+18% шанс редких классов","desc_en":"+18% rarer drop weight","eff":{"luck":0.18}},
	{"id":"a_dup1","branch":"anomaly","x":56,"y":-48,"req":["hub_147"],"max_lv":4,"cur":"ash","base":22,"grow":2.4,
		"name_ru":"Оценка дублей","name_en":"Dup Appraisal","desc_ru":"+30% Тугриков с дублей","desc_en":"+30% dup tugriki","eff":{"dup_pct":0.30}},
	{"id":"a_m3","branch":"anomaly","x":-56,"y":-92,"req":["a_luck1"],"max_lv":3,"cur":"tugriki","base":320,"grow":2.8,
		"name_ru":"Подкрутка 3-в-ряд","name_en":"Rigged 3-Match","desc_ru":"+12% шанс линии на скретче","desc_en":"+12% scratch match chance","eff":{"match3_chance":0.12}},
	{"id":"a_note1","branch":"anomaly","x":0,"y":-96,"req":["a_luck1"],"max_lv":4,"cur":"ash","base":45,"grow":2.5,
		"name_ru":"Острый глаз","name_en":"Archive Eye","desc_ru":"+0.8% шанс секрет. записки","desc_en":"+0.8% secret note chance","eff":{"note_bonus":0.008}},
	{"id":"a_tok1","branch":"anomaly","x":56,"y":-96,"req":["a_dup1"],"max_lv":4,"cur":"ash","base":65,"grow":2.7,
		"name_ru":"Карман жетонов","name_en":"Token Pocket","desc_ru":"+4% шанс жетона 777 с пака","desc_en":"+4% 777 token per pack","eff":{"token_chance":0.04}},
	{"id":"a_cash2","branch":"anomaly","x":-56,"y":-140,"req":["a_m3"],"max_lv":5,"cur":"tugriki","base":1500,"grow":2.4,
		"name_ru":"Наценка КРСК","name_en":"KRSK Markup","desc_ru":"+30% Тугриков со всех тиров","desc_en":"+30% all tugriki","eff":{"cash_pct":0.30}},
	{"id":"a_luck2","branch":"anomaly","x":0,"y":-144,"req":["a_note1"],"max_lv":5,"cur":"ash","base":160,"grow":2.7,
		"name_ru":"Фольга удачи","name_en":"Lucky Foil","desc_ru":"+28% шанс Евклид+/Кетер+","desc_en":"+28% Euclid/Keter odds","eff":{"luck":0.28}},
	{"id":"a_seal_c","branch":"anomaly","x":56,"y":-144,"req":["a_tok1"],"max_lv":4,"cur":"tugriki","base":2200,"grow":2.6,
		"name_ru":"Золотой сургуч","name_en":"Golden Wax","desc_ru":"+35% бонус за срыв пломбы","desc_en":"+35% seal payout bonus","eff":{"seal_cash":0.35}},
	{"id":"a_class","branch":"anomaly","x":-56,"y":-188,"req":["a_cash2"],"max_lv":3,"cur":"mist","base":12,"grow":2.8,
		"name_ru":"Фантомный допуск","name_en":"Phantom Pass","desc_ru":"+45% шанс [УДАЛЕНО]","desc_en":"+45% [REDACTED] chance","eff":{"luck":0.45}},
	{"id":"tier_6","branch":"anomaly","x":0,"y":-192,"req":["a_luck2"],"max_lv":1,"cur":"tugriki","base":680000,"grow":1.0,
		"name_ru":"ТИР 6: SCP-001","name_en":"TIER 6: SCP-001","desc_ru":"Открывает кейсы №001","desc_en":"Unlocks Crate #001","eff":{"unlock_tier":5}},
	{"id":"a_fine","branch":"anomaly","x":56,"y":-188,"req":["a_seal_c"],"max_lv":3,"cur":"mist","base":24,"grow":2.8,
		"name_ru":"Иммунитет Р.М.","name_en":"R.M. Waiver","desc_ru":"Штрафы аудита -50%","desc_en":"Audit fines -50%","eff":{"fine_cut":0.50}},
	{"id":"a_key","branch":"anomaly","x":0,"y":-240,"req":["a_class","tier_6"],"max_lv":1,"cur":"mist","base":110,"grow":1.0,"keystone":true,
		"name_ru":"★ ТЁМНЫЙ ОПТ","name_en":"★ DARK WHOLESALE","desc_ru":"+80% шанс редких, ×1.5 к доходу с Кетеров+","desc_en":"+80% luck, ×1.5 Keter+ value","eff":{"kp_dark":1.0,"luck":0.80}},

	# BRANCH 3: SHREDDER / SLOT 777 (12 nodes, RIGHT +x)
	{"id":"s_ash1","branch":"shred_slot","x":56,"y":0,"req":["hub_147"],"max_lv":5,"cur":"tugriki","base":28,"grow":2.2,
		"name_ru":"Острые зубцы","name_en":"Sharp Teeth","desc_ru":"+30% Пепла со шредера","desc_en":"+30% shredder ash","eff":{"ash_pct":0.30}},
	{"id":"s_spd1","branch":"shred_slot","x":56,"y":44,"req":["hub_147"],"max_lv":4,"cur":"ash","base":18,"grow":2.4,
		"name_ru":"Турбо-вал","name_en":"Turbo Roller","desc_ru":"+30% скорость помола","desc_en":"+30% shred speed","eff":{"shred_speed":0.30}},
	{"id":"s_cool1","branch":"shred_slot","x":112,"y":44,"req":["s_spd1"],"max_lv":4,"cur":"ash","base":36,"grow":2.5,
		"name_ru":"Обдув углей","name_en":"Coal Fan","desc_ru":"-20% нагрев шредера","desc_en":"-20% shredder heat","eff":{"shred_cool":0.20}},
	{"id":"s_jam1","branch":"shred_slot","x":112,"y":0,"req":["s_ash1"],"max_lv":4,"cur":"ash","base":42,"grow":2.5,
		"name_ru":"Пинок по зажору","name_en":"Jam Kick","desc_ru":"+45% Пепла за прочистку","desc_en":"+45% unjam ash burst","eff":{"jam_bonus":0.45}},
	{"id":"unlock_slot","branch":"shred_slot","x":112,"y":-44,"req":["s_ash1"],"max_lv":1,"cur":"tugriki","base":18000,"grow":1.0,
		"name_ru":"ПОДСОБКА 777","name_en":"BACKROOM 777","desc_ru":"Открывает автомат «ДЫМ'ОК-777»","desc_en":"Unlocks DYM'OK-777 slots","eff":{"unlock_slot":1}},
	{"id":"s_ash2","branch":"shred_slot","x":168,"y":0,"req":["s_jam1"],"max_lv":5,"cur":"tugriki","base":4500,"grow":2.7,
		"name_ru":"Макулатура+","name_en":"Scrap Exam+","desc_ru":"+40% Пепла из всех паков","desc_en":"+40% ash from packs","eff":{"ash_pct":0.40}},
	{"id":"s_auto_jam","branch":"shred_slot","x":168,"y":44,"req":["s_cool1"],"max_lv":3,"cur":"ash","base":320,"grow":2.9,
		"name_ru":"Двойной лоток","name_en":"Twin Chute","desc_ru":"+1 лист за цикл и +25% темп","desc_en":"+1 sheet/cycle & +25% spd","eff":{"shred_batch":1.0,"shred_speed":0.25}},
	{"id":"sl_luck","branch":"shred_slot","x":168,"y":-44,"req":["unlock_slot"],"max_lv":4,"cur":"ash","base":360,"grow":2.8,
		"name_ru":"Подпилка 777","name_en":"Rigged Reels","desc_ru":"+6% шанс баффа/джекпота 777","desc_en":"+6% 777 buff/jackpot odds","eff":{"slot_luck":0.06}},
	{"id":"sl_cost","branch":"shred_slot","x":224,"y":-44,"req":["sl_luck"],"max_lv":4,"cur":"tugriki","base":36000,"grow":2.8,
		"name_ru":"Дешёвый рычаг","name_en":"Cheap Lever","desc_ru":"-10% цена крутки 777","desc_en":"-10% 777 spin cost","eff":{"slot_cost_cut":0.10}},
	{"id":"sl_dur","branch":"shred_slot","x":224,"y":0,"req":["s_ash2"],"max_lv":4,"cur":"ash","base":750,"grow":2.8,
		"name_ru":"Длинный дым","name_en":"Long Veil","desc_ru":"+30% длительность баффов 777","desc_en":"+30% 777 buff duration","eff":{"slot_dur":0.30}},
	{"id":"s_mist_sh","branch":"shred_slot","x":224,"y":44,"req":["s_auto_jam"],"max_lv":3,"cur":"mist","base":20,"grow":2.8,
		"name_ru":"Зольный реактор","name_en":"Ash Reactor","desc_ru":"+50% ✦ и туман со шредера","desc_en":"+50% ✦ & shred mist","eff":{"ash_pct":0.50,"shred_mist":0.3}},
	{"id":"s_key","branch":"shred_slot","x":280,"y":0,"req":["sl_dur","s_mist_sh"],"max_lv":1,"cur":"ash","base":3600,"grow":1.0,"keystone":true,
		"name_ru":"★ ДОН ЖИРЛИОНЕ","name_en":"★ DON ZHIRLIONE","desc_ru":"Зажор даёт ×2.5 Пепла, +12% 777 джекпот","desc_en":"Jams pay 2.5× Ash, +12% 777 luck","eff":{"kp_don":1.0,"jam_bonus":1.5,"slot_luck":0.12}},

	# BRANCH 4: KRSK / HELPERS (11 nodes, DOWN +y -> total 1+12+12+12+11 = 48 nodes!)
	{"id":"h_beetle","branch":"krsk_auto","x":0,"y":48,"req":["hub_147"],"max_lv":5,"cur":"ash","base":20,"grow":2.4,
		"name_ru":"Пепельный Жук","name_en":"Ash Beetle","desc_ru":"Ползает и грызёт маску сам","desc_en":"Crawls & chews the mask","eff":{"beetle":1.0}},
	{"id":"h_intern","branch":"krsk_auto","x":-56,"y":92,"req":["h_beetle"],"max_lv":4,"cur":"tugriki","base":420,"grow":2.8,
		"name_ru":"Рука Стажёра","name_en":"Intern Hand","desc_ru":"Рвёт пломбы и кидает брак","desc_en":"Rips seals & feeds shred","eff":{"intern":1.0}},
	{"id":"h_cyclone","branch":"krsk_auto","x":56,"y":92,"req":["h_beetle"],"max_lv":4,"cur":"ash","base":120,"grow":2.7,
		"name_ru":"Вытяжка ЦИКЛОН","name_en":"CYCLONE-04 Fan","desc_ru":"Охлаждает шредер и тянет дым","desc_en":"Cools shred & clears fog","eff":{"cyclone":1.0}},
	{"id":"h_b_spd","branch":"krsk_auto","x":-56,"y":140,"req":["h_intern"],"max_lv":4,"cur":"ash","base":210,"grow":2.6,
		"name_ru":"Кофе помощникам","name_en":"Helper Espresso","desc_ru":"+30% скорость всех помощников","desc_en":"+30% all helper speed","eff":{"helper_spd":0.30}},
	{"id":"unlock_krsk","branch":"krsk_auto","x":0,"y":96,"req":["h_beetle"],"max_lv":1,"cur":"tugriki","base":360000,"grow":1.0,
		"name_ru":"КАНАЛ КРСК","name_en":"KRSK CONDUIT","desc_ru":"Открывает филиал Красноярск","desc_en":"Unlocks Krasnoyarsk branch","eff":{"unlock_krsk":1}},
	{"id":"k_yield1","branch":"krsk_auto","x":0,"y":144,"req":["unlock_krsk"],"max_lv":5,"cur":"tugriki","base":680000,"grow":2.5,
		"name_ru":"Труба через Обь","name_en":"Siberia Pipe","desc_ru":"+40% добыча Тумана в КРСК","desc_en":"+40% KRSK mist yield","eff":{"mist_pct":0.40}},
	{"id":"k_vent","branch":"krsk_auto","x":56,"y":140,"req":["unlock_krsk","h_cyclone"],"max_lv":4,"cur":"ash","base":720,"grow":2.7,
		"name_ru":"Анти-давление","name_en":"Auto-Baffle","desc_ru":"-20% рост давления КРСК","desc_en":"-20% KRSK pressure gain","eff":{"krsk_slow":0.20}},
	{"id":"k_cross1","branch":"krsk_auto","x":-56,"y":188,"req":["k_yield1","h_b_spd"],"max_lv":4,"cur":"mist","base":16,"grow":2.6,
		"name_ru":"Обмен НСК↔КРСК","name_en":"Cross-City Sync","desc_ru":"+35% ₮ и ✦ от синхрона","desc_en":"+35% ₮ & ✦ synergy","eff":{"cash_pct":0.35,"ash_pct":0.35}},
	{"id":"k_cross2","branch":"krsk_auto","x":56,"y":188,"req":["k_yield1","k_vent"],"max_lv":4,"cur":"mist","base":22,"grow":2.7,
		"name_ru":"Холодный конденсат","name_en":"Cold Condense","desc_ru":"+50% Тумана с ручного сброса","desc_en":"+50% manual condense","eff":{"mist_pct":0.50}},
	{"id":"k_auto_v","branch":"krsk_auto","x":0,"y":192,"req":["k_yield1"],"max_lv":3,"cur":"mist","base":28,"grow":2.8,
		"name_ru":"Авто-клапан КРСК","name_en":"Auto-Valve KRSK","desc_ru":"Сам стравливает на 88%","desc_en":"Auto-vents at 88% pressure","eff":{"krsk_auto":1.0}},
	{"id":"k_key","branch":"krsk_auto","x":0,"y":240,"req":["k_cross1","k_cross2","k_auto_v"],"max_lv":1,"cur":"mist","base":140,"grow":1.0,"keystone":true,
		"name_ru":"★ ЕДИНАЯ СЕТЬ","name_en":"★ UNIFIED CHAIN","desc_ru":"Все помощники ×2, Туман ×1.75","desc_en":"Helpers ×2, Mist ×1.75","eff":{"kp_chain":1.0,"mist_pct":0.75}},
]

# 12 Протоколов (перки 1 из 3 за выживание в Инциденте ОУС)
const PERKS := [
	{"id":"p_nail","name_ru":"Двойной ноготь","name_en":"Twin Thumbnail","desc_ru":"+35% Тугриков с каждого пака","desc_en":"+35% tugriki per pack","eff":{"cash_pct":0.35}},
	{"id":"p_ash","name_ru":"Жадный шредер","name_en":"Greedy Shredder","desc_ru":"+40% Пепла отовсюду","desc_en":"+40% ash everywhere","eff":{"ash_pct":0.40}},
	{"id":"p_luck","name_ru":"Везучий штамп","name_en":"Lucky Stamp","desc_ru":"+30% шанс редких классов","desc_en":"+30% rarer class odds","eff":{"luck":0.30}},
	{"id":"p_coffee","name_ru":"Ночной кофе","name_en":"Shift Espresso","desc_ru":"+1 радиус скретча и +0.5с комбо","desc_en":"+1 radius & +0.5s combo","eff":{"radius":1.0,"combo_keep":0.5}},
	{"id":"p_bugs","name_ru":"Злая моль","name_en":"Rabid Moths","desc_ru":"+50% скорость всех помощников","desc_en":"+50% helper speed","eff":{"helper_spd":0.50}},
	{"id":"p_jam","name_ru":"Скрепочный кайф","name_en":"Clip Euphoria","desc_ru":"+80% Пепла за прочистку зажора","desc_en":"+80% unjam ash bonus","eff":{"jam_bonus":0.80}},
	{"id":"p_cool","name_ru":"Сквозняк подсобки","name_en":"Backroom Draft","desc_ru":"-30% нагрев шредера","desc_en":"-30% shredder heat","eff":{"shred_cool":0.30}},
	{"id":"p_tok","name_ru":"Блат в 777","name_en":"777 Hookup","desc_ru":"+6% шанс жетона 777 + 15% джекпот","desc_en":"+6% token drop & +15% luck","eff":{"token_chance":0.06,"slot_luck":0.15}},
	{"id":"p_mist","name_ru":"Сибирский мороз","name_en":"Siberian Chill","desc_ru":"+45% добыча Тумана в КРСК","desc_en":"+45% KRSK mist yield","eff":{"mist_pct":0.45}},
	{"id":"p_seal","name_ru":"Тяжёлая лапа","name_en":"Heavy Paw","desc_ru":"+40% награда за срыв пломбы","desc_en":"+40% seal burst reward","eff":{"seal_cash":0.40}},
	{"id":"p_m3","name_ru":"Кривой барабан","name_en":"Crooked Foil","desc_ru":"+18% шанс 3-в-ряд на билетах","desc_en":"+18% 3-match chance","eff":{"match3_chance":0.18}},
	{"id":"p_quiet","name_ru":"Похуизм Артёма","name_en":"Total Apathy","desc_ru":"Штрафы аудита -60%, +15% ₮","desc_en":"Audit fines -60%, +15% ₮","eff":{"fine_cut":0.60,"cash_pct":0.15}},
]

# 4 Инцидента ОУС (каждые 3 смены)
const AUDITS := [
	{"id":"smoke_leak","name_ru":"УТЕЧКА ДЫМА","name_en":"SMOKE LEAK","dur":28.0},
	{"id":"kkt_audit","name_ru":"РЕВИЗИЯ ККТ","name_en":"KKT AUDIT","dur":26.0},
	{"id":"clip_jam","name_ru":"СКРЕПОЧНЫЙ ЗАЖОР","name_en":"CLIP JAM","dur":26.0},
	{"id":"curator_eye","name_ru":"ГЛАЗ КУРАТОРА","name_en":"OVERSEER EYE","dur":30.0},
]

# 6 символов автомата ДЫМ'ОК-777
const SLOT_SYMBOLS := [
	{"id":"tugriki","label":"₮","col":"#FFD24D"},
	{"id":"ash","label":"✦","col":"#A4FF54"},
	{"id":"coal","label":"♨","col":"#FF7A2B"},
	{"id":"eye","label":"◎","col":"#E85DB5"},
	{"id":"mist","label":"◌","col":"#4FD8E8"},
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

static func get_note_def(id: String) -> Dictionary:
	for n in NOTES:
		if n["id"] == id:
			return n
	return {}

static func node_cost(def: Dictionary, cur_lv: int) -> float:
	if cur_lv <= 0 and float(def["base"]) == 0.0:
		return 0.0
	return round(float(def["base"]) * pow(float(def["grow"]), float(cur_lv)))

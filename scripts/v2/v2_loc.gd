class_name V2Loc
extends RefCounted

static var lang: String = "ru"

const STRINGS := {
	# Brand & First-Run
	"brand": {"ru": "ДЫМ’ОК", "en": "DYM’OK"},
	"subtitle": {"ru": "Вторая подпись · срез P1", "en": "Second Signature · P1 Slice"},
	"addr_full": {"ru": "Новосибирск · Немировича, 156", "en": "Novosibirsk · Nemirovicha 156"},
	"addr_short": {"ru": "НСК", "en": "NSK"},
	"cash_label": {"ru": "Касса · %s", "en": "Till · %s"},
	"cash_short": {"ru": "%s", "en": "%s"},
	"first_title": {"ru": "Выбери шрифт для смены", "en": "Choose Shift Typography"},
	"first_sub": {"ru": "Оба набора полные (RU/EN, ё, ₽, №). Позже можно сменить в настройках.", "en": "Both sets are complete (RU/EN, ё, ₽, №). Change anytime in Settings."},
	"font_pixel": {"ru": "Пиксельный (Terminus)", "en": "Pixel (Terminus)"},
	"font_smooth": {"ru": "Гладкий (Golos)", "en": "Smooth (Golos)"},
	"sample_head": {"ru": "Касса 3 622 ₽ · Ёж, №017", "en": "Till 3 622 ₽ · Note #017"},
	"sample_body": {"ru": "По акту списали целый рулон. Вернули одну крышку.", "en": "Ledger wrote off a full roll. Returned one bowl cap."},
	"scale_label": {"ru": "Масштаб текста", "en": "Text scale"},
	"first_start": {"ru": "Выбрать и начать", "en": "Apply & Start"},

	# Title
	"title_tag": {"ru": "23:14. Белая «Газель» скинула 39 мест вместо 40 и уехала.", "en": "23:14. White van dropped 39 of 40 crates and drove off."},
	"title_continue": {"ru": "Продолжить смену", "en": "Continue Shift"},
	"title_start": {"ru": "Начать приёмку", "en": "Start Intake"},
	"title_settings": {"ru": "Настройки", "en": "Settings"},
	"title_quit": {"ru": "Выйти", "en": "Quit"},
	"title_last_check": {"ru": "Профиль V2 · Касса: %s · Записей: %d", "en": "V2 Profile · Till: %s · Entries: %d"},
	"title_isolated": {"ru": "Отдельный профиль V2 (сейв RC7 не трогаем)", "en": "Isolated V2 profile (RC7 save untouched)"},

	# Nav & Header
	"nav_desk": {"ru": "Стол", "en": "Desk"},
	"nav_gear": {"ru": "Оснастка", "en": "Gear"},
	"nav_journal": {"ru": "Журнал", "en": "Journal"},
	"nav_settings": {"ru": "Настройки", "en": "Settings"},
	"nav_receipts": {"ru": "Чеки", "en": "Receipts"},
	"nav_more": {"ru": "Ещё", "en": "More"},
	"btn_pause": {"ru": "Пауза", "en": "Pause"},
	"btn_menu": {"ru": "Меню", "en": "Menu"},
	"btn_back": {"ru": "Назад", "en": "Back"},
	"btn_details": {"ru": "Подробнее", "en": "Details"},
	"btn_close": {"ru": "Закрыть", "en": "Close"},

	# Goals
	"goal_005_open": {"ru": "Открой возврат 005 и проверь, что списали", "en": "Open return 005 and check what was written off"},
	"goal_005_post": {"ru": "Оформи возврат 005 · +40 ₽", "en": "Post return 005 · +40 ₽"},
	"goal_buy_clamp": {"ru": "Купи зажим · 40 ₽ из %s", "en": "Buy Clamp · 40 ₽ of %s"},
	"goal_pick_batch": {"ru": "Выбери следующую партию · осталось %d мест", "en": "Pick next batch · %d units left"},
	"goal_open_L": {"ru": "Л · Потяни синий язычок к нужному шву", "en": "L · Pull blue tab to the seam end"},
	"goal_open_C": {"ru": "Ч · Найди дубль продажи на двух чеках", "en": "C · Find the duplicate sale on both receipts"},
	"goal_eval": {"ru": "Проверь находку и назначь расчёт", "en": "Review the item and post the receipt"},
	"goal_reload": {"ru": "Рейс разобран · закажи догрузку +12 мест", "en": "Manifest cleared · order free +12 reload"},

	# Carrier L (Sleeve)
	"l_tab_name": {"ru": "Синий язычок", "en": "Blue pull-tab"},
	"l_end_tut": {"ru": "Конец шва", "en": "Seam end"},
	"l_end_short": {"ru": "Быстрый шов · 120 ₽", "en": "Quick seam · 120 ₽"},
	"l_end_long": {"ru": "Длинный шов (бирка цела) · +80 ₽", "en": "Long seam (keep tag) · +80 ₽"},
	"l_hint_center": {"ru": "Центр не открывает пакет. Потяни синий язычок к краю.", "en": "Center won’t open the sleeve. Pull the blue tab to the seam edge."},
	"l_hint_idle": {"ru": "Выбери синий край, затем второй конец.", "en": "Pick the blue tab, then pick the seam end."},
	"l_hint_grabbed": {"ru": "Теперь выбери конец шва (Enter / клик). Esc — отпустить.", "en": "Now pick the seam end (Enter / click). Esc releases."},
	"l_btn_step_tab": {"ru": "Взять синий язычок", "en": "Grab blue tab"},
	"l_btn_step_short": {"ru": "Снять быстро (120 ₽)", "en": "Quick rip (120 ₽)"},
	"l_btn_step_long": {"ru": "Сохранить бирку (200 ₽)", "en": "Keep tag (200 ₽)"},
	"l_btn_release": {"ru": "Отпустить", "en": "Release"},

	# Carrier C (Receipt 017 — training outside story profile)
	"c_hdr_left": {"ru": "Касса НСК", "en": "NSK Register"},
	"c_hdr_right": {"ru": "Копия · Красный 45", "en": "Copy · Krasny 45"},
	"c_badge_train": {"ru": "Учебная сверка · вне сюжета", "en": "Training check · off-story"},
	"c_btn_diff": {"ru": "Показать несовпадения", "en": "Show mismatch"},
	"c_btn_quick": {"ru": "Быстрый возврат · 120 ₽", "en": "Quick return · 120 ₽"},
	"c_hint_pick": {"ru": "Выбери повторяющуюся строку на обеих лентах.", "en": "Select the duplicate line appearing on both strips."},
	"c_hint_wrong": {"ru": "Эта строка не дубль. Сверь время 03:17 и сумму.", "en": "Not a duplicate. Compare 03:17 and the amount."},
	"c_hint_guide": {"ru": "Подсказка: отмечена строка №017 · 33 087 ₽.", "en": "Hint: highlighted line is #017 · 33 087 ₽."},
	"c_row_1": {"ru": "01:05 · Уголь 1кг · 420 ₽", "en": "01:05 · Coal 1kg · 420 ₽"},
	"c_row_2": {"ru": "02:18 · Мундштуки · 180 ₽", "en": "02:18 · Tips · 180 ₽"},
	"c_row_3": {"ru": "03:17 · №017 · 33 087 ₽", "en": "03:17 · #017 · 33 087 ₽"},
	"c_row_4": {"ru": "04:02 · Жижа Мята · 650 ₽", "en": "04:02 · Mint Juice · 650 ₽"},
	"c_row_r1": {"ru": "01:22 · Щипцы · 390 ₽", "en": "01:22 · Tongs · 390 ₽"},
	"c_row_r2": {"ru": "02:41 · Фольга 10м · 310 ₽", "en": "02:41 · Foil 10m · 310 ₽"},
	"c_row_r4": {"ru": "04:19 · Чаша глина · 590 ₽", "en": "04:19 · Clay bowl · 590 ₽"},

	# Items & Evaluation
	"item_005_title": {"ru": "005 · Мятая фольга №7", "en": "005 · Crumpled Foil #7"},
	"item_005_declared": {"ru": "Заявлено: целый рулон фольги", "en": "Declared: full foil roll"},
	"item_005_found": {"ru": "Нашли: вырезанная крышка на чашку", "en": "Found: punched bowl cap cutout"},
	"item_005_story": {"ru": "«По акту списали целый рулон. Вернули одну крышку».", "en": "“Ledger wrote off a full roll. Returned one bowl cap.”"},
	"item_005_post": {"ru": "Оформить возврат · +40 ₽", "en": "Post return · +40 ₽"},

	"item_clean_title": {"ru": "Расходники · 3 места", "en": "Consumables · 3 units"},
	"item_clean_declared": {"ru": "Заявлено: 3 возврата с витрины", "en": "Declared: 3 display returns"},
	"item_clean_found": {"ru": "Нашли: бирка цела, недостачи нет", "en": "Found: tag intact, no shortage"},
	"item_clean_found_short": {"ru": "Нашли: товар цел, бирка срезана", "en": "Found: goods ok, tag cut"},
	"item_clean_story": {"ru": "Обычная пачка. Без сюрпризов, но зажим берёт её за один проход.", "en": "Routine bundle. No drama; the Clamp handles it cleanly."},

	"item_017_title": {"ru": "017 · Квитанция «Красный 45»", "en": "017 · Krasny 45 Receipt"},
	"item_017_declared": {"ru": "Заявлено: одна закрытая продажа", "en": "Declared: single closed sale"},
	"item_017_found": {"ru": "Нашли: дубль №017 на 33 087 ₽", "en": "Found: duplicate #017 for 33 087 ₽"},
	"item_017_story": {"ru": "Учебная копия. В полной V2 после неё открывается звонок в КРСК.", "en": "Training copy. In full V2 this unlocks the call to KRSK."},

	"post_save_ev": {"ru": "Сохранить улику · +%s", "en": "Save evidence · +%s"},
	"post_quick_ret": {"ru": "Быстро · +%s", "en": "Quick return · +%s"},
	"eval_calc": {"ru": "База: %s · Премия: %s", "en": "Base: %s · Bonus: %s"},
	"eval_no_bonus": {"ru": "Быстрый путь: без доплаты за бирку.", "en": "Quick path: no tag bonus."},
	"eval_saved_ev": {"ru": "Оттиск и объяснение уйдут в журнал.", "en": "Stamp & explanation logged in Journal."},

	# Batch Selection
	"pick_title": {"ru": "Две партии на тележке", "en": "Two Batches on Cart"},
	"pick_sub": {"ru": "Выбери следующую работу. Базовая оплата гарантирована всегда.", "en": "Pick your next job. Base pay is always guaranteed."},
	"batch_a_title": {"ru": "Л · Возврат · 3 места", "en": "L · Return · 3 units"},
	"batch_a_desc": {"ru": "Гарантия: %s\nЦелая бирка: +%s", "en": "Guaranteed: %s\nIntact tag: +%s"},
	"batch_b_title": {"ru": "Ч · Сверка 017 (учебная)", "en": "C · Check 017 (training)"},
	"batch_b_desc": {"ru": "Гарантия: %s\nНайти дубль: +%s", "en": "Guaranteed: %s\nFind dup: +%s"},
	"batch_take": {"ru": "Взять выбранную", "en": "Take Selected"},
	"batch_reload": {"ru": "Заказать догрузку +12 мест (бесплатно)", "en": "Order free +12 reload"},

	# Gear (Clamp / Loupe / Feeder)
	"gear_title": {"ru": "Оснастка смены", "en": "Shift Gear"},
	"gear_sub": {"ru": "Одна валюта — ₽. Покупка сразу появляется на столе.", "en": "Single currency: ₽. Gear mounts directly on the desk."},
	"gear_clamp_name": {"ru": "Зажим", "en": "Clamp"},
	"gear_clamp_desc": {"ru": "Держит край пачки: 3 места за один проход и выбор длинного/короткого шва.", "en": "Holds the bundle edge: 3 units per pass plus quick/keep-tag choice."},
	"gear_clamp_fx": {"ru": "Было: 1 место (40 ₽)\nСтанет: 3 места (120 ₽ / +80 ₽)", "en": "Before: 1 unit (40 ₽)\nAfter: 3 units (120 ₽ / +80 ₽)"},
	"gear_loupe_name": {"ru": "Лупа (Экспертиза)", "en": "Loupe (Inspection)"},
	"gear_loupe_desc": {"ru": "Подсвечивает верную бирку и дубль до начала. +40 ₽ к премии за сверку.", "en": "Highlights safe seam & duplicate upfront. +40 ₽ verification bonus."},
	"gear_loupe_fx": {"ru": "Было: премия +80 ₽\nСтанет: премия +120 ₽ + подсказка", "en": "Before: +80 ₽ bonus\nAfter: +120 ₽ bonus + preview"},
	"gear_feeder_name": {"ru": "Подача (Поток)", "en": "Feeder (Flow)"},
	"gear_feeder_desc": {"ru": "Сменщик сам берёт отдельную чистую тройку (120 ₽ / 6с), не трогая твой груз.", "en": "Shift-mate clears a separate clean 3-pack (120 ₽ / 6s) without touching yours."},
	"gear_feeder_fx": {"ru": "Было: всё вручную\nСтанет: +авто-тройка 120 ₽ / 6с", "en": "Before: manual only\nAfter: +auto 3-pack 120 ₽ / 6s"},
	"gear_owned": {"ru": "Есть", "en": "Owned"},
	"gear_buy_btn": {"ru": "Купить за %s", "en": "Buy for %s"},
	"gear_short": {"ru": "Не хватает %s", "en": "Need %s more"},
	"gear_after_bal": {"ru": "Останется в кассе: %s", "en": "Balance after: %s"},
	"gear_locked_clamp": {"ru": "Сначала купи Зажим (40 ₽)", "en": "Buy Clamp (40 ₽) first"},

	# Shift-mate bar
	"sm_working": {"ru": "Сменщик принимает 3 места · %d%%", "en": "Shift-mate clearing 3 units · %d%%"},
	"sm_idle": {"ru": "Сменщик ждёт свободную тройку", "en": "Shift-mate waiting for clean 3-pack"},
	"sm_paused": {"ru": "Сменщик на паузе", "en": "Shift-mate paused"},
	"sm_done_log": {"ru": "Сменщик принял 3 места · +%s", "en": "Shift-mate cleared 3 units · +%s"},
	"sm_toggle_on": {"ru": "Авто: ВКЛ", "en": "Auto: ON"},
	"sm_toggle_off": {"ru": "Авто: ВЫКЛ", "en": "Auto: OFF"},

	# Journal & Archive
	"j_tab_ledger": {"ru": "Чеки (%d)", "en": "Receipts (%d)"},
	"j_tab_archive": {"ru": "Находки (%d)", "en": "Archive (%d)"},
	"j_empty": {"ru": "Пока пусто.", "en": "Nothing logged yet."},
	"j_ev_saved": {"ru": "Улика сохранена", "en": "Evidence saved"},
	"j_quick": {"ru": "Быстрый возврат", "en": "Quick return"},
	"j_last_line": {"ru": "Последняя запись: %s", "en": "Latest: %s"},
	"j_all_btn": {"ru": "Все чеки", "en": "All receipts"},

	# Pause & Settings
	"pause_title": {"ru": "Пауза", "en": "Paused"},
	"pause_reason_manual": {"ru": "Смена остановлена вручную. Сменщик не работает.", "en": "Paused manually. Shift-mate frozen."},
	"pause_reason_focus": {"ru": "Окно потеряло фокус — стол на паузе.", "en": "Window lost focus — desk paused."},
	"pause_resume": {"ru": "Продолжить", "en": "Resume"},
	"pause_settings": {"ru": "Настройки", "en": "Settings"},
	"pause_title_btn": {"ru": "В меню", "en": "To Title"},
	"set_title": {"ru": "Настройки V2", "en": "V2 Settings"},
	"set_cat_read": {"ru": "Чтение", "en": "Reading"},
	"set_cat_audio": {"ru": "Звук", "en": "Audio"},
	"set_cat_access": {"ru": "Доступность", "en": "Accessibility"},
	"set_cat_save": {"ru": "Сохранения", "en": "Saves"},
	"set_lang": {"ru": "Язык", "en": "Language"},
	"set_font": {"ru": "Шрифт", "en": "Typography"},
	"set_mute": {"ru": "Выключить звук", "en": "Mute all"},
	"set_sfx": {"ru": "Эффекты", "en": "SFX"},
	"set_amb": {"ru": "Помещение", "en": "Room"},
	"set_mus": {"ru": "Музыка", "en": "Music"},
	"set_reduced": {"ru": "Снижение движения", "en": "Reduced motion"},
	"set_contrast": {"ru": "Высокий контраст", "en": "High contrast"},
	"set_save_ok": {"ru": "Профиль V2 сохранён (рев. %d).", "en": "V2 profile saved (rev %d)."},
	"set_save_err": {"ru": "Ошибка записи V2! Изменения не потеряны.", "en": "V2 write failed! Previous save intact."},
	"set_export": {"ru": "Экспорт JSON", "en": "Export JSON"},
	"set_reset": {"ru": "Сбросить смену V2", "en": "Reset V2 Night"},
	"set_reset_confirm": {"ru": "Точно сбросить V2?", "en": "Confirm V2 reset?"},
	"set_web_temp": {"ru": "Внимание: хранилище браузера недоступно — скачайте JSON.", "en": "Warning: browser storage unavailable — export JSON."},
}

static func t(key: String) -> String:
	var e: Dictionary = STRINGS.get(key, {})
	if e.is_empty():
		return key
	return String(e.get(lang, e.get("en", key)))

static func tf(key: String, args: Array) -> String:
	return t(key) % args

static func pick(ru: String, en: String) -> String:
	return ru if lang == "ru" else en

static func set_lang(new_lang: String) -> void:
	lang = "en" if new_lang == "en" else "ru"
	TranslationServer.set_locale(lang)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.dymokSetHtmlLang && window.dymokSetHtmlLang('%s');" % lang)

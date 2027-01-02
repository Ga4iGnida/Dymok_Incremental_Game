class_name V2Loc
extends RefCounted

# DYM'OK V2 P2 Localization — 100% RU/EN key & format-specifier parity, grounded diegetic copy.
static var lang: String = "ru"

const STRINGS := {
	# Brand & Global
	"brand": {"ru": "ДЫМ'ОК", "en": "DYM'OK"},
	"addr_full": {"ru": "Новосибирск · Немировича, 156", "en": "Novosibirsk · Nemirovicha 156"},
	"addr_short": {"ru": "НСК", "en": "NSK"},
	"cash_label": {"ru": "Касса · %s", "en": "Cash · %s"},
	"cash_short": {"ru": "%s", "en": "%s"},
	"manifest_short": {"ru": "Опись: %d", "en": "Left: %d"},
	"tok_short": {"ru": "777: %d", "en": "777: %d"},
	"btn_pause": {"ru": "Пауза", "en": "Pause"},
	"btn_menu": {"ru": "Меню", "en": "Menu"},
	"btn_back": {"ru": "Назад", "en": "Back"},
	"btn_close": {"ru": "Закрыть", "en": "Close"},

	# First Run (Typography Choice)
	"fr_title": {"ru": "ВЫБЕРИТЕ ШРИФТ СМЕНЫ", "en": "CHOOSE SHIFT TYPOGRAPHY"},
	"fr_sub": {"ru": "Можно поменять позже в настройках. Оба шрифта поддерживают RU/EN, ё, ₽ и №.", "en": "Switchable anytime in Settings. Both fonts support RU/EN, ё, ₽ and №."},
	"font_pixel": {"ru": "Пиксельный (Terminus)", "en": "Pixel (Terminus)"},
	"font_smooth": {"ru": "Гладкий (Golos)", "en": "Smooth (Golos)"},
	"sample_head": {"ru": "Касса 3 622 ₽ · Ёж, №017", "en": "Cash 3 622 ₽ · Check #017"},
	"sample_body": {"ru": "По акту списали целый рулон. Вернули одну крышку.", "en": "Ledger wrote off a full roll. Returned one bowl cap."},
	"scale_label": {"ru": "Масштаб текста", "en": "Text Scale"},
	"fr_start": {"ru": "Выбрать и начать", "en": "Select & Start"},

	# Title
	"title_tagline": {"ru": "23:14 · Немировича, 156 · Вторая подпись", "en": "23:14 · Nemirovicha 156 · Second Signature"},
	"title_sub": {"ru": "Белая «Газель» уехала. По накладной 40 мест, на полу 39.", "en": "The white Gazelle left. Manifest lists 40; floor has 39."},
	"title_continue": {"ru": "Продолжить смену", "en": "Continue Shift"},
	"title_start": {"ru": "Начать приёмку", "en": "Start Intake"},
	"title_settings": {"ru": "Настройки", "en": "Settings"},
	"title_last_check": {"ru": "Касса: %s · Записей в журнале: %d", "en": "Cash: %s · Receipts logged: %d"},

	# Nav
	"nav_desk": {"ru": "Стол", "en": "Desk"},
	"nav_orders": {"ru": "Заказы", "en": "Orders"},
	"nav_gear": {"ru": "Оснастка", "en": "Gear"},
	"nav_line": {"ru": "Линия", "en": "Line"},
	"nav_journal": {"ru": "Журнал", "en": "Journal"},
	"nav_receipts": {"ru": "Чеки", "en": "Receipts"},
	"nav_settings": {"ru": "Настройки", "en": "Settings"},
	"nav_more": {"ru": "Ещё", "en": "More"},

	# Goals
	"goal_005_open": {"ru": "Л · Потяни синий край рукава 005 и проверь списание", "en": "L · Pull the cyan edge of sleeve 005 to inspect"},
	"goal_005_post": {"ru": "Оформи возврат 005 и получи первые 40 ₽", "en": "Post 005 return to earn your first 40 ₽"},
	"goal_buy_clamp": {"ru": "Купи Зажим · 40 ₽ из %s — откроет партии по 3 места", "en": "Buy Clamp · 40 ₽ of %s — unlocks 3-unit batches"},
	"goal_pick_batch": {"ru": "Выбери партию с тележки · в описи %d мест", "en": "Pick a batch from the cart · %d units left"},
	"goal_reload": {"ru": "Опись закрыта — закажи бесплатную догрузку +12 мест", "en": "Manifest cleared — order a free +12 reload"},
	"goal_open_L": {"ru": "Л · Короткий шов (120 ₽) или длинный с целой биркой", "en": "L · Short seam (120 ₽) or long seam to keep tag"},
	"goal_open_F": {"ru": "Ф · Сними защитное поле на бирке возврата", "en": "F · Peel the foil window on the return tag"},
	"goal_open_P": {"ru": "П · Сверь половину пломбы и открой защёлки ящика", "en": "P · Match the seal half and unlock crate latches"},
	"goal_open_C": {"ru": "Ч · Найди единственную дублирующуюся строку", "en": "C · Select the sole duplicate line on both strips"},
	"goal_eval": {"ru": "Проверь находку и проведи чек", "en": "Review the finding and post receipt"},

	# Carrier L
	"l_hint_center": {"ru": "Центр не открывает — возьми синий край слева.", "en": "Center won't open — grab the cyan edge on the left."},
	"l_hint_idle": {"ru": "Выбери синий край, затем доведи до шва справа.", "en": "Pick the cyan edge, then pull to the right seam."},
	"l_hint_grabbed": {"ru": "Край захвачен — выбери верхний (улика) или нижний (быстро) шов.", "en": "Edge grabbed — choose upper (evidence) or lower (quick) seam."},
	"l_step_grab": {"ru": "Взять синий край", "en": "Grab cyan edge"},
	"l_step_open": {"ru": "Открыть шов", "en": "Rip seam"},
	"l_step_long": {"ru": "Длинный шов (улика)", "en": "Long seam (evidence)"},
	"l_step_short": {"ru": "Короткий (быстро)", "en": "Short seam (quick)"},
	"l_step_cancel": {"ru": "Отпустить край", "en": "Release edge"},

	# Carrier F (Scratch Tag)
	"f_field_a": {"ru": "Поле А · Код", "en": "Field A · Code"},
	"f_field_b": {"ru": "Поле Б · Время", "en": "Field B · Shift"},
	"f_hint_pick": {"ru": "Открой нужное защитное поле (А или Б). Второе без Копира снимает премию.", "en": "Peel the needed window (A or B). Peeling both without a Copier drops the bonus."},
	"f_peel_a": {"ru": "Открыть поле А", "en": "Peel Field A"},
	"f_peel_b": {"ru": "Открыть поле Б", "en": "Peel Field B"},
	"f_warn_both": {"ru": "Копира нет: второе поле снимет доплату за целую бирку.", "en": "No Copier: peeling the second field drops the intact bonus."},
	"f_copier_safe": {"ru": "Копир готов: можно открыть оба поля без потери премии.", "en": "Copier ready: both fields stay eligible for the bonus."},
	"f_done_btn": {"ru": "К оформлению", "en": "Finish Inspection"},
	"f_hint_found": {"ru": "Нужное поле открыто! Можно сразу оформить с премией.", "en": "Target field revealed! Ready to post with bonus."},
	"f_hint_miss": {"ru": "Здесь только справка. Расхождение — в соседнем поле.", "en": "Routine info only. The discrepancy is in the other field."},

	# Carrier P (Sealed Crate)
	"p_seal_title": {"ru": "Пломба: %s — ?", "en": "Seal: %s — ?"},
	"p_hint_match": {"ru": "Выбери совпадающую половину пломбы. При двойном обжиме сначала сними фото.", "en": "Pick the matching seal half. If re-crimped, shoot a photo first."},
	"p_hint_wrong": {"ru": "Половины не сходятся. Попробуй другой код.", "en": "Seal halves don't match. Try another code."},
	"p_hint_recrimped": {"ru": "След повторного обжима! Сними фото до открытия.", "en": "Re-crimped lead! Take a photo before opening."},
	"p_photo_btn": {"ru": "Снять фото пломбы [P]", "en": "Photo Seal [P]"},
	"p_photo_done": {"ru": "Фото сохранено", "en": "Photo saved"},
	"p_open_btn": {"ru": "Снять защёлки", "en": "Unlock latches"},
	"p_force_btn": {"ru": "Вскрыть без фото (база)", "en": "Open without photo (base)"},

	# Carrier C (Receipt Match)
	"c_btn_diff": {"ru": "Показать несовпадения", "en": "Show mismatch"},
	"c_btn_quick": {"ru": "Быстрый возврат · %s", "en": "Quick return · %s"},
	"c_hint_pick": {"ru": "Выбери единственную повторяющуюся строку на обеих лентах.", "en": "Select the sole duplicate line on both strips."},
	"c_hint_wrong": {"ru": "Эта строка не дубль. Сверь время и сумму.", "en": "Not a duplicate. Compare time and amount."},
	"c_hint_guide": {"ru": "Подсказка: дубль отмечен коралловой рамкой.", "en": "Hint: the duplicate row is highlighted in coral."},

	# Evaluation & Posting
	"post_save_ev": {"ru": "Сохранить улику · +%s", "en": "Save evidence · +%s"},
	"post_quick_ret": {"ru": "Быстро · +%s", "en": "Quick return · +%s"},
	"item_005_post": {"ru": "Оформить возврат · +40 ₽", "en": "Post return · +40 ₽"},
	"eval_calc": {"ru": "База: %s · Премия: %s", "en": "Base: %s · Bonus: %s"},
	"eval_no_bonus": {"ru": "Быстрый путь: только базовая оплата.", "en": "Quick path: base pay only."},
	"eval_saved_ev": {"ru": "Оттиск и запись уйдут в журнал.", "en": "Stamp & note saved to Journal."},
	"eval_compromised": {"ru": "Открыты оба поля без Копира — премия снята.", "en": "Both fields peeled without Copier — bonus waived."},
	"eval_no_photo": {"ru": "Пломба не сфотографирована — только база.", "en": "Seal not photographed — base pay only."},

	# Batch Selection & Reload
	"pick_title": {"ru": "Партии на тележке", "en": "Batches on Cart"},
	"pick_sub": {"ru": "Выбери следующий груз. База 40 ₽ за место гарантирована.", "en": "Pick your next batch. Base 40 ₽/unit is guaranteed."},
	"batch_line_fmt": {"ru": "%s · %d шт · %s", "en": "%s · %d u · %s"},
	"batch_bonus_fmt": {"ru": "Сверка: +%s", "en": "Bonus: +%s"},
	"batch_clean_tag": {"ru": "Обычная (для линии)", "en": "Clean (line-safe)"},
	"batch_tray_tag": {"ru": "Из лотка исключений", "en": "From exception tray"},
	"batch_take": {"ru": "Взять партию", "en": "Take Batch"},
	"reload_title": {"ru": "Опись принята — догрузка +12 мест", "en": "Manifest cleared — reload +12 units"},
	"reload_sub": {"ru": "Бесплатно. Выбери уклон следующей машины:", "en": "Free. Pick the next van's mix:"},
	"reload_showcase": {"ru": "Витрина (больше Л)", "en": "Showcase (more L)"},
	"reload_returns": {"ru": "Возвраты (Ф / П)", "en": "Returns (F / P)"},
	"reload_archive": {"ru": "Архив (чеки Ч)", "en": "Archive (C checks)"},

	# Gear (1 root + 3 shelves)
	"gear_title": {"ru": "Оснастка смены", "en": "Shift Gear"},
	"gear_sub": {"ru": "Единая валюта — ₽. Купленное сразу появляется на столе.", "en": "Single currency: ₽. Purchased gear mounts right on the desk."},
	"shelf_root": {"ru": "База", "en": "Base"},
	"shelf_inspection": {"ru": "Экспертиза", "en": "Inspection"},
	"shelf_flow": {"ru": "Поток", "en": "Flow"},
	"shelf_link": {"ru": "Связь", "en": "Link"},
	"gear_owned": {"ru": "Есть", "en": "Owned"},
	"gear_buy_btn": {"ru": "Купить за %s", "en": "Buy for %s"},
	"gear_short": {"ru": "Не хватает %s", "en": "Need %s more"},
	"gear_after_bal": {"ru": "Остаток после покупки: %s", "en": "Balance after: %s"},
	"gear_req_017": {"ru": "Сначала сверь 017", "en": "Verify 017 first"},
	"gear_req_fmt": {"ru": "Нужен модуль: %s", "en": "Requires: %s"},

	"gear_clamp_name": {"ru": "Зажим", "en": "Clamp"},
	"gear_clamp_desc": {"ru": "Держит край пачки: партии по 3 места и выбор длинного/короткого шва.", "en": "Holds the bundle edge: 3-unit batches plus keep-tag seam choice."},
	"gear_clamp_fx": {"ru": "Было: 1 место (40 ₽)\nСтанет: 3 места (120 ₽ / +80 ₽)", "en": "Before: 1 unit (40 ₽)\nAfter: 3 units (120 ₽ / +80 ₽)"},

	"gear_loupe_name": {"ru": "Лупа", "en": "Loupe"},
	"gear_loupe_desc": {"ru": "Подсвечивает риск потери бирки и повышает премию за сверку.", "en": "Highlights safe seam/window upfront and boosts check bonus."},
	"gear_loupe_fx": {"ru": "Было: премия +80 ₽\nСтанет: премия +120 ₽ + подсказка", "en": "Before: +80 ₽ bonus\nAfter: +120 ₽ bonus + preview"},

	"gear_copier_name": {"ru": "Копир", "en": "Copier"},
	"gear_copier_desc": {"ru": "Снимает оттиск поля: можно открыть оба поля бирки Ф без потери премии.", "en": "Saves a tag impression: open both F windows without losing bonus."},
	"gear_copier_fx": {"ru": "Было: 2-е поле Ф снимает премию\nСтанет: оба поля безопасны (+40 ₽)", "en": "Before: 2nd F field drops bonus\nAfter: both fields safe (+40 ₽)"},

	"gear_stand_name": {"ru": "Стенд", "en": "Stand"},
	"gear_stand_desc": {"ru": "Стационарный свет и упор: +40 ₽ к премии на всех ручных проверках.", "en": "Mounted lamp & jig: +40 ₽ bonus on every manual verification."},
	"gear_stand_fx": {"ru": "Было: база +120 ₽\nСтанет: база +160 ₽ за улику", "en": "Before: +120 ₽ bonus\nAfter: +160 ₽ evidence bonus"},

	"gear_feeder_name": {"ru": "Подача", "en": "Feeder"},
	"gear_feeder_desc": {"ru": "Сменщик сам берёт обычные чистые тройки из описи. На исключениях — пауза.", "en": "Shift-mate clears clean 3-packs from manifest. Pauses on disputes."},
	"gear_feeder_fx": {"ru": "Было: всё вручную\nСтанет: авто 3 места / 8с", "en": "Before: manual only\nAfter: auto 3 units / 8s"},

	"gear_cart_name": {"ru": "Тележка", "en": "Cart"},
	"gear_cart_desc": {"ru": "Сменщик берёт до 6 обычных мест (2 чистые тройки) за один проход.", "en": "Shift-mate clears up to 6 clean units (2 packs) per pass."},
	"gear_cart_fx": {"ru": "Было: 3 места за проход\nСтанет: до 6 мест за проход", "en": "Before: 3 units / pass\nAfter: up to 6 units / pass"},

	"gear_splitter_name": {"ru": "Разделитель", "en": "Splitter"},
	"gear_splitter_desc": {"ru": "Откладывает спорные грузы в лоток и не останавливает чистый поток.", "en": "Moves disputes to the tray so clean packs keep flowing."},
	"gear_splitter_fx": {"ru": "Было: пауза на исключении\nСтанет: обход в лоток (до 3)", "en": "Before: stops on dispute\nAfter: bypasses into tray (max 3)"},

	"gear_frame_name": {"ru": "Рамка связи", "en": "Link Frame"},
	"gear_frame_desc": {"ru": "Держит обе копии чека ровно и открывает ветку «Связь».", "en": "Aligns dual receipt copies and unlocks the Link shelf."},
	"gear_frame_fx": {"ru": "Было: сверка от руки\nСтанет: +40 ₽ за чеки Ч", "en": "Before: freehand match\nAfter: +40 ₽ on C checks"},

	"gear_return_run_name": {"ru": "Обратный рейс", "en": "Return Run"},
	"gear_return_run_desc": {"ru": "Добавляет +3 чистых места к каждой догрузке и +60 ₽ за заказ «Архив».", "en": "Adds +3 clean units per reload and +60 ₽ on Archive orders."},
	"gear_return_run_fx": {"ru": "Было: +12 / +160 ₽\nСтанет: +15 мест / +220 ₽ Архив", "en": "Before: +12 / +160 ₽\nAfter: +15 units / +220 ₽ Archive"},

	"gear_dispatcher_name": {"ru": "Диспетчер", "en": "Dispatcher"},
	"gear_dispatcher_desc": {"ru": "Показывает 3-й слот выбора на тележке и ускоряет линию на 25%.", "en": "Shows a 3rd cart choice and trims line pass time by 25%."},
	"gear_dispatcher_fx": {"ru": "Было: 2 партии / 8с\nСтанет: 3 партии / 6с", "en": "Before: 2 choices / 8s\nAfter: 3 choices / 6s"},

	# Orders & 777 Tokens
	"ord_title": {"ru": "Заказы смены", "en": "Shift Orders"},
	"ord_sub": {"ru": "Один активный заказ. Смена заказа бесплатна и сохраняет улики.", "en": "One active order. Swapping is free and keeps all evidence."},
	"ord_active_hdr": {"ru": "Активный заказ · +%s", "en": "Active Order · +%s"},
	"ord_offers_hdr": {"ru": "Альтернативы (замена бесплатно)", "en": "Alternatives (free swap)"},
	"ord_swap_btn": {"ru": "Взять этот", "en": "Switch"},
	"ord_go_desk": {"ru": "К столу", "en": "To Desk"},
	"ord_done_toast": {"ru": "Заказ закрыт · +%s", "en": "Order closed · +%s"},
	"ord_tok_hdr": {"ru": "Жетоны 777 · %d шт.", "en": "777 Tokens · %d"},
	"ord_tok_desc": {"ru": "1 жетон выпадает за каждые 2 закрытых заказа (%d / 2). За ₽ не продаются.", "en": "1 token drops every 2 closed orders (%d / 2). Not sold for rubles."},
	"ord_tok_locked": {"ru": "После 2 закрытых заказов откроются жетоны отключённого автомата 777 (%d / 2).", "en": "Close 2 orders to unlock tokens from the unplugged 777 machine (%d / 2)."},
	"ord_mini_fmt": {"ru": "Заказ: %s", "en": "Order: %s"},

	# Line, Exception Tray & Shredder
	"line_title": {"ru": "Линия и шредер", "en": "Line & Shredder"},
	"line_flow_hdr": {"ru": "Входящие → Сменщик → Чек → Пустая тара", "en": "Inbox → Shift-mate → Receipt → Empty Carton"},
	"line_rule_auto": {"ru": "Правило: чистые Л — автоматически", "en": "Rule: clean L packs — auto"},
	"line_rule_off": {"ru": "Правило: линия на паузе", "en": "Rule: line paused"},
	"line_no_feeder": {"ru": "Купи «Подачу» в Оснастке (240 ₽), чтобы запустить сменщика.", "en": "Buy Feeder in Gear (240 ₽) to enable automation."},
	"line_queue_hdr": {"ru": "Прогноз по ближайшим партиям", "en": "Next Queued Forecast"},
	"line_fc_take": {"ru": "Примет линия", "en": "Line will clear"},
	"line_fc_tray": {"ru": "Отложит в лоток", "en": "Pause / send to tray"},
	"line_fc_bypass": {"ru": "В лоток (обойдёт разделитель)", "en": "To tray (bypassed)"},
	"line_tray_hdr": {"ru": "Лоток исключений (%d / 3)", "en": "Exception Tray (%d / 3)"},
	"line_tray_empty": {"ru": "Спорных коробок нет.", "en": "No deferred disputes."},
	"line_take_tray": {"ru": "Взять на стол", "en": "Pull to Desk"},
	"line_shred_hdr": {"ru": "Шредер тары · пустых коробок: %d", "en": "Carton Shredder · empties: %d"},
	"line_shred_sub": {"ru": "Режет только уже проведённые коробки. Иногда в шве есть потерянная метка (+20 ₽).", "en": "Shreds only posted empties. Seams sometimes hold a missed mark (+20 ₽)."},
	"line_shred_inspect": {"ru": "Осмотреть швы (1 шт)", "en": "Inspect seam (1 box)"},
	"line_shred_clear": {"ru": "В утиль (всё)", "en": "Shred all"},
	"line_shred_empty": {"ru": "Лоток тары пуст.", "en": "Carton tray is empty."},
	"line_shred_found": {"ru": "Найдена скрытая метка · +20 ₽", "en": "Missed mark recovered · +20 ₽"},
	"line_shred_cleared": {"ru": "Утилизировано коробок: %d", "en": "Boxes shredded: %d"},

	# Shift-mate status
	"sm_working": {"ru": "Линия: %d шт · %d%%", "en": "Line: %d u · %d%%"},
	"sm_idle": {"ru": "Линия ждёт чистую Л", "en": "Line waits for clean L"},
	"sm_paused": {"ru": "Линия на паузе", "en": "Line paused"},
	"sm_blocked_exception": {"ru": "Пауза: исключение впереди", "en": "Paused: dispute ahead"},
	"sm_tray_full": {"ru": "Пауза: лоток полон (3/3)", "en": "Paused: tray full (3/3)"},
	"sm_done_log": {"ru": "Линия приняла %d шт · +%s", "en": "Line cleared %d u · +%s"},
	"sm_toggle_on": {"ru": "Авто: ВКЛ", "en": "Auto: ON"},
	"sm_toggle_off": {"ru": "Авто: ВЫКЛ", "en": "Auto: OFF"},

	# Journal
	"j_tab_ledger": {"ru": "Чеки (%d)", "en": "Receipts (%d)"},
	"j_tab_archive": {"ru": "Находки (%d)", "en": "Archive (%d)"},
	"j_tab_notes": {"ru": "Записи (%d)", "en": "Notes (%d)"},
	"j_empty": {"ru": "Пока пусто.", "en": "Nothing logged yet."},
	"j_ev_saved": {"ru": "Улика сохранена", "en": "Evidence saved"},
	"j_quick": {"ru": "Быстрый возврат", "en": "Quick return"},
	"j_all_btn": {"ru": "Все чеки", "en": "All receipts"},

	# Pause & Compact Settings
	"pause_title": {"ru": "Пауза", "en": "Paused"},
	"pause_reason_manual": {"ru": "Смена остановлена вручную. Линия не двигается.", "en": "Paused manually. Line is frozen."},
	"pause_reason_focus": {"ru": "Окно потеряло фокус — смена на паузе.", "en": "Window lost focus — shift paused."},
	"pause_resume": {"ru": "Продолжить", "en": "Resume"},
	"pause_settings": {"ru": "Настройки", "en": "Settings"},
	"pause_title_btn": {"ru": "В меню", "en": "To Title"},
	"set_title": {"ru": "Настройки", "en": "Settings"},
	"set_cat_read": {"ru": "Чтение", "en": "Reading"},
	"set_cat_controls": {"ru": "Управление", "en": "Controls"},
	"set_cat_audio": {"ru": "Звук", "en": "Audio"},
	"set_cat_access": {"ru": "Доступность", "en": "Accessibility"},
	"set_cat_save": {"ru": "Сохранение", "en": "Save"},
	"set_lang": {"ru": "Язык", "en": "Language"},
	"set_font": {"ru": "Шрифт", "en": "Typography"},
	"set_ctrl_desc": {"ru": "Tab / Shift+Tab — переход между зонами.\nСтрелки — выбор шва, поля, пломбы или строки.\nEnter / Пробел — захват и подтверждение.\nP — фото пломбы до вскрытия.\nEsc — отпустить предмет, затем пауза.", "en": "Tab / Shift+Tab — move between areas.\nArrows — choose seam, field, seal, or row.\nEnter / Space — grab and confirm.\nP — photograph seal before opening.\nEsc — release item, then pause."},
	"set_mute": {"ru": "Выключить звук", "en": "Mute all"},
	"set_sfx": {"ru": "Эффекты", "en": "SFX"},
	"set_amb": {"ru": "Помещение", "en": "Room"},
	"set_mus": {"ru": "Музыка", "en": "Music"},
	"set_reduced": {"ru": "Снижение движения", "en": "Reduced motion"},
	"set_contrast": {"ru": "Высокий контраст", "en": "High contrast"},
	"set_export": {"ru": "Экспорт JSON", "en": "Export JSON"},
	"set_reset": {"ru": "Начать смену заново", "en": "Restart Shift"},
	"set_reset_confirm": {"ru": "Точно сбросить? Нажми ещё раз", "en": "Confirm reset? Click again"},
	"set_save_ok": {"ru": "Смена сохранена (рев. %d).", "en": "Shift saved (rev. %d)."},
	"set_save_err": {"ru": "Ошибка записи — прежнее состояние сохранено.", "en": "Write failed — previous state preserved."},
}

static func t(key: String) -> String:
	var e: Dictionary = STRINGS.get(key, {})
	if e.is_empty():
		return key
	return String(e.get(lang, e.get("ru", key)))

static func tf(key: String, args: Array) -> String:
	var tmpl: String = t(key)
	if args.is_empty():
		return tmpl
	return tmpl % args

static func pick(ru_txt: String, en_txt: String) -> String:
	return en_txt if lang == "en" else ru_txt

static func set_lang(new_lang: String) -> void:
	lang = "en" if new_lang == "en" else "ru"
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.dymokSetHtmlLang && window.dymokSetHtmlLang('%s');" % lang)

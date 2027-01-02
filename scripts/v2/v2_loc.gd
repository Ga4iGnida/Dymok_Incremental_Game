class_name V2Loc
extends RefCounted

# DYM'OK V2 P2b Localization — 100% RU/EN key & format-specifier parity, grounded diegetic copy.
static var lang: String = "ru"

const STRINGS := {
	# Brand & Global
	"brand": {"ru": "ДЫМ'ОК", "en": "DYM'OK"},
	"addr_full": {"ru": "Новосибирск · Немировича, 156", "en": "Novosibirsk · Nemirovicha 156"},
	"addr_short": {"ru": "НСК", "en": "NSK"},
	"cash_label": {"ru": "Касса · %s", "en": "Cash · %s"},
	"cash_short": {"ru": "%s", "en": "%s"},
	"case_short": {"ru": "Дело: %d/40", "en": "Case: %d/40"},
	"btn_pause": {"ru": "Пауза", "en": "Pause"},
	"btn_menu": {"ru": "Меню", "en": "Menu"},
	"btn_back": {"ru": "Назад", "en": "Back"},

	# First Run & Title
	"fr_title": {"ru": "ВЫБЕРИТЕ ШРИФТ СМЕНЫ", "en": "CHOOSE SHIFT TYPOGRAPHY"},
	"fr_sub": {"ru": "Можно поменять в настройках. Оба шрифта поддерживают RU/EN, ё, ₽ и №.", "en": "Switchable anytime in Settings. Both fonts support RU/EN, ё, ₽ and №."},
	"font_pixel": {"ru": "Пиксельный (Terminus)", "en": "Pixel (Terminus)"},
	"font_smooth": {"ru": "Гладкий (Golos)", "en": "Smooth (Golos)"},
	"sample_head": {"ru": "Касса 3 622 ₽ · Ёж, №017", "en": "Cash 3 622 ₽ · Check #017"},
	"sample_body": {"ru": "По акту списали целый рулон. Вернули одну крышку.", "en": "Ledger wrote off a full roll. Returned one bowl cap."},
	"scale_label": {"ru": "Масштаб текста", "en": "Text Scale"},
	"fr_start": {"ru": "Выбрать и начать", "en": "Select & Start"},
	"title_tagline": {"ru": "23:14 · Немировича, 156 · Вторая подпись", "en": "23:14 · Nemirovicha 156 · Second Signature"},
	"title_sub": {"ru": "Белая «Газель» уехала. На столе первый возврат и полка поставщика.", "en": "The white Gazelle left. First return and supplier shelf are ready."},
	"title_continue": {"ru": "Продолжить смену", "en": "Continue Shift"},
	"title_start": {"ru": "Начать приёмку", "en": "Start Intake"},
	"title_settings": {"ru": "Настройки", "en": "Settings"},
	"title_last_check": {"ru": "Касса: %s · Находок в деле: %d / 40", "en": "Cash: %s · Case finds: %d / 40"},

	# Minimal Bottom Nav (NO Receipt Ledger!)
	"nav_desk": {"ru": "Стол", "en": "Desk"},
	"nav_gear": {"ru": "Оснастка", "en": "Gear"},
	"nav_case": {"ru": "Дело 39/40", "en": "Case 39/40"},
	"nav_case_short": {"ru": "Дело", "en": "Case"},
	"nav_settings": {"ru": "Настройки", "en": "Settings"},
	"nav_more": {"ru": "Ещё", "en": "More"},

	# Goals
	"goal_005_open": {"ru": "Потяни синий край рукава 005 на столе и проверь списание", "en": "Pull the cyan edge of sleeve 005 on the mat to inspect"},
	"goal_005_sell": {"ru": "Продай 005, чтобы получить стартовые 60 ₽", "en": "Sell 005 to collect your starting 60 ₽"},
	"goal_buy_first": {"ru": "Купи возвраты на полке справа (1 / 5 / 10 / Max)", "en": "Buy packs on the supplier shelf (1 / 5 / 10 / Max)"},
	"goal_pick_stack": {"ru": "Кликни стопку слева на столе или докупи ещё пачек", "en": "Click a stack on the left tray or buy more packs"},
	"goal_open_L": {"ru": "Л · Верхний шов (+20% чисто) · нижний (быстро, риск надрыва)", "en": "L · Upper seam (+20% clean) · lower (quick, tear risk)"},
	"goal_open_F": {"ru": "Ф · Сотри защитную зону прямо на бирке (избегай ловушки)", "en": "F · Scratch a foil zone right on the card (avoid trap)"},
	"goal_open_P": {"ru": "П · Сверь пломбу ОДНИМ выбором (ошибка = реальный убыток)", "en": "P · Match seal in ONE final pick (miss = real loss)"},
	"goal_open_C": {"ru": "Ч · Найди дубль на ленте ОДНИМ выбором (ошибка = штраф)", "en": "C · Pick the duplicate row in ONE shot (miss = penalty)"},
	"goal_eval": {"ru": "Проверь результат и забери выручку", "en": "Review payout and collect"},

	# Pack Categories (readable names, zero EV jargon!)
	"cat_L_name": {"ru": "Крафт-возвраты", "en": "Kraft Returns"},
	"cat_F_name": {"ru": "Бирки-скретч", "en": "Foil Scratch Tags"},
	"cat_P_name": {"ru": "Пломб. ящики", "en": "Sealed Crates"},
	"cat_C_name": {"ru": "Кассовые ленты", "en": "Register Rolls"},
	"shelf_title": {"ru": "Полка поставщика", "en": "Supplier Shelf"},
	"shelf_unit_price": {"ru": "%s / шт", "en": "%s / ea"},
	"shelf_lv_bonus": {"ru": "Ур.%d · %d/%d XP · бонус +%d%%", "en": "Lv.%d · %d/%d XP · +%d%% bonus"},
	"shelf_avg_range": {"ru": "Средняя: ~%s · от %s до %s", "en": "Avg: ~%s · %s to %s"},
	"shelf_counts": {"ru": "На столе: %d/%d · В аппарате: %d", "en": "Desk: %d/%d · Auto: %d"},
	"shelf_buy_1": {"ru": "Купить 1 (%s)", "en": "Buy 1 (%s)"},
	"shelf_buy_1_short": {"ru": "1 (%s)", "en": "1 (%s)"},
	"shelf_buy_max": {"ru": "Макс (%d)", "en": "Max (%d)"},
	"shelf_buy_max_0": {"ru": "Макс", "en": "Max"},
	"shelf_locked_fmt": {"ru": "Откроется: %s Ур.%d или %s", "en": "Unlocks: %s Lv.%d or %s"},
	"shelf_to_auto": {"ru": "→ Аппарат (%d, 85%%)", "en": "→ Auto (%d, 85%%)"},
	"auto_queue_lbl": {"ru": "Очередь: %d", "en": "Queue: %d"},
	"auto_status_run": {"ru": "Аппарат: %d%% · в очереди %d", "en": "Auto: %d%% · queued %d"},
	"auto_status_idle": {"ru": "Аппарат готов · очередь %d", "en": "Auto idle · queued %d"},
	"auto_status_off": {"ru": "Аппарат на паузе (%d)", "en": "Auto paused (%d)"},
	"auto_story_saved": {"ru": "Особая находка отложена на стол!", "en": "Story find set aside on desk!"},
	"rescue_btn": {"ru": "Аварийный пакет (+30 ₽, 0 XP)", "en": "Rescue sleeve (+30 ₽, 0 XP)"},
	"rescue_desc": {"ru": "Касса пуста и стопок нет. Возьми разовую подработку без редкостей.", "en": "No cash or stacks left. Take one basic sleeve to recover."},

	# Desk Hints (NO gesture-clone buttons!)
	"hint_L_center": {"ru": "Центр не открывает — тяни синий край слева.", "en": "Center won't open — grab the cyan edge on the left."},
	"hint_L_grab": {"ru": "Тяни к верхнему (+20% чисто) или нижнему (риск) шву. KB: ↑/↓ + Enter.", "en": "Pull to upper (+20% clean) or lower (risk) seam. KB: ↑/↓ + Enter."},
	"hint_F_play": {"ru": "Кликни зону на бирке (или ←/→ + Space). Вторая без Копира = штраф.", "en": "Click a zone (or ←/→ + Space). 2nd zone without Copier = penalty."},
	"hint_F_target": {"ru": "Попадание! Нажми Enter на бирке или кнопку «Забрать», чтобы оценить.", "en": "Target hit! Press Enter on card or button below to evaluate."},
	"hint_F_trap": {"ru": "Ловушка! Покрытие повреждено (−45%).", "en": "Trap hit! Coating damaged (−45%)."},
	"hint_F_neutral": {"ru": "Пусто. Открой другую зону или завершай осмотр.", "en": "Neutral. Scratch another zone or finish inspection."},
	"hint_F_finish": {"ru": "Завершить осмотр", "en": "Finish Inspection"},
	"hint_P_play": {"ru": "Выбери ОДНУ половину пломбы (клик или ←/→ + Enter). Ошибка ломает пломбу!", "en": "Pick ONE seal half (click or ←/→ + Enter). Wrong pick snaps the seal!"},
	"hint_P_photo": {"ru": "Сначала сними фото [P], если пломба переобжата.", "en": "Shoot photo [P] first if seal is re-crimped."},
	"hint_P_done": {"ru": "Фото сохранено", "en": "Photo saved"},
	"hint_P_photo_btn": {"ru": "Фото пломбы [P]", "en": "Photo Seal [P]"},
	"hint_C_play": {"ru": "Выбери единственную повторяющуюся строку. Ошибка = −60% штраф!", "en": "Select the sole duplicate row. Wrong pick = −60% penalty!"},

	# Evaluation & Profit/Loss Feedback
	"eval_cost_line": {"ru": "Закупка: %s · Выручка: %s", "en": "Cost: %s · Payout: %s"},
	"eval_profit_line": {"ru": "ПРИБЫЛЬ: +%s (+%d XP)", "en": "PROFIT: +%s (+%d XP)"},
	"eval_loss_line": {"ru": "УБЫТОК: %s (+%d XP)", "en": "LOSS: %s (+%d XP)"},
	"eval_mistake_tag": {"ru": "Ошибка при вскрытии — стоимость срезана!", "en": "Opening mistake — value slashed!"},
	"eval_torn_tag": {"ru": "Резкий рывок порвал бирку (−40%)!", "en": "Rough rip tore the tag (−40%)!"},
	"eval_sell_btn": {"ru": "Забрать · +%s", "en": "Collect · +%s"},
	"lv_up_toast": {"ru": "%s выросла до Lv.%d!", "en": "%s reached Lv.%d!"},
	"pop_profit": {"ru": "+%s (профит +%s)", "en": "+%s (net +%s)"},
	"pop_loss": {"ru": "+%s (убыток %s)", "en": "+%s (loss %s)"},

	# Gear (7 clear upgrades)
	"gear_title": {"ru": "Оснастка стола", "en": "Desk Gear"},
	"gear_sub": {"ru": "Каждая покупка меняет сам стол и экономику вскрытия.", "en": "Every upgrade mounts on the desk and shifts pack economics."},
	"gear_owned": {"ru": "Есть", "en": "Owned"},
	"gear_buy_btn": {"ru": "Купить за %s", "en": "Buy for %s"},
	"gear_short": {"ru": "Не хватает %s", "en": "Need %s more"},
	"gear_req_fmt": {"ru": "Сначала купи: %s", "en": "Requires: %s"},
	"gear_after_bal": {"ru": "Остаток: %s", "en": "After: %s"},
	"gear_clamp_name": {"ru": "Зажим", "en": "Clamp"},
	"gear_clamp_desc": {"ru": "Фиксирует край рукава Л: аккуратный шов даёт +35% вместо +20%.", "en": "Holds L sleeve edge: clean seam pays +35% instead of +20%."},
	"gear_auto_opener_name": {"ru": "Аппарат (Авто)", "en": "Auto-Opener"},
	"gear_auto_opener_desc": {"ru": "Встаёт на стол справа. Сам вскрывает очередь (4с/шт, 85% цены), откладывая сюжетные находки.", "en": "Mounts on the right bay. Auto-opens queue (4s/pack, 85% pay), sets story finds aside."},
	"gear_auto_speed_name": {"ru": "Ускоритель привода", "en": "Drive Boost"},
	"gear_auto_speed_desc": {"ru": "Разгоняет Аппарат до 2с/шт и поднимает отдачу до 92%.", "en": "Boosts Auto-Opener to 2s/pack and 92% payout."},
	"gear_rack_name": {"ru": "Стеллаж стопок", "en": "Stack Rack"},
	"gear_rack_desc": {"ru": "Увеличивает вместимость каждой стопки на столе с 25 до 60.", "en": "Expands each desk stack capacity from 25 to 60."},
	"gear_loupe_name": {"ru": "Лупа", "en": "Loupe"},
	"gear_loupe_desc": {"ru": "+8% к шансу редкой находки и мягкая подсветка верной зоны.", "en": "+8% rare chance and subtle clue glint on F/P/C."},
	"gear_copier_name": {"ru": "Копир", "en": "Copier"},
	"gear_copier_desc": {"ru": "Снимает штраф за вторую зону бирки Ф и добавляет +20% к чистому вскрытию.", "en": "Removes 2nd F-zone penalty and adds +20% tag bonus."},
	"gear_seal_kit_name": {"ru": "Набор пломбира", "en": "Seal Kit"},
	"gear_seal_kit_desc": {"ru": "Смягчает штраф ошибки на П/Ч до −30% и даёт +20% за идеальную сверку.", "en": "Cushions P/C mistake penalty to −30% and adds +20% on perfect match."},

	# Case 39/40 Collection
	"case_title": {"ru": "Дело 39/40 · Особые находки", "en": "Case 39/40 · Story Finds"},
	"case_sub": {"ru": "Редкие сюжетные предметы выпадают из стопок по ходу работы (без лимита на обычные пачки).", "en": "Unique story items drop from packs naturally (regular stacks are unlimited)."},
	"case_empty": {"ru": "Пока собрана только первая находка.", "en": "No story finds logged yet."},

	# Pause & Compact Settings
	"pause_title": {"ru": "Пауза", "en": "Paused"},
	"pause_reason_manual": {"ru": "Смена остановлена вручную. Аппарат не работает.", "en": "Paused manually. Auto-Opener frozen."},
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
	"set_ctrl_desc": {"ru": "Л · Потяни синий край (или Enter → ↑/↓ → Enter).\nФ · Кликни зону на бирке (или ←/→ → Space).\nП · Сверь пломбу ОДНИМ выбором ([P] — фото).\nЧ · Выбери дубль на ленте ОДНИМ выбором.\nEsc · Отпустить край, затем пауза.", "en": "L · Pull cyan edge (or Enter → ↑/↓ → Enter).\nF · Click foil zone (or ←/→ → Space).\nP · Match seal in ONE pick ([P] — photo).\nC · Pick duplicate row in ONE shot.\nEsc · Release grip, then pause."},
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

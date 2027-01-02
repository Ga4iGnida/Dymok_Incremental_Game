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
	"nav_krsk": {"ru": "КРСК", "en": "KRSK"},
	"nav_777": {"ru": "777", "en": "777"},
	"nav_gear": {"ru": "Оснастка", "en": "Gear"},
	"nav_gear_short": {"ru": "Вещи", "en": "Gear"},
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
	"goal_open_K": {"ru": "К · Открой защёлки, поверни вставку и выбери номер корпуса", "en": "K · Unclip latches, rotate insert, pick housing mark"},
	"goal_open_S": {"ru": "С · Повтори стук (• / —) и укажи точку-владельца (!)", "en": "S · Match knock code (• / —) and pick owning branch (!)"},
	"goal_eval": {"ru": "Проверь результат и забери выручку", "en": "Review payout and collect"},

	# Pack Categories (readable names, zero EV jargon!)
	"cat_L_name": {"ru": "Крафт-возвраты", "en": "Kraft Returns"},
	"cat_F_name": {"ru": "Бирки-скретч", "en": "Foil Scratch Tags"},
	"cat_P_name": {"ru": "Пломб. ящики", "en": "Sealed Crates"},
	"cat_C_name": {"ru": "Кассовые ленты", "en": "Register Rolls"},
	"cat_K_name": {"ru": "Кофры техники", "en": "Tech Cases"},
	"cat_S_name": {"ru": "Переброс НСК-КРСК", "en": "NSK-KRSK Link"},
	"shelf_title": {"ru": "Полка поставщика", "en": "Supplier Shelf"},
	"shelf_unit_price": {"ru": "%s / шт", "en": "%s / ea"},
	"shelf_lv_bonus": {"ru": "Ур.%d · %d/%d XP · бонус +%d%%", "en": "Lv.%d · %d/%d XP · +%d%% bonus"},
	"shelf_avg_range": {"ru": "Средняя: ~%s · от %s до %s", "en": "Avg: ~%s · %s to %s"},
	"shelf_counts": {"ru": "На столе: %d/%d · В аппарате: %d", "en": "Desk: %d/%d · Auto: %d"},
	"shelf_buy_1": {"ru": "Купить 1 (%s)", "en": "Buy 1 (%s)"},
	"shelf_buy_1_short": {"ru": "1 (%s)", "en": "1 (%s)"},
	"shelf_buy_max": {"ru": "Макс (%d)", "en": "Max (%d)"},
	"shelf_buy_max_0": {"ru": "Макс", "en": "Max"},
	"shelf_preview_default": {"ru": "5 шт = %s · 10 шт = %s", "en": "5 = %s · 10 = %s"},
	"shelf_preview_exact": {"ru": "К оплате: %d шт = %s", "en": "Total: %d × %s"},
	"shelf_locked_fmt": {"ru": "Откроется: %s Ур.%d или %s", "en": "Unlocks: %s Lv.%d or %s"},
	"shelf_locked_krsk": {"ru": "Откроется после сверки 017 в КРСК", "en": "Unlocks after verifying 017 in KRSK"},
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
	"hint_K_play": {"ru": "1) Щёлкни обе защёлки. 2) Поверни вставку ровно вверх (0°). 3) Выбери ОДИН номер корпуса!", "en": "1) Open both latches. 2) Rotate insert upright (0°). 3) Pick ONE housing mark!"},
	"hint_K_rotate": {"ru": "Повернуть (%d°)", "en": "Rotate (%d°)"},
	"hint_K_aligned": {"ru": "Ровно 0°!", "en": "Aligned 0°!"},
	"hint_S_play": {"ru": "Набей код стука (• / —) и выбери город с меткой (!). Ошибка = штраф!", "en": "Tap knock code (• / —) and pick city tagged (!). Wrong pick = penalty!"},
	"hint_S_short": {"ru": "Короткий [•]", "en": "Short [•]"},
	"hint_S_long": {"ru": "Длинный [—]", "en": "Long [—]"},
	"hint_S_reset": {"ru": "Сброс", "en": "Clear"},
	"hint_S_owner_nsk": {"ru": "НСК", "en": "NSK"},
	"hint_S_owner_krsk": {"ru": "КРСК", "en": "KRSK"},
	"voucher_badge": {"ru": "Купоны 777: Прогноз %d · 2× %d", "en": "777 Vouchers: Peek %d · 2× %d"},

	# KRSK Station & Story (Дело №40)
	"krsk_title": {"ru": "Красноярск · Взлётка", "en": "Krasnoyarsk · Vzletka"},
	"krsk_sub": {"ru": "Вторая точка. Сверка 017, переброс пачек (+35%), свидетель и синхрон люка 040.", "en": "Second branch. Verify 017, dispatch packs (+35%), witness & hatch 040 sync."},
	"krsk_unlocked_toast": {"ru": "Открыт канал КРСК (Взлётка)! Найден дубль 017.", "en": "KRSK (Vzletka) channel unlocked! Duplicate 017 found."},
	"krsk_verified_toast": {"ru": "Дубль 017 подтверждён (+180 ₽). Открыта категория С!", "en": "Duplicate 017 verified (+180 ₽). Category S unlocked!"},
	"krsk_verify_btn": {"ru": "Сверить дубль 017 (+180 ₽)", "en": "Verify Duplicate 017 (+180 ₽)"},
	"krsk_verify_wait": {"ru": "Найди квитанцию 017 в кассовых лентах (Ч), чтобы открыть связь.", "en": "Find receipt 017 in Register Rolls (C) to open the link."},
	"krsk_verify_done": {"ru": "Сверка 017 пройдена · 33 087 ₽ подтверждены в обеих кассах.", "en": "017 verified · 33 087 ₽ confirmed on both registers."},
	"krsk_witness_title": {"ru": "Выбери свидетеля смены", "en": "Choose Shift Witness"},
	"krsk_witness_L": {"ru": "Позвать Л. (подпись на чеке)", "en": "Call L. (register signer)"},
	"krsk_witness_T": {"ru": "Позвать Т. (ремонтник, метка на стуле)", "en": "Call T. (stool-stamp tech)"},
	"krsk_witness_set_L": {"ru": "Свидетель: Л. (знает вторую подпись)", "en": "Witness: L. (knows second signature)"},
	"krsk_witness_set_T": {"ru": "Свидетель: Т. (держит ключи люка)", "en": "Witness: T. (holds hatch wrench)"},
	"krsk_dispatch_title": {"ru": "Переброс на Взлётку (+35%%, %d/3)", "en": "Dispatch to Vzletka (+35%%, %d/3)"},
	"krsk_dispatch_empty": {"ru": "Нет пачек на столе или жди 2 ручных вскрытия (+1 рейс).", "en": "No desk packs or complete 2 manual opens (+1 run)."},
	"krsk_dispatch_btn": {"ru": "%s (+~%s)", "en": "%s (+~%s)"},
	"krsk_hatch_title": {"ru": "Люк №156 и короб 001", "en": "Hatch #156 & Crate 001"},
	"krsk_hatch_lock": {"ru": "Нужны: свидетель + улики 023 (К), 035 и 037 (С).", "en": "Requires: witness + clues 023 (K), 035 & 037 (S)."},
	"krsk_hatch_prompt": {"ru": "Стук из коаксиала 035: • — (короткий, потом длинный). Введено: %s", "en": "Coax 035 knock: • — (short, then long). Entered: %s"},
	"krsk_hatch_bad": {"ru": "Неверный ритм — попробуй • —.", "en": "Wrong rhythm — try • —."},
	"krsk_lift_btn": {"ru": "Поднять короб 001 вдвоём", "en": "Lift Crate 001 Together"},
	"krsk_end_prompt": {"ru": "Короб 001 на прилавке. Решай исход смены:", "en": "Crate 001 is on the counter. Decide the night:"},
	"krsk_end_a_btn": {"ru": "Финал A · Заварить и списать", "en": "Ending A · Weld & Write Off"},
	"krsk_end_b_btn": {"ru": "Финал B · Оставить под камерой", "en": "Ending B · Keep On Camera"},
	"krsk_clues_line": {"ru": "Опорные улики: %d / 8", "en": "Core clues: %d / 8"},

	# Optional 777 Machine (in-game tokens only!)
	"slot_title": {"ru": "Автомат 777 (необязательно)", "en": "777 Cabinet (Optional)"},
	"slot_badge": {"ru": "Только игровые жетоны · Не нужно для финала", "en": "In-game tokens only · Not required for endings"},
	"slot_balance": {"ru": "Жетоны: %d", "en": "Tokens: %d"},
	"slot_earn_hint": {"ru": "Как получить: +1 за каждый Lv-up категории и за 8 пачек (%d/8).", "en": "Earned: +1 per category Lv-up and every 8 packs (%d/8)."},
	"slot_token_earned": {"ru": "+1 жетон 777 за смену!", "en": "+1 777 token earned!"},
	"slot_forecast_btn": {"ru": "Прогноз (1 жетон · 3 пачки +25% редкость)", "en": "Forecast (1 token · +25% rare next 3 packs)"},
	"slot_spin_btn": {"ru": "Крутить 777 (1 жетон)", "en": "Pull 777 (1 token)"},
	"slot_odds": {"ru": "Исходы прокрутки (по 1/3): 7-7-7 = купон 2× · +-+-+ = бесплатная пачка · ×-·-× = пусто (потеря жетона).", "en": "Pull odds (1/3 each): 7-7-7 = 2× voucher · +-+-+ = bonus pack · ×-·-× = bust (token lost)."},
	"slot_res_none": {"ru": "Выбери прогноз или рычаг. Покупка жетонов за рубли отключена.", "en": "Choose forecast or pull. Buying tokens with rubles is disabled."},
	"slot_res_forecast": {"ru": "Активирован прогноз на 3 следующих вскрытия (+25% редкость).", "en": "Forecast active for next 3 manual opens (+25% rare)."},
	"slot_res_double": {"ru": "7-7-7! Купон 2× выручки на следующую пачку.", "en": "7-7-7! 2× payout voucher on your next pack."},
	"slot_res_bonus_pack": {"ru": "+-+-+! Бесплатная пачка добавлена на стол.", "en": "+-+-+! Bonus pack stacked on your desk."},
	"slot_res_bust": {"ru": "Пустой ход (×-·-×). Жетон сгорел.", "en": "Bust pull (×-·-×). Token spent with no prize."},
	"slot_no_tokens": {"ru": "Нет жетонов. Открой пачки или апни уровень категории.", "en": "No tokens left. Open packs or level up a category."},

	# Case 39/40 extras & Endings A/B
	"case_source_fmt": {"ru": "Источник: %s", "en": "Source: %s"},
	"case_replay_a": {"ru": "Повтор финала A", "en": "Replay Ending A"},
	"case_replay_b": {"ru": "Повтор финала B", "en": "Replay Ending B"},
	"end_a_title": {"ru": "ФИНАЛ A · ЗАВАРИТЬ И СПИСАТЬ", "en": "ENDING A · WELD & WRITE OFF"},
	"end_b_title": {"ru": "ФИНАЛ B · ОСТАВИТЬ ПОД КАМЕРОЙ", "en": "ENDING B · KEEP ON CAMERA"},
	"end_replay_tag": {"ru": "[ПОВТОР ИЗ ДЕЛА · БЕЗ НАГРАД]", "en": "[ARCHIVE REPLAY · NO AWARDS]"},
	"end_a_body_L": {"ru": "К рассвету Л. привёз сварку и закрыл люк №156 тремя заплатами. Дубль 017 прошёл как техутрата.\n\nСиний пар всё ещё тянется из шва, но у кассы снова тихо. Вторая подпись осталась только на обороте акта.", "en": "By dawn L. brought a welder and patched hatch #156 with three plates. Duplicate 017 closed as shrinkage.\n\nBlue vapor still curls from the seam, yet the register is quiet. The second signature lives only on the back of the act."},
	"end_a_body_T": {"ru": "К рассвету Т. прихватил люк №156 стальными уголками и сбил пломбу. На накладной расписались обе точки.\n\nПайка гудит в трубе под полом, но утренняя смена войдёт в чистую подсобку без лишних вопросов.", "en": "By dawn T. bolted steel brackets over hatch #156 and clipped the old seal. Both branches signed the sheet.\n\nThe pipe still hums beneath the grate, yet the morning shift walks into a clean backroom with no questions."},
	"end_b_body_L": {"ru": "Короб 001 стоит на прилавке под камерой на штативе. Л. вытянул длинную ленту и не стал прятать вторую подпись.\n\nУ окна собирается утренняя очередь. На этот раз запись 03:17 увидят все, а не только ночная смена.", "en": "Crate 001 sits on the counter beneath the tripod camera. L. pulled the long receipt roll and left both signatures visible.\n\nA morning crowd gathers outside the frosted window. This time the 03:17 tape belongs to everyone."},
	"end_b_body_T": {"ru": "Короб 001 стоит открыто на прилавке. Т. проверил объектив и оставил коаксиал НСК-КРСК подключённым к кассе.\n\nЗа окном с рассветом собираются люди. Две точки больше не списывают пропажи втихую.", "en": "Crate 001 stands openly on the counter. T. checked the lens and kept the NSK-KRSK coax live on the register.\n\nBy sunrise people pause outside the window. Neither branch writes off missing stock in secret again."},
	"end_stats_fmt": {"ru": "Касса: %s · Улики: %d/8 · Свидетель: %s · 777: %d", "en": "Cash: %s · Clues: %d/8 · Witness: %s · 777: %d"},
	"end_stay_btn": {"ru": "Остаться за столом", "en": "Stay at Desk"},
	"end_menu_btn": {"ru": "В меню", "en": "To Title"},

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

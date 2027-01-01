class_name Loc
extends RefCounted

static var lang: String = "ru"

const STRINGS := {
	"game_title": {"ru": "ДЫМ'ОК: НОЧНАЯ ПРИЁМКА", "en": "DYM'OK: NIGHT INTAKE"},
	"game_subtitle": {"ru": "НЕМИРОВИЧА, 156 · НСК — КРСК · 18+", "en": "NEMIROVICHA 156 · NSK — KRSK · 18+"},
	"title_flavor": {"ru": "В 23:14 белая «Газель» скинула коробки с припиской «переброс из КРСК».\nПод фольгой и сажей — какая-то местная чертовщина. Вскрывай, крути 777, жми клапан.", "en": "At 23:14 a ghost cargo van dumped crates marked 'transfer from KRSK'.\nWeird local crap hides under the foil. Scratch, spin 777, vent the shaft."},
	"btn_start": {"ru": "ОТКРЫТЬ ПРИЁМКУ", "en": "START SHIFT"},
	"btn_continue": {"ru": "ПРОДОЛЖИТЬ", "en": "CONTINUE"},
	"btn_new_shift_plus": {"ru": "НОВАЯ РЕВИЗИЯ+", "en": "FRESH AUDIT+"},

	# Tabs
	"tab_desk": {"ru": "ПРИЁМ", "en": "DESK"},
	"tab_777": {"ru": "777", "en": "777"},
	"tab_krsk": {"ru": "КРСК", "en": "KRSK"},
	"tab_tree": {"ru": "СХЕМА", "en": "TREE"},
	"tab_catalog": {"ru": "ОПИСЬ", "en": "LOGS"},
	"tab_settings": {"ru": "ОПЦ", "en": "OPT"},

	# HUD
	"hud_shift": {"ru": "СМ.%d", "en": "SH.%d"},
	"hud_clearance": {"ru": "УР.%d", "en": "LV.%d"},
	"hud_goal": {"ru": "ПЛАН 001", "en": "GOAL 001"},
	"hud_combo": {"ru": "x%.1f", "en": "x%.1f"},
	"hud_locked": {"ru": "ЗАКРЫТО", "en": "LOCKED"},
	"hud_open_at": {"ru": "НУЖНО: %s", "en": "REQ: %s"},

	# Desk & Shredder
	"desk_header": {"ru": "НСК · НЕМИРОВИЧА, 156", "en": "NSK · NEMIROVICHA 156"},
	"desk_hint": {"ru": "СДИРАЙ ОБЁРТКУ [ЛКМ]", "en": "SCRATCH WRAP [LMB]"},
	"desk_next": {"ru": "СЛЕД:", "en": "NEXT:"},
	"desk_match3": {"ru": "3 В РЯД! x2.25!", "en": "3-MATCH! x2.25!"},
	"desk_seal": {"ru": "ПЛОМБА СОРВАНА!", "en": "SEAL RIPPED!"},
	"desk_stamp": {"ru": "ШТАМП [SPACE]", "en": "STAMP [SPACE]"},
	"desk_smoke_hint": {"ru": "МАШИ КУРСОРОМ — СГОНИ ДЫМ!", "en": "WAVE CURSOR — CLEAR SMOKE!"},
	"desk_vault_ready": {"ru": "КОРОБ №001 ВСПЛЫЛ В ПОДВАЛЕ!", "en": "CRATE #001 SURFACED!"},
	"desk_open_vault": {"ru": "ВСКРЫТЬ №001", "en": "OPEN #001"},
	"desk_finish_shift": {"ru": "СДАТЬ КАССУ", "en": "CLOSE SHIFT"},
	"shred_title": {"ru": "ДЫМ-УТИЛЬ МК-II", "en": "SMOKE-SHRED MK-II"},
	"shred_feed": {"ru": "В ШРЕДЕР (%d)", "en": "FEED (%d)"},
	"shred_queue": {"ru": "МАКУЛАТ: %d", "en": "SCRAP: %d"},
	"shred_heat": {"ru": "ЖАР", "en": "HEAT"},
	"shred_jam": {"ru": "ЗАЖОР! ЖМИ [%d]", "en": "JAM! SLAM [%d]"},
	"shred_unjammed": {"ru": "ПРОБИТО! +%d♦", "en": "CLEARED! +%d♦"},
	"shred_auto_on": {"ru": "АВТО: ВКЛ", "en": "AUTO: ON"},
	"shred_auto_off": {"ru": "АВТО: ВЫКЛ", "en": "AUTO: OFF"},
	"shred_empty": {"ru": "ПУСТО", "en": "EMPTY"},
	"tier_label": {"ru": "ПАРТИЯ %d", "en": "BATCH %d"},
	"tier_next_hint": {"ru": "СЛЕДУЮЩАЯ В СХЕМЕ", "en": "UNLOCK IN TREE"},
	"btn_tier_prev": {"ru": "<", "en": "<"},
	"btn_tier_next": {"ru": ">", "en": ">"},

	# Original Dym'Ok Categories
	"class_safe": {"ru": "БЫТОВУХА", "en": "MUNDANE"},
	"class_euclid": {"ru": "С БРАЧКОМ", "en": "DEFECTIVE"},
	"class_keter": {"ru": "ЧЕРТОВЩИНА", "en": "HAUNTED"},
	"class_thaumiel": {"ru": "СТАРЫЙ ПРИВОЗ", "en": "OLD STOCK"},
	"class_redacted": {"ru": "ЗАПРЕЩЁНКА", "en": "BOOTLEG"},
	"new_entry": {"ru": "НОВОЕ!", "en": "NEW!"},
	"note_found": {"ru": "ЗАПИСКА #%d!", "en": "NOTE #%d!"},
	"dup_to_shred": {"ru": "ДУБЛЬ → ШРЕДЕР", "en": "DUP → SHREDDER"},
	"token_drop": {"ru": "+1 ЖЕТОН 777!", "en": "+1 TOKEN 777!"},
	"gold_receipt_warn": {"ru": "НЕ ШРЕДЬ ЗОЛОТОЙ ЧЕК!", "en": "DON'T SHRED GOLD RECEIPT!"},
	"penalty_fine": {"ru": "ШТРАФ ПО СТАТЬЕ!", "en": "STATUTORY FINE!"},

	# Slot 777
	"slot_title": {"ru": "АВТОМАТ «ДЫМ'ОК-777»", "en": "DYM'OK-777 CABINET"},
	"slot_locked_msg": {"ru": "ПОДСОБКА ЗАПЕРТА.\nОТКРОЙ УЗЕЛ «ПОДСОБКА 777» В СХЕМЕ\n(ИЛИ НАКОПИ 55 000₮).", "en": "BACKROOM LOCKED.\nUNLOCK 'BACKROOM 777' IN TREE\n(OR REACH 55,000₮)."},
	"slot_spin_token": {"ru": "КРУТИТЬ (1 ЖЕТОН · ЕСТЬ %d)", "en": "SPIN (1 TOKEN · HAVE %d)"},
	"slot_spin_cash": {"ru": "КРУТИТЬ (%s₮)", "en": "SPIN (%s₮)"},
	"slot_spinning": {"ru": "КРУТИТСЯ БЕЗ РОЗЕТКИ...", "en": "SPINNING UNPLUGGED..."},
	"slot_jackpot": {"ru": "ДЖЕКПОТ 7-7-7! ПОЛНЫЙ ДЫМ!", "en": "JACKPOT 7-7-7! FULL FOG!"},
	"slot_buffs": {"ru": "АКТИВНЫЕ РАЗГОНЫ:", "en": "ACTIVE BOOSTS:"},
	"slot_no_buffs": {"ru": "ПОКА ПУСТО. ДЁРГАЙ РУЧКУ.", "en": "NONE. PULL THE LEVER."},
	"slot_win_pair": {"ru": "ПАРА! НЕПЛОХО.", "en": "PAIR! NICE."},
	"slot_lose": {"ru": "МИМО. НО С ЩЕЛЧКОМ, БЛЯ.", "en": "BUST. STILL ADDICTIVE THOUGH."},
	"slot_buff_surge": {"ru": "x2 СКРЕТЧ (%ds)", "en": "x2 SCRATCH (%ds)"},
	"slot_buff_hot": {"ru": "x2.5 ЗОЛА (%ds)", "en": "x2.5 ASH (%ds)"},
	"slot_buff_magnet": {"ru": "ЧУЙКА НА РАР (%ds)", "en": "RARE NOSE (%ds)"},
	"slot_buff_veil": {"ru": "ЗАВЕСА 777 x3 (%ds)", "en": "VEIL 777 x3 (%ds)"},
	"slot_stats": {"ru": "КРУТОК: %d  ·  ДЖЕКПОТОВ: %d", "en": "SPINS: %d  ·  JACKPOTS: %d"},

	# KRSK Station
	"krsk_title": {"ru": "КАНАЛ КРСК · ВЗЛЁТКА", "en": "KRSK LINK · VZLYOTKA"},
	"krsk_locked_msg": {"ru": "ТРУБА НА КРАСНОЯРСК ЗАБИТА.\nОТКРОЙ УЗЕЛ «КАНАЛ КРСК» В СХЕМЕ\n(ИЛИ НАКОПИ 2 400 000₮).", "en": "PIPE TO KRASNOYARSK CLOGGED.\nUNLOCK 'KRSK LINK' IN TREE\n(OR REACH 2,400,000₮)."},
	"krsk_pressure": {"ru": "ТЯГА В ШАХТЕ", "en": "SHAFT PRESSURE"},
	"krsk_mist_rate": {"ru": "ТУМАН: +%.1f≈/с", "en": "MIST: +%.1f≈/s"},
	"krsk_mult_info": {"ru": "ПОДПИТКА НСК: ×%.2f ₮  ·  ×%.2f ♦  ·  ×%.2f 777", "en": "NSK BOOST: ×%.2f ₮  ·  ×%.2f ♦  ·  ×%.2f 777"},
	"krsk_vent": {"ru": "СТРАВИТЬ ТЯГУ (-35%)", "en": "VENT SHAFT (-35%)"},
	"krsk_condense": {"ru": "СОБРАТЬ ТУМАН (+%s≈)", "en": "CONDENSE (+%s≈)"},
	"krsk_upg_tank": {"ru": "КОМПРЕССОР УР.%d (%s₮)", "en": "COMPRESSOR LV.%d (%s₮)"},
	"krsk_upg_valve": {"ru": "КЛАПАН УР.%d (%s♦)", "en": "VALVE LV.%d (%s♦)"},
	"krsk_upg_link": {"ru": "СИНЕРГИЯ НСК УР.%d (%s≈)", "en": "NSK SYNC LV.%d (%s≈)"},
	"krsk_lore": {"ru": "Старый короб на Взлётке гудит в такт Немировича, 156.\nРедкие находки в НСК сами сбрасывают тягу.\nНа 100% бахнет клапан — минус 20% тумана.", "en": "The Vzlyotka depot duct hums in sync with Nemirovicha 156.\nRare NSK drops passively ease pressure.\nHit 100% and the valve blows — losing 20% mist."},
	"krsk_pop": {"ru": "БАХНУЛА ТРУБА! -20% ТУМАНА", "en": "PIPE BLOWOUT! -20% MIST"},

	# Tree
	"tree_title": {"ru": "СХЕМА ПОДСОБКИ · НЕМИРОВИЧА, 156", "en": "BACKROOM MAP · NEMIROVICHA 156"},
	"tree_drag_hint": {"ru": "ТЯНИ ФОН ДЛЯ ОБЗОРА", "en": "DRAG TO PAN"},
	"tree_buy": {"ru": "КУПИТЬ", "en": "BUY"},
	"tree_maxed": {"ru": "МАКС", "en": "MAX"},
	"tree_locked": {"ru": "НУЖЕН ПРЕД. УЗЕЛ", "en": "LOCKED"},
	"tree_lv": {"ru": "УР. %d/%d", "en": "LV. %d/%d"},
	"tree_branch_desk": {"ru": "ПРИЁМ/РУКИ", "en": "DESK/HANDS"},
	"tree_branch_anomaly": {"ru": "ДИЧЬ/УДАЧА", "en": "WEIRD/LUCK"},
	"tree_branch_shred_slot": {"ru": "ШРЕДЕР/777", "en": "SHRED/777"},
	"tree_branch_krsk_auto": {"ru": "КРСК/ПОМОЩЬ", "en": "KRSK/CREW"},
	"tree_keystone": {"ru": "★ ГЛАВНАЯ ФИШКА", "en": "★ KEYSTONE"},
	"tree_reset_center": {"ru": "ЦЕНТР", "en": "CENTER"},

	# Catalog
	"cat_objects": {"ru": "НАХОДКИ (%d/%d)", "en": "FINDS (%d/%d)"},
	"cat_notes": {"ru": "ЗАПИСКИ (%d/%d)", "en": "NOTES (%d/%d)"},
	"cat_all": {"ru": "ВСЕ", "en": "ALL"},
	"cat_unknown": {"ru": "[ПОКА НЕ ПОПАДАЛОСЬ]\nОткрывай партии постарше, не тупи.", "en": "[NOT FOUND YET]\nCrack higher batches, keep digging."},
	"cat_note_locked": {"ru": "КЛОЧОК НЕ НАЙДЕН.\nИщи в сургуче, банках и чёрных папках.", "en": "SCRAP MISSING.\nDig through wax packs, tins, and folders."},
	"cat_found_count": {"ru": "ШТУК: %d", "en": "FOUND: %d"},
	"cat_close": {"ru": "ЗАКРЫТЬ", "en": "CLOSE"},

	# Night Incidents & Perks
	"audit_banner": {"ru": "НОЧНОЕ ЧП: %s", "en": "INCIDENT: %s"},
	"audit_timer": {"ru": "ОСТАЛОСЬ: %ds", "en": "LEFT: %ds"},
	"audit_survived": {"ru": "ВЫВЕЗЛИ СМЕНУ! БЕРИ ПРИЁМ:", "en": "SHIFT SURVIVED! PICK TRICK:"},
	"audit_curator_open": {"ru": "КАМЕРА ЩЁЛКНУЛА! ЖМИ ШТАМП!", "en": "OFFICE CAM ON! STAMP NOW!"},
	"audit_curator_ok": {"ru": "ОТМАЗАЛСЯ! +%s♦", "en": "CLEAN! +%s♦"},
	"perk_pick": {"ru": "ВЗЯТЬ", "en": "TAKE"},
	"perk_owned": {"ru": "ПРИЁМЫ: %d", "en": "TRICKS: %d"},

	# Settings
	"set_title": {"ru": "НАСТРОЙКИ И СЕЙВ", "en": "SETTINGS & SAVE"},
	"set_lang": {"ru": "ЯЗЫК: РУССКИЙ", "en": "LANG: ENGLISH"},
	"set_sound_on": {"ru": "ЗВУК: ВКЛ", "en": "AUDIO: ON"},
	"set_sound_off": {"ru": "ЗВУК: ВЫКЛ", "en": "AUDIO: OFF"},
	"set_export": {"ru": "ЭКСПОРТ JSON", "en": "EXPORT JSON"},
	"set_import": {"ru": "ИМПОРТ JSON", "en": "IMPORT JSON"},
	"set_save_now": {"ru": "СОХРАНИТЬ", "en": "SAVE NOW"},
	"set_reset": {"ru": "СБРОСИТЬ СЕЙВ", "en": "WIPE SAVE"},
	"set_reset_confirm": {"ru": "ТОЧНО СТЕРЕТЬ ВСЁ НАХУЙ?", "en": "NUKE ENTIRE SAVE?"},
	"set_saved": {"ru": "СОХРАНЕНО!", "en": "SAVED!"},
	"set_save_failed": {"ru": "Не удалось записать сейв", "en": "Could not write save"},
	"set_exported": {"ru": "JSON В ПОЛЕ (И БУФЕРЕ)", "en": "JSON EXPORTED!"},
	"set_imported": {"ru": "СЕЙВ ЗАГРУЖЕН!", "en": "SAVE LOADED!"},
	"set_bad_json": {"ru": "БИТЫЙ JSON, ХУЙНЯ!", "en": "INVALID JSON!"},
	"set_stats": {"ru": "Смен: %d · Вскрыто: %d · Ревизий: %d · Время: %s", "en": "Shifts: %d · Opened: %d · Audits: %d · Time: %s"},
	"set_hotkeys": {"ru": "[Space] Штамп / прочистка шредера · [1-6] Вкладки\n[M] Звук · [L] Язык · [Esc] На приёмку", "en": "[Space] Stamp / unjam shredder · [1-6] Tabs\n[M] Mute · [L] Lang · [Esc] Back to desk"},

	# Ending
	"end_title": {"ru": "КОРОБ №001 ВСКРЫТ", "en": "CRATE #001 OPENED"},
	"end_intro": {"ru": "Под линолеумом на Немировича, 156 реально лежит кривой короб-кальян 98-го года.\nОт него тянет трубой прямо на красноярскую Взлётку — весь ночной бред лезет оттуда.\nДо рассвета полчаса. Чё делаем, сменщик?", "en": "Under the linoleum at Nemirovicha 156 sits a crooked 1998 hookah-box.\nA duct links it straight to Krasnoyarsk — every cursed crate came from there.\nDawn is 30 minutes out. Your call, night clerk."},
	"end_choice_a": {"ru": "ЗАВАРИТЬ ЛЮК И СДАТЬ КАССУ\n(списать на бой, молча уйти пить кофе)", "en": "WELD IT SHUT & CLOSE TILL\n(write it off as breakage, grab coffee)"},
	"end_choice_b": {"ru": "СТРИМ НА YOURTUBE И АРВИТО\n(пустить город смотреть на эту дичь)", "en": "STREAM ON YOURTUBE & ARVITO\n(show the whole city this circus)"},
	"end_a_text": {"ru": "ФИНАЛ A — «ТИХАЯ СМЕНА»\n\nВы с дежурным по КРСК прихватили люк кривой сваркой «на отъебись».\nК 07:00 в магазине пахло только мятой и дешёвым кофе.\nСменщик зевнул, пробил первую одноразку — а под плиткой\nтихо, довольным басом, булькнула труба.\n\nОткрыта «Новая Ревизия+». Бонус: +%d%% ко всему.", "en": "ENDING A — 'QUIET SHIFT'\n\nYou and the KRSK guy tack-welded the hatch half-assed.\nBy 07:00 the shop smelled only of mint and burnt coffee.\nThe morning clerk yawned and rang up the first vape — while\nthe pipe under the tile gave one quiet, satisfied bubble.\n\nFresh Audit+ unlocked. Permanent bonus: +%d%% to all yields."},
	"end_b_text": {"ru": "ФИНАЛ B — «ХАЙП НА АРВИТО»\n\nТы врубил эфир на YourTube и выкатил всю Опись на Арвито по оверпрайсу.\nК утру очередь из НСК и КРСК стояла до соседнего КБ —\nвсе хотели сфоткаться с ДЫМ'ОК-777 и понюхать жижу «2007».\n«ДуюДым» в ярости, офис выписал тебе легендарный штраф…\nно с премией, бля, за охваты.\n\nОткрыта «Новая Ревизия+». Бонус: +%d%% ко всему.", "en": "ENDING B — 'ARVITO HYPE'\n\nYou went live on YourTube and listed the whole log on Arvito at 10× markup.\nBy dawn, lines wrapped all the way to the corner liquor store —\neverybody wanted a selfie with DYM'OK-777 and a whiff of Flavor '2007'.\nDuyuDym raged, HQ slapped you with a legendary fine…\nplus a fat bonus for the views.\n\nFresh Audit+ unlocked. Permanent bonus: +%d%% to all yields."},
	"end_keep_playing": {"ru": "ОСТАТЬСЯ В СМЕНЕ", "en": "STAY ON SHIFT"},
	"end_prestige": {"ru": "НОВАЯ РЕВИЗИЯ+ (×%.2f)", "en": "FRESH AUDIT+ (×%.2f)"},

	# Onboarding directives & station clarity
	"dir_first_pack": {"ru": "23:14 · «Газель» скинула коробки. Сдери обёртку [ЛКМ].", "en": "23:14 · White van dropped crates. Scratch the wrap [LMB]."},
	"dir_first_shred": {"ru": "Дубль в шредере справа — переработай в Золу (♦).", "en": "Scrap queued on the right — shred it into Ash (♦)."},
	"dir_buy_upgrade": {"ru": "Хватает на улучшение! Открой [4] СХЕМУ.", "en": "Upgrade affordable! Open [4] TREE."},
	"dir_to_tier2": {"ru": "Цель: ПАРТИЯ 2 «ДЫМ-ЛОТО» (%s / 600₮).", "en": "Goal: BATCH 2 SCRATCHER (%s / 600₮)."},
	"dir_to_tier3": {"ru": "Цель: ПАРТИЯ 3 «Сургуч» (%s / 4 500₮).", "en": "Goal: BATCH 3 WAX PACK (%s / 4,500₮)."},
	"dir_to_777": {"ru": "Подсобка 777 просыпается на 55 000₮ (есть %s₮).", "en": "Backroom 777 wakes at 55,000₮ (%s₮ lifetime)."},
	"dir_to_krsk": {"ru": "Пробей трубу на КРСК (2.4M₮ · есть %s₮).", "en": "Clear the KRSK duct (2.4M₮ · %s₮ lifetime)."},
	"dir_to_vault": {"ru": "Тяни план до Короба №001 (%s / 42M₮).", "en": "Push quota to Crate #001 (%s / 42M₮)."},
	"dir_breach_vault": {"ru": "Короб №001 всплыл! Жми «ВСКРЫТЬ №001».", "en": "Crate #001 surfaced! Hit 'OPEN #001'."},

	"desk_hint_seal": {"ru": "Сорви красную пломбу — вскроет кусок разом!", "en": "Rip the red seal — pops a big chunk at once!"},
	"desk_hint_scratcher": {"ru": "Ищи 3 одинаковых символа под фольгой (×2.25)!", "en": "Match 3 symbols under the foil (×2.25)!"},
	"desk_hint_count": {"ru": "Сдирай обёртку [ЛКМ] · Вскрыто: %d", "en": "Scratch wrap [LMB] · Opened: %d"},
	"tier_locked_cost": {"ru": "СЛЕД: %s₮ В СХЕМЕ", "en": "NEXT: %s₮ IN TREE"},
	"tier_ready_tree": {"ru": "НОВАЯ ПАРТИЯ ГОТОВА В СХЕМЕ!", "en": "NEXT BATCH READY IN TREE!"},
	"tier_maxed_lbl": {"ru": "МАКС. ПАРТИЯ ОТКРЫТА", "en": "MAX BATCH UNLOCKED"},
	"result_note_banner": {"ru": "★ ЗАПИСКА #%d: %s — читай в [5] ОПИСИ", "en": "★ NOTE #%d: %s — read in [5] LOGS"},
	"result_click_skip": {"ru": "[Клик — следующая]", "en": "[Click — next]"},

	"stamp_idle": {"ru": "ШТАМП [SPACE] · ЖДЁТ ЧП", "en": "STAMP [SPACE] · STANDBY"},
	"stamp_cam": {"ru": "ШТАМП! КАМЕРА [SPACE]", "en": "STAMP! CCTV [SPACE]"},
	"stamp_receipt": {"ru": "ШТАМП! ЧЕК ×%d [SPACE]", "en": "STAMP! RECEIPT ×%d [SPACE]"},
	"stamp_jam": {"ru": "ПРОБИТЬ ЗАЖОР [SPACE]", "en": "SLAM JAM [SPACE]"},
	"shred_hint_empty": {"ru": "Дубли → Зола (♦) для Схемы", "en": "Dups → Ash (♦) for Tree"},
	"shred_hint_hot": {"ru": "ЖАР 55–89% = ×1.5 ЗОЛЫ", "en": "HEAT 55–89% = ×1.5 ASH"},
	"shred_paused_kkt": {"ru": "ПАУЗА: ШТАМПАНИ ЗОЛОТОЙ ЧЕК!", "en": "PAUSED: STAMP GOLD RECEIPT!"},

	"slot_why": {"ru": "Стоит без розетки в подсобке. Жетоны с паков и Тугрики\nдают разгоны ×2 скретч, ×2.5 Зола, чуйку на рар и 7-7-7!", "en": "Unplugged in the backroom. Pack tokens & Tugriki spin up\n×2 scratch, ×2.5 Ash, Rare Nose, and 7-7-7 Overdrive!"},
	"krsk_why": {"ru": "Пробей шахту на Взлётку (800 км): собирай Сибирский Туман (≈),\nкоторый разгоняет выручку, Золу и 777 в Новосибирске!", "en": "Clear the 800km duct to Vzlyotka: harvest Siberian Mist (≈)\nto multiply Tugriki, Ash, and 777 payouts back in NSK!"},
	"btn_open_in_tree": {"ru": "ОТКРЫТЬ В СХЕМЕ [4]", "en": "OPEN IN TREE [4]"},
	"lock_progress": {"ru": "ПРОГРЕСС: %s / %s₮", "en": "PROGRESS: %s / %s₮"},
	"toast_slot_unlocked": {"ru": "ПОДСОБКА 777 ОТКРЫТА! Жми [2]", "en": "BACKROOM 777 UNLOCKED! Press [2]"},
	"toast_krsk_unlocked": {"ru": "КАНАЛ КРСК ПРОБИТ! Жми [3]", "en": "KRSK LINK OPEN! Press [3]"},

	"ms_t2": {"ru": "ПАРТ.2", "en": "B.2"},
	"ms_t3": {"ru": "ПАРТ.3", "en": "B.3"},
	"ms_777": {"ru": "777", "en": "777"},
	"ms_t4": {"ru": "ПАРТ.4", "en": "B.4"},
	"ms_t5": {"ru": "ПАРТ.5", "en": "B.5"},
	"ms_krsk": {"ru": "КРСК", "en": "KRSK"},
	"ms_t6": {"ru": "ПАРТ.6", "en": "B.6"},
	"ms_001": {"ru": "№001", "en": "#001"},

	# Pause, Volume, Buffs, KRSK Redline, Slot High-Roller, Endings, Tree, Catalog
	"pause_btn": {"ru": "||", "en": "||"},
	"paused_title": {"ru": "СМЕНА НА ПАУЗЕ", "en": "SHIFT PAUSED"},
	"paused_hint": {"ru": "Таймеры смен, проверок, шредера и КРСК остановлены.", "en": "Shift, incident, shredder, and KRSK timers are paused."},
	"resume_btn": {"ru": "ПРОДОЛЖИТЬ [P]", "en": "RESUME [P]"},
	"pause_open_settings": {"ru": "НАСТРОЙКИ [6]", "en": "SETTINGS [6]"},
	"sfx_vol": {"ru": "ГРОМКОСТЬ SFX: %d%%", "en": "SFX VOLUME: %d%%"},
	"vol_test": {"ru": "ТЕСТ", "en": "TEST"},
	"set_hotkeys_ext": {"ru": "[1–6] станции · [SPACE] штамп/зажор · [P] пауза · [M] звук · [L] RU/EN · [ESC] стол/пауза", "en": "[1–6] tabs · [SPACE] stamp/jam · [P] pause · [M] mute · [L] RU/EN · [ESC] desk/pause"},

	"buff_cash": {"ru": "×%s ₮ %ds", "en": "×%s ₮ %ds"},
	"buff_ash": {"ru": "×%s ♦ %ds", "en": "×%s ♦ %ds"},
	"buff_surge": {"ru": "КРСК +25%% %ds", "en": "KRSK +25%% %ds"},
	"krsk_redline_hint": {"ru": "ЗОНА РАЗГОНА 75–94% = +25% ТУМАНА И 15с БАФФА НСК", "en": "OVERDRIVE 75–94% = +25% MIST & 15s NSK SURGE"},
	"krsk_surge_ready": {"ru": "КОНДЕНС +%s≈ · РАЗГОН!", "en": "CONDENSE +%s≈ · SURGE!"},
	"toast_krsk_surge": {"ru": "СИБИРСКИЙ РАЗГОН! +25% ₮/♦ на 15с", "en": "SIBERIAN SURGE! +25% ₮/♦ for 15s"},

	"slot_high_tok": {"ru": "ДОРОГОЙ ×3 (2 ЖЕТ.)", "en": "HIGH ROLL ×3 (2 TOK)"},
	"slot_high_cash": {"ru": "ДОРОГОЙ ×3 (%s₮)", "en": "HIGH ROLL ×3 (%s₮)"},
	"slot_high_hint": {"ru": "×3 ставка: ×2.5 Зола/Туман, ×1.75 длительность баффов (EV ₮ прежний)", "en": "×3 stake: ×2.5 Ash/Mist, ×1.75 buff duration (same Cash EV)"},
	"slot_legend_title": {"ru": "ВЫПЛАТЫ 777", "en": "777 PAYTABLE"},
	"slot_leg_777": {"ru": "7-7-7 → ×18₮ + ВЕЙЛ", "en": "7-7-7 → ×18₮ + VEIL"},
	"slot_leg_tug": {"ru": "₮-₮-₮ → ×10.5₮ (пара ×2.55)", "en": "₮-₮-₮ → ×10.5₮ (pair ×2.55)"},
	"slot_leg_ash": {"ru": "♦-♦-♦ → Зола · ≈ → Туман", "en": "♦-♦-♦ → Ash · ≈ → Mist"},
	"slot_leg_buff": {"ru": "X2 / ЖАР / РАР → баффы 14–32с", "en": "X2 / HOT / RARE → buffs 14–32s"},
	"slot_unplugged_tag": {"ru": "НЕ В СЕТИ!", "en": "UNPLUGGED!"},

	"end_summary_line": {"ru": "Время: %s · Смен: %d · Паков: %d · Опись: %d/40 · Записок: %d/18", "en": "Time: %s · Shifts: %d · Packs: %d · Archive: %d/40 · Notes: %d/18"},
	"end_perk_a": {"ru": "Перманентный бонус: +15% Золы · −15% перегрев шредера", "en": "Permanent perk: +15% Ash · −15% shredder heat"},
	"end_perk_b": {"ru": "Перманентный бонус: +15% Тугриков · 4 жетона 777 со старта", "en": "Permanent perk: +15% Tugriki · 4 starting 777 tokens"},
	"end_kept_line": {"ru": "СОХРАНИТСЯ: Опись, Записки, бонусы финалов (%s), ×%.2f", "en": "KEPT: Archive, Notes, ending perks (%s), ×%.2f"},
	"end_reset_line": {"ru": "СБРОСИТСЯ: Тугрики, Зола, Туман, Схема, Смены, Перки смены", "en": "RESET: Tugriki, Ash, Mist, Skill Tree, Shifts, Shift Perks"},
	"end_none": {"ru": "пока нет", "en": "none"},

	"tree_req_prefix": {"ru": "НУЖНО: %s", "en": "NEEDS: %s"},
	"tree_jump_desk": {"ru": "ПРИЁМ", "en": "DESK"},
	"tree_jump_shred": {"ru": "ШРЕД", "en": "SHRED"},
	"tree_jump_slot": {"ru": "777", "en": "777"},
	"tree_jump_krsk": {"ru": "КРСК", "en": "KRSK"},
	"tree_branch_map_desk": {"ru": "ПРИЁМ", "en": "DESK"},
	"tree_branch_map_anom": {"ru": "АНОМАЛИИ", "en": "WEIRD"},
	"tree_branch_map_slot": {"ru": "777 / ШРЕД", "en": "777 / SHRED"},
	"tree_branch_map_krsk": {"ru": "КРСК", "en": "KRSK"},
	"cat_progress_bar": {"ru": "ПРОГРЕСС: %d / %d", "en": "PROGRESS: %d / %d"},
	"cat_new_tag": {"ru": " [НОВАЯ]", "en": " [NEW]"},
	"shred_batch_lbl": {"ru": "  ×%d/цикл", "en": "  ×%d/cycle"},
	"perk_owned_count": {"ru": "Перков на смене: %d/%d", "en": "Active run perks: %d/%d"},

	# Package 1 overhaul: Title, Save Recovery, Import Preview, Confirmations, Accessibility, Reveal
	"title_tagline": {"ru": "Немировича, 156 · −36°C · Ночная «Газель» ушла, коробки у двери", "en": "Nemirovicha 156 · −36°C · Ghost van left, crates by the door"},
	"title_continue_meta": {"ru": "Смена %d · Опись %d/40 · Записок %d/18", "en": "Shift %d · Archive %d/40 · Notes %d/18"},
	"title_settings": {"ru": "НАСТРОЙКИ", "en": "SETTINGS"},
	"title_backup_note": {"ru": "Смена восстановлена из резервной копии.", "en": "Shift was recovered from backup copy."},

	"rec_title": {"ru": "НЕ УДАЛОСЬ ПРОЧИТАТЬ СЕЙВ", "en": "COULD NOT READ SAVE"},
	"rec_body": {"ru": "Основной файл смены и резервная копия повреждены. Автосохранение заблокировано, чтобы не перезаписать ваши данные.", "en": "Primary save and backup could not be read. Autosave is locked so your data will not be overwritten."},
	"rec_try_bak": {"ru": "ПРОВЕРИТЬ РЕЗЕРВ", "en": "TRY BACKUP"},
	"rec_copy_raw": {"ru": "ПОКАЗАТЬ СЫРОЙ ТЕКСТ", "en": "SHOW RAW TEXT"},
	"rec_fresh": {"ru": "НАЧАТЬ НОВУЮ СМЕНУ", "en": "START FRESH SHIFT"},
	"rec_fresh_confirm": {"ru": "ПОДТВЕРДИТЬ СБРОС", "en": "CONFIRM FRESH"},

	"set_back": {"ru": "НАЗАД", "en": "BACK"},
	"set_copy": {"ru": "КОПИРОВАТЬ", "en": "COPY JSON"},
	"set_copied": {"ru": "Скопировано в буфер.", "en": "Copied to clipboard."},
	"set_copy_manual": {"ru": "Выдели текст в поле и скопируй (Ctrl+C).", "en": "Select text in box and copy (Ctrl+C)."},
	"set_exported_box": {"ru": "JSON выгружен в поле ниже.", "en": "JSON exported into the box below."},
	"set_motion_on": {"ru": "ЭФФЕКТЫ: ОБЫЧНЫЕ", "en": "MOTION: FULL"},
	"set_motion_off": {"ru": "СПОКОЙНЫЙ РЕЖИМ: ВКЛ", "en": "REDUCED MOTION: ON"},
	"set_imp_empty": {"ru": "Пустой файл или объект {} — не сейв Дым'ОК.", "en": "Empty text or {} is not a Dym'Ok save."},
	"set_imp_foreign": {"ru": "Чужой JSON: нет полей смены Дым'ОК.", "en": "Foreign JSON: missing Dym'Ok save fields."},
	"set_imp_future": {"ru": "Версия сейва новее поддерживаемой.", "en": "Save version is newer than supported."},
	"set_imp_preview_title": {"ru": "ПОДТВЕРДИТЬ ИМПОРТ СЕЙВА?", "en": "CONFIRM SAVE IMPORT?"},
	"set_imp_preview_body": {"ru": "Сейчас: См.%d · %s₮ · Опись %d/40 · Записок %d/18\nИмпорт: См.%d · %s₮ · Опись %d/40 · Записок %d/18\nТекущая смена сохранится в резерв .bak.", "en": "Current: Sh.%d · %s₮ · Archive %d/40 · Notes %d/18\nImport:  Sh.%d · %s₮ · Archive %d/40 · Notes %d/18\nYour current shift will be backed up to .bak."},
	"set_imp_confirm": {"ru": "ЗАМЕНИТЬ СМЕНУ", "en": "REPLACE SHIFT"},
	"set_reset_title": {"ru": "СТЕРЕТЬ ТЕКУЩУЮ СМЕНУ?", "en": "WIPE CURRENT SHIFT?"},
	"set_reset_body": {"ru": "Прогресс, опись и записки сбросятся. Язык, громкость и спокойный режим сохранятся. Копия уйдёт в .bak.", "en": "Progress, archive, and notes will be wiped. Language, volume, and reduced motion are kept. A .bak copy is saved first."},
	"set_cancel": {"ru": "ОТМЕНА", "en": "CANCEL"},
	"set_save_locked": {"ru": "АВТОСЕЙВ ЗАБЛОКИРОВАН (нужно восстановление)", "en": "AUTOSAVE LOCKED (recovery needed)"},

	"end_pres_confirm_q": {"ru": "Запустить Новую Ревизию+ сейчас? Текущий цикл уйдёт в .bak.", "en": "Start Fresh Audit+ now? Current run will be backed up to .bak."},
	"end_pres_confirm_yes": {"ru": "ДА, НАЧАТЬ ×%.2f", "en": "YES, START ×%.2f"},

	"desk_peel_btn": {"ru": "ВСКРЫВАТЬ [ДЕРЖИ E]", "en": "PEEL WRAP [HOLD E]"},
	"desk_seal_cue": {"ru": "Зажми ЛКМ и проведи по пломбе (или держи E)", "en": "Hold LMB & drag across seal (or hold E)"},
	"desk_result_next": {"ru": "В ОПИСЬ · ДАЛЬШЕ [ENTER]", "en": "LOG & NEXT [ENTER]"},
	"desk_goal_till": {"ru": "в кассе", "en": "in till"},
	"desk_goal_turn": {"ru": "оборот", "en": "turnover"},
	"desk_receipt_dup": {"ru": "ДУБЛЬ · %s  +%s₮ +%s♦", "en": "DUP · %s  +%s₮ +%s♦"},
	"dir_to_rad1": {"ru": "Первый апгрейд: «Широкий скребок» (%s / 25₮ %s).", "en": "First upgrade: 'Wide Scraper' (%s / 25₮ %s)."},
	"dir_to_tier2_ex": {"ru": "Цель: ПАРТИЯ 2 «ДЫМ-ЛОТО» (%s / 600₮ %s).", "en": "Goal: BATCH 2 SCRATCHER (%s / 600₮ %s)."},
	"cat_mark_all_read": {"ru": "ПРОЧИТАТЬ ВСЕ", "en": "MARK ALL READ"},
	"cat_unread_dot": {"ru": "● ", "en": "● "},
}

static func t(key: String) -> String:
	var entry: Dictionary = STRINGS.get(key, {})
	if entry.is_empty():
		return key
	return String(entry.get(lang, entry.get("en", key)))

static func tf(key: String, args: Array) -> String:
	return t(key) % args

static func pick(ru: String, en: String) -> String:
	return ru if lang == "ru" else en

static func set_lang(new_lang: String) -> void:
	lang = "en" if new_lang == "en" else "ru"
	TranslationServer.set_locale(lang)

class_name Loc
extends RefCounted

static var lang: String = "ru"

const STRINGS := {
	"game_title": {"ru": "SCP-DYM: «ДЫМ'ОК»", "en": "SCP-DYM: DYM'OK"},
	"game_subtitle": {"ru": "НОЧНАЯ СМЕНА · НСК–КРСК · 18+", "en": "NIGHT SHIFT · NSK–KRSK · 18+"},
	"title_flavor": {"ru": "После 23:00 склад «Ок Опт» шлёт полную хуйню.\nВскрывай, каталогизируй, шредь, не сдохни на ревизии.", "en": "Past 23:00, Ok Opt ships absolute anomalous bullshit.\nScratch, log, shred, and survive the damn audit."},
	"btn_start": {"ru": "НАЧАТЬ СМЕНУ", "en": "CLOCK IN"},
	"btn_continue": {"ru": "ПРОДОЛЖИТЬ", "en": "CONTINUE"},
	"btn_new_shift_plus": {"ru": "ЦИКЛ АМНЕЗИАКА+", "en": "AMNESTIC CYCLE+"},

	# Tabs
	"tab_desk": {"ru": "СТОЛ", "en": "DESK"},
	"tab_777": {"ru": "777", "en": "777"},
	"tab_krsk": {"ru": "КРСК", "en": "KRSK"},
	"tab_tree": {"ru": "ДЕРЕВО", "en": "TREE"},
	"tab_catalog": {"ru": "АРХИВ", "en": "SCP"},
	"tab_settings": {"ru": "ОПЦ", "en": "OPT"},

	# HUD
	"hud_shift": {"ru": "СМ.%d", "en": "SH.%d"},
	"hud_clearance": {"ru": "Д.%d", "en": "CL.%d"},
	"hud_goal": {"ru": "КВОТА 001", "en": "QUOTA 001"},
	"hud_combo": {"ru": "x%.1f", "en": "x%.1f"},
	"hud_locked": {"ru": "ЗАКРЫТО", "en": "LOCKED"},
	"hud_open_at": {"ru": "ОТКР: %s", "en": "REQ: %s"},

	# Desk & Shredder
	"desk_header": {"ru": "НСК · НЕМИРОВИЧА, 147", "en": "NSK · NEMIROVICHA 147"},
	"desk_hint": {"ru": "ТЯНИ ПО МАСКЕ [ЛКМ]", "en": "SCRATCH MASK [LMB]"},
	"desk_next": {"ru": "СЛЕД:", "en": "NEXT:"},
	"desk_match3": {"ru": "3 В РЯД! x3!", "en": "3-MATCH! x3!"},
	"desk_seal": {"ru": "ПЛОМБА СОРВАНА!", "en": "SEAL RIPPED!"},
	"desk_stamp": {"ru": "ШТАМП [SPACE]", "en": "STAMP [SPACE]"},
	"desk_smoke_hint": {"ru": "МАШИ КУРСОРОМ — СДУЙ ДЫМ!", "en": "WAVE CURSOR — CLEAR SMOKE!"},
	"desk_vault_ready": {"ru": "SCP-DYM-001 ДОСТУПЕН!", "en": "SCP-DYM-001 UNLOCKED!"},
	"desk_open_vault": {"ru": "ВСКРЫТЬ 001", "en": "BREACH 001"},
	"desk_finish_shift": {"ru": "СДАТЬ КАССУ", "en": "CLOSE SHIFT"},
	"shred_title": {"ru": "ДЫМ-УТИЛЬ МК-II", "en": "SMOKE-SHRED MK-II"},
	"shred_feed": {"ru": "В ШРЕДЕР (%d)", "en": "FEED (%d)"},
	"shred_queue": {"ru": "ОЧЕРЕДЬ: %d", "en": "QUEUE: %d"},
	"shred_heat": {"ru": "НАГРЕВ", "en": "HEAT"},
	"shred_jam": {"ru": "ЗАЖОР! ЖМИ [%d]", "en": "JAM! SLAM [%d]"},
	"shred_unjammed": {"ru": "ПРОБИТО! +%d✦", "en": "CLEARED! +%d✦"},
	"shred_auto_on": {"ru": "АВТО: ВКЛ", "en": "AUTO: ON"},
	"shred_auto_off": {"ru": "АВТО: ВЫКЛ", "en": "AUTO: OFF"},
	"shred_empty": {"ru": "ПУСТО", "en": "EMPTY"},
	"tier_label": {"ru": "ТИР %d", "en": "TIER %d"},
	"tier_next_hint": {"ru": "ТИР ВЫШЕ В ДЕРЕВЕ", "en": "UPGRADE IN TREE"},
	"btn_tier_prev": {"ru": "<", "en": "<"},
	"btn_tier_next": {"ru": ">", "en": ">"},

	# Rarities / SCP Classes
	"class_safe": {"ru": "БЕЗОПАСНЫЙ", "en": "SAFE"},
	"class_euclid": {"ru": "ЕВКЛИД", "en": "EUCLID"},
	"class_keter": {"ru": "КЕТЕР", "en": "KETER"},
	"class_thaumiel": {"ru": "ТАУМИЭЛЬ", "en": "THAUMIEL"},
	"class_redacted": {"ru": "[УДАЛЕНО]", "en": "[REDACTED]"},
	"new_entry": {"ru": "НОВОЕ!", "en": "NEW!"},
	"note_found": {"ru": "ЗАПИСКА #%d!", "en": "NOTE #%d!"},
	"dup_to_shred": {"ru": "ДУБЛЬ → ШРЕДЕР", "en": "DUP → SHREDDER"},
	"token_drop": {"ru": "+1 ЖЕТОН 777!", "en": "+1 TOKEN 777!"},
	"gold_receipt_warn": {"ru": "НЕ ШРЕДЬ ЗОЛОТОЙ ЧЕК!", "en": "DON'T SHRED GOLD RECEIPT!"},
	"penalty_fine": {"ru": "ШТРАФ ПО СТАТЬЕ!", "en": "STATUTORY FINE!"},

	# Slot 777
	"slot_title": {"ru": "АВТОМАТ «ДЫМ'ОК-777»", "en": "DYM'OK-777 MACHINE"},
	"slot_locked_msg": {"ru": "ПОДСОБКА ЗАПЕРТА.\nКУПИ УЗЕЛ «ПОДСОБКА 777» В ДЕРЕВЕ\n(ИЛИ НАКОПИ 12 000₮).", "en": "BACKROOM LOCKED.\nUNLOCK 'BACKROOM 777' IN TREE\n(OR REACH 12,000₮)."},
	"slot_spin_token": {"ru": "КРУТИТЬ (1 ЖЕТОН · ЕСТЬ %d)", "en": "SPIN (1 TOKEN · HAVE %d)"},
	"slot_spin_cash": {"ru": "КРУТИТЬ (%s₮)", "en": "SPIN (%s₮)"},
	"slot_spinning": {"ru": "КРУТИТСЯ, БЛЯ...", "en": "SPINNING..."},
	"slot_jackpot": {"ru": "ДЖЕКПОТ 7-7-7! ЗАВЕСА!", "en": "JACKPOT 7-7-7! OVERDRIVE!"},
	"slot_buffs": {"ru": "АКТИВНЫЕ БАФФЫ:", "en": "ACTIVE BUFFS:"},
	"slot_no_buffs": {"ru": "ПОКА ПУСТО. ТЯНИ РУЧКУ.", "en": "NONE. PULL THE LEVER."},
	"slot_win_pair": {"ru": "ПАРА! НЕПЛОХО.", "en": "PAIR! NICE."},
	"slot_lose": {"ru": "МИМО. НО СЛЕД. ПОВЕЗЁТ (НЕТ).", "en": "BUST. HOUSE WINS. USUALLY."},
	"slot_buff_surge": {"ru": "x2 СКРЕТЧ (%ds)", "en": "x2 SCRATCH (%ds)"},
	"slot_buff_hot": {"ru": "x2.5 ПЕПЕЛ (%ds)", "en": "x2.5 ASH (%ds)"},
	"slot_buff_magnet": {"ru": "МАГНИТ РЕДКИХ (%ds)", "en": "RARE MAGNET (%ds)"},
	"slot_buff_veil": {"ru": "ДЫМ-ДЖЕКПОТ x3 (%ds)", "en": "VEIL JACKPOT x3 (%ds)"},
	"slot_stats": {"ru": "КРУТОК: %d  ·  ДЖЕКПОТОВ: %d", "en": "SPINS: %d  ·  JACKPOTS: %d"},

	# KRSK Station
	"krsk_title": {"ru": "ФИЛИАЛ КРСК · КОНТЕЙНЕР", "en": "KRSK BRANCH · TANK"},
	"krsk_locked_msg": {"ru": "МОСТ В КРАСНОЯРСК ПЕРЕКРЫТ.\nКУПИ УЗЕЛ «КАНАЛ КРСК» В ДЕРЕВЕ\n(ИЛИ НАКОПИ 450 000₮).", "en": "BRIDGE TO KRASNOYARSK CLOSED.\nUNLOCK 'KRSK LINK' IN TREE\n(OR REACH 450,000₮)."},
	"krsk_pressure": {"ru": "ДАВЛЕНИЕ РАЗЛОМА", "en": "RIFT PRESSURE"},
	"krsk_mist_rate": {"ru": "ДОБЫЧА: +%.1f◌/с", "en": "YIELD: +%.1f◌/s"},
	"krsk_mult_info": {"ru": "БОНУС К НСК: ×%.2f ₮  ·  ×%.2f ✦  ·  ×%.2f 777", "en": "NSK BONUS: ×%.2f ₮  ·  ×%.2f ✦  ·  ×%.2f 777"},
	"krsk_vent": {"ru": "СТРАВИТЬ ДАВЛЕНИЕ (-35%)", "en": "VENT PRESSURE (-35%)"},
	"krsk_condense": {"ru": "КОНДЕНСИРОВАТЬ (+%s◌)", "en": "CONDENSE (+%s◌)"},
	"krsk_upg_tank": {"ru": "КОМПРЕССОР УР.%d (%s₮)", "en": "COMPRESSOR LV.%d (%s₮)"},
	"krsk_upg_valve": {"ru": "КЛАПАН УР.%d (%s✦)", "en": "VALVE LV.%d (%s✦)"},
	"krsk_upg_link": {"ru": "СИНЕРГИЯ НСК УР.%d (%s◌)", "en": "NSK SYNC LV.%d (%s◌)"},
	"krsk_lore": {"ru": "Красноярский склад «Ок Опт» гудит.\nРедкий лут из НСК сам сбрасывает давление.\nЕсли ёбнет 100%% — сработает сброс и потеря 20%% тумана.", "en": "KRSK Ok Opt depot is humming.\nRare NSK drops passively vent pressure.\nHit 100%% and it pops, losing 20%% mist."},
	"krsk_pop": {"ru": "КРСК ПЕРЕГРУЗ! -20%% ТУМАНА", "en": "KRSK BLOWOUT! -20%% MIST"},

	# Tree
	"tree_title": {"ru": "ДЕРЕВО ДОПУСКА · НЕМИРОВИЧА, 147", "en": "CLEARANCE TREE · NEMIROVICHA 147"},
	"tree_drag_hint": {"ru": "ТЯНИ ФОН ДЛЯ ОБЗОРА", "en": "DRAG TO PAN"},
	"tree_buy": {"ru": "КУПИТЬ", "en": "BUY"},
	"tree_maxed": {"ru": "МАКС", "en": "MAX"},
	"tree_locked": {"ru": "НУЖЕН ПРЕД. УЗЕЛ", "en": "LOCKED"},
	"tree_lv": {"ru": "УР. %d/%d", "en": "LV. %d/%d"},
	"tree_branch_desk": {"ru": "СТОЛ/РУКИ", "en": "DESK/HANDS"},
	"tree_branch_anomaly": {"ru": "АНОМАЛИИ", "en": "ANOMALIES"},
	"tree_branch_shred_slot": {"ru": "ШРЕДЕР/777", "en": "SHRED/777"},
	"tree_branch_krsk_auto": {"ru": "КРСК/АВТО", "en": "KRSK/AUTO"},
	"tree_keystone": {"ru": "★ КЛЮЧЕВОЙ ПРОТОКОЛ", "en": "★ KEYSTONE PROTOCOL"},
	"tree_reset_center": {"ru": "ЦЕНТР", "en": "CENTER"},

	# Catalog
	"cat_objects": {"ru": "ОБЪЕКТЫ (%d/%d)", "en": "OBJECTS (%d/%d)"},
	"cat_notes": {"ru": "ПРОТОКОЛЫ (%d/%d)", "en": "NOTES (%d/%d)"},
	"cat_all": {"ru": "ВСЕ", "en": "ALL"},
	"cat_unknown": {"ru": "[ДАННЫЕ НЕ ПОЛУЧЕНЫ]\nВскрывай посылки тиров выше, ёпта.", "en": "[DATA EXPUNGED]\nKeep breaching higher tiers, dammit."},
	"cat_note_locked": {"ru": "ЗАПИСКА ЗАБЛОКИРОВАНА.\nИщи секретные досье и банки.", "en": "NOTE LOCKED.\nCheck dossiers and mystery tins."},
	"cat_found_count": {"ru": "НАЙДЕНО: %d", "en": "FOUND: %d"},
	"cat_close": {"ru": "ЗАКРЫТЬ", "en": "CLOSE"},

	# Audits & Perks
	"audit_banner": {"ru": "ИНЦИДЕНТ ОУС: %s", "en": "BREACH: %s"},
	"audit_timer": {"ru": "ОСТАЛОСЬ: %ds", "en": "LEFT: %ds"},
	"audit_survived": {"ru": "СМЕНА ВЫЖИЛА! ВЫБЕРИ ПРОТОКОЛ:", "en": "SHIFT SURVIVED! PICK PROTOCOL:"},
	"audit_curator_open": {"ru": "КУРАТОР СМОТРИТ! ЖМИ ШТАМП!", "en": "CURATOR WATCHES! STAMP NOW!"},
	"audit_curator_ok": {"ru": "ОТМАЗАЛСЯ! +%s✦", "en": "CLEAR! +%s✦"},
	"perk_pick": {"ru": "ПРИНЯТЬ", "en": "TAKE"},
	"perk_owned": {"ru": "АКТИВНЫЕ ПРОТОКОЛЫ: %d", "en": "ACTIVE PROTOCOLS: %d"},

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
	"set_exported": {"ru": "JSON В ПОЛЕ (И БУФЕРЕ)", "en": "JSON EXPORTED!"},
	"set_imported": {"ru": "СЕЙВ ЗАГРУЖЕН!", "en": "SAVE LOADED!"},
	"set_bad_json": {"ru": "БИТЫЙ JSON, ХУЙНЯ!", "en": "INVALID JSON!"},
	"set_stats": {"ru": "Смен: %d · Вскрыто: %d · Цикл: %d · Время: %s", "en": "Shifts: %d · Opened: %d · Cycle: %d · Time: %s"},
	"set_hotkeys": {"ru": "[Space] Штамп / прочистка шредера · [1-6] Вкладки\n[M] Звук · [L] Язык · [Esc] Закрыть окно", "en": "[Space] Stamp / unjam shredder · [1-6] Tabs\n[M] Mute · [L] Lang · [Esc] Close modal"},

	# Ending
	"end_title": {"ru": "SCP-DYM-001 ВСКРЫТ", "en": "SCP-DYM-001 BREACHED"},
	"end_intro": {"ru": "Под полом «Немировича, 147» реально дышит старая дымовая хуйня,\nсвязанная с красноярским складом «Ок Опт» тоннелем из чеков ККТ.\nКуратор ждёт твою подпись, Старший по смене.", "en": "Under Nemirovicha 147, an ancient smoke entity breathes,\nlinked to the KRSK Ok Opt depot by a tunnel of KKT receipts.\nThe Overseer waits for your call, Shift Lead."},
	"end_choice_a": {"ru": "РАСПЫЛИТЬ АМНЕЗИАК\n(сдать кассу, все забудут)", "en": "DEPLOY AMNESTICS\n(close shift, everyone forgets)"},
	"end_choice_b": {"ru": "СЛИТЬ АРХИВ В СЕТЬ\n(пускай вся Сибирь охуеет)", "en": "LEAK THE ARCHIVE\n(let all of Siberia lose its mind)"},
	"end_a_text": {"ru": "КОНЦОВКА A — «ЧИСТАЯ КАССА»\n\nТы дёрнул чеку амнезиака класса D прямо в вытяжку.\nУтром продавец открыл точку, удивился горам пепла,\nвыписал себе кофе и пробил первую одноразку.\nГде-то внизу счётчик ККТ тикнул с нуля.\n\nЦикл Амнезиака+ готов. Постоянный бонус: +%d%% ко всему.", "en": "ENDING A — 'CLEAN REGISTER'\n\nYou popped a Class-D amnestic right into the exhaust duct.\nNext morning the clerk opened up, shrugged at the ash,\nsipped coffee, and rang up the first disposable vape.\nDown below, the KKT counter ticked back to zero.\n\nAmnestic Cycle+ unlocked. Permanent bonus: +%d%% to all yields."},
	"end_b_text": {"ru": "КОНЦОВКА B — «СЕТЕВОЙ ВЫХЛОП»\n\nТы залил все 18 протоколов и 40 досье в открытый доступ.\nК утру у «Дым'ОК» в НСК и КРСК выстроилась очередь\nпосмотреть на живую аномалию и сфоткаться с ДЫМ'ОК-777.\nФонд выписал тебе пожизненный штраф по статье,\nно выручка взлетела в ебеня.\n\nЦикл Амнезиака+ готов. Постоянный бонус: +%d%% ко всему.", "en": "ENDING B — 'NETWORK BLOWOUT'\n\nYou dumped all 18 protocols and 40 dossiers online.\nBy dawn, lines wrapped around both NSK and KRSK shops\njust to take selfies with DYM'OK-777.\nThe Foundation slapped you with a lifetime fine,\nbut daily revenue blasted straight into orbit.\n\nAmnestic Cycle+ unlocked. Permanent bonus: +%d%% to all yields."},
	"end_keep_playing": {"ru": "ИГРАТЬ ДАЛЬШЕ", "en": "KEEP PLAYING"},
	"end_prestige": {"ru": "ЦИКЛ АМНЕЗИАКА+ (×%.2f)", "en": "AMNESTIC CYCLE+ (×%.2f)"},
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

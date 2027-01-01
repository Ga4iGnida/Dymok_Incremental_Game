# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (`v1.1.0`)

**Релизная версия:** `v1.1.0` (согласовано в `project.godot` и `export_presets.cfg`).  
**Рабочая ветка:** `release/dymok-night-intake` (проверенный код: `2112f5d`, run **`53205526843`**).  
**Репозиторий:** https://github.com/Ga4iGnida/Dymok_Incremental_Game  
**Web (GitHub Pages):** https://ga4ignida.github.io/Dymok_Incremental_Game/  
**Releases:** https://github.com/Ga4iGnida/Dymok_Incremental_Game/releases

## Итог финального прохода `v1.1.0`
1. **Типографика и визуальная цельность (`2112f5d`):**
   - `PixelifySans.ttf` (неполная кириллица) полностью заменён на **`Golos Text`** (`assets/fonts/GolosText.ttf`, SIL OFL 1.1, `FontVariation` `wght: 560`) для всего UI и русского/английского текста; **`Press Start 2P`** (`OFL-1.1`) оставлен для пиксельных заголовков и небуквенных иконок (`₮`, `♦`, `★`, `▲`).
   - Исправлены гигантские смешанные `О`/`П` внутри слов и tofu-квадратики в WebGL; смягчена тень подписей (`1×1`), убран дублирующий стартовый тост на столе.
   - `СХЕМА`: у всех **48 узлов** добавлены различимые 2-строчные бейджи (`R+`, `HP+`, `П2–П6`, `777`, `ЖУК`, `КРС`, `MAX`…), золотая точка/рамка для доступных апгрейдов и белая подсветка выбранного узла.
   - Добавлены 2.5D-детали материальности: фактура дерева на столе и стойке `777`, мерные риски и маховик вентиля на `KRSK-01`, заменены символы `♨`/`◎` на чёткие `▲`/`★`.
2. **Версия, лицензии, приватность:**
   - `project.godot` `config/version="1.1.0"`, `export_presets.cfg` `1.1.0.0`, русская/английская локализация имени (`DYM'OK: Night Intake` / `ДЫМ'ОК: Ночная приёмка`).
   - `THIRD_PARTY_LICENSES.md`, `assets/fonts/OFL-1.1.txt`, `CHANGELOG.md`, `README.md` обновлены; локальные пути и личные данные отсутствуют (**`PII_HITS=0`**, **`PIXELIFY_HITS=0`**, **`SCP_HITS=0`** в пользовательских текстах).

## Проверенный CI (`audit-checks.yml`, run **`53205526843`**, `2112f5d`) — **4/4 `success`**
- **`Headless Logic & Desktop Visual QA`**: **`success`**
  - `audit.log`: **`ALL CHECKS PASSED (0 failures)`**, `config/version == 1.1.0`, **0** `SCP`, **0** `%%`, **0** отсутствующих WebGL-глифов, **0** `ObjectDB` утечек.
  - Прогрессия: `seed=101` **`104.7m`**, `seed=777` **`102.4m`**, `seed=2027` **`102.2m`**, `casual 1.25×` **`104.5m`** (`17/18` записок до финала).
  - `visual.log` (`--audio-driver Dummy`, `2560×1440` + `1600×900`): **`VISUAL SMOKE: 0 failures`**, **0** ALSA ошибок, **0** anchor-варнингов.
- **`Web Export & Headless Browser Smoke`**: **`success`** (`web-qa`).
- **`Export RC Artifacts (windows)` / `(linux)`**: **`success`** (`rc-windows`, `rc-linux`).
- **Визуально просмотрены финальные скриншоты (`53205526843`):** `02-desk-ru`, `05-tree-ru`, `10-777-ru`, `11-krsk-ru`, `16-ending-ru`, `19-desk-en`, `20-777-en`, `22-tree-en` и `web-screens/web-title.png` — везде единый ровный шрифт, без гигантских букв, без tofu и без перекрытий.

## Что не проверялось
1. Живой локальный запуск игры, `--headless --quit` и ручной плейтест на 90–120 минут (запрещены правилами: все прогоны только в GitHub Actions).
2. Прослушивание баланса громкости SFX на реальных колонках/наушниках.

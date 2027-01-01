# SCP-DYM: Ночная смена «Дым'ОК» / Dym'Ok Night Shift (18+)

[![CI](https://github.com/Ga4iGnida/Dymok_Incremental_Game/actions/workflows/ci.yml/badge.svg)](https://github.com/Ga4iGnida/Dymok_Incremental_Game/actions/workflows/ci.yml)
[![Deploy Web](https://github.com/Ga4iGnida/Dymok_Incremental_Game/actions/workflows/deploy-pages.yml/badge.svg)](https://github.com/Ga4iGnida/Dymok_Incremental_Game/actions/workflows/deploy-pages.yml)

**Играть в браузере (GitHub Pages):** https://ga4ignida.github.io/Dymok_Incremental_Game/  
**Релизы (Windows / Linux / Web ZIP):** https://github.com/Ga4iGnida/Dymok_Incremental_Game/releases

Пиксельная **2.5D** инкрементальная игра на **Godot 4.7.2** в сеттинге **SCP × сибирская сеть вейп-шопов «Дым'ОК»** (Новосибирск — *Немировича, 147* и Красноярск).  
Вдохновлено тактильным форматом *Scritchy Scratchy*, *Moth-Eaten*, *Paper Shredder*, *Fortune Mill* и *Sardoinky*. **18+ без цензуры**, с переключателем **RU / EN**.

## Что внутри
- **4 взаимосвязанные станции** (~1.5–2 часа до финала + Престиж):
  1. **Стол НСК (`Немировича, 147`)** — скретч/срыв пиксельных масок (6 тиров, HP 1–4, скретч-билеты 3-в-ряд, сургучные пломбы, жестянки, досье `[УДАЛЕНО]`, кейс `SCP-DYM-001`), 2.5D параллакс, тёплая лампа, дым и пылинки.
  2. **Шредер «Дым-Утиль МК-II»** — переработка дублей и чеков в Пепел/Допуск, нагрев, скрепочный зажор с бонусом за прочистку и автоподача.
  3. **Автомат «ДЫМ'ОК-777»** — 3 барабана с временными баффами и джекпотом `7-7-7`.
  4. **Филиал КРСК (Красноярск)** — Дымовой Контейнер, *Эссенция Тумана* и перекрёстные множители на все станции НСК.
- **Каталог из 40 аномальных объектов** (5 классов SCP) и **18 секретных протоколов-записок**.
- **Дерево Допуска на 48 узлов** от центра `Немировича, 147` + 4 ключевых протокола (Keystones).
- **3 анимированных помощника**: Пепельный Жук, Рука Стажёра, Вытяжка «ЦИКЛОН-04».
- **4 Инцидента ОУС** каждые 3 смены (Утечка дыма, Ревизия ККТ, Скрепочный зажор, Глаз Куратора) + выбор **1 из 3 Протоколов**.
- **2 концовки** + **Цикл Амнезиака+ (Престиж)**, экспорт/импорт сейва JSON.
- **Процедурные пиксельные спрайты и процедурный звук** (Web/Desktop без внешних ассетов).

## Управление
- **ЛКМ (зажать и водить)** — скретч/зачистка маски, разгон дыма при Утечке.
- **`Space`** — удар штампом / прочистка зажора шредера.
- **`1–6`** — переключение вкладок (`СТОЛ`, `777`, `КРСК`, `ДЕРЕВО`, `АРХИВ`, `ОПЦ`).
- **`M`** — звук вкл/выкл · **`L`** — RU/EN · **`Esc`** — вернуться на стол.

## Локальный запуск и сборка (Godot 4.7.2)
- Вёрстка логического канваса: **`1280×720`** (`canvas_items`, отлично масштабируется на `1920×1080` и `2560×1440`!).
- Шрифты (SIL OFL, оффлайн): `Pixelify Sans` и `Press Start 2P` в `assets/fonts/`.
- Импорт и проверка:
  ```powershell
  C:\DymokGame\Godot_v4.7.2-stable_win64.exe --headless --path . --import --quit
  ```
- Экспорт релизов:
  ```powershell
  C:\DymokGame\Godot_v4.7.2-stable_win64.exe --headless --path . --export-release "Windows Desktop" build/windows/SCP-DYM.exe
  C:\DymokGame\Godot_v4.7.2-stable_win64.exe --headless --path . --export-release "Web" build/web/index.html
  ```

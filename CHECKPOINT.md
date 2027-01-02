# CHECKPOINT — ДЫМ’ОК V2 «Вторая подпись» (Package P3)

- **Branch:** `v2/second-signature` (from base RC7 `68b05c6`; `main`, `polish/quality-overhaul`, tags, Pages, releases, and `stash@{0}` untouched)
- **Version:** `2.0.0-p3` (`export_presets.cfg` `2.0.0.5`)
- **Verified code commit:** `b16ead0` (`b16ead018d1d9200969e4c4fcfcebf6665bc41dc`)
- **CI Run (4/4 GREEN, 0 failures, 0 errors, 0 ObjectDB leaks):** `53314236340` (`V2 P3 Checks (Test-Only)`)
  - `V2 Headless Logic & Visual Smoke` — success
  - `V2 Web Export & Chromium Smoke` — success
  - `Export V2 P3 (windows)` — success
  - `Export V2 P3 (linux)` — success

## Verified CI Artifacts (Run `53314236340`)
- `v2-rc-windows`: `54,200,481` bytes (`DYMOK-V2-P3-windows-x86_64.zip`)
- `v2-rc-linux`: `44,678,558` bytes (`DYMOK-V2-P3-linux-x86_64.zip`)
- `v2-web-qa`: `27,369,565` bytes (`DYMOK-V2-P3-web-html5.zip` + Chromium boot PNGs)
- `v2-desktop-qa`: `9,515,493` bytes (14 real-scene PNGs at `1600×934` and `1280×720@150%` RU/EN + logs)

## Completed in P3
1. **Fixed all 3 P2c UI/UX regressions (confirmed in real CI PNGs `03`/`13`/`14`):**
   - Stacked `"На столе: X/Y · В аппарате: Z"` above `"→ Аппарат (N, 85%)"` at all resolutions (zero overlap).
   - Auto-sized Auto-Opener queue pill width (`"Очередь: 2"` / `"Queue: 2"` unclipped at `1280×720@150%`).
   - Added pre-click total price readout on Supplier Shelf cards (`5 шт = 150 ₽ · 10 шт = 300 ₽`, updates on hover/focus of `1`/`5`/`10`/`Max`).
2. **Added Carriers `K` & `S` (distinct mouse + KB gestures, no free gesture-clone buttons):**
   - `K` (`Кофры техники`, `380 ₽`): unclip 2 latches → rotate insert to `0°` → 1-shot housing mark pick (`45%` penalty on miss).
   - `S` (`Переброс НСК-КРСК`, `700 ₽`, unlocks after `017` verified): enter 2-beat visual knock (`• / —`) → 1-shot owning city pick (`50%` penalty on miss).
   - Lower-left overflow shelf keeps the original 2×2 tray (`L`/`F`/`P`/`C`) intact.
3. **KRSK (`Красноярск · Взлётка`) & Story Chain (`Дело №40`):**
   - Fullscreen station using harmonized `krsk_room_v2.png` + `krsk_tank_v2.png` and 3-column wrapping dispatch grid.
   - `017` unlocks KRSK → verify `017` (`+180 ₽`, unlocks `S`) → choose witness (`Л.` or `Т.`) → dispatch desk packs (`+35%`, recharges every 2 manual opens, max 3) → `040` hatch sync (`• —`, gated on witness + `023`/`035`/`037`) → lift `001` crate → Ending A or B.
   - `040` and `001` never drop from regular packs or Auto-Opener.
4. **Optional `777` Cabinet (strictly in-game tokens only):**
   - Fullscreen station using harmonized `slot_room_v2.png` + `slot_cabinet_v2.png` with 3 dynamic reel symbols centered inside the physical recesses.
   - Tokens earned only via category Lv-ups (`+1`) and every 8 opened packs (`+1`); zero ruble-to-token conversion; never required for endings.
   - Atomic 1-token `Forecast` (next 3 manual opens `+25%` rare) and `Pull` (1/3 each: `2×` voucher, bonus pack, or bust/loss), committed before return with save-fault rollback.
5. **Endings A & B + `Дело 39/40` Journal:**
   - Harmonized `ending_a_v2.png` / `ending_b_v2.png`, witness-tailored epilogues (`Л.` vs `Т.`), archive replay with zero duplicate awards.
   - `Дело 39/40` shows 8-clue progress chain, recorded organic `source` per find, and replay buttons for unlocked endings.
   - Progressive 6-tab bottom nav (`Стол`, `КРСК`, `777`, `Вещи`/`Оснастка`, `Дело`, `Ещё`/`Настройки`) fits cleanly inside `1280px` at `150%`.
6. **Art & Font Quality:**
   - Harmonized all P3 assets via `tools/gen_v2_p3_art.py` (documented in `docs/ART_PROVENANCE.md`).
   - 100% RU/EN key & format-specifier parity (`202` keys) and 100% glyph coverage on both Terminus Pixel and Golos Smooth fonts.
7. **Organic Route Verification (CI `v2_audit_checks.gd`, 0 failures):**
   - Two independent clean-profile routes reached Ending A (witness `Л.`) and Ending B (witness `Т.`) with **8/8 core clues, 0 prestige, and 0 777 spins** (`sources`: `005: starter_L`, `012: pack_P`, `014: pack_K`, `017: pack_C`, `023: pack_K`, `035: pack_S`, `037: pack_S`, `040: hatch_sync`).
   - Note: test routes inject operating cash (`25 000 ₽`) solely to skip the wait between pack purchases while still buying and opening packs organically through real game actions.

## Visually Inspected Real CI PNGs
- `v2-p3-03-desk-stacks-auto-ru-1600.png` — counts stacked cleanly above Auto button, pre-click `5 шт = 150 ₽` visible, `K`/`S` stacks seated on overflow shelf.
- `v2-p3-04-carrier-F-ru-1600.png`, `v2-p3-05-carrier-K-ru-1600.png`, `v2-p3-06-carrier-S-ru-1600.png` — crisp distinct carriers, clean hit zones.
- `v2-p3-07-krsk-station-ru-1600.png` — full-rect frosty room, tank on grate floor, 3-col dispatch grid unclipped.
- `v2-p3-08-slot777-ru-1600.png` — full-rect brick backroom, cabinet on counter, 3 reel symbols centered inside recesses.
- `v2-p3-09-case-story-ru-1600.png` — 8-clue progress bar, clue sources, replay button.
- `v2-p3-10-ending-a-ru-1600.png` & `v2-p3-11-ending-b-en-1600.png` — fixed `b16ead0` layout, full art + witness-specific epilogue + stats + both buttons visible and unclipped.
- `v2-p3-13-compact-150-ru-1280.png` & `v2-p3-14-compact-150-en-1280.png` — unclipped queue pill, all 6 nav buttons inside `1280px`, zero overlap.
- `v2-web-desk-005.png` — clean WebGL boot.

## Honest Unverified Limits
- **No live human playtest:** subjective fun, tactile feel, and real-world shift duration have not been measured by a player.
- **No non-Dummy audio listening:** CI runs with `--audio-driver Dummy`.
- **No local Windows GPU launch:** all runtime checks ran inside GitHub Actions CI only (zero local Godot/browser execution per repo rules).

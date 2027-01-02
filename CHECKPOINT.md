# CHECKPOINT — ДЫМ’ОК V2 «Вторая подпись» (Package P4)

- **Branch:** `v2/second-signature` (from base RC7 `68b05c6`; `main`, `polish/quality-overhaul`, tags, Pages, releases, and `stash@{0}` untouched)
- **Version:** `2.0.0-p4` (`export_presets.cfg` `2.0.0.6`)
- **Verified code commit:** `9dc3ca4` (`9dc3ca42881104352f8068c8397e5a282c2cac44`)
- **CI Run (4/4 GREEN, 0 failures, 0 errors, 0 ObjectDB leaks):** `53318777059` (`V2 P4 Checks (Test-Only)`)
  - `V2 Headless Logic & Visual Smoke` — success
  - `V2 Web Export & Chromium Smoke` — success
  - `Export V2 P4 (windows)` — success
  - `Export V2 P4 (linux)` — success

## Verified CI Artifacts (Run `53318777059`)
- `v2-rc-windows`: `54,281,071` bytes (`DYMOK-V2-P4-windows-x86_64.zip`)
- `v2-rc-linux`: `44,759,720` bytes (`DYMOK-V2-P4-linux-x86_64.zip`)
- `v2-web-qa`: `27,451,178` bytes (`DYMOK-V2-P4-web-html5.zip` + Chromium boot PNGs)
- `v2-desktop-qa`: `7,201,656` bytes (15 real-scene PNGs at `1600×934` and `1280×720@150%` RU/EN + logs)

## Completed in P4
1. **Spatial grounding, contact shadows & currency visibility (`KRSK` & `777`):**
   - Grounded `krsk_tank_v2.png` on the steel grate floor and `slot_cabinet_v2.png` on the wooden counter with layered contact shadows (`_stage` custom draw in both views).
   - Added permanent top currency bars (`Касса · Жетоны 777 · Подписи`).
   - Replaced cryptic `L/F/P/C/K/S` KRSK dispatch buttons with localized category names + stack counts (`Крафт · 2 (+~46 ₽)` … `Связь · 1 (+~1 180 ₽)`) and concise dispatch explanation.
2. **3-step interactive Ending A/B epilogues:**
   - Upgraded from static 2 paragraphs to `Сцена 1/3` → `Реакция свидетеля 2/3` → `Последствия 3/3` with `Далее →` / `К выбору` and optional non-coercive `Книга подписей (передача)` button alongside `Остаться за столом` and `В меню`.
3. **Voluntary Shift Handover (Prestige), «Книга подписей» (9 nodes) & 3 Starting Contracts:**
   - 3×3 connected node tree (`Ревизор`, `Бригадир`, `Связной`) with original pixel seals (`seal_rev/brig/link.png`), costs `1/2/3` signatures, strict parent chain, clear owned/available/locked states.
   - 3 starting roles (`rev`: Clamp + free C roll; `brig`: Auto-Opener + Clamp + 3 L packs; `link`: KRSK address + `120 ₽` + 1 F tag + `4/4` dispatches) and 3 optional Tier III contracts (`zero_writeoff`, `hands_free`, `one_line`).
   - Voluntary handover confirmation modal showing exact signature reward breakdown (`017` + clue bundle + ending), explicit `Сбросится` vs `Сохранится` lists, Cancel (`Продолжить эту ночь`) by default, single atomic transaction guarded by `handover_ids[night_id]` and blocked while an active pack is open; full rollback on `primary_write` fault verified in CI.
4. **All 40 unique harmonized finds & 18 notes (`Дело 39/40`):**
   - Harmonized remaining 21 item sprites via `tools/gen_v2_p4_art.py` (`40/40` existing sprites verified in CI, documented in `docs/ART_PROVENANCE.md`).
   - Dual-tab journal: `Находки (N/40)` (acquisition hints + free 1-slot `В следующую поставку` target order for unlocked regular categories, never `001`/`040`) and `Записи (M/18)` (source, fact, character voice, unlock hint; unlocked automatically via `_sync_notes()`).
5. **Responsive Foley audio polish:**
   - Added `pack_buy`, `mistake_buzz`, `handover_chime`, `sig_unlock`, and `note_flip` to `scripts/v2/v2_audio.gd` with clean mute/volume balance and `_exit_tree()` teardown.
6. **Zero-Injection Natural Economy Verification (CI `v2_audit_checks.gd`, 0 failures):**
   - Started from fresh Night #1 (`0 ₽`, `0 XP`, `0` gear, `0` clues, `0` `777` spins, `0` prestige) with **zero injected cash/XP/items/story flags**:
   - Reached **Ending A** with `8/8` core clues, `0` `777` spins, `0` prestige!
   - Exact **simulator counts (NOT human playtest duration)**: `packs_bought: 19`, `packs_opened: 20` (incl. starter `005`), `losses: 1`, `rescues: 0`, `gear_bought: ["clamp", "loupe"]`, `final_cash: 5649`, `items: 16`, `notes: 15`.
   - `282` RU/EN keys, `100%` format-specifier parity, `100%` glyph coverage on both Terminus Pixel and Golos Smooth fonts.

## Visually Inspected Real CI PNGs
- `v2-p4-02-krsk-grounded-ru-1600.png` — tank grounded on grate, crisp `+35% (+50%...)`, readable category buttons, top currency bar.
- `v2-p4-03-slot777-grounded-ru-1600.png` — cabinet grounded on counter, 3 reels centered, top currency bar.
- `v2-p4-05-ending-a-step3-ru-1600.png` & `v2-p4-06-ending-b-step3-en-1600.png` — 3-step epilogue, stats, optional handover button.
- `v2-p4-07-meta-tree-before-ru-1600.png`, `v2-p4-08-meta-handover-confirm-ru-1600.png`, `v2-p4-09-meta-tree-after-contracts-ru-1600.png` — 3×3 tree with seals, Reset-vs-Kept modal, unlocked cyan branch & contracts.
- `v2-p4-10-new-night-brig-ru-1600.png` — Night #3 Brigadier with Auto-Opener, Clamp & `×3` Kraft packs already mounted.
- `v2-p4-11-case-40-items-ru-1600.png` & `v2-p4-12-case-18-notes-ru-1600.png` — 40 finds (target order) & 18 notes tabs.
- `v2-p4-13-compact-150-ru-1280.png`, `v2-p4-14-compact-150-en-1280.png`, `v2-p4-15-meta-compact-150-ru-1280.png` — all 7 compact nav tabs fit inside `1280px`, wrapped tree node text unclipped.

## Honest Unverified Limits
- **No live human playtest:** subjective fun, tactile pacing, and real-world duration are not proven by CI simulator counts.
- **No non-Dummy audio listening:** CI runs with `--audio-driver Dummy`.
- **No local Windows GPU launch:** all runtime verification ran inside GitHub Actions CI only (zero local Godot/browser execution per repo rules).
- **Ready for P5:** independent balance/UX/art/story evaluation and owner release-candidate packaging (not public release yet).

# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch — `1.2.0-rc7`, Final Limited Package)

## Current State (`1.2.0-rc7` — Owner Preview Ready, Unpublished)
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest:** `RC_MANIFEST.json` — `1.2.0-rc7` (`UNPUBLISHED_RC7_OWNER_PREVIEW`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** All 4 RC6-final blockers, Q5 simulation fixes, Z4 unified ending exit, and honest Q2/Q9 checks are complete and verified **4/4 GREEN** in GitHub Actions CI. Ready for owner personal preview.
- **Verified 4/4 GREEN CI Run (code commit `3940e83`):**
  - Run `53263243932` — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (1m39s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`)
    - `Web Export & Headless Browser Smoke`: **success** (3m32s, `Q7 STORAGE WARN VISIBLE: true`, `B1 WEB PERK EXPORT`, `B1 WEB ENDING EXPORT`, `B1 WEB RECOVERED FINAL`, `T7 LOAD ERROR OVERLAY VISIBLE: true`, **0 page/console errors**)
    - `Export RC Artifacts (windows)`: **success** (34s — artifact `rc-windows` / `DYMOK-windows-x86_64.zip`, **50M**)
    - `Export RC Artifacts (linux)`: **success** (37s — artifact `rc-linux` / `DYMOK-linux-x86_64.zip`)
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact. Untracked `scratch/` not committed.

## RC7 Fact-Sheet (4 Final Blockers + Q5 + Z4 + Q2/Q9)
> Per Astra RC6 final audit: no art/story/architecture redesign, no economy price changes, and **no formal 82-ID recount**.

| Item | Status | Fix & CI Evidence (`53263243932` / `3940e83`) |
|---|---|---|
| **Blocker 1 (P0)** — Persistent write refusal traps Perk Draft & Ending A/B | **FIXED & CI-VERIFIED** | Added inline red recovery bar (`RETRY` / `EXPORT JSON` / `EXIT TO DESK`) in `PerkDraftView` & `EndingView`; `GameState.export_current_json_now()` triggers real Web JSON download (`JavaScriptBridge.download_buffer`) or desktop clipboard; deferring leaves `pending_perk_choices` / `vault_unlocked` intact with Desk `CLAIM PERK (N)` button. Desktop: `PASS BLOCKER 1 (DESKTOP FAULT RECOVERY)`. Web Playwright: `B1 WEB PERK EXPORT: {"pending":3,"perks":0}`, `B1 WEB ENDING EXPORT: {"chosen":"","vault":true}`, `B1 WEB RECOVERED FINAL: {"chosen":"a","perks":["p_nail"],"pending":0}`. Screenshots: `web-blocked-perk-err.png`, `web-blocked-ending-err.png`. |
| **Blocker 2 (P1)** — In-game import `pending_perk_choices` lost on Settings exit | **FIXED & CI-VERIFIED** | Unified `_sync_pending_perk_modal()` call inside `_switch_tab()` (skipped only when `_perk_draft_deferred` or on Settings/Pause). Desktop CI: `PASS BLOCKER 2 (ALL 4 SETTINGS EXIT PATHS)` — Back button, `Esc`, `Digit1`, and real HUD tab click all show the exact 3 pending options once. |
| **Blocker 3 (P1)** — Hidden result card freezes 777/KRSK; blank KRSK button | **FIXED & CI-VERIFIED** | Scoped `"reading"` pause strictly to `_desk.is_result_open() and _cur_tab == "desk"`; extracted `KrskStation._update_live_readouts()` called from both `_refresh()` and `_process()`. Desktop CI: `PASS BLOCKER 3 (HIDDEN READING CARD + 777 + KRSK)`. Visually verified `11-krsk-ru.png` (`КОНДЕНС +77≈ [C]`) & `11b-krsk-vent-ru.png` (`КОНДЕНС +66≈ [C]`). |
| **Blocker 4 (P1)** — HUD Pause & RU Sound clipped at 150% `1280×720` + `EXHAUST FAN` overlap | **FIXED & CI-VERIFIED** | Capped HUD font scaling (`fs_cap = 1.18`), zeroed dead min-widths, collapsed secondary goal bar/label under 125/150% + CCTV, localized RU mute label (`ЗВУК`/`ВЫКЛ`), set `clip_text = true` on all Desk left-rail buttons (`end.x = 316 < 380`). Verified all 12 combos (`ru`/`en` × `100/125/150%` × CCTV off/on) keep Mute & Pause inside `1280px` + real Pause click at 150% RU/EN with CCTV. Visually verified `31-heavy-150-ru-1280.png`, `31b-heavy-150-en-1280.png`, `31c-hud-cctv-150-ru-1280.png`, `31d-hud-cctv-150-en-1280.png`. |
| **Z4** — Unified Ending exit & audio restore | **FIXED & CI-VERIFIED** | Both `KEY_ESCAPE` and Stay button call `EndingView.close_post()`; `"climax"` audio restores only when `vault_unlocked && ending_seen == ""`, otherwise restores `_cur_tab` (`"desk"`). Verified in `PASS BLOCKER 1 (DESKTOP FAULT RECOVERY) + Z4 (UNIFIED ENDING EXIT)`. |
| **Q5** — Simulation clock / double-payout / minimal-tree / card-vs-clue fixes | **FIXED & CI-VERIFIED** | `step_simulation(0.25)` × 4 substeps per 1.0s (fixed 4× clamp distortion); removed duplicate `resolve_slot_spin()` after `commit_slot_spin()`; genuinely minimal `no_bets_min_tree` spine (`17/48` nodes, 0 bets/helpers/KRSK/shredder/777); separated `confirmations_count` (`cards=`, mandatory card popups) from `clue_events_count` (`clues=`) **after** random note roll. **No economy prices changed.** |
| **Q9** — Active-shift 120-frame profiler | **FIXED & CI-VERIFIED** | Dismissed open discovery card and asserted `not _gs.is_paused()` before profiling: `PERF Q9 FULL-SCENE (120 frames, overloaded desk, Mesa llvmpipe): p50=23.67ms p95=26.55ms max=28.82ms` (`30-overload-01.png` confirmed active unpaused crate/smoke/shredder); `120` late-game sim ticks: `p50=3us p95=5us`. |
| **Q2** — Real-input vs prepared-fixture honesty | **FIXED & CI-VERIFIED** | Q2-KB now holds real `Input.parse_input_event(KEY_E)` through Godot's real frame loop (instead of calling `mask._process(0.06)` directly). Fixture setup steps (cash grant, shift end timer, incident trigger) are explicitly tagged `[PREPARED_FIXTURE]` in logs. |

### Truthful Post-Fix Q5 Model Results (`53263243932`, **zero price changes**)
| Policy | Tree | Goal (model) | Packs (hum / coop / auto) | Cards / Clues | Repeat Max (post-crew) | Finds / Notes / Beats |
|---|---:|---:|---|---:|---:|---|
| `no_bets_min_tree` | 17/48 | **136.1m** | 3189 (3189 / 0 / 0) | 43 / 653 | 2482 (0) | 39/40 · 15/18 · 6/6 |
| `active_777_krsk` | 48/48 | **20.5m** | 6842 (8 / 550 / 6284) | 44 / 192 | 17 (17) | 39/40 · 16/18 · 6/6 |
| `manual_preserve_seals` | 48/48 | **50.4m** | 1210 (1210 / 0 / 0) | 45 / 237 | 640 (640) | 39/40 · 16/18 · 6/6 |
| `early_automation` | 48/48 | **22.9m** | 7076 (5 / 626 / 6445) | 43 / 217 | 12 (12) | 39/40 · 16/18 · 6/6 |

- **Organic Routes (0 bets, minimal 17-node tree):** Route A (early condense) = **133.6m** · Route B (zero condense) = **129.4m**.
- **Important honest note:** These are automated model times, **not** measured human playthrough pacing (`B1`).

### Honest Unverified Limits
- **Human playthrough (`B1`):** No live human 90–120m end-to-end session has been played or timed.
- **Audio listening (`Z6` / `Q8`):** No human listening pass or live non-Dummy mixer capture was performed (`ubuntu-latest` uses `--audio-driver Dummy`).
- **Windows GUI execution:** Windows RC7 zip (`DYMOK-windows-x86_64.zip`, 50M, run `53263243932`) was built & zip-verified in CI, but not launched on a local Windows GPU (ready for owner preview).
- **No local Godot/browser/test runs** were performed; all verification ran strictly in GitHub Actions CI.

---

## Previous Milestone Archive — `1.2.0-rc6` (Pack 3)
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest (historical):** `1.2.0-rc6` (`UNPUBLISHED_RC6_PACK3_VERIFIED`)
- **Release Gate:** Historical checkpoint retained below for traceability.
- **Verified 4/4 GREEN CI Run (code commit `f948da1`):**
  - Run `53256654040` — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (1m37s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, `PASS Q2 KEYBOARD-ONLY E2E`, `PASS Q2 MOUSE-ONLY E2E`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`)
    - `Web Export & Headless Browser Smoke`: **success** (3m6s, `0px` overlay alignment at `1440×900` & `1280×720`, `Q7 STORAGE WARN VISIBLE: true`, `T7 LOAD ERROR OVERLAY VISIBLE: true` on aborted `index.pck`, **0 page/console errors**)
    - `Export RC Artifacts (windows)`: **success** (44s)
    - `Export RC Artifacts (linux)`: **success** (33s)
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 3 Summary (Astra RC3 §5/§7.3 — «Читаемость и доказательство управления»)
1. **Localization, Format Parity & Glyph Audit (`scripts/core/loc.gd`, `scripts/core/data_registry.gd`, `tests/run_audit_checks.gd`):**
   - **`L3`:** Localized `"%d ЖЕТ"` in Slot 777 receipt, `"УДАРНЫЙ ФОРСАЖ 35с!"` consumable toast, Russian seconds (`с` instead of `s`) across HUD/buffs/audit timer/777 paytable, and localized JSON placeholder `{ Данные сохранения JSON }`.
   - **`L4`:** Reworded `sl_luck` and `p_tok` descriptions to describe reel luck weights honestly instead of raw jackpot %.
   - **`L5`:** Replaced rude syntax error text with constructive `"Ошибка синтаксиса JSON — проверь скобки и кавычки."`; `×10` RU/EN parity verified.
   - **`L6`:** Automated CI checks passed across **385** `Loc.STRINGS` keys for exact RU/EN format-specifier parity and **0 missing UI font glyphs** (caught and fixed `●` U+25CF → `•` U+2022).
2. **UX, Unified Text Scaling, Focus & Caching (`scripts/core/palette.gd`, `scripts/ui/skill_tree_view.gd`, `scripts/ui/catalog_view.gd`, `scripts/ui/settings_view.gd`, `scripts/ui/hud.gd`, `scripts/main.gd`, `scripts/gameplay/desk_station.gd`):**
   - **`U13`:** Unified `Palette.scaled_fs()` (`1.50` cap) & `reapply_scale_recursive()` wired across all stations, HUD, and overlays when `settings_changed` fires.
   - **`U5`:** Explicit directives for `protocol_stage` `1`/`2`, `ms_t4`, `ms_t5`, and `ms_t6` instead of falling back to 42M.
   - **`U6`:** `SkillTreeView._node_size(def)` shared between `_hit_node()` and `_draw_map()` so hitboxes equal drawn nodes at 100%/125%/150%.
   - **`U8`:** Removed forced Catalog mode switch on tab open; unlocked notes are focusable `Button`s (`Enter`/`Click`) retaining keyboard focus safely via `_focus_note_if_alive()`.
   - **`U9`:** Non-clobbering `_toast_queue` (survives tab switches), actual note numbers (`#9`, `#14`, `#17`) instead of array count, and slim bottom-edge `_beat_panel` (`y=666`, `MOUSE_FILTER_IGNORE` so it never steals clicks from 777 `_btn_spin` or overlaps KRSK `ТУМАН`).
   - **`U12`:** Title screen distinguishes Fresh Audit+ (`prestige > 0 && opened_count == 0`) with `Новая Ревизия+N` metadata and CTA before parcel #1 (`01c-title-audit-plus-ru.png`).
   - **`U14`:** Reduced-motion CCTV reaction window widened to `6.5s` vs normal `4.2s` (CI verified).
   - **`T4` / `T6`:** Hidden `DeskStation` and idle hidden `SlotStation` skip `_process()`; `CatalogView` caches all 40 object `Button` instances in `_obj_cells` (reused across refreshes, CI verified).
3. **Visual Feedback & Semantic Art Patches (`assets/art/items/`, `scripts/gameplay/desk_station.gd`, `scripts/gameplay/slot_station.gd`, `scripts/gameplay/krsk_station.gd`):**
   - **`A4`:** Upgraded 4 semantic items to `256×256` RGBA with clean transparent corners: `dym_001.png` (cropped directly from painted chest in `ending_b_scene.png` + mist glow + `№001` badge), `dym_017.png` (`КРАСНЫЙ 45`, `33 087 ₽`, `Л.` stamp), `dym_026.png` (painterly violet-aged thermal receipt tape from `dym_018.png` with `НДС: 20%`, `ДУША`), `dym_037.png` (`ПРАЙС · 1998`, `№001 ×10` stamp).
   - **`A2` / `A6`:** Tinted parcel-reactive desk lamp halo; animated 777 brass lever pull, spinning reel blur/offset & tray win glint (`10b-777-spinning-ru.png`); KRSK rising valve steam puffs & conduit surge pulse (`11b-krsk-vent-ru.png`).
4. **Audio Fixes (`scripts/core/audio_synth.gd`, `scripts/ui/settings_view.gd`):**
   - **`Z1`:** `play_shred()` modulates desk ambient hum pitch (`1.0 → 1.08`) and resonance (`+2 dB`), verified in CI.
   - **`Z3` / `Z4`:** Dual priority `_alarm_players` prevent truncating simultaneous `jam` + `audit`; import plays soft `"buy"` only when unmuted; importing a muted save enforces `AudioSynth.muted = true`; returning from `end_b` restores `mus_shift` & `amb_desk`.
   - **`Z6`:** Loop diagnostics now measure `wrap_jump` & `wrap_rms_diff` across the playable boundary: all 9 music/ambient loops pass `wrap_jump <= 0.0005` & `wrap_rms <= 0.0060`.
5. **Web Error Overlay (`T7`) & E2E Evidence (`Q2, Q3, Q6, Q9`):**
   - Added Playwright step 8 aborting `**/index.pck` with HTTP 500 → confirmed `#dymok-err-overlay` & `#dymok-retry-btn` visible (`web-screens/web-load-error.png`).
   - Enabled `html/export_icon=true` (`T8`).
   - Added dedicated real-input `PASS Q2 KEYBOARD-ONLY E2E` & `PASS Q2 MOUSE-ONLY E2E` routes (using `root.push_input(...)`, zero `pressed.emit()`) in `tests/run_visual_smoke.gd`.
   - Full-scene `Q9` profiling (`120` rendered frames on overloaded desk, software Mesa llvmpipe): **`p50=23.06ms p95=24.03ms max=25.68ms`** (plus `120` late-game sim ticks: `p50=3us p95=5us`), with 6 consecutive overloaded frames `30-overload-01..06.png`.

## Key Audio & Perf Measurements (`53256654040` / `f948da1`)
- `PERF Q9 (120 late-game sim ticks): p50=3us p95=5us`
- `PERF Q9 FULL-SCENE (120 frames, overloaded desk, Mesa llvmpipe): p50=23.06ms p95=24.03ms max=25.68ms`
- `mus_title` (36s, peak `0.323`, `wrap_jump=0.0001`), `mus_shift` (48s, peak `0.314`, `wrap_jump=0.0002`), `mus_climax` (36s, peak `0.319`, `wrap_jump=0.0002`), `mus_end_a` (32s, peak `0.282`, `wrap_jump=0.0001`), `mus_end_b` (32s, peak `0.337`, `wrap_jump=0.0002`)
- `amb_title` (16s, peak `0.206`, `wrap_jump=0.0005`), `amb_desk` (20s, peak `0.137`, `wrap_jump=0.0002`), `amb_777` (16s, peak `0.155`, `wrap_jump=0.0005`), `amb_krsk` (20s, peak `0.258`, `wrap_jump=0.0005`)
- `foley_pack` (7.0s, peak `0.520`, tail `0.000`)

## Visual Artifact Inspection (`53256654040`)
- `ci-screens/10b-777-spinning-ru.png`: Mechanical lever deflected downward, reel blur strips, RU paytable (`57с`, `66с / 31с`), `ЗАПИСКА #17!`, bottom strip clear of `_btn_spin`.
- `ci-screens/11b-krsk-vent-ru.png` & `29-krsk-protocol-ru.png`: Steam puffs, conduit pulse, pulsing cyan coax ring, `ТУМАН: +3.0≈/с` unobstructed, `ОТВЕТИТЬ КЛАПАНОМ ВЗЛЁТКЕ [V]` clear.
- `ci-screens/13c-catalog-a4-ru.png`: Painterly violet thermal tape `ЛОТ-026` & crimson-stamped `ЛОТ-017` visible cleanly in Catalog.
- `ci-screens/14b-notes-focus-ru.png`: Crisp `•` bullet, retained cyan focus ring on `№01` after Enter, `ЗАПИСКИ (8/18 · +7)` badge. *(Minor non-blocking polish note: right `_detail_meta` line touches card right border.)*
- `ci-screens/01c-title-audit-plus-ru.png`: `Новая Ревизия+1 · Опись 1/40 · Записок 1/18` + `НОВАЯ РЕВИЗИЯ+` CTA clearly shown before parcel #1.
- `ci-screens/31-heavy-150-ru-1280.png`, `31b-heavy-150-en-1280.png`, `12c-tree-1280-scale150-ru.png`: Readable 150% overloaded desk RU/EN & Tree. *(Minor non-blocking 150% `1280×720` polish notes: `EXHAUST FAN [F] (100%)` extends behind the center discovery modal; Tree header `СХЕМА ПОДСОБКИ · НЕМИРОВИ…` clips near jump button.)*
- `web-screens/web-load-error.png` & `web-screens/web-storage-fail.png`: Bilingual load-error/Retry overlay on `.pck` failure; localized placeholder & unobstructed storage warning banner below HUD tabs.

## Honest Audit ID Matrix — All 82 Original IDs
> Progression: Astra RC3 `17 DONE / 58 PARTIAL / 7 OPEN` → RC4 `31 / 45 / 6` → RC5 `45 / 33 / 4` → **RC6: `69 DONE · 13 PARTIAL · 0 OPEN`**.

### Integrity & Saves (`S1–S7`)
| ID | Pri | RC6 | Evidence |
|---|---|---|---|
| S1 | P0 | **DONE** | Strict type checks reject malformed JSON in desktop & Web CI. |
| S2 | P0 | **DONE** | Validated `backup_current_save()`; `.bak Shift 9` survives 18 fault injections. |
| S3 | P1 | **DONE** | Transactional `commit_slot_spin()`. |
| S4 | P1 | **DONE** | Persistent `pending_perk_choices` (+ consumables) & P2/P6 `hp_rle` across 2 reloads. |
| S5 | P1 | **DONE** | Atomic 2-step Wipe/Prestige; no `.bak` resurrection. |
| S6 | P1 | **DONE** | `save_status_changed` wired; Web blocked-IndexedDB banner cleanly below HUD. |
| S7 | P2 | **DONE** | Strict sanitization invariants, legacy migrations & `vault_unlocked` gate. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| U1 | P1 | **DONE** | Nested reading/manual pause & timer freeze. |
| U2 | P0 | **DONE** | Focus capture across modals & Title `[S]`. |
| U3 | P1 | **DONE** | Stale LMB fix & P2 choice lock. |
| U4 | P1 | **DONE** | First-discovery card waits with combo/threats paused. |
| U5 | P1 | **DONE** | Explicit directives for P4–P6 & `protocol_stage` 1/2. |
| U6 | P1 | **DONE** | `_node_size(def)` unifies hitbox & draw size at 100%/125%/150%. |
| U7 | P1 | **DONE** | Tree selects first actionable node. |
| U8 | P1 | **DONE** | No forced Catalog mode switch; focusable keyboard-read notes keep focus (`14b-notes-focus-ru.png`). |
| U9 | P2 | **DONE** | Non-clobbering `_toast_queue`, true note numbers (`#9`/`#14`/`#17`), bottom beat strip. |
| U10 | P2 | **DONE** | `_change_tier()` queues next batch without resetting active parcel. |
| U11 | P2 | **PARTIAL** | Real mouse/key work everywhere; minor bottom beat strip overlap on 150% Tree. |
| U12 | P2 | **DONE** | Fresh Audit+ clearly recognized on Title before parcel #1 (`01c-title-audit-plus-ru.png`). |
| U13 | P2 | **PARTIAL** | Unified `reapply_scale_recursive()` works; minor 150% `1280×720` clip on `EXHAUST FAN` / Tree header. |
| U14 | P1 | **DONE** | Reduced-motion widens CCTV window to `6.5s` vs `4.2s` (CI verified). |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | RC6 | Evidence |
|---|---|---|---|
| A1 | P0 | **DONE** | Standalone doorway Title, Desk, 777, KRSK, and ending scenes. |
| A2 | P1 | **DONE** | Parcel-tinted desk lamp halo light response added in `DeskStation._draw()`. |
| A3 | P0 | **DONE** | 6 wrap sets with inner liner, shadow, and pre-rolled object reveal. |
| A4 | P1 | **DONE** | Semantic painterly updates for `dym_001`, `dym_017`, `dym_026`, `dym_037` (`13c-catalog-a4-ru.png`). |
| A5 | P1 | **DONE** | Foreground FX layer and targeted helper hand. |
| A6 | P2 | **DONE** | Animated 777 lever/blur/glint (`10b`) & KRSK steam/conduit pulse (`11b`). |
| A7 | P2 | **DONE** | Distinct early vs late room progression. |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| G1 | P0 | **PARTIAL** | Routine handoff belt cuts post-crew repeats (`repMax=4`); human feel/variety playtest unperformed. |
| G2 | P1 | **PARTIAL** | Combo decay bar shown; subjective bump feel unplaytested. |
| G3 | P1 | **DONE** | Shredder hot zone `[55, 90)` matches preview & multiplier. |
| G4 | P1 | **DONE** | Exact mixed-batch preview == actual ash (CI verified). |
| G5 | P1 | **DONE** | Slot 777 buff duration `int(round(...))` parity (CI verified). |
| G6 | P1 | **DONE** | Slot 777 cash wins excluded from `lifetime_tugriki`. |
| G7 | P1 | **DONE** | KRSK condense/redline/danger thresholds unified. |
| G8 | P1 | **DONE** | KRSK `syn["slot"]` scales Slot 777 cash/ash/mist wins. |
| G9 | P2 | **DONE** | Intern Hand never breaks seals in `preserve_seals` mode. |
| G10 | P2 | **DONE** | Late belt never touches known clues (`012/023/040`) or Crate #001. |
| G11 | P1 | **PARTIAL** | `active_clear` Ash bonus & distinct headers wired; separate screenshot of both headers not captured. |

### Balance & Progression (`B1–B5`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| B1 | P0 | **PARTIAL** | 4-policy unified sim: `34.1–62.2m` bot model time; **real human playthrough unmeasured**. |
| B2 | P1 | **PARTIAL** | Legacy threshold reconciliation + 4-policy verified; human late-pacing feel unmeasured. |
| B3 | P1 | **DONE** | Both `42M ₮` AND `tier_6` required before protocol starts. |
| B4 | P1 | **DONE** | `a_fine` capped at `85%` + `would_node_have_effect()` blocks zero-effect buys. |
| B5 | P1 | **PARTIAL** | Post-crew `repMax=4` with belt; `manual_preserve_seals` `repMax=34` by design. |

### Narrative & Lore (`N1–N9`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| N1 | P0 | **DONE** | Two-step coax knock + KRSK valve answer before Crate #001, survives reload (`29-krsk-protocol-ru.png`). |
| N2 | P1 | **PARTIAL** | Solo/Co-op/Belt summary counters separated; prose alignment optional. |
| N3 | P2 | **DONE** | Folder L. `33,087 ₽` persists into Catalog (`dym_017`) and Ending A/B beat 2. |
| N4 | P2 | **DONE** | All 6 `STORY_BEATS` wired & verified firing exactly once across all 4 policies. |
| N5 | P2 | **DONE** | Strict causal 18 notes: only `n06`/`n11` in random pool; `n16` strictly on raise. |
| N6 | P1 | **PARTIAL** | Clue badge added on Desk card; full 8-clue narrative playtest optional. |
| N7 | P1 | **DONE** | Ending A/B panoramas distinct, mutually exclusive per cycle, idempotent. |
| N8 | P1 | **DONE** | Ending summary delta updates accurately (`+1/+1`, `+0/+0`). |
| N9 | P1 | **DONE** | Truthful Prestige compare modal with actual `catalog/40`, `notes/18`, endings. |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| Z1 | P1 | **DONE** | 5 music + 4 ambient WAVs + shred-hum ambient pitch/resonance modulation (CI verified). |
| Z2 | P1 | **DONE** | 6 material scratch + dup + A/B SFX wired. |
| Z3 | P1 | **DONE** | Dual priority alarm voices prevent truncation; muted-safe import chime. |
| Z4 | P1 | **DONE** | Muted save import enforces `muted = true`; return from `end_b` restores `mus_shift`/`amb_desk`. |
| Z5 | P2 | **DONE** | `AudioSynth.play_shred()` uses isolated `_audio_rng`. |
| Z6 | P2 | **PARTIAL** | All 9 loops pass `wrap_jump <= 0.0005` & `wrap_rms <= 0.0060`; **human listening unperformed**. |

### Tech & Build (`T1–T8`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| T1 | P1 | **DONE** | Web rich-profile persistence & blocked-IndexedDB warning verified. |
| T2 | P1 | **DONE** | Import/copy/edit separation; TextEdit blocks hotkeys. |
| T3 | P1 | **DONE** | Single unified `GameState.step_simulation()` clock. |
| T4 | P1 | **DONE** | Hidden `DeskStation` & idle hidden `SlotStation` skip `_process()`. |
| T5 | P2 | **DONE** | `MaskCanvas` ticks only active hit-cooldown cells. |
| T6 | P2 | **DONE** | `CatalogView` caches & reuses 40 object `Button` instances (CI verified). |
| T7 | P2 | **DONE** | Web `.pck`-abort error/retry overlay verified in Chromium (`web-load-error.png`) + `focus-visible`. |
| T8 | P3 | **PARTIAL** | `html/export_icon=true` enabled; dedicated Windows `.ico` deferred P3. |

### Localization (`L1–L6`)
| ID | Pri | RC6 | Evidence |
|---|---|---|---|
| L1 | P1 | **DONE** | English short Tree node labels. |
| L2 | P1 | **DONE** | `LOT-` / `ЛОТ-` code formatting and locked note keys. |
| L3 | P1 | **DONE** | Localized `ЖЕТ`, `УДАРНЫЙ ФОРСАЖ 35с!`, RU `с`, JSON placeholder. |
| L4 | P1 | **DONE** | Honest reel luck weight descriptions for `sl_luck` & `p_tok`. |
| L5 | P1 | **DONE** | Constructive JSON syntax error message & `×10` RU/EN parity. |
| L6 | P1 | **DONE** | 385-key format-specifier parity & 0 missing UI font glyphs (`●`→`•` fixed). |

### QA & CI (`Q1–Q9`)
| ID | Pri | RC6 | Evidence / Remaining Gap |
|---|---|---|---|
| Q1 | P0 | **DONE** | 18 fault-injection scenarios, `wipe_all()` persistence, 0/10/11/12 perk reloads green. |
| Q2 | P0 | **DONE** | `PASS Q2 KEYBOARD-ONLY E2E` & `PASS Q2 MOUSE-ONLY E2E` via real `root.push_input(...)`. |
| Q3 | P0 | **DONE** | Complete screenshot suite incl. `02d-p0..p5`, `10b`, `11b`, `13c`, `14b`, `01c`, `31`/`31b`, `12c`, `29`. |
| Q4 | P1 | **DONE** | Mixed scrap, failure receipts, clip button, `U9`/`U14`, `Z1–Z6` all verified in CI. |
| Q5 | P1 | **DONE** | 4-policy unified-step benchmark + 2 full organic A/B routes from 0 (no cash injection, 0 bets). |
| Q6 | P2 | **DONE** | `1440×900` & `1280×720` `0px` Web overlay + `31`/`31b` 150% RU/EN overloaded desk. |
| Q7 | P1 | **DONE** | Web rich-profile download/import/cancel/confirm/reload + unobstructed storage-warn banner. |
| Q8 | P1 | **PARTIAL** | 10 WAVs & 6 consecutive overload frames captured; `--audio-driver Dummy` cannot capture live mixed audio bus output on headless `ubuntu-latest`, and **human listening unperformed**. |
| Q9 | P2 | **DONE** | Full-scene 120-frame Mesa llvmpipe profile (`p50=23.06ms p95=24.03ms max=25.68ms`) + `30-overload-01..06.png`. |

## Honest Limits (What Was Not Checked)
- No local Godot runs, local playtests, or local browser runs were executed (GitHub Actions CI only).
- Real human manual playthrough (`B1`, 90–120 min target) and speaker/headphone listening (`Z6`/`Q8`) have **not** been performed.
- Live mixed audio bus capture on headless `ubuntu-latest` is unavailable under `--audio-driver Dummy` (no fabricated stitched clip substituted).
- Minor non-blocking cosmetic notes at `150%` `1280×720`: `EXHAUST FAN [F] (100%)` extends behind the center discovery modal, Tree header clips near jump buttons, and right Catalog notes summary line touches the card edge.

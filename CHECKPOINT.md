# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Awaiting independent re-audit & Bibka approval.
- **Verified 4/4 GREEN CI Run (latest code commit `9c00202`):**
  - Run `53223394125` (commit `9c00202`) — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (45s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, zero `ObjectDB` leaks, zero `SCRIPT ERROR` / `ERROR:`)
    - `Web Export & Headless Browser Smoke`: **success** (1m25s, Chromium WebGL boot + keyboard `Enter` + `E`-key peel + `page.reload()` re-init, 0 page errors)
    - `Export RC Artifacts (windows)`: **success** (38s)
    - `Export RC Artifacts (linux)`: **success** (39s)
  - Previous Package 2 verified run: `53223048953` (commit `534cc2b`) — 4/4 success.
  - Previous Package 1 verified runs: `53219696946` (`33ed4ae`), `53219331433` (`a0f2ba5`) — 4/4 success.
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Visual QA Evidence (Downloaded `desktop-qa` Artifacts)
- **Run `53223048953` (`534cc2b`) inspected:** `02-desk-ru.png`, `02b-desk-mid-peel-ru.png`, `02c-desk-result-ru.png`, `02d-parcel-p1.png`, `02d-parcel-p2.png`, `02d-parcel-p3.png`, `02d-parcel-p4.png`, `02d-parcel-p5.png`, `05-tree-ru.png`, `09-desk-late-ru.png`, `10-777-ru.png`, `11-krsk-ru.png`, `13-catalog-late-ru.png`, `19-desk-en.png`, `22-tree-en.png`.
- **3 real visual defects caught & fixed in `9c00202`:**
  1. `slot_station.gd`: widened & separated `VALUTA` / `PULL LEVER` / `STAKE` controls with `clip_text` so RU/EN never overlap.
  2. `catalog_view.gd`: added `EXPAND_IGNORE_SIZE` to grid & detail icons so 256×256 item illustrations (`dym_002`, `dym_003`) fit cleanly inside 48×48 cells.
  3. `mask_canvas.gd`: cleared completed cells cleanly to transparent alpha so adjacent cleared cells never leave checkerboard `edge_lip` grid lines.
- **Run `53223394125` (`9c00202`) re-verified visually:** `02b-desk-mid-peel-ru.png`, `02d-parcel-p2.png`, `10-777-ru.png`, `13-catalog-late-ru.png`, `20-777-en.png` — all 3 fixes confirmed clean.

## Verified CI Simulation Metrics (`audit.log` from Run `53223048953`)
> **Honest note:** Numbers below come from a **zero-pause automated bot simulation** with fractional parcel timing (`next_parcel += dt_parcel`) and `_process_auto_dup()` enabled — **NOT** a measured human playthrough.

| Profile | T2 | T3 | 777 | T4 | T5 | KRSK | T6 | Goal 001 | Shifts | Packs (Manual / Auto) | Auto % | Obj | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| Active `seed=101` | 4.7m | 7.7m | 8.5m | 14.2m | 20.7m | 23.4m | 35.9m | **41.6m** | 34 | 2401 (`1154` / `1247`) | 51.9% | 39/40 | 17/18 |
| Active `seed=777` | 4.6m | 7.5m | 8.4m | 14.2m | 20.7m | 23.4m | 37.2m | **43.5m** | 35 | 2628 (`1209` / `1419`) | 54.0% | 39/40 | 17/18 |
| Active `seed=2027` | 2.5m | 6.0m | 6.8m | 12.2m | 17.4m | 19.6m | 31.2m | **36.9m** | 30 | 2188 (`1029` / `1159`) | 53.0% | 39/40 | 17/18 |
| Casual (`1.25×` slower) | — | — | — | — | — | — | — | **48.2m** | — | 2533 total | — | — | 17/18 |

## Package 2 Summary (Foreground 2.5D Craft + `G1–G11` / `B2–B4` / `N1`)
- **Cohesive 2.5D Foreground Sprites (`assets/art/`):**
  - 6 distinct parcel materials (`parcels/p0..p5_{wrap,inner}.png`, 480×312): kraft mailer with postal stamp, metallic `DYM-LOTO` foil scratcher, butcher paper with twine & wax seal, brushed steel juice tin, charcoal security folder, riveted Soviet steel **Shaft Repair Kit** with dual brass latches.
  - Illustrated vintage `slot_cabinet.png` (640×360) + 6 reel emblems (`slot_syms/sym_0..5.png`, 96×96).
  - Illustrated `krsk_tank.png` (380×440 transparent sight glass drawn over mist & ticks) + `krsk_gauge.png` (140×140 brass analog dial).
  - Matched-scale helper sprites (`helpers/{beetle_0,beetle_1,drone_0,drone_1,intern_hand}.png`).
  - All 40 unique item illustrations (`items/dym_001.png .. dym_040.png`).
- **Gameplay & UX Fixes:**
  - Contextual first-screen reveal on Desk (shredder hidden until `opened_count >= 1`, stamp hidden until `opened_count >= 3`, batch selector hidden at tier 0, `≈` mist hidden in HUD until KRSK unlocked).
  - Slot `777`: single prominent **Pull Lever (`[Enter]`)** + Currency `[Q]` & Stake `[W]` toggles, non-overlapping on RU/EN, dynamic paytable, `_set_buff_no_shrink()`, cash wins excluded from `lifetime_tugriki`.
  - KRSK: live `get_krsk_condense_preview()` (`<15%` disabled, `[75, 95)` redline, `>=95%` danger), `[V]`/`[C]` keys, `k_auto_v` thresholds `88% → 82% → 76% + mist`, `k_key` true `×1.75` mist rate.
  - Tree: auto-selects `get_first_actionable_node()` instead of maxed `hub_147`, live marginal effect preview, arrow + `Enter` navigation (`handle_key()`).
  - Catalog: 40 unique item illustrations contained in 48×48 cells, `Mark All Read` button in Notes mode, manual/auto crate summary.
  - Shredder: strict `[55, 90)` hot zone, live next-sheet preview, tier-tagged FIFO `shred_batches`.
  - Helpers & Anti-Grind: `helper_mode` (`auto_dups` / `preserve_seals`) auto-batching already-seen duplicates (>51% of total volume in sim).
  - Incidents & Endings: global pulsing `CCTV! [SPACE]` button in HUD on any tab, honest `survived = fines == 0` audit result, post-12 consumable rewards, `dym_001` excluded from random drops, `Joint Protocol` gate, mutually exclusive cycle endings locked in `EndingView` until `Fresh Audit+`.

## Complete Audit ID Tracking Matrix (`AUDIT_ASTRA_V110.md`)

### Integrity & Saves (`S1–S7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| S1 | P0 | **DONE** | `parse_save_candidate()` rejects empty/`{}`/foreign/future JSON; preview+confirm in `SettingsView`; backup+verify before mutating live state. CI `Q1` passed. |
| S2 | P0 | **DONE** | `load_save_detailed()` (`new`/`ok`/`recovered_backup`/`needs_recovery`), `.bak` rotation, `save_locked` blocks auto-overwrite, Recovery UI on Title. CI `Q1` passed. |
| S3 | P1 | **DONE** | `commit_slot_spin()` atomic deduct+resolve+save before reel animation in `SlotStation`. CI `Q1` passed. |
| S4 | P1 | **DONE** | `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`, `read_notes`, `cycle_playtime` persisted & restored. CI `Q1` passed. |
| S5 | P1 | **DONE** | 2-step Wipe & 2-step Prestige confirmations; `.bak` before reset; settings isolated. CI `Q2` passed. |
| S6 | P1 | **DONE** | Honest save-fail banner & SFX gating; Export separated from Copy with read-back check. |
| S7 | P2 | OPEN | Package `АГ-8`: full save/schema versioning doc & Web file download helper. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| U1 | P1 | **DONE** | Nested `pause_reasons`, non-live tabs pause timers, focus-out pauses, `P → Settings → Esc → Pause` verified in CI. |
| U2 | P0 | **DONE** | `FOCUS_ALL` + cyan focus ring; Title `Enter` start; station `handle_key()` (`777`/`KRSK`/`Tree`); modal blocking verified. |
| U3 | P1 | **DONE** | Seamless mouse re-entry while holding LMB; clean transparent tear reveal verified in `02b-desk-mid-peel-ru.png` (`9c00202`). |
| U4 | P1 | **DONE** | First-discovery card waits with combo paused; duplicates log to receipt strip. |
| U5 | P1 | **DONE** | Unified `get_next_goal_info()` shared by HUD & Desk showing Till vs Turnover & prerequisite. |
| U6 | P1 | **DONE** | All 48 nodes fit cleanly inside bounds; verified in `05-tree-ru.png` & `22-tree-en.png`. |
| U7 | P1 | **DONE** | Fixed `s_spd` → `s_spd1` jump target; Tree auto-selects first actionable node instead of maxed `hub_147`. |
| U8 | P1 | **DONE** | `read_notes` set separated from `notes`, `Mark All Read` button, clean `№XX` prefix, contained 40 item icons verified in `13-catalog-late-ru.png`. |
| U9 | P2 | **DONE** | Slot `777` single Pull Lever + 2 toggles (`[Q]`/`[W]`/`[Enter]`), zero overlap verified in `10-777-ru.png` & `20-777-en.png`. |
| U10 | P2 | **DONE** | KRSK pressure gauge, redline preview, `[V]`/`[C]` keys verified in `11-krsk-ru.png`. |
| U11 | P2 | **PARTIAL** | Contextual first-90s desk reveal (shredder/stamp/mist hidden initially) done; deeper midgame contextual hints remain. |
| U12 | P2 | **PARTIAL** | `EndingView` shows locked post-ending state when reopened mid-cycle; richer archive summary open (`АГ-6`). |
| U13 | P2 | OPEN | Package `АГ-8`: optional UI scale / font size accessibility control. |
| U14 | P1 | **DONE** | Persisted `reduced_motion` toggle disables shake, flash, parallax, blinking & survives `wipe_all()`. |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| A1 | P0 | **DONE** | Standalone `title_doorway.png`, early/late desk rooms, clean contextual first desk & shaded `p0..p5` wraps verified in `02-desk-ru.png`, `09-desk-late-ru.png`. |
| A2 | P1 | **DONE** | Early vs late room lighting, frost, scorch ring, leaking seam & matched `slot_room.png`/`krsk_room.png` visually verified. |
| A3 | P0 | **DONE** | Pre-rolled parcel reveals illustrated item art cleanly under torn mask with zero grid artifacts (`02b-desk-mid-peel-ru.png`, `9c00202`). |
| A4 | P1 | **DONE** | 6 distinct parcel material textures (`p0..p5`) & 40 unique item illustrations (`dym_001..040.png`) integrated & verified (`02d-parcel-p1..p5.png`, `13-catalog-late-ru.png`). |
| A5 | P1 | **DONE** | Foreground `_fx_layer` above mask/shredder/helpers; matched-scale beetle/drone/hand sprites; seal exclusion zone active. |
| A6 | P2 | **DONE** | `slot_cabinet.png`, `sym_0..5.png`, `krsk_tank.png`, `krsk_gauge.png` composited over `slot_room.png` & `krsk_room.png`; verified in `10-777-ru.png`, `20-777-en.png`, `11-krsk-ru.png`. |
| A7 | P2 | **PARTIAL** | Tree uses clear short RU/EN tags + live marginal preview; dedicated custom icon glyphs for every node/HUD currency open (`АГ-7`). |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| G1 | P0 | **PARTIAL** | P2 scratcher choice, P3 wax crack scaling, P6 dual brass latches, & `auto_dups` batching (>51% of sim packs) done; deeper distinct gesture flows for P1/P4/P5 remain. |
| G2 | P1 | **PARTIAL** | Combo decay bar shown & bump normalized; minor visual polish of floating text overlap above parcel bar remains. |
| G3 | P1 | **DONE** | Strict `[55, 90)` shredder hot zone & live next-sheet preview; CI `Q4` passed. |
| G4 | P1 | **DONE** | Tier-tagged `shred_batches` FIFO dequeue prevents inflating old scrap; CI `Q4` passed. |
| G5 | P1 | **DONE** | `_set_buff_no_shrink()`, itemized receipt, dynamic paytable, `1×`/`3×` & currency toggles; CI `Q4` passed. |
| G6 | P1 | **DONE** | Slot `777` cash wins pass `count_turnover = false` (do not inflate `lifetime_tugriki`); CI `Q4` passed. |
| G7 | P1 | **DONE** | Unified `get_krsk_condense_preview()` (`<15%` disabled, `[75, 95)` redline, `>=95%` danger); CI `Q4` passed. |
| G8 | P1 | **DONE** | Passive mist notifies UI when `sync` becomes affordable; `k_auto_v` thresholds `88%→82%→76% + mist`. |
| G9 | P2 | **DONE** | Switchable `helper_mode` (`auto_dups` / `preserve_seals`) + `auto_dup_logged` line. |
| G10 | P2 | **DONE** | Routine duplicates auto-batched separately from new discoveries & story notes. |
| G11 | P1 | **PARTIAL** | Global pulsing `CCTV! [SPACE]` HUD alert on any tab, honest `survived = fines == 0`, post-12 consumable rewards (`c_tokens`/`c_ash`/`c_surge`) done; full rework of Draft/Clip/KKT visuals remains. |

### Balance & Progression (`B1–B5`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| B1 | P0 | **PARTIAL** | Fractional remainder fixed & `_process_auto_dup()` stepped in CI (`casual` 48.2m > `active` 36.9–43.5m); human playthrough timing NOT yet measured. |
| B2 | P1 | **DONE** | `unlock_slot` & `unlock_krsk` auto-marked owned FREE at turnover threshold (no double-pay); CI `Q4` passed. |
| B3 | P1 | **DONE** | `tier_6` prerequisite includes `tier_5`; CI `Q4` passed. |
| B4 | P1 | **DONE** | Direct `dup_pct`/`seal_cash`, `k_key` true `×1.75` mist rate (removed additive `mist_pct`), `get_node_effect_preview()`; CI `Q4` passed. |
| B5 | P1 | **PARTIAL** | Auto-dup reduces manual grind to ~1,029–1,209 manual packs in bot sim; multi-strategy pacing traces & late-midgame beats remain (`АГ-6`). |

### Narrative & Lore (`N1–N9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| N1 | P0 | **DONE** | `dym_001` excluded from all random drops, `Joint Protocol` required before Vault 001, mutually exclusive cycle endings; CI `Q4` passed. |
| N2 | P1 | **PARTIAL** | Manual vs auto crate counts shown in Catalog (`cat_crates_summary`); full 40-item prose pass open (`АГ-6`). |
| N3 | P1 | OPEN | Package `АГ-6`: deepen narrative causality & mid-shift story events. |
| N4 | P2 | **PARTIAL** | Renamed `p_quiet` to `Method A.` / `Метод А.`; full tone/voice pass open (`АГ-6`). |
| N5 | P2 | OPEN | Package `АГ-6`: cross-station story callbacks (777 ↔ KRSK ↔ Desk). |
| N6 | P2 | OPEN | Package `АГ-6`: expand 18 notes editorial consistency & timestamps. |
| N7 | P2 | OPEN | Package `АГ-6`: distinct pre-ending climax beat & epilogue scenes. |
| N8 | P2 | OPEN | Package `АГ-6`: New Cycle+ (`Fresh Audit+`) narrative acknowledgement. |
| N9 | P2 | OPEN | Package `АГ-6`: verify every object's lore against `story_bible.md`. |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Z1 | P1 | OPEN | Package `АГ-7`: original procedural background music bed / night ambience. |
| Z2 | P1 | OPEN | Package `АГ-7`: per-station acoustic identity (Desk / 777 / KRSK). |
| Z3 | P2 | OPEN | Package `АГ-7`: dynamic mix ducking during discoveries, audits & endings. |
| Z4 | P1 | **PARTIAL** | Volume & mute isolated in `user://settings_v1.json` and survive `wipe_all()`. |
| Z5 | P2 | OPEN | Package `АГ-7`: velocity/combo-varied Foley polish across all 6 materials. |
| Z6 | P2 | OPEN | Package `АГ-7`: real human speaker/headphone listening QA. |

### Tech & Build (`T1–T8`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| T1 | P1 | **DONE** | Clean Godot 4.7.2 import & export for Windows, Linux, and Web (nothreads) in CI `53223394125`. |
| T2 | P1 | **DONE** | Zero `SCRIPT ERROR`, zero `ERROR:`, zero `ObjectDB` leaks in both audit & visual smoke logs. |
| T3 | P1 | **PARTIAL** | Web build boots in Chromium, accepts `Enter` + `E`, and reloads cleanly with 0 page errors. |
| T4 | P2 | OPEN | Package `АГ-8`: Web file-picker save import/download helper. |
| T5 | P2 | OPEN | Package `АГ-8`: asset compression & load-time profiling. |
| T6 | P2 | OPEN | Package `АГ-8`: font license & third-party asset audit file. |
| T7 | P2 | OPEN | Package `АГ-8`: CI action runtime upgrade (`actions/*` Node 24 warnings). |
| T8 | P2 | OPEN | Package `АГ-8`: automated Web artifact size budget check. |

### Localization (`L1–L6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| L1 | P1 | **DONE** | `SHORT_LABELS_EN` for all 48 Tree nodes verified in `22-tree-en.png`. |
| L2 | P1 | **DONE** | Zero leftover `SCP` references across all player-facing RU/EN text (CI check). |
| L3 | P1 | **DONE** | All 289 `Loc.STRINGS` keys non-empty in both RU and EN (CI check). |
| L4 | P1 | **DONE** | Zero stray unformatted `%%` placeholders (CI check). |
| L5 | P1 | **DONE** | Zero unbundled WebGL-missing glyphs (`✦`/`◌`/`↔`/`♨`/`◎`) in player text (CI check). |
| L6 | P1 | **DONE** | EN seal (`DYM`), Desk, `777`, and Tree layouts verified in `19-desk-en.png`, `20-777-en.png`, `22-tree-en.png`. |

### QA & CI (`Q1–Q9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Q1 | P0 | **DONE** | Negative save/recovery/atomic 777/mid-shift/pause suite green in CI `53223394125`. |
| Q2 | P0 | **DONE** | Real keyboard `Enter`, `Esc` pause nesting, Settings reject `{}` green in visual smoke. |
| Q3 | P0 | **DONE** | Desktop captures at 1280×720, 1600×900, 2560×1440 RU/EN uploaded & inspected. |
| Q4 | P1 | **DONE** | `_check_pack2_mechanics_q4()` covers `B2`, `B3`, `B4`, `G3`, `G4`, `G5`, `G6`, `G7`, `G11`, `N1` — all green. |
| Q5 | P2 | OPEN | Package `АГ-8`: multi-strategy balance trace CI matrix. |
| Q6 | P2 | OPEN | Package `АГ-8`: end-to-end automated playthrough trace covering both endings. |
| Q7 | P1 | **PARTIAL** | Web Chromium boot + `Enter` + `E` peel + `reload()` green; deeper Web storage persistence test open. |
| Q8 | P2 | OPEN | Package `АГ-8`: audio/video artifact capture check where runner supports it. |
| Q9 | P2 | OPEN | Package `АГ-8`: pre-release checklist automation & tag verification. |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (CI only).
- Real human manual playthrough (90–120 min feel, reading pace, satisfaction) has **not** been performed.
- Real speaker/headphone audio listening has **not** been performed (`--audio-driver Dummy` in CI).
- Remaining overhaul packages `АГ-6` (narrative depth, 18 notes & 40 items editorial pass), `АГ-7` (original music/ambience/mix + custom node icons), and `АГ-8` (Web save download, UI scale, doc/license/CI polish) remain `OPEN`.

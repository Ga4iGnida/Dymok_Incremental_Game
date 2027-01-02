# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch — `1.2.0-rc5`, Pack 2)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest:** `RC_MANIFEST.json` — `1.2.0-rc5` (`UNPUBLISHED_RC5_PACK2_VERIFIED`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Package 1 (`1.2.0-rc4`, §7.1) and Package 2 (`1.2.0-rc5`, §7.2: unified simulation, live story beats, Folder L., coax protocol, economy fixes) are complete & verified **4/4 GREEN** in CI. Package 3 (UX/audio/profiling polish) remains next.
- **Verified 4/4 GREEN CI Run (code commit `fd16755`):**
  - Run `53253986904` — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (1m38s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, `PERF Q9 (120 late-game sim ticks): p50=5us p95=8us`)
    - `Web Export & Headless Browser Smoke`: **success** (3m5s, `web-storage-fail.png` confirms `#dymok-storage-warn` sits cleanly below the top HUD bar at `top: 58px`)
    - `Export RC Artifacts (windows)`: **success** (43s)
    - `Export RC Artifacts (linux)`: **success** (34s)
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 2 Summary (Astra RC3 §3/§4/§7.2 — «Работа, которая двигает историю»)
1. **Unified Time Model & Telemetry (`scripts/core/game_state.gd`, `scripts/core/save_manager.gd`, `scripts/gameplay/shredder_station.gd`, `scripts/gameplay/desk_station.gd`):**
   - `GameState.step_simulation(dt)` now owns desk/shift, audits, KRSK, shredder auto-feed/cooling (`_step_shredder()`), and duplicate-handoff belt on one clock. `ShredderStation._process()` no longer duplicates cooling or feed increments.
   - Separated telemetry persisted in `SaveManager`: `human_opened_count`, `coop_opened_count`, `auto_opened_count`, `new_discoveries_count`, `confirmations_count`, `repeat_streak_cur`, `repeat_streak_max`.
   - Real duplicate-handoff belt in `ensure_current_parcel()` hands off known routine stacks (3-pack) once crew is hired & `auto_dups` is active, keeping `early_automation` post-crew `repeat_streak_max = 4` (`<= 6`). Clues, first discoveries, P2 scratchers, Folder L., and Crate #001 stay on the desk.
2. **Economy & Mechanics Fixes (`scripts/core/data_registry.gd`, `scripts/core/game_state.gd`, `scripts/gameplay/helpers.gd`, `scripts/gameplay/mask_canvas.gd`):**
   - **`G4`:** Shared `_peek_scrap_batch()` / `_calc_shred_ash()` guarantees exact mixed-batch shred preview == actual processed ash.
   - **`G5`:** Slot 777 buff duration uses `int(round(...))` parity (no 24s vs 25s mismatch).
   - **`G8`:** KRSK `syn["slot"]` scales Slot 777 cash/ash/mist wins (`count_turnover = false` preserved).
   - **`G9`:** Intern Hand in `preserve_seals` mode never calls `mask.break_seal_by_helper()` (verified in real visual smoke).
   - **`B3`:** Protocol requires both `42M ₮` AND `tier_6` (`max_tier >= 5`).
   - **`B4`:** `a_fine` tuned to `0.28` (`max_lv: 3`, `<= 85%` cap); `would_node_have_effect()` blocks buying capped zero-effect nodes inside `can_buy_node()`.
   - **`G11`:** Incident `active_clear` (`ok_actions > 0`) grants immediate Ash bonus and displays distinct `audit_handled` vs `audit_waited_out` headers in `PerkDraftView`.
   - **`Z5`:** `AudioSynth.play_shred()` isolates shred pitch randomization onto `_audio_rng` (zero gameplay RNG consumption).
3. **Live Story, Folder L., Coax Protocol & Strict Causal Notes (`scripts/core/data_registry.gd`, `scripts/core/loc.gd`, `scripts/core/game_state.gd`, `scripts/gameplay/krsk_station.gd`, `scripts/ui/catalog_view.gd`, `scripts/ui/ending_view.gd`, `scripts/main.gd`):**
   - **`N4`:** All 6 `STORY_BEATS` (`beat_van`, `beat_floor`, `beat_shred`, `beat_777`, `beat_krsk`, `beat_001`) wired via `trigger_story_beat()` & `notify_station_visited()`, each verified firing **exact once** across all 4 policies.
   - **`N3`:** Folder L. (`33,087 ₽`) reconciliation (`reconcile_l_folder()`) persists `l_folder_reconciled` into Catalog (`dym_017`) and Ending A/B epilogues (beat 2).
   - **`N1`:** Two-step coax knock (`protocol_stage == 1` → audible/visual `coax_knock` → `[3] KRSK` always-enabled `answer_krsk_protocol()` / `[V]` → `protocol_stage == 2` surviving reload → `raise_crate_001()`). Emits `state_changed` on knock and refreshes `KrskStation` on `visibility_changed` (real UI bug caught & fixed in CI `53253986904`, screenshot `29-krsk-protocol-ru.png`).
   - **`N5`:** Strict causal 18 notes: random pool allows only `n06` & `n11`; `n16` removed from `open_parcel(5)` and granted strictly on `raise_crate_001()`.
   - **`N9` / `L5`:** Truthful Prestige compare modal displaying actual `catalog/40`, `notes/18`, unlocked endings, and `×10` RU/EN parity.
4. **Quick Pack 3 Polish:** Moved `#dymok-storage-warn` in `web/custom_shell.html` to `top: 58px; right: 12px;` (verified unobstructed HUD in `web-screens/web-storage-fail.png`).

## Unified-Step Model Benchmark (`53253986904` / `fd16755`)
> **Note:** Model simulation times below are generated by the headless zero-pause `GameState.step_simulation(1.0)` bot — they are **not** measured human playthrough times.

| Policy / Route | `t2` | `t3` | `777` | `t4` | `t5` | `krsk` | `t6` | `goal` | Packs (`hum` / `coop` / `auto`) | `conf` | `repMax` | `obj` | `notes` | `beats` |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `no_bets_min_tree` | 3.9m | 5.0m | 7.1m | 11.8m | 16.9m | 19.1m | 33.4m | **48.0m** | 4886 (8 / 1325 / 3553) | 392 | 5 | 39/40 | 15/18 | 6/6 |
| `active_777_krsk` | 4.5m | 5.0m | 7.2m | 10.0m | 13.6m | 16.0m | 23.2m | **34.1m** | 3147 (8 / 927 / 2212) | 296 | 7 | 39/40 | 15/18 | 6/6 |
| `manual_preserve_seals` | 5.0m | 9.9m | 10.4m | 15.0m | 25.0m | 28.6m | 49.6m | **62.2m** | 1498 (1498 / 0 / 0) | 319 | 34 | 39/40 | 16/18 | 6/6 |
| `early_automation` | 4.6m | 5.0m | 7.3m | 11.8m | 16.4m | 18.6m | 33.7m | **43.4m** | 4223 (5 / 1201 / 3017) | 365 | 4 | 39/40 | 15/18 | 6/6 |

- **Organic Routes from 0 (no direct cash injection, 0 Slot 777 bets):**
  - Route A (early KRSK condensation → Ending A + Prestige 1): **48.1m** model time
  - Route B (zero KRSK condensation → Ending B): **48.9m** model time
- **Audio CI metrics (`53253986904`):** All 5 music loops (`32–48s`, peak `0.282–0.337`, seam `0.0000`), 4 ambient loops (`16–20s`, peak `0.137–0.258`, seam `0.0000`), `foley_pack` (`7.0s`, peak `0.520`, seam `0.0197`).

## Visual Artifact Inspection (`53253986904`)
- `ci-screens/29-krsk-protocol-ru.png`: Frosted tank, cyan pulsing coax ring around gauge, cyan knock banner, and enabled `ОТВЕТИТЬ КЛАПАНОМ ВЗЛЁТКЕ [V]` button verified. *(Minor Pack 3 note: temporary 4.6s `_beat_panel` toast overlaps top edge of `ТУМАН: +3.0≈/c` when shown simultaneously.)*
- `ci-screens/16-ending-ru.png`, `17-ending-a-ru.png`, `18-ending-b-ru.png`: Panoramic framing, sharp RU typography, `×10` parity on Ending B, zero overlap.
- `web-screens/web-storage-fail.png`: `#dymok-storage-warn` sits cleanly below the top HUD bar; all HUD tabs uncovered.

## Honest Audit ID Matrix — All 82 Original IDs (Astra RC3: `17 / 58 / 7` → RC4: `31 / 45 / 6` → **RC5: `45 / 33 / 4`**)
> Pack 2 promoted **14 IDs** (`G4`, `G5`, `G8`, `G9`, `B3`, `B4`, `N1`, `N3`, `N4`, `N5`, `N9`, `Z5`, `Q5`, `T3`) backed by code & CI `53253986904` evidence. Human playthrough (`B1`), real audio listening (`Z6`/`Q8`), and Pack 3 UX/audio items stay honestly `PARTIAL` or `OPEN`.

### Integrity & Saves (`S1–S7`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| S1 | P0 | Done | **DONE** | Strict type checks reject malformed JSON in desktop & Web CI. |
| S2 | P0 | Done | **DONE** | Validated `backup_current_save()`; `.bak Shift 9` survives 18 fault injections. |
| S3 | P1 | Done | **DONE** | Transactional `commit_slot_spin()`. |
| S4 | P1 | Done | **DONE** | Persistent `pending_perk_choices` (+ consumables) & P2/P6 `hp_rle` across 2 reloads. |
| S5 | P1 | Done | **DONE** | Atomic 2-step Wipe/Prestige; no `.bak` resurrection. |
| S6 | P1 | Done | **DONE** | `save_status_changed` wired; Web blocked-IndexedDB banner cleanly below HUD. |
| S7 | P2 | Done | **DONE** | Strict sanitization invariants, legacy migrations & `vault_unlocked` gate. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| U1 | P1 | Done | **DONE** | Nested reading/manual pause & timer freeze. |
| U2 | P0 | Done | **DONE** | Focus capture across modals & Title `[S]`. |
| U3 | P1 | Done | **DONE** | Stale LMB fix & P2 choice lock. |
| U4 | P1 | Done | **DONE** | First-discovery card waits with combo/threats paused. |
| U5 | P1 | Partial | **PARTIAL** | P4–P6 Desk prompt refinement (Pack 3). |
| U6 | P1 | Partial | **PARTIAL** | Tree hitbox/150% zoom polish (Pack 3). |
| U7 | P1 | Done | **DONE** | Tree selects first actionable node. |
| U8 | P1 | Partial | **PARTIAL** | `read_notes` & Mark All Read work; Catalog open mode polish (Pack 3). |
| U9 | P2 | Open | **OPEN** | Single toast can overwrite during transitions; note toast numbering (Pack 3). |
| U10 | P2 | Done | **DONE** | `_change_tier()` queues next batch without resetting active parcel. |
| U11 | P2 | Partial | **PARTIAL** | Clickable `_clip_btn` + KRSK valve button added; minor `_beat_panel` overlap when active on KRSK (Pack 3). |
| U12 | P2 | Partial | **PARTIAL** | Title `has_progress` now includes `prestige > 0`; revision entry label polish (Pack 3). |
| U13 | P2 | Partial | **PARTIAL** | `TEXT: 100%/125%/150%` persists; uniform scaling polish pending (Pack 3). |
| U14 | P1 | Partial | **PARTIAL** | `reduced_motion` works; paired motion check pending (Pack 3). |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| A1 | P0 | Done | **DONE** | Standalone doorway Title, Desk, 777, KRSK, and ending scenes. |
| A2 | P1 | Partial | **PARTIAL** | Lighting response per parcel pending (Pack 3). |
| A3 | P0 | Done | **DONE** | 6 wrap sets with inner liner, shadow, and pre-rolled object reveal. |
| A4 | P1 | Partial | **PARTIAL** | 40 painterly items; semantic tweaks for `026`/`017`/`037`/`001` pending (Pack 3). |
| A5 | P1 | Done | **DONE** | Foreground FX layer and targeted helper hand. |
| A6 | P2 | Partial | **PARTIAL** | Grounded 777/KRSK art + coax pulse ring; mid-spin action capture pending (Pack 3). |
| A7 | P2 | Done | **DONE** | Distinct early vs late room progression. |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| G1 | P0 | Partial | **PARTIAL** | Routine handoff belt cuts post-crew repeats (`repMax=4`); human feel/variety playtest unperformed (Pack 3). |
| G2 | P1 | Partial | **PARTIAL** | Combo decay bar shown; bump tuning pending (Pack 3). |
| G3 | P1 | Done | **DONE** | Shredder hot zone `[55, 90)` matches preview & multiplier. |
| G4 | P1 | Partial | **DONE** | Shared `_peek_scrap_batch()`/`_calc_shred_ash()` guarantees exact mixed-batch preview == actual ash (CI verified). |
| G5 | P1 | Partial | **DONE** | Slot 777 buff duration uses `int(round(...))` parity (CI verified). |
| G6 | P1 | Done | **DONE** | Slot 777 cash wins excluded from `lifetime_tugriki`. |
| G7 | P1 | Done | **DONE** | KRSK condense/redline/danger thresholds unified. |
| G8 | P1 | Partial | **DONE** | KRSK `syn["slot"]` scales Slot 777 cash/ash/mist wins (CI verified). |
| G9 | P2 | Partial | **DONE** | Intern Hand never breaks seals in `preserve_seals` mode (CI visual smoke verified). |
| G10 | P2 | Done | **DONE** | Late belt never touches known clues (`012/023/040`) or Crate #001. |
| G11 | P1 | Partial | **PARTIAL** | `active_clear` Ash bonus & `audit_handled`/`audit_waited_out` labels added; full UI visual capture pending (Pack 3). |

### Balance & Progression (`B1–B5`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| B1 | P0 | Partial | **PARTIAL** | 4-policy unified sim: `34.1–62.2m` bot model time; **human playthrough unmeasured** (honest limit). |
| B2 | P1 | Partial | **PARTIAL** | Legacy threshold reconciliation + 4-policy verified; manual review of late pacing remains (Pack 3). |
| B3 | P1 | Partial | **DONE** | Both `42M ₮` AND `tier_6` (`max_tier >= 5`) required before protocol starts (CI verified). |
| B4 | P1 | Partial | **DONE** | `a_fine` (`0.28`, `max_lv: 3`) capped at `85%` + `would_node_have_effect()` blocks useless purchase (CI verified). |
| B5 | P1 | Partial | **PARTIAL** | Telemetry & handoff belt keep post-crew `repMax=4`; `manual_preserve_seals` still has `repMax=34` by design (Pack 3). |

### Narrative & Lore (`N1–N9`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| N1 | P0 | Partial | **DONE** | Two-step coax knock + always-accessible KRSK valve answer before Crate #001, survives reload; desk cannot bypass (CI + `29-krsk-protocol-ru.png`). |
| N2 | P1 | Partial | **PARTIAL** | Solo/Co-op/Belt summary counters separated in Catalog; prose polish optional (Pack 3). |
| N3 | P2 | Open | **DONE** | Folder L. `33,087 ₽` reconciliation persists into Catalog (`dym_017`) and Ending A/B epilogue beat 2 (CI verified). |
| N4 | P2 | Partial | **DONE** | All 6 `STORY_BEATS` wired & verified firing exactly once across all 4 policies (CI verified). |
| N5 | P2 | Partial | **DONE** | Strict causal 18 notes: only `n06`/`n11` in random pool; `n16` strictly on `raise_crate_001()` (CI verified). |
| N6 | P1 | Partial | **PARTIAL** | Clue badge added on Desk result card; full 8-clue chain review pending (Pack 3). |
| N7 | P1 | Done | **DONE** | Ending A/B panoramas distinct, mutually exclusive per cycle, idempotent. |
| N8 | P1 | Done | **DONE** | Ending summary delta updates accurately (`+1/+1`, `+0/+0`). |
| N9 | P1 | Partial | **DONE** | Truthful Prestige compare modal shows actual `catalog/40`, `notes/18`, and unlocked endings (CI verified). |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| Z1 | P1 | Partial | **PARTIAL** | 5 music + 4 ambient WAVs present; shred-hum response pending (Pack 3). |
| Z2 | P1 | Done | **DONE** | 6 material scratch + dup + A/B SFX wired; subjective listening unperformed. |
| Z3 | P1 | Partial | **PARTIAL** | Ducking exists; overlapping alarms share single player (Pack 3). |
| Z4 | P1 | Partial | **PARTIAL** | Import applies volumes; overlap/mute test pending (Pack 3). |
| Z5 | P2 | Open | **DONE** | `AudioSynth.play_shred()` uses isolated `_audio_rng` (CI verified identical gameplay RNG sequence). |
| Z6 | P2 | Partial | **PARTIAL** | WAV seams & peaks metric-checked; **human listening unperformed**. |

### Tech & Build (`T1–T8`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| T1 | P1 | Done | **DONE** | Web rich-profile persistence & blocked-IndexedDB warning verified. |
| T2 | P1 | Done | **DONE** | Import/copy/edit separation; TextEdit blocks hotkeys. |
| T3 | P1 | Partial | **DONE** | Single unified `GameState.step_simulation()` clock for desk/shredder/KRSK/audits/belt (FPS-invariance CI verified). |
| T4 | P1 | Partial | **PARTIAL** | Hidden `DeskStation` idle redraw polish (Pack 3). |
| T5 | P2 | Done | **DONE** | `MaskCanvas` ticks only active hit-cooldown cells. |
| T6 | P2 | Open | **OPEN** | `CatalogView` grid rebuild caching pending (Pack 3). |
| T7 | P2 | Partial | **PARTIAL** | `focus-visible` & `dymokSetHtmlLang` present; `.pck`-abort screenshot pending (Pack 3). |
| T8 | P3 | Partial | **PARTIAL** | Windows exe icon / html favicon deferred P3. |

### Localization (`L1–L6`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| L1 | P1 | Done | **DONE** | English short Tree node labels. |
| L2 | P1 | Done | **DONE** | `LOT-` / `ЛОТ-` code formatting and locked note keys. |
| L3 | P1 | Partial | **PARTIAL** | Minor `TOK` / `OVERDRIVE 35s` strings left in RU receipt/toast (Pack 3). |
| L4 | P1 | Partial | **PARTIAL** | Slot weight vs percentage wording pending (Pack 3). |
| L5 | P1 | Partial | **PARTIAL** | `×10` RU/EN parity & Prestige copy updated; syntax tone audit pending (Pack 3). |
| L6 | P1 | Partial | **PARTIAL** | Full format-specifier & glyph parity audit pending (Pack 3). |

### QA & CI (`Q1–Q9`)
| ID | Pri | RC4 | RC5 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| Q1 | P0 | Done | **DONE** | 18 fault-injection scenarios, `wipe_all()` persistence, 0/10/11/12 perk reloads green. |
| Q2 | P0 | Partial | **PARTIAL** | Full E2E mouse-only/keyboard-only playthrough pending (Pack 3). |
| Q3 | P0 | Partial | **PARTIAL** | Added `29-krsk-protocol-ru.png`; heavy 150% RU visual pass pending (Pack 3). |
| Q4 | P1 | Partial | **PARTIAL** | `G4` mixed-scrap preview == actual tested; failure receipt UI polish pending (Pack 3). |
| Q5 | P1 | Partial | **DONE** | 4-policy unified-step benchmark + 2 full organic A/B routes from 0 (no cash injection, 0 bets) green in CI `53253986904`. |
| Q6 | P2 | Partial | **PARTIAL** | 150% RU danger/clue screen capture pending (Pack 3). |
| Q7 | P1 | Done | **DONE** | Web rich-profile download/import/cancel/confirm/reload + unobstructed storage-warn banner verified. |
| Q8 | P1 | Partial | **PARTIAL** | 10 WAVs metric-checked; live mixed capture & **human listening unperformed**. |
| Q9 | P2 | Open | **OPEN** | Sim micro-benchmark `p50=5us p95=8us`; full-scene frame profiling pending (Pack 3). |

## Next Steps (Package 3 — UX, Audio & Final Independent Verification)
- Move temporary `_beat_panel` toast slightly so it doesn't overlap `_rate_lbl` when triggered while entering KRSK (`29-krsk-protocol-ru.png`).
- Remaining Pack 3 items: `U5`/`U6`/`U8`/`U9`/`U11–U14`, `A2`/`A4`/`A6`, `Z1`/`Z3`/`Z4`/`Z6`, `T4`/`T6–T8`, `L3–L6`, `Q2`/`Q3`/`Q6`/`Q8`/`Q9`.

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (GitHub Actions CI only).
- Real human manual playthrough (`B1`) and speaker/headphone listening (`Z6`/`Q8`) have **not** been performed.

# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Awaiting independent re-audit & Bibka approval.
- **Verified 4/4 GREEN CI Run (latest code commit `3128d59`):**
  - Run `53228443845` (commit `3128d59`) — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (40s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, `ci-audio-mix.wav` uploaded)
    - `Web Export & Headless Browser Smoke`: **success** (1m30s, Chromium WebGL boot + `Enter` + `E`-key peel + `page.reload()` re-init, 0 page errors)
    - `Export RC Artifacts (windows)`: **success** (37s)
    - `Export RC Artifacts (linux)`: **success** (27s)
  - Previous verified runs: `53225226084` (`95fca16`, 4/4), `53223394125` (`9c00202`, 4/4), `53223048953` (`534cc2b`, 4/4).
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 4 Summary (Bulk Belt + 6 Material `[R]` Actions + Narrative + `U13`/`A7`/`S7`/`T3`/`T5`/`T8`/`Q6`/`Q9`)
- **Core Loop & Anti-Grind (`G1`, `G11`, `B1`, `B5`):**
  - **Bulk Duplicate Belt (`game_state.gd`):** `_process_auto_dup()` now batches `1 + int((beetle + intern) / 2)` (cap 6) routine known duplicates every `2.4s` base into one receipt line (`ЛЕНТА ×%d · +%s₮ +%s♦`), never eating unseen items, featured clues, or story notes. Manual bot packs dropped from `~1,084–1,147` down to **`847–880`** (**83.5–84.7% automated!**).
  - **6-Material `[R]` Quick Actions (`mask_canvas.gd`, `desk_station.gd`, `main.gd`):** `P1` Quick Tear, `P2` Safe Cashout `×1.35`, `P3` Wax Mold (`+35%` Ash), `P4` Quiet Pop-Tab (calms active CCTV), `P5` Stamp `33,087` (`+20%` Cash), `P6` Send Part to KRSK (`+6` Mist).
  - **Silhouette-Ready Mask Contract:** `MaskCanvas.spawn_parcel()` detects transparent alpha pixels (`a < 0.1`) in wrap PNGs and excludes them from `_solid_cells` so future non-rectangular painterly sprites calibrate `0% → 100%` automatically.
  - **Interactive Incidents (`G11`):** `[F]` Exhaust Fan (`use_exhaust_fan()` clears smoke), `[R]` Pull Paperclip (`pull_paperclip_safe()` cools `-20` heat & removes `×2` clip rate), `[X]` Safe Write-Off (`writeoff_gold_receipt()` discards gold receipt for 1 scrap, zero fine), plus red-striped `СНАЧАЛА ШТАМП!` badge on shredder during `kkt_audit`.
- **Narrative Overhaul (`N2`, `N3`, `N5`, `N7`):**
  - **40 bilingual item reactions (`DataRegistry.OBJECT_REACTIONS`)** displayed on Result Card & Catalog detail panel.
  - **18 localized note unlock hints (`DataRegistry.NOTE_UNLOCK_HINTS`)** replacing raw `LOCKED // N02` text.
  - **6 milestone `STORY_BEATS`** (`seen_beats` persisted & sanitized).
  - **Distinct 3-beat interactive Ending A / Ending B epilogues (`ending_view.gd`)** with `[Enter]` Next and `[Esc]` Skip, verified in `17-ending-a-ru.png`.
- **UI Scale, Tree Icons, Schema & Performance (`U13`, `A7`, `T3`, `T5`, `T8`, `S7`, `Q6`, `Q9`):**
  - `Palette.font_scale` + Settings `TEXT: 100% / 125% / 150%` toggle (`ui_scale` persisted across `wipe_all()`); verified in `25-desk-scale125-ru.png` & `26-settings-scale150-en.png`.
  - Distinct pixel mini-icons inside Skill Tree nodes (`05-tree-ru.png`).
  - Original 256×256 `assets/icon.png` wired into `project.godot` (`T8`).
  - `docs/SAVE_SCHEMA_AND_LICENSES.md` covering Save v1 schema, migration, backups & font/asset licenses (`S7`, `T6`).
  - `MaskCanvas` active-cell cooldown list (`T5`) & `GameState.step_simulation(dt)` FPS-invariant sub-stepping (`T3`: 10fps vs 60fps CI verified).
  - `Q9` late-game sim micro-benchmark (120 ticks): **`p50 = 5 µs`, `p95 = 8 µs`** (2000× under 16ms budget).
  - Localized Desk buff badges stacked cleanly vertically (`L3`).

## Verified CI Simulation Metrics (`audit.log` from `53228443845` / `3128d59`)
> **Honest note:** Zero-pause automated bot simulation — **NOT** a measured human playthrough.

| Profile | T2 | T3 | 777 | T4 | T5 | KRSK | T6 | Goal 001 | Shifts | Packs (Manual / Auto) | Auto % | Obj | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| Active `seed=101` | 3.8m | 6.2m | 6.6m | 10.4m | 14.7m | 16.4m | 26.2m | **30.8m** | 25 | 5532 (`847` / `4685`) | **84.7%** | 39/40 | 17/18 |
| Active `seed=777` | 2.5m | 5.0m | 6.2m | 10.1m | 14.2m | 16.1m | 26.8m | **31.6m** | 26 | 5553 (`876` / `4677`) | **84.2%** | 39/40 | 17/18 |
| Active `seed=2027` | 4.1m | 6.2m | 7.3m | 11.2m | 15.5m | 17.3m | 27.3m | **31.9m** | 26 | 5363 (`880` / `4483`) | **83.6%** | 39/40 | 17/18 |
| Casual (`1.25×` slower) | — | — | — | — | — | — | — | **34.1m** | — | 6279 total | — | — | 17/18 |

## Complete Audit ID Tracking Matrix (`AUDIT_ASTRA_V110.md` — 82 individual rows)

### Integrity & Saves (`S1–S7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| S1 | P0 | **DONE** | `parse_save_candidate()` rejects empty/`{}`/foreign/future JSON; preview+confirm in `SettingsView`. CI `Q1` passed. |
| S2 | P0 | **DONE** | `load_save_detailed()`, `.bak` rotation, `save_locked`, Recovery UI on Title. CI `Q1` passed. |
| S3 | P1 | **DONE** | `commit_slot_spin()` atomic deduct+resolve+save before reel animation. CI `Q1` passed. |
| S4 | P1 | **DONE** | `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`, `read_notes`, `cycle_playtime` persisted. CI `Q1` passed. |
| S5 | P1 | **DONE** | 2-step Wipe & 2-step Prestige confirmations; `.bak` before reset; settings isolated. CI `Q2` passed. |
| S6 | P1 | **DONE** | Honest save-fail banner & SFX gating; Export separated from Copy with read-back check. |
| S7 | P2 | **DONE** | `docs/SAVE_SCHEMA_AND_LICENSES.md` + Web JSON download button (`JavaScriptBridge.download_buffer`). |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| U1 | P1 | **DONE** | Nested `pause_reasons`, non-live tabs pause timers, focus-out pauses, `P → Settings → Esc → Pause` verified. |
| U2 | P0 | **DONE** | `FOCUS_ALL` + cyan focus ring; Title `Enter` start; station `handle_key()` (`Desk`/`777`/`KRSK`/`Tree`). |
| U3 | P1 | **DONE** | Seamless mouse re-entry while holding LMB; silhouette-ready clean transparent tear reveal. |
| U4 | P1 | **DONE** | First-discovery card waits with combo paused; duplicates log to bundled `BELT` receipt strip. |
| U5 | P1 | **DONE** | Unified `get_next_goal_info()` shared by HUD & Desk showing Till vs Turnover & prerequisite. |
| U6 | P1 | **DONE** | All 48 nodes fit cleanly inside bounds (`05-tree-ru.png`, `22-tree-en.png`). |
| U7 | P1 | **DONE** | Fixed `s_spd` → `s_spd1` jump target; Tree auto-selects first actionable node. |
| U8 | P1 | **DONE** | `read_notes` set, `Mark All Read`, clean `№XX` prefix, contained 40 item icons (`13-catalog-late-ru.png`). |
| U9 | P2 | **DONE** | Slot `777` single Pull Lever + 2 toggles (`[Q]`/`[W]`/`[Enter]`), `ЖЕТ` fix, zero overlap (`10-777-ru.png`). |
| U10 | P2 | **DONE** | KRSK pressure gauge, redline preview, `[V]`/`[C]` keys verified (`11-krsk-ru.png`). |
| U11 | P2 | **DONE** | Contextual first-90s desk reveal, hidden `0%` bar on parcel #1, contextual `[R]`/`[F]`/`[X]` action pills. |
| U12 | P2 | **DONE** | `EndingView` locks cycle choice, 3-beat Ending A/B epilogues, live delta & `NOW/NEXT/KEPT/RESET` confirm. |
| U13 | P2 | **DONE** | `TEXT: 100% / 125% / 150%` persisted across `wipe_all()`; verified in `25-desk-scale125-ru.png` & `26-settings-scale150-en.png`. |
| U14 | P1 | **DONE** | Persisted `reduced_motion` toggle disables shake, flash, parallax, blinking & survives `wipe_all()`. |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| A1 | P0 | **PARTIAL** | Room backgrounds, contextual desk & silhouette mask contract ready; **painterly perspective foreground wrap sprites handled externally** (image-gen HTTP 429). |
| A2 | P1 | **DONE** | Early vs late room lighting, frost, scorch ring, leaking seam & matched `slot_room.png`/`krsk_room.png`. |
| A3 | P0 | **PARTIAL** | Pre-rolled illustrated object reveals cleanly with silhouette alpha calibration; painterly outer wrap art deferred (HTTP 429). |
| A4 | P1 | **DONE** | 6 distinct parcel materials (`p0..p5`) & 40 unique item illustrations (`dym_001..040.png`). |
| A5 | P1 | **DONE** | Foreground `_fx_layer`, seal exclusion zone, matched-scale helper sprites. |
| A6 | P2 | **PARTIAL** | `slot_cabinet.png`, `sym_0..5.png`, `krsk_tank.png`, `krsk_gauge.png` integrated & overlap-free; **painterly chassis art deferred** (HTTP 429). |
| A7 | P2 | **DONE** | Distinct pixel mini-icons inside Skill Tree nodes by effect (`radius`/`power`/`tier`/`shred`/`777`/`helpers`, `05-tree-ru.png`). |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| G1 | P0 | **DONE** | Distinct `[R]` actions for all 6 materials (`P1`–`P6`) + Bulk Duplicate Belt (83.6–84.7% auto in sim). |
| G2 | P1 | **DONE** | Combo decay bar shown, bump normalized, `КЛАПАН -12!` moved clear of progress bar (`y=274`). |
| G3 | P1 | **DONE** | Strict `[55, 90)` shredder hot zone & live next-sheet preview. |
| G4 | P1 | **DONE** | Tier-tagged `shred_batches` FIFO dequeue prevents inflating old scrap. |
| G5 | P1 | **DONE** | `_set_buff_no_shrink()`, itemized receipt, dynamic paytable, `1×`/`3×` & currency toggles. |
| G6 | P1 | **DONE** | Slot `777` cash wins pass `count_turnover = false`. |
| G7 | P1 | **DONE** | Unified `get_krsk_condense_preview()` (`<15%` disabled, `[75, 95)` redline, `>=95%` danger). |
| G8 | P1 | **DONE** | Passive mist notifies UI when `sync` becomes affordable; `k_auto_v` thresholds `88%→82%→76% + mist`. |
| G9 | P2 | **DONE** | Switchable `helper_mode` (`auto_dups` / `preserve_seals`) + bundled `BELT` receipt line. |
| G10 | P2 | **DONE** | Routine known duplicates bulk-belted separately from unseen items, featured clues & story notes. |
| G11 | P1 | **DONE** | `[F]` exhaust fan (`smoke_leak`), `[R]` pull clip (`clip_jam`), `[X]` write-off (`kkt_audit`), pulsing `CCTV! [SPACE]`, honest `survived = fines == 0`, post-12 consumables. |

### Balance & Progression (`B1–B5`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| B1 | P0 | **PARTIAL** | Fractional timing + Bulk Belt stepped in CI (`casual` 34.1m > `active` 30.8–31.9m); human playthrough NOT yet measured. |
| B2 | P1 | **DONE** | `unlock_slot` & `unlock_krsk` auto-marked owned FREE at turnover threshold. |
| B3 | P1 | **DONE** | `tier_6` prerequisite includes `tier_5`. |
| B4 | P1 | **DONE** | Direct `dup_pct`/`seal_cash`, `k_key` true `×1.75` mist rate, `get_node_effect_preview()`. |
| B5 | P1 | **DONE** | Manual bot volume lowered to `847–880` packs (~84% auto) with intact station unlock order (`t2 < t3 < 777 < t4 < t5 < krsk < t6 < goal`). |

### Narrative & Lore (`N1–N9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| N1 | P0 | **DONE** | `dym_001` excluded from random drops, `Joint Protocol` required, mutually exclusive cycle endings. |
| N2 | P1 | **DONE** | All 40 objects have bilingual character reactions (`OBJECT_REACTIONS`) shown on reveal & Catalog (`13-catalog-late-ru.png`). |
| N3 | P1 | **DONE** | 6 milestone `STORY_BEATS` defined & `seen_beats` persisted/sanitized. |
| N4 | P2 | **DONE** | Renamed `p_quiet` → `Method A.` / `Метод А.`; rumor disclaimers added on `dym_031`/`dym_032`. |
| N5 | P2 | **DONE** | All 18 notes have localized unlock clues (`NOTE_UNLOCK_HINTS`) shown in Catalog. |
| N6 | P1 | **DONE** | All 8 featured clues tagged (`"clue": true`) and displayed on reveal; CI verified count == 8. |
| N7 | P1 | **DONE** | Distinct 3-beat interactive Ending A / Ending B epilogues with `[Enter]` Next & `[Esc]` Skip (`17-ending-a-ru.png`). |
| N8 | P1 | **DONE** | `last_ending_delta` recomputes summary immediately after `choose_ending()`; CI verified `+1/+1` & `+0/+0`. |
| N9 | P1 | **DONE** | `Fresh Audit+` confirm shows `NOW/NEXT/KEPT/RESET`, separate cycle/total playtime, Cycle 2+ greeting toast. |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Z1 | P1 | **DONE** | 4 ambient room loops + 5 original midnight music beds switched via `set_scene_audio()`. |
| Z2 | P1 | **DONE** | 6 distinct material scratch Foley sounds + soft `open_dup` + distinct `ending_a`/`ending_b`. |
| Z3 | P1 | **DONE** | Dynamic `-5.5 dB` ducking & dedicated priority `_alarm_player` voice. |
| Z4 | P1 | **DONE** | 3-channel volumes (`sfx`/`music`/`ambient`) & mute stop beds immediately; survive `wipe_all()`. |
| Z5 | P2 | **DONE** | Separate `_audio_rng`; CI verified identical gameplay RNG sequence muted vs unmuted. |
| Z6 | P2 | **PARTIAL** | 5ms fade-out tail on all WAVs verified (`tail_peak < 0.03`); human listening QA not performed. |

### Tech & Build (`T1–T8`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| T1 | P1 | **DONE** | Clean Windows, Linux, and Web (nothreads) exports in CI `53228443845`. |
| T2 | P1 | **DONE** | **0 `SCRIPT ERROR`, 0 `ERROR:`, 0 `ObjectDB` leaks** in both audit & visual smoke logs. |
| T3 | P1 | **DONE** | `step_simulation(dt)` FPS-invariant sub-stepping verified in CI (10fps vs 60fps). |
| T4 | P1 | **DONE** | Web JSON download helper; `KrskStation` skips hidden `_process()` & caches styles. |
| T5 | P2 | **DONE** | `MaskCanvas` ticks only `_active_cd_indices` (not 4,160 cells) & halts redraw when `open_anim >= 1.0`. |
| T6 | P2 | **DONE** | Settings sliders persist on `drag_ended`; `docs/SAVE_SCHEMA_AND_LICENSES.md` complete. |
| T7 | P2 | **PARTIAL** | Web ZIP/PCK/WASM sizes logged in CI; custom HTML error/retry overlay open. |
| T8 | P3 | **DONE** | Original 256×256 `assets/icon.png` wired into `project.godot`. |

### Localization (`L1–L6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| L1 | P1 | **DONE** | `SHORT_LABELS_EN` for all 48 Tree nodes verified (`22-tree-en.png`). |
| L2 | P1 | **DONE** | Zero leftover `SCP` references; localized `LOT-???` / `LOCKED · N08` + hints. |
| L3 | P1 | **DONE** | All `Loc.STRINGS` keys non-empty in RU/EN; `ЖЕТ` in `777`; localized stacked Desk buff badges. |
| L4 | P1 | **DONE** | Zero stray unformatted `%%` placeholders. |
| L5 | P1 | **DONE** | Zero unbundled WebGL-missing glyphs (`✦`/`◌`/`↔`/`♨`/`◎`). |
| L6 | P1 | **DONE** | EN seal (`DYM`), Desk, `777`, Tree, Settings & 150% scale verified. |

### QA & CI (`Q1–Q9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Q1 | P0 | **DONE** | Negative save/recovery/atomic 777/mid-shift/pause suite green in CI `53228443845`. |
| Q2 | P0 | **DONE** | Real keyboard `Enter`, `Esc` pause nesting, Settings reject `{}` green. |
| Q3 | P0 | **DONE** | Desktop captures at 1280×720, 1600×900, 2560×1440 RU/EN uploaded & inspected. |
| Q4 | P1 | **DONE** | `_check_pack2_mechanics_q4()` covers `B2`, `B3`, `B4`, `G3`, `G4`, `G5`, `G6`, `G7`, `G11`, `N1` — all green. |
| Q5 | P1 | **DONE** | `Cycle1(A) → Prestige → Cycle2(B)` continuity + active/casual sim traces green in CI. |
| Q6 | P2 | **DONE** | `25-desk-scale125-ru.png` & `26-settings-scale150-en.png` captured & visually verified. |
| Q7 | P1 | **PARTIAL** | Web Chromium boot + `Enter` + `E` peel + `reload()` green; deeper Web IndexedDB save assertion open. |
| Q8 | P1 | **PARTIAL** | Deterministic `ci-audio-mix.wav` exported & uploaded in `desktop-qa`; real live audio recording not run (`Dummy` driver). |
| Q9 | P2 | **DONE** | 120-tick late-game sim micro-benchmark green: **`p50=5µs, p95=8µs`** (<16ms budget). |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (CI only).
- Real human manual playthrough (feel, reading pace, satisfaction) has **not** been performed.
- Real speaker/headphone audio listening of `ci-audio-mix.wav` or live game audio has **not** been performed.
- Painterly perspective replacement sprites for `A1`/`A3`/`A6` remain `PARTIAL` pending external art delivery (image-gen HTTP 429).

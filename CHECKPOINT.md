# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Awaiting independent re-audit & Bibka approval.
- **Verified 4/4 GREEN CI Run (latest code commit `95fca16`):**
  - Run `53225226084` (commit `95fca16`) — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (43s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, `ci-audio-mix.wav` uploaded)
    - `Web Export & Headless Browser Smoke`: **success** (1m25s, Chromium WebGL boot + keyboard `Enter` + `E`-key peel + `page.reload()` re-init, 0 page errors)
    - `Export RC Artifacts (windows)`: **success** (30s)
    - `Export RC Artifacts (linux)`: **success** (31s)
  - Previous verified runs: `53223394125` (`9c00202`, 4/4), `53223048953` (`534cc2b`, 4/4), `53219696946` (`33ed4ae`, 4/4).
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 3 Summary (`АГ-6` Narrative + `АГ-7` Original Audio + `АГ-8` Tech/QA + Polish)
- **Image-gen status (honest blocker):** Built-in `image-generator` returned `HTTP 429 RESOURCE_EXHAUSTED` (quota reset ~4h2m). No paid credits used, zero retry stalls. Therefore **`A1`, `A3`, `A6` are honestly marked `PARTIAL`** for painterly foreground art craft until quota resets (while technical reveal, sizing, layout, shadow, and button fixes are done & verified).
- **Audio Overhaul (`АГ-7` — `Z1–Z6`):**
  - 3 independent persisted channels in `user://settings_v1.json` (`sfx_volume`, `music_volume`, `ambient_volume`, plus `muted`) surviving `wipe_all()`.
  - 6 distinct material scratch Foley banks (`scratch_kraft`, `scratch_foil`, `scratch_twine`, `scratch_tin`, `scratch_folder`, `scratch_steel`) + soft `open_dup` for duplicates + distinct `ending_a`/`ending_b`.
  - 4 seamless ambient room loops (`title`, `desk`, `777`, `krsk`) and 5 sparse original midnight procedural music beds (`title`, `shift`, `climax`, `end_a`, `end_b`) wired to `main.gd` via `AudioSynth.set_scene_audio()`.
  - Dynamic `-5.5 dB` ducking during alarms/rare finds, priority alarm voice, separate `_audio_rng` (audio never consumes gameplay RNG), 5ms fade-out tail on all WAVs (`get_tail_peak < 0.03`).
  - Mute-gated bed playback & clean stream swap fixed 4 `ObjectDB` leaks at exit (`95fca16` → 0 leaks).
  - Deterministic `ci-audio-mix.wav` preview exported and uploaded inside `desktop-qa`.
- **Narrative & Endings (`АГ-6` — `N6`, `N8`, `N9`):**
  - Marked all 8 featured clues (`dym_001`, `dym_012`, `dym_014`, `dym_017`, `dym_023`, `dym_035`, `dym_037`, `dym_040`) with `"clue": true` and `★ CLUE` badge under mask.
  - Editorial pass on Note 04 (removed unfulfilled "втрое"), Note 18 (removed assumption of reading all 18), `dym_031`/`dym_032` ("байка сменщика" rumor disclaimer).
  - `N8`: `EndingView` recomputes `_summary` after `choose_ending()` and displays exact `+obj / +note` delta plus separate `cycle_playtime` and `total_playtime`.
  - `N9`: `Fresh Audit+` confirm shows `NOW / NEXT / KEPT / RESET` breakdown; Cycle 2+ emits partner greeting toast.
  - `G11`: leftover un-stamped `kkt_audit` receipts revert cleanly into regular scrap on audit end.
- **Visual, UX & Tech Polish:**
  - `slot_station.gd`: Russian `ЖЕТ` instead of `TOK`; zero overlap on RU/EN verified (`10-777-ru.png`).
  - `mask_canvas.gd` & `desk_station.gd`: removed acid-green rectangle border around revealed object, softened wax seal, hid `0%` progress bar until peeling starts, shifted `КЛАПАН -12!` popup to `y=274`.
  - `skill_tree_view.gd`: pixel branch glyphs added in node corners (`05-tree-ru.png`).
  - `settings_view.gd`: added Music & Ambience sliders (`drag_ended` persistence, `T6`), Web JSON download helper (`JavaScriptBridge.download_buffer`, `T4`); verified in `07-settings-ru.png`.
  - `krsk_station.gd`: skipped hidden `_process()` and cached condense button style (`T4`).
  - `game_state.gd`: tuned `_auto_dup_cd` `4.6s → 3.4s` for lower manual repetition while preserving unlock order.

## Verified CI Simulation Metrics (`audit.log` from `53224707181` / `53225226084`)
> **Honest note:** Numbers below come from a **zero-pause automated bot simulation** with fractional parcel timing and `_process_auto_dup()` enabled — **NOT** a measured human playthrough.

| Profile | T2 | T3 | 777 | T4 | T5 | KRSK | T6 | Goal 001 | Shifts | Packs (Manual / Auto) | Auto % | Obj | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| Active `seed=101` | 4.7m | 7.7m | 8.5m | 12.5m | 18.8m | 21.1m | 33.6m | **39.4m** | 32 | 2220 (`1091` / `1129`) | 50.9% | 39/40 | 17/18 |
| Active `seed=777` | 3.8m | 6.6m | 7.3m | 12.6m | 18.4m | 21.0m | 34.6m | **41.3m** | 34 | 2559 (`1147` / `1412`) | 55.2% | 39/40 | 17/18 |
| Active `seed=2027` | 3.7m | 6.6m | 7.5m | 13.0m | 18.8m | 21.1m | 33.4m | **38.9m** | 32 | 2546 (`1084` / `1462`) | 57.4% | 39/40 | 17/18 |
| Casual (`1.25×` slower) | — | — | — | — | — | — | — | **47.8m** | — | 2619 total | — | — | 17/18 |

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
| S7 | P2 | **PARTIAL** | Web JSON download button added (`JavaScriptBridge.download_buffer`); schema doc still open. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| U1 | P1 | **DONE** | Nested `pause_reasons`, non-live tabs pause timers, focus-out pauses, `P → Settings → Esc → Pause` verified. |
| U2 | P0 | **DONE** | `FOCUS_ALL` + cyan focus ring; Title `Enter` start; station `handle_key()` (`777`/`KRSK`/`Tree`). |
| U3 | P1 | **DONE** | Seamless mouse re-entry while holding LMB; clean transparent tear reveal verified (`02b-desk-mid-peel-ru.png`). |
| U4 | P1 | **DONE** | First-discovery card waits with combo paused; duplicates log to receipt strip. |
| U5 | P1 | **DONE** | Unified `get_next_goal_info()` shared by HUD & Desk showing Till vs Turnover & prerequisite. |
| U6 | P1 | **DONE** | All 48 nodes fit cleanly inside bounds (`05-tree-ru.png`, `22-tree-en.png`). |
| U7 | P1 | **DONE** | Fixed `s_spd` → `s_spd1` jump target; Tree auto-selects first actionable node. |
| U8 | P1 | **DONE** | `read_notes` set, `Mark All Read`, clean `№XX` prefix, contained 40 item icons. |
| U9 | P2 | **DONE** | Slot `777` single Pull Lever + 2 toggles (`[Q]`/`[W]`/`[Enter]`), `ЖЕТ` fix, zero overlap (`10-777-ru.png`). |
| U10 | P2 | **DONE** | KRSK pressure gauge, redline preview, `[V]`/`[C]` keys verified (`11-krsk-ru.png`). |
| U11 | P2 | **PARTIAL** | Contextual first-90s desk reveal & hidden `0%` bar on parcel #1 done; deeper midgame hints remain. |
| U12 | P2 | **DONE** | `EndingView` locks cycle choice, distinguishes Ending A/B, live delta & `NOW/NEXT/KEPT/RESET` confirm. |
| U13 | P2 | OPEN | Optional UI scale / font size accessibility control. |
| U14 | P1 | **DONE** | Persisted `reduced_motion` toggle disables shake, flash, parallax, blinking & survives `wipe_all()`. |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| A1 | P0 | **PARTIAL** | Room backgrounds & contextual first desk verified, acid border/overlap fixed; **painterly perspective foreground wrap sprites deferred** (`image-generator` HTTP 429, reset ~4h). |
| A2 | P1 | **DONE** | Early vs late room lighting, frost, scorch ring, leaking seam & matched `slot_room.png`/`krsk_room.png`. |
| A3 | P0 | **PARTIAL** | Pre-rolled illustrated object reveals cleanly with zero grid artifacts & no acid border (`02b-desk-mid-peel-ru.png`); painterly outer wrap art deferred (HTTP 429). |
| A4 | P1 | **DONE** | 6 distinct parcel materials (`p0..p5`) & 40 unique item illustrations (`dym_001..040.png`). |
| A5 | P1 | **DONE** | Foreground `_fx_layer`, seal exclusion zone, matched-scale helper sprites. |
| A6 | P2 | **PARTIAL** | `slot_cabinet.png`, `sym_0..5.png`, `krsk_tank.png`, `krsk_gauge.png` integrated & overlap-free; **painterly illustrated 777/KRSK chassis deferred** (HTTP 429). |
| A7 | P2 | **PARTIAL** | Tree now renders pixel branch glyphs in node corners (`05-tree-ru.png`); full bespoke 48-icon set open. |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| G1 | P0 | **PARTIAL** | P2 choice, P3 crack scaling, P6 dual latches, `auto_dups` tuned to `3.4s` (51–57% auto in sim); deeper P1/P4/P5 gesture flows remain. |
| G2 | P1 | **DONE** | Combo decay bar shown, bump normalized, `КЛАПАН -12!` moved clear of progress bar (`y=274`). |
| G3 | P1 | **DONE** | Strict `[55, 90)` shredder hot zone & live next-sheet preview. |
| G4 | P1 | **DONE** | Tier-tagged `shred_batches` FIFO dequeue prevents inflating old scrap. |
| G5 | P1 | **DONE** | `_set_buff_no_shrink()`, itemized receipt, dynamic paytable, `1×`/`3×` & currency toggles. |
| G6 | P1 | **DONE** | Slot `777` cash wins pass `count_turnover = false`. |
| G7 | P1 | **DONE** | Unified `get_krsk_condense_preview()` (`<15%` disabled, `[75, 95)` redline, `>=95%` danger). |
| G8 | P1 | **DONE** | Passive mist notifies UI when `sync` becomes affordable; `k_auto_v` thresholds `88%→82%→76% + mist`. |
| G9 | P2 | **DONE** | Switchable `helper_mode` (`auto_dups` / `preserve_seals`) + `auto_dup_logged` line. |
| G10 | P2 | **DONE** | Routine duplicates auto-batched separately from new discoveries & story notes. |
| G11 | P1 | **PARTIAL** | Global pulsing `CCTV! [SPACE]`, honest `survived = fines == 0`, post-12 consumables, leftover `kkt_audit` receipts convert to scrap; Draft `[F]` fan UI rework remains. |

### Balance & Progression (`B1–B5`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| B1 | P0 | **PARTIAL** | Honest fractional timing & `_process_auto_dup()` stepped in CI (`casual` 47.8m > `active` 38.9–41.3m); human playthrough NOT yet measured. |
| B2 | P1 | **DONE** | `unlock_slot` & `unlock_krsk` auto-marked owned FREE at turnover threshold. |
| B3 | P1 | **DONE** | `tier_6` prerequisite includes `tier_5`. |
| B4 | P1 | **DONE** | Direct `dup_pct`/`seal_cash`, `k_key` true `×1.75` mist rate, `get_node_effect_preview()`. |
| B5 | P1 | **PARTIAL** | Manual bot volume ~1,084–1,147 packs (`38.9–41.3m`); human pacing & richer midgame station hooks still open. |

### Narrative & Lore (`N1–N9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| N1 | P0 | **DONE** | `dym_001` excluded from random drops, `Joint Protocol` required, mutually exclusive cycle endings. |
| N2 | P1 | **PARTIAL** | Manual vs auto crate counts shown in Catalog; full 40-item interactive reactions open. |
| N3 | P1 | **PARTIAL** | Cross-station protocol & clue tags (`★ CLUE`) added; extra mid-shift mini-scenes open. |
| N4 | P2 | **DONE** | Renamed `p_quiet` → `Method A.` / `Метод А.`; rumor disclaimers added on `dym_031`/`dym_032`. |
| N5 | P2 | **PARTIAL** | Causal note gating intact; `n04` & `n18` editorial fixes applied; full 18-note scene triggers open. |
| N6 | P1 | **DONE** | All 8 featured clues tagged (`"clue": true`) and displayed on reveal; CI verified count == 8. |
| N7 | P1 | **PARTIAL** | Distinct Ending A/B title/color/audio cues & mutually exclusive cycle lock; dedicated animated epilogue scenes open. |
| N8 | P1 | **DONE** | `last_ending_delta` recomputes summary immediately after `choose_ending()`; CI verified `+1/+1` & `+0/+0`. |
| N9 | P1 | **DONE** | `Fresh Audit+` confirm shows `NOW/NEXT/KEPT/RESET`, separate cycle/total playtime, Cycle 2+ greeting toast. |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Z1 | P1 | **DONE** | 4 ambient room loops + 5 original midnight music beds switched via `set_scene_audio()`; CI verified. |
| Z2 | P1 | **DONE** | 6 distinct material scratch Foley sounds + soft `open_dup` + distinct `ending_a`/`ending_b`. |
| Z3 | P1 | **DONE** | Dynamic `-5.5 dB` ducking & dedicated priority `_alarm_player` voice. |
| Z4 | P1 | **DONE** | 3-channel volumes (`sfx`/`music`/`ambient`) & mute stop beds immediately; survive `wipe_all()`. |
| Z5 | P2 | **DONE** | Separate `_audio_rng`; CI verified identical gameplay RNG sequence muted vs unmuted. |
| Z6 | P2 | **PARTIAL** | 5ms fade-out tail on all WAVs verified (`tail_peak < 0.03`); human listening QA not performed. |

### Tech & Build (`T1–T8`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| T1 | P1 | **DONE** | Clean Windows, Linux, and Web (nothreads) exports in CI `53225226084`. |
| T2 | P1 | **DONE** | **0 `SCRIPT ERROR`, 0 `ERROR:`, 0 `ObjectDB` leaks** in both audit & visual smoke logs. |
| T3 | P1 | **PARTIAL** | Web build boots in Chromium, accepts `Enter` + `E`, reloads cleanly with 0 page errors. |
| T4 | P1 | **DONE** | Web JSON download helper (`JavaScriptBridge.download_buffer`); `KrskStation` skips hidden `_process()` & caches styles. |
| T5 | P2 | OPEN | Mask active-cell dirty rect optimization & perf profiling. |
| T6 | P2 | **PARTIAL** | Settings sliders now persist on `drag_ended` instead of every tick; Catalog cell-diffing open. |
| T7 | P2 | OPEN | Web HTML loader error/retry polish & Tab focus styling. |
| T8 | P3 | OPEN | Custom game icon (16–256px) & Windows/Web icon presets. |

### Localization (`L1–L6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| L1 | P1 | **DONE** | `SHORT_LABELS_EN` for all 48 Tree nodes verified in `22-tree-en.png`. |
| L2 | P1 | **DONE** | Zero leftover `SCP` references across all player-facing RU/EN text. |
| L3 | P1 | **DONE** | All `Loc.STRINGS` keys non-empty in both RU and EN; `ЖЕТ` fixed in `777`. |
| L4 | P1 | **DONE** | Zero stray unformatted `%%` placeholders. |
| L5 | P1 | **DONE** | Zero unbundled WebGL-missing glyphs (`✦`/`◌`/`↔`/`♨`/`◎`). |
| L6 | P1 | **DONE** | EN seal (`DYM`), Desk, `777`, Tree, and Settings verified. |

### QA & CI (`Q1–Q9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Q1 | P0 | **DONE** | Negative save/recovery/atomic 777/mid-shift/pause suite green in CI `53225226084`. |
| Q2 | P0 | **DONE** | Real keyboard `Enter`, `Esc` pause nesting, Settings reject `{}` green. |
| Q3 | P0 | **DONE** | Desktop captures at 1280×720, 1600×900, 2560×1440 RU/EN uploaded & inspected. |
| Q4 | P1 | **DONE** | `_check_pack2_mechanics_q4()` covers `B2`, `B3`, `B4`, `G3`, `G4`, `G5`, `G6`, `G7`, `G11`, `N1` — all green. |
| Q5 | P1 | **DONE** | `Cycle1(A) → Prestige → Cycle2(B)` continuity + active/casual sim traces green in CI. |
| Q6 | P2 | OPEN | Automated 125%/150% text-scale overflow & contrast report. |
| Q7 | P1 | **PARTIAL** | Web Chromium boot + `Enter` + `E` peel + `reload()` green; deeper Web storage persistence test open. |
| Q8 | P1 | **PARTIAL** | Deterministic `ci-audio-mix.wav` exported & uploaded in `desktop-qa`; real live audio recording not run (`Dummy` driver). |
| Q9 | P2 | OPEN | Frame-cost profiling benchmark & pre-release checklist automation. |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (CI only).
- Real human manual playthrough (feel, reading pace, 90–120 min target) has **not** been performed.
- Real speaker/headphone audio listening of `ci-audio-mix.wav` or live game audio has **not** been performed.
- Built-in `image-generator` returned `HTTP 429` (~4h reset); painterly replacement sprites for `A1`/`A3`/`A6` remain `PARTIAL` until quota resets.

# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch — `1.2.0-rc1`)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest:** `RC_MANIFEST.json` — `1.2.0-rc1` (`UNPUBLISHED_RC_AWAITING_ASTRA_MAX_AUDIT`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Ready for Bibka review & independent Astra MAX re-audit.
- **Verified 4/4 GREEN CI Run (latest code commit `515777d`):**
  - Run `53234722117` (commit `515777d`) — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (1m3s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, 37 screenshots + 10 full-length CI audio WAVs + `ci-audio-mix.wav` uploaded)
    - `Web Export & Headless Browser Smoke`: **success** (1m58s, `web/custom_shell.html` retry overlay verified, Chromium WebGL boot + `Enter` + `E` peel + `L` save + IndexedDB `/userfs` persistence across `page.reload()` + `Digit6` Settings w/ `DOWNLOAD JSON`, 0 page/console errors, `DYMOK-web-html5.zip` = `20.6 MB`)
    - `Export RC Artifacts (windows)`: **success** (41s)
    - `Export RC Artifacts (linux)`: **success** (45s)
  - Previous verified runs: `53231421939` (`7a94c39`, 4/4), `53231104515` (`712157a`, 4/4), `53228443845` (`3128d59`, 4/4), `53225226084` (`95fca16`, 4/4).
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 6 Summary (Cinematic Endings, 40 Frameless Items, Long-Form Audio, Live RU/EN Fixes, Web Retry Shell)
- **Cinematic Endings (`N7`, `U12`):**
  - Split `endings-atlas` cleanly along the horizontal divider into `assets/art/ending_a_scene.png` (`1280×360`, dawn hatch/printer/mug) and `assets/art/ending_b_scene.png` (`1280×356`, tripod camera/Crate #001/register ribbon/crowd).
  - Rebuilt `scripts/ui/ending_view.gd` with opaque backdrop (zero HUD bleed), 3-beat full-bleed epilogue with prop-focus camera drift (static when `reduced_motion`), dark gradient bottom subtitle strip, `СЦЕНА X/3` / `SCENE X/3` pill, live RU↔EN switching, and compact post-ending summary card over the dimmed scene.
  - Wired non-blocking top story-beat accent banner (`_beat_panel`) in `scripts/main.gd` (`N3`).
- **40 Frameless Item Illustrations & Brass Gauge (`A3`, `A4`, `A6`):**
  - Replaced all 36 low-res neon-bordered placeholder sprites (`dym_005..040.png`) with frameless `128×128` RGBA pixel-illustrated sprites matching `DataRegistry.OBJECTS` (e.g. turned-wood `dym_008` stamp, bolted cyan-mist `dym_040` hatch door, frosted `dym_029` Yenisei-0 tin, obsidian `dym_038` cartridge) and cleaned transparent corners on painterly `dym_001..004.png` — verified in CI (`40/40 >=128×128`, transparent corners).
  - Removed all sliced text/clue labels beneath the wrap in `scripts/gameplay/mask_canvas.gd` (`02b-desk-mid-peel-ru.png`).
  - Replaced flat `krsk_gauge.png` with shaded tarnished brass bezel (`160×160`), 4 rivets, aged cream dial, and glass glare (`11-krsk-ru.png`, `21-krsk-en.png`).
- **Desk, 777 & KRSK Polish (`A1`, `A6`, `U9`, `U10`, `U11`):**
  - Fine material-dependent debris particles (`2.0–6.5px` flecks/glints/fibers/sparks) and clean progress/combo pill moved clear of the hanging lamp bulb (`02b-desk-mid-peel-ru.png`, `02c-desk-result-ru.png`).
  - Grounded `slot_cabinet.png` (`cy=104`) with dual foot shadows and localized `ЗАВЕСА`/`VEIL` + in-game currency explanation (`10-777-ru.png`, `20-777-en.png`).
  - Grounded `krsk_tank.png` (`ty=104`) with volumetric 5-band translucent mist, animated wave meniscus, soft circular bubbles, and vertical glass specular glare (`11-krsk-ru.png`, `21-krsk-en.png`).
- **Root-Cause Live RU/EN Fixes (`L1–L6`):**
  - Added `DataRegistry.format_code()` (`ЛОТ-` ↔ `LOT-`), structured `_receipts` in `desk_station.gd` (`auto_dup_batch`), `_render_result_card()` on `lang_changed`, `_msg_key` tracking in `settings_view.gd`, localized `EndingView` epilogue beats, recovery overlay re-translation, and cleared stale toasts on language switch.
  - Verified ZERO mixed-language leaks in `25-desk-scale125-ru.png` (100% RU including `ЛОТ-032` & all 3 `ЛЕНТА ×5` lines!), `26-settings-scale150-en.png` (`Empty text or {} is not a Dym'Ok save.`), `17b-ending-a-en.png`, and `18b-ending-b-en.png`.
- **Long-Form Original Procedural Audio (`Z1–Z6`, `Q8`):**
  - Synthesized 9 original seamless-loop WAV assets into `assets/audio/` (`IMA-ADPCM` `.wav.import`): 5 multi-phrase music themes (`32–48s`, `seam=0.0000`) and 4 ambient room beds (`16–20s`, `seam=0.0000`), keeping Foley separate (`foley_pack.wav`).
- **Web Retry Shell (`T7`) & `1.2.0-rc1` Metadata:**
  - Added `web/custom_shell.html` with localized RU/EN load error & Retry overlay (`#dymok-err-overlay`, `#dymok-retry-btn`), verified in `audit-checks.yml` + `web-settings.png`.
  - Aligned `project.godot` (`1.2.0-rc1`), `export_presets.cfg` (`1.2.0.0`), `RC_MANIFEST.json`, and `docs/SAVE_SCHEMA_AND_LICENSES.md`.

## Verified CI Simulation Metrics (`audit.log` from `53234722117` / `515777d`)
> **Honest note:** Zero-pause automated bot simulation — **NOT** a measured human playthrough.

| Profile | T2 | T3 | 777 | T4 | T5 | KRSK | T6 | Goal 001 | Shifts | Packs (Manual / Auto) | Auto % | Obj | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| Active `seed=101` | 4.0m | 6.2m | 7.3m | 11.2m | 15.7m | 17.7m | 27.5m | **32.0m** | 26 | 5846 (`882` / `4964`) | **84.9%** | 39/40 | 17/18 |
| Active `seed=777` | 2.5m | 5.3m | 6.0m | 9.7m | 13.9m | 15.8m | 25.3m | **30.2m** | 25 | 5148 (`838` / `4310`) | **83.7%** | 39/40 | 17/18 |
| Active `seed=2027` | 3.8m | 6.5m | 7.2m | 11.1m | 15.1m | 17.0m | 26.5m | **31.2m** | 25 | 5108 (`859` / `4249`) | **83.2%** | 39/40 | 17/18 |
| Casual (`1.25×` slower) | — | — | — | — | — | — | — | **33.7m** | — | 5589 (`741` / `4848`) | **86.7%** | — | 17/18 |
| Manual-Focus (`preserve_seals`, no belt) | — | — | — | — | — | — | — | **44.1m** | — | 1219 (`1219` / `0`) | **0.0%** | — | 17/18 |

## Verified CI Audio Pack Metrics (`audit.log` from `53234722117` / `515777d`)
> **Honest note:** Algorithmic signal checks only — **NOT** human speaker/headphone listening QA.

| WAV File | Duration | Peak | RMS | Seam | Tail |
|---|---:|---:|---:|---:|---:|
| `mus_title.wav` | 36.0s | 0.323 | 0.064 | 0.0000 | 0.000 |
| `mus_shift.wav` | 48.0s | 0.314 | 0.067 | 0.0000 | 0.000 |
| `mus_climax.wav` | 36.0s | 0.319 | 0.068 | 0.0000 | 0.000 |
| `mus_end_a.wav` | 32.0s | 0.282 | 0.061 | 0.0000 | 0.000 |
| `mus_end_b.wav` | 32.0s | 0.337 | 0.067 | 0.0000 | 0.000 |
| `amb_title.wav` | 16.0s | 0.206 | 0.043 | 0.0000 | 0.000 |
| `amb_desk.wav` | 20.0s | 0.137 | 0.031 | 0.0000 | 0.000 |
| `amb_777.wav` | 16.0s | 0.155 | 0.038 | 0.0000 | 0.000 |
| `amb_krsk.wav` | 20.0s | 0.258 | 0.054 | 0.0000 | 0.000 |
| `foley_pack.wav` | 7.0s | 0.520 | 0.064 | 0.0197 | 0.000 |

## Visually Inspected Screenshots (`desktop-qa` & `web-qa` from `53234722117`)
- `02-desk-ru.png`, `02b-desk-mid-peel-ru.png`, `02c-desk-result-ru.png`: Clean kraft envelope, frameless crumpled foil reveal inside envelope (zero sliced text/neon border), fine paper specks, progress/combo pill clear of lamp.
- `10-777-ru.png`, `20-777-en.png`: Grounded burgundy-brass cabinet, recessed visible reels w/ smoked-glass shading, localized `ЗАВЕСА`/`VEIL` & in-game currency explanation, separated bottom labels.
- `11-krsk-ru.png`, `21-krsk-en.png`: Grounded frosted tank, volumetric 5-band translucent mist, undulating wave meniscus, circular soft bubbles, vertical glass glare, shaded tarnished brass gauge.
- `13-catalog-late-ru.png`: All revealed item icons frameless, crisp, and visually cohesive.
- `17-ending-a-ru.png`, `17b-ending-a-en.png`, `17c-ending-post-ru.png`, `18-ending-b-ru.png`, `18b-ending-b-en.png`: Distinct full-bleed widescreen Ending A & B scenes with zero HUD bleed, bottom gradient subtitle strip, compact summary card over dimmed scene, instant RU↔EN switch.
- `25-desk-scale125-ru.png`: 100% RU (`ЛОТ-032`, `В ОПИСЬ · ДАЛЬШЕ [ENTER]`, all 3 `ЛЕНТА ×5` lines).
- `26-settings-scale150-en.png`: 100% EN (`Empty text or {} is not a Dym'Ok save.`).
- `web-screens/web-settings.png`: Web Chromium build booted via custom shell, EN persisted across reload, `DOWNLOAD JSON` button visible.

## Complete Audit ID Tracking Matrix (`AUDIT_ASTRA_V110.md` — 82 individual rows)

### Integrity & Saves (`S1–S7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| S1 | P0 | **DONE** | `parse_save_candidate()` rejects empty/`{}`/foreign/future JSON; preview+confirm in `SettingsView`. CI `Q1` passed. |
| S2 | P0 | **DONE** | `load_save_detailed()`, `.bak` rotation, `save_locked`, Recovery UI on Title (re-translates on `lang_changed`). CI `Q1` passed. |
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
| U3 | P1 | **DONE** | Seamless mouse re-entry while holding LMB; silhouette-calibrated clean transparent tear reveal. |
| U4 | P1 | **DONE** | First-discovery card waits with combo paused; duplicates log to bundled `BELT` receipt strip. |
| U5 | P1 | **DONE** | Unified `get_next_goal_info()` shared by HUD & Desk showing Till vs Turnover & prerequisite. |
| U6 | P1 | **DONE** | All 48 nodes fit cleanly inside bounds (`05-tree-ru.png`, `22-tree-en.png`). |
| U7 | P1 | **DONE** | Fixed `s_spd` → `s_spd1` jump target; Tree auto-selects first actionable node. |
| U8 | P1 | **DONE** | `read_notes` set, `Mark All Read`, clean `№XX` prefix, contained 40 frameless item icons (`13-catalog-late-ru.png`). |
| U9 | P2 | **DONE** | Grounded `777` single Pull Lever + 2 toggles, localized VEIL & currency legend, separated bottom labels (`10-777-ru.png`, `20-777-en.png`). |
| U10 | P2 | **DONE** | KRSK shaded brass gauge, volumetric mist, redline preview, `[V]`/`[C]` keys verified (`11-krsk-ru.png`, `21-krsk-en.png`). |
| U11 | P2 | **DONE** | Contextual first-90s desk reveal, slim progress/combo pill clear of lamp, contextual `[R]`/`[F]`/`[X]` action pills. |
| U12 | P2 | **DONE** | Full-bleed cinematic `EndingView` (zero HUD bleed), 3-beat Ending A/B scenes, compact summary & 2-step confirm (`17*`, `18*`). |
| U13 | P2 | **DONE** | `TEXT: 100% / 125% / 150%` persisted across `wipe_all()`; verified in `25-desk-scale125-ru.png` & `26-settings-scale150-en.png`. |
| U14 | P1 | **DONE** | Persisted `reduced_motion` toggle disables shake, flash, parallax, camera drift & survives `wipe_all()`. |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| A1 | P0 | **DONE** | Painterly RGBA parcel sprites (`p0..p5`) extracted & integrated on cutting mat; zero flat boxes (`02-desk-ru.png`). |
| A2 | P1 | **DONE** | Early vs late room lighting, frost, scorch ring, leaking seam & matched `slot_room.png`/`krsk_room.png`. |
| A3 | P0 | **DONE** | Frameless illustrated object reveals cleanly inside silhouette-calibrated alpha mask with zero sliced text (`02b-desk-mid-peel-ru.png`). |
| A4 | P1 | **DONE** | 6 distinct illustrated parcel materials (`p0..p5`) & 40 frameless `128×128` RGBA item sprites (`dym_001..040.png`). |
| A5 | P1 | **DONE** | Foreground `_fx_layer`, fine material-dependent debris particles, matched-scale helper sprites. |
| A6 | P2 | **DONE** | Grounded `slot_cabinet.png` (visible recessed reels w/ smoked-glass glaze), `krsk_tank.png` (volumetric mist), tarnished brass `krsk_gauge.png`. |
| A7 | P2 | **DONE** | Distinct pixel mini-icons inside Skill Tree nodes by effect (`05-tree-ru.png`). |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| G1 | P0 | **DONE** | Distinct `[R]` actions for all 6 materials (`P1`–`P6`) + Bulk Duplicate Belt (`83.2–84.9%` auto in active sim). |
| G2 | P1 | **DONE** | Combo decay bar shown, bump normalized, `КЛАПАН -12!` clear of progress bar. |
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
| B1 | P0 | **PARTIAL** | 5-profile CI sim (`30.2–32.0m` active, `33.7m` casual, `44.1m` manual-focus); human playthrough NOT yet measured. |
| B2 | P1 | **DONE** | `unlock_slot` & `unlock_krsk` auto-marked owned FREE at turnover threshold. |
| B3 | P1 | **DONE** | `tier_6` prerequisite includes `tier_5`. |
| B4 | P1 | **DONE** | Direct `dup_pct`/`seal_cash`, `k_key` true `×1.75` mist rate, `get_node_effect_preview()`. |
| B5 | P1 | **DONE** | Manual bot volume `838–882` packs (`~83–85%` auto) with intact station unlock order (`t2 < t3 < 777 < t4 < t5 < krsk < t6 < goal`). |

### Narrative & Lore (`N1–N9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| N1 | P0 | **DONE** | `dym_001` excluded from random drops, `Joint Protocol` required, mutually exclusive cycle endings. |
| N2 | P1 | **DONE** | All 40 objects have bilingual character reactions (`OBJECT_REACTIONS`) shown on reveal & Catalog. |
| N3 | P1 | **DONE** | 6 milestone `STORY_BEATS` with non-blocking top accent banner (`_beat_panel`) & persisted `seen_beats`. |
| N4 | P2 | **DONE** | Renamed `p_quiet` → `Method A.` / `Метод А.`; rumor disclaimers added on `dym_031`/`dym_032`. |
| N5 | P2 | **DONE** | All 18 notes have localized unlock clues (`NOTE_UNLOCK_HINTS`) shown in Catalog. |
| N6 | P1 | **DONE** | All 8 featured clues tagged (`"clue": true`) and displayed on reveal; CI verified count == 8. |
| N7 | P1 | **DONE** | Distinct full-bleed cinematic Ending A & B scenes (`ending_a_scene.png`, `ending_b_scene.png`), 3 beats, prop-focus drift, `[Enter]` Next & `[Esc]` Skip (`17*`, `18*`). |
| N8 | P1 | **DONE** | `last_ending_delta` recomputes summary immediately after `choose_ending()`; CI verified `+1/+1` & `+0/+0`. |
| N9 | P1 | **DONE** | `Fresh Audit+` confirm shows `NOW/NEXT/KEPT/RESET`, separate cycle/total playtime, Cycle 2+ greeting toast. |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Z1 | P1 | **DONE** | 4 long ambient room beds (`16–20s`) + 5 original multi-phrase music themes (`32–48s`, `seam=0.0000`). |
| Z2 | P1 | **DONE** | 6 distinct material scratch Foley sounds + soft `open_dup` + distinct `ending_a`/`ending_b` (separate from music). |
| Z3 | P1 | **DONE** | Dynamic `-5.5 dB` ducking & dedicated priority `_alarm_player` voice. |
| Z4 | P1 | **DONE** | 3-channel volumes (`sfx`/`music`/`ambient`) & mute stop beds immediately; survive `wipe_all()`. |
| Z5 | P2 | **DONE** | Separate `_audio_rng`; CI verified identical gameplay RNG sequence muted vs unmuted. |
| Z6 | P2 | **PARTIAL** | All 9 long WAV loops (`16–48s`, `seam=0.0000`) + `foley_pack.wav` unclipped & metric-verified; human listening QA not performed. |

### Tech & Build (`T1–T8`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| T1 | P1 | **DONE** | Clean Windows, Linux, and Web (nothreads) exports in CI `53234722117`. |
| T2 | P1 | **DONE** | **0 `SCRIPT ERROR`, 0 `ERROR:`, 0 `ObjectDB` leaks** in both audit & visual smoke logs. |
| T3 | P1 | **DONE** | `step_simulation(dt)` FPS-invariant sub-stepping verified in CI (10fps vs 60fps). |
| T4 | P1 | **DONE** | Web JSON download helper; `KrskStation` skips hidden `_process()` & caches styles. |
| T5 | P2 | **DONE** | `MaskCanvas` ticks only `_active_cd_indices` & halts redraw when `open_anim >= 1.0`. |
| T6 | P2 | **DONE** | Settings sliders persist on `drag_ended`; `docs/SAVE_SCHEMA_AND_LICENSES.md` updated with Package 6 provenance. |
| T7 | P2 | **DONE** | `web/custom_shell.html` dark loading bar + localized RU/EN error/retry overlay (`#dymok-err-overlay`, `#dymok-retry-btn`) verified in CI; `DYMOK-web-html5.zip` = `20.6 MB`. |
| T8 | P3 | **DONE** | Original 256×256 `assets/icon.png` wired into `project.godot`. |

### Localization (`L1–L6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| L1 | P1 | **DONE** | `SHORT_LABELS_EN` for all 48 Tree nodes (`22-tree-en.png`) + `DataRegistry.format_code()` (`ЛОТ-` ↔ `LOT-`). |
| L2 | P1 | **DONE** | Zero leftover `SCP` references; localized `LOT-???` / `LOCKED · N08` + hints. |
| L3 | P1 | **DONE** | All `Loc.STRINGS` keys non-empty in RU/EN; `ЖЕТ` in `777`; structured receipts (zero mixed `ЛЕНТА`/`BELT`). |
| L4 | P1 | **DONE** | Zero stray unformatted `%%` placeholders. |
| L5 | P1 | **DONE** | Zero unbundled WebGL-missing glyphs (`✦`/`◌`/`↔`/`♨`/`◎`). |
| L6 | P1 | **DONE** | Live RU↔EN switching verified on open Result Card, Settings `{}` error, Ending A & B epilogues, `25-desk-scale125-ru.png`, `26-settings-scale150-en.png`. |

### QA & CI (`Q1–Q9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Q1 | P0 | **DONE** | Negative save/recovery/atomic 777/mid-shift/pause suite green in CI `53234722117`. |
| Q2 | P0 | **DONE** | Real keyboard `Enter`, `Esc` pause nesting, Settings reject `{}` green. |
| Q3 | P0 | **DONE** | Desktop captures at 1280×720, 1600×900, 2560×1440 RU/EN uploaded & inspected (37 PNGs). |
| Q4 | P1 | **DONE** | `_check_pack2_mechanics_q4()` covers `B2`, `B3`, `B4`, `G3`, `G4`, `G5`, `G6`, `G7`, `G11`, `N1` — all green. |
| Q5 | P1 | **DONE** | `Cycle1(A) → Prestige → Cycle2(B)` continuity + active/casual/manual-focus sim traces green in CI `53234722117`. |
| Q6 | P2 | **DONE** | `25-desk-scale125-ru.png` & `26-settings-scale150-en.png` captured & visually verified with zero mixed-language strings. |
| Q7 | P1 | **DONE** | Playwright Chromium smoke: `Enter` → `E` → `L` → `page.reload()` → `/userfs` IDB persisted + `Digit6` Settings (`web-settings.png`), 0 page/console errors. |
| Q8 | P1 | **PARTIAL** | All 10 WAV loops (`16–48s` music/ambient + `foley_pack.wav`) + `ci-audio-mix.wav` exported & metric-verified; live speaker recording not run (`Dummy` driver). |
| Q9 | P2 | **DONE** | 120-tick late-game sim micro-benchmark green: **`p50=3µs, p95=3µs`** (<16ms budget). |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (GitHub Actions CI only).
- Real human manual playthrough (feel, reading pace, satisfaction) has **not** been performed (`B1` stays `PARTIAL`).
- Real speaker/headphone audio listening of the 9 long WAV loops or live game audio has **not** been performed (`Z6`/`Q8` stay `PARTIAL`).

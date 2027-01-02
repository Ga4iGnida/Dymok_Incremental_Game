# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch — `1.2.0-rc2`)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest:** `RC_MANIFEST.json` — `1.2.0-rc2` (`UNPUBLISHED_RC_AWAITING_ASTRA_MAX_AUDIT`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Ready for Bibka review & independent Astra MAX re-audit.
- **Verified 4/4 GREEN CI Run (latest code commit `9c0b8fb`):**
  - Run `53237774444` (commit `9c0b8fb`) — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (1m15s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, 42 screenshots + 10 full-length CI audio WAVs + `ci-audio-mix.wav` uploaded)
    - `Web Export & Headless Browser Smoke`: **success** (1m35s, real `T7` `.pck`-abort error/retry verified, `Q7` `/userfs` IDB reload + `DOWNLOAD JSON` + `JSON.parse()` + `<input id="dymok-file-input">` invalid reject + valid import preview modal verified, 0 page/console errors, `DYMOK-web-html5.zip` = `23.5 MB`)
    - `Export RC Artifacts (windows)`: **success** (46s)
    - `Export RC Artifacts (linux)`: **success** (40s)
  - Previous verified runs: `53234722117` (`515777d`, 4/4), `53231421939` (`7a94c39`, 4/4), `53231104515` (`712157a`, 4/4), `53228443845` (`3128d59`, 4/4).
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 7 Summary (36 Painterly `256×256` RGBA Items, Proportional 3-Beat Cinema, Real Web `Q7`/`T7` Verification)
- **36 Painterly Item Illustrations (`A3`, `A4`):**
  - Extracted `dym_005..022.png` and `dym_023..040.png` from the two original project-generated `1774×887` RGBA inventory atlases (6×3 row-major) with connected-component alpha cleanup, zero-RGB-on-transparent edge hygiene, aspect-ratio-preserving LANCZOS resize centered inside `256×256` transparent RGBA (`10px` padding). Retained painterly `dym_001..004.png`.
  - Switched illustrated item `TextureRect`s to `TEXTURE_FILTER_LINEAR` in `scripts/ui/catalog_view.gd` & `scripts/gameplay/desk_station.gd` (keeping `NEAREST` for 16×16 undiscovered silhouettes).
  - Verified in CI: `40/40` items load cleanly with transparent corners (`dym_005..040` `256×256`, `dym_001..004` `>=128×128`), and visually inspected on `02b-desk-mid-peel-ru.png` (`dym_006`), `02c-desk-result-ru.png`, `02e-desk-1280-ru.png` (`dym_030`!), `13-catalog-late-ru.png` (`002/003/015/016/022/029`), `13b-catalog-040-ru.png` (`dym_040` Hatch Door #156!), and `25-desk-scale125-ru.png`.
- **Proportional 3-Beat Cinematic Endings (`N7`, `U12`):**
  - Re-extracted `ending_a_scene.png` (`1672×470`) and `ending_b_scene.png` (`1672×465`) at native resolution.
  - Rebuilt `EndingView` camera framing to preserve **100% aspect ratio** (proportional horizontal pan on Beats 0 & 1, full panoramic wide letterbox on Beat 2 and `reduced_motion`) and fixed `advance_epilogue()` so all 3 distinct beats (`0 → 1 → 2 → post`) display cleanly.
  - Made `GameState.choose_ending()` idempotent (CI verified calling `choose_ending("a")` twice does not duplicate `dym_001` or notes).
- **Real Web `Q7` & `T7` Playwright Verification (`53237774444`):**
  - Added `<input id="dymok-file-input">` + `window.dymokRegisterJsonCallback` in `web/custom_shell.html` and clean `web_row` (`DOWNLOAD JSON` / `UPLOAD JSON`) in `scripts/ui/settings_view.gd`.
  - **`T7` verified:** Aborting `**/*.pck` opened `#dymok-err-overlay` (`web-error-overlay.png`), clicking `#dymok-retry-btn` hid the overlay and booted the WebGL canvas (`1280×720`).
  - **`Q7` verified:** `/userfs` IndexedDB survived `page.reload()`, clicking `DOWNLOAD JSON` fired a real download parsed as `{"version":1,"lang":"en","shift":1}`, feeding `{"hello":1}` into `#dymok-file-input` cleanly rejected it (`web-import-invalid.png`: `Foreign JSON: missing Dym'Ok save fields.`, `Shifts: 1 · Opened: 0` untouched), and feeding a valid modified save (`shift:17, tugriki:123456`) opened the 2-step `CONFIRM SAVE IMPORT?` modal (`web-import-preview.png`).
  - **Honest gap noted:** In `web-import-valid.png`, Playwright's click at `(760, 435)` missed slightly below the `REPLACE SHIFT` button center (`y ≈ 410`), so that screenshot still shows the confirm preview modal rather than the post-confirm screen.
- **Gameplay Variety & `150%` UX Polish (`G1`, `B1`, `U11`):**
  - Expanded Bulk Duplicate Belt at `selected_tier >= 3` to also process known non-clue `keter`/`thaumiel` duplicates (cap `8` with `crew >= 6`), still preserving all unseen items, clues, and story notes.
  - Fixed `STAMP [SPACE]` button fit at `150%` scale (`clip_text = true`, shorter idle label) — verified cleanly inside bounds in `02e-desk-1280-ru.png`!
  - De-duplicated `[LMB]` between `dir_first_pack` and `desk_seal_cue`.
- **RC2 Metadata:** `project.godot` (`1.2.0-rc2`), `export_presets.cfg` (`1.2.0.0`), `RC_MANIFEST.json`, `docs/SAVE_SCHEMA_AND_LICENSES.md` updated (zero personal paths).

## Verified CI Simulation Metrics (`audit.log` from `53237774444` / `9c0b8fb`)
> **Honest note:** Zero-pause automated bot simulation — **NOT** a measured human playthrough.

| Profile | T2 | T3 | 777 | T4 | T5 | KRSK | T6 | Goal 001 | Shifts | Packs (Manual / Auto) | Auto % | Obj | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| Active `seed=101` | 4.0m | 6.2m | 7.3m | 11.1m | 14.8m | 16.5m | 25.7m | **30.2m** | 25 | 5274 (`830` / `4444`) | **84.3%** | 39/40 | 17/18 |
| Active `seed=777` | 3.6m | 6.0m | 6.5m | 10.4m | 14.3m | 16.0m | 25.7m | **30.4m** | 25 | 5186 (`843` / `4343`) | **83.7%** | 39/40 | 17/18 |
| Active `seed=2027` | 3.4m | 5.0m | 6.0m | 9.6m | 13.3m | 15.0m | 23.8m | **28.2m** | 23 | 5597 (`779` / `4818`) | **86.1%** | 39/40 | 17/18 |
| Casual (`1.25×` slower) | — | — | — | — | — | — | — | **34.4m** | — | 5736 (`761` / `4975`) | **86.7%** | — | 17/18 |
| Manual-Focus (`preserve_seals`, no belt) | — | — | — | — | — | — | — | **45.3m** | — | 1251 (`1251` / `0`) | **0.0%** | — | 17/18 |

## Verified CI Audio Pack Metrics (unchanged long-form WAVs from `53234722117` / `53237774444`)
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

## Visually Inspected Screenshots (`desktop-qa` & `web-qa` from `53237404697` / `53237774444`)
- `02b-desk-mid-peel-ru.png`: Painterly glass cyan bottle (`dym_006`) revealing smoothly inside torn kraft envelope; zero sliced text/borders.
- `02c-desk-result-ru.png`: Silky-smooth linear-filtered painterly `dym_006` on Result Card.
- `02e-desk-1280-ru.png`: Painterly `dym_030` Shredder Alpha Tooth, 100% EN (`LOT-030`, `BELT ×5`), `STAMP [SPACE]` fits cleanly inside bounds at `150%` scale.
- `13-catalog-late-ru.png`, `13b-catalog-040-ru.png`: Painterly `002`, `003`, `015`, `016`, `022`, `029`, and `040` Hatch Door #156 (`ЛЮК №156`) crisp and borderless.
- `17b-ending-a-beat2-ru.png`, `18c-ending-b-beat2-ru.png`: Exact proportional widescreen Beat 2 panoramas with zero distortion & zero HUD bleed.
- `25-desk-scale125-ru.png`: 100% RU (`ЛОТ-040 — Люк №156`, `В ОПИСЬ · ДАЛЬШЕ [ENTER]`, `ЛЕНТА ×5`).
- `26b-settings-1280-scale150-en.png`: Clean layout at `1280×720` `150%` scale, 100% EN error message.
- `web-screens/web-error-overlay.png`: Localized RU/EN `.pck` load error overlay + Retry button.
- `web-screens/web-import-invalid.png`: Real `<input type="file">` rejected `{"hello":1}` cleanly without losing shift.
- `web-screens/web-import-preview.png`: Real `<input type="file">` opened 2-step `CONFIRM SAVE IMPORT?` preview (`Sh.1` → `Sh.17`, `123.5K₮`).

## Complete Audit ID Tracking Matrix (`AUDIT_ASTRA_V110.md` — 82 individual rows)

### Integrity & Saves (`S1–S7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| S1 | P0 | **DONE** | `parse_save_candidate()` rejects empty/`{}`/foreign/future JSON; preview+confirm verified in desktop & Web (`web-import-invalid.png`, `web-import-preview.png`). |
| S2 | P0 | **DONE** | `load_save_detailed()`, `.bak` rotation, `save_locked`, Recovery UI on Title (re-translates on `lang_changed`). |
| S3 | P1 | **DONE** | `commit_slot_spin()` atomic deduct+resolve+save before reel animation. |
| S4 | P1 | **DONE** | `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`, `read_notes`, `cycle_playtime` persisted. |
| S5 | P1 | **DONE** | 2-step Wipe & 2-step Prestige confirmations; `.bak` before reset; settings isolated. |
| S6 | P1 | **DONE** | Honest save-fail banner & SFX gating; Export separated from Copy with read-back check. |
| S7 | P2 | **DONE** | `docs/SAVE_SCHEMA_AND_LICENSES.md` + Web `DOWNLOAD JSON` (`JSON.parse()` verified in CI) & `UPLOAD JSON`. |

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
| U8 | P1 | **DONE** | `read_notes` set, `Mark All Read`, clean `№XX` prefix, 40 painterly borderless icons (`13-catalog-late-ru.png`, `13b-catalog-040-ru.png`). |
| U9 | P2 | **DONE** | Grounded `777` single Pull Lever + 2 toggles, localized VEIL & currency legend, separated bottom labels. |
| U10 | P2 | **DONE** | KRSK shaded brass gauge, volumetric mist, redline preview, `[V]`/`[C]` keys verified. |
| U11 | P2 | **DONE** | Contextual desk reveal, slim progress/combo pill clear of lamp, de-duplicated `[LMB]` cue, `STAMP [SPACE]` fits `150%` scale. |
| U12 | P2 | **DONE** | Full-bleed proportional 3-beat `EndingView` (`0→1→2→post`), idempotent `choose_ending()`, compact summary & 2-step confirm. |
| U13 | P2 | **DONE** | `TEXT: 100% / 125% / 150%` persisted across `wipe_all()`; verified at `1280×720` (`26b-settings-1280-scale150-en.png`). |
| U14 | P1 | **DONE** | Persisted `reduced_motion` toggle disables shake, flash, parallax, camera drift & survives `wipe_all()`. |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| A1 | P0 | **DONE** | Painterly RGBA parcel sprites (`p0..p5`) extracted & integrated on cutting mat; zero flat boxes. |
| A2 | P1 | **DONE** | Early vs late room lighting, frost, scorch ring, leaking seam & matched `slot_room.png`/`krsk_room.png`. |
| A3 | P0 | **DONE** | Painterly `256×256` RGBA object reveals cleanly inside silhouette-calibrated mask with zero sliced text (`02b-desk-mid-peel-ru.png`). |
| A4 | P1 | **DONE** | 6 distinct illustrated parcel materials & **40 painterly frameless RGBA items** (`dym_001..040.png`, 36 `256×256` extracted from `1774×887` atlases). |
| A5 | P1 | **DONE** | Foreground `_fx_layer`, fine material-dependent debris particles, matched-scale helper sprites. |
| A6 | P2 | **DONE** | Grounded `slot_cabinet.png`, `krsk_tank.png` (volumetric mist), tarnished brass `krsk_gauge.png`. |
| A7 | P2 | **DONE** | Distinct pixel mini-icons inside Skill Tree nodes by effect. |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| G1 | P0 | **DONE** | Distinct `[R]` actions for all 6 materials + Bulk Duplicate Belt (`83.7–86.1%` auto in active sim; high-tier routine dups at T4+). |
| G2 | P1 | **DONE** | Combo decay bar shown, bump normalized, `КЛАПАН -12!` clear of progress bar. |
| G3 | P1 | **DONE** | Strict `[55, 90)` shredder hot zone & live next-sheet preview. |
| G4 | P1 | **DONE** | Tier-tagged `shred_batches` FIFO dequeue prevents inflating old scrap. |
| G5 | P1 | **DONE** | `_set_buff_no_shrink()`, itemized receipt, dynamic paytable, `1×`/`3×` & currency toggles. |
| G6 | P1 | **DONE** | Slot `777` cash wins pass `count_turnover = false`. |
| G7 | P1 | **DONE** | Unified `get_krsk_condense_preview()` (`<15%` disabled, `[75, 95)` redline, `>=95%` danger). |
| G8 | P1 | **DONE** | Passive mist notifies UI when `sync` becomes affordable; `k_auto_v` thresholds `88%→82%→76% + mist`. |
| G9 | P2 | **DONE** | Switchable `helper_mode` (`auto_dups` / `preserve_seals`) + bundled `BELT` receipt line. |
| G10 | P2 | **DONE** | Routine known duplicates bulk-belted separately from unseen items, featured clues & story notes. |
| G11 | P1 | **DONE** | `[F]` exhaust fan (`smoke_leak`), `[R]` pull clip (`clip_jam`), `[X]` write-off (`kkt_audit`), pulsing `CCTV! [SPACE]`, honest `survived = fines == 0`. |

### Balance & Progression (`B1–B5`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| B1 | P0 | **PARTIAL** | 5-profile CI sim (`28.2–30.4m` active, `34.4m` casual, `45.3m` manual-focus); human playthrough NOT yet measured. |
| B2 | P1 | **DONE** | `unlock_slot` & `unlock_krsk` auto-marked owned FREE at turnover threshold. |
| B3 | P1 | **DONE** | `tier_6` prerequisite includes `tier_5`. |
| B4 | P1 | **DONE** | Direct `dup_pct`/`seal_cash`, `k_key` true `×1.75` mist rate, `get_node_effect_preview()`. |
| B5 | P1 | **DONE** | Manual bot volume lowered to `779–843` packs (`~84–86%` auto) with intact station unlock order. |

### Narrative & Lore (`N1–N9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| N1 | P0 | **DONE** | `dym_001` excluded from random drops, `Joint Protocol` required, mutually exclusive cycle endings. |
| N2 | P1 | **DONE** | All 40 objects have bilingual character reactions (`OBJECT_REACTIONS`) shown on reveal & Catalog. |
| N3 | P1 | **DONE** | 6 milestone `STORY_BEATS` with non-blocking top accent banner (`_beat_panel`) & persisted `seen_beats`. |
| N4 | P2 | **DONE** | Renamed `p_quiet` → `Method A.` / `Метод А.`; rumor disclaimers added on `dym_031`/`dym_032`. |
| N5 | P2 | **DONE** | All 18 notes have localized unlock clues (`NOTE_UNLOCK_HINTS`) shown in Catalog. |
| N6 | P1 | **DONE** | All 8 featured clues tagged (`"clue": true`) and displayed on reveal; CI verified count == 8. |
| N7 | P1 | **DONE** | Native `1672px` proportional 3-beat Ending A & B panoramas (`0→1→2→post`), idempotent `choose_ending()`, `[Enter]` Next & `[Esc]` Skip. |
| N8 | P1 | **DONE** | `last_ending_delta` recomputes summary immediately after `choose_ending()`; CI verified `+1/+1` & `+0/+0`. |
| N9 | P1 | **DONE** | `Fresh Audit+` confirm shows `NOW/NEXT/KEPT/RESET`, separate cycle/total playtime, Cycle 2+ greeting toast. |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Z1 | P1 | **DONE** | 4 long ambient room beds (`16–20s`) + 5 original multi-phrase music themes (`32–48s`, `seam=0.0000`). |
| Z2 | P1 | **DONE** | 6 distinct material scratch Foley sounds + soft `open_dup` + distinct `ending_a`/`ending_b`. |
| Z3 | P1 | **DONE** | Dynamic `-5.5 dB` ducking & dedicated priority `_alarm_player` voice. |
| Z4 | P1 | **DONE** | 3-channel volumes (`sfx`/`music`/`ambient`) & mute stop beds immediately; survive `wipe_all()`. |
| Z5 | P2 | **DONE** | Separate `_audio_rng`; CI verified identical gameplay RNG sequence muted vs unmuted. |
| Z6 | P2 | **PARTIAL** | All 9 long WAV loops (`16–48s`, `seam=0.0000`) + `foley_pack.wav` unclipped & metric-verified; human listening QA not performed. |

### Tech & Build (`T1–T8`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| T1 | P1 | **DONE** | Clean Windows, Linux, and Web (nothreads) exports in CI `53237774444`. |
| T2 | P1 | **DONE** | **0 `SCRIPT ERROR`, 0 `ERROR:`, 0 `ObjectDB` leaks** in both audit & visual smoke logs. |
| T3 | P1 | **DONE** | `step_simulation(dt)` FPS-invariant sub-stepping verified in CI (10fps vs 60fps). |
| T4 | P1 | **DONE** | Web JSON download/upload helpers; `KrskStation` skips hidden `_process()` & caches styles. |
| T5 | P2 | **DONE** | `MaskCanvas` ticks only `_active_cd_indices` & halts redraw when `open_anim >= 1.0`. |
| T6 | P2 | **DONE** | Settings sliders persist on `drag_ended`; `docs/SAVE_SCHEMA_AND_LICENSES.md` updated with Package 7 inventory atlas provenance. |
| T7 | P2 | **DONE** | `web/custom_shell.html` real `.pck`-abort error overlay (`web-error-overlay.png`) + Retry recovery verified in CI; `DYMOK-web-html5.zip` = `23.5 MB`. |
| T8 | P3 | **DONE** | Original 256×256 `assets/icon.png` wired into `project.godot`. |

### Localization (`L1–L6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| L1 | P1 | **DONE** | `SHORT_LABELS_EN` for all 48 Tree nodes + `DataRegistry.format_code()` (`ЛОТ-` ↔ `LOT-`). |
| L2 | P1 | **DONE** | Zero leftover `SCP` references; localized `LOT-???` / `LOCKED · N08` + hints. |
| L3 | P1 | **DONE** | All `Loc.STRINGS` keys non-empty in RU/EN; `ЖЕТ` in `777`; structured receipts (zero mixed `ЛЕНТА`/`BELT`). |
| L4 | P1 | **DONE** | Zero stray unformatted `%%` placeholders. |
| L5 | P1 | **DONE** | Zero unbundled WebGL-missing glyphs (`✦`/`◌`/`↔`/`♨`/`◎`). |
| L6 | P1 | **DONE** | Live RU↔EN switching verified on Result Card, Settings `{}` error, Ending A/B epilogues, `125%`/`150%` scales. |

### QA & CI (`Q1–Q9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Q1 | P0 | **DONE** | Negative save/recovery/atomic 777/mid-shift/pause suite green in CI `53237774444`. |
| Q2 | P0 | **DONE** | Real keyboard `Enter`, `Esc` pause nesting, Settings reject `{}` green. |
| Q3 | P0 | **DONE** | Desktop captures at 1280×720, 1600×900, 2560×1440 RU/EN uploaded & inspected (42 PNGs). |
| Q4 | P1 | **DONE** | `_check_pack2_mechanics_q4()` covers `B2`, `B3`, `B4`, `G3`, `G4`, `G5`, `G6`, `G7`, `G11`, `N1` — all green. |
| Q5 | P1 | **DONE** | `Cycle1(A) → Prestige → Cycle2(B)` continuity + active/casual/manual-focus sim traces green in CI `53237774444`. |
| Q6 | P2 | **DONE** | `25-desk-scale125-ru.png`, `26-settings-scale150-en.png`, `26b-settings-1280-scale150-en.png`, `02e-desk-1280-ru.png` verified clean. |
| Q7 | P1 | **PARTIAL** | Real Chromium IDB reload + `DOWNLOAD JSON` (`JSON.parse()` verified) + `<input type="file">` invalid reject (`web-import-invalid.png`) + valid preview (`web-import-preview.png`) verified; final Playwright confirm click at `(760, 435)` missed slightly below `REPLACE SHIFT` (`y ≈ 410`). |
| Q8 | P1 | **PARTIAL** | All 10 WAV loops (`16–48s` music/ambient + `foley_pack.wav`) + `ci-audio-mix.wav` exported & metric-verified; live speaker recording not run (`Dummy` driver). |
| Q9 | P2 | **DONE** | 120-tick late-game sim micro-benchmark green: **`p50=8µs, p95=10µs`** (<16ms budget). |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (GitHub Actions CI only).
- Real human manual playthrough (feel, reading pace, satisfaction) has **not** been performed (`B1` stays `PARTIAL`).
- Real speaker/headphone audio listening of the 9 long WAV loops or live game audio has **not** been performed (`Z6`/`Q8` stay `PARTIAL`).
- Playwright's final `REPLACE SHIFT` click (`(760, 435)`) missed slightly below the modal button (`y ≈ 410`) in `web-import-valid.png` (`Q7` stays honestly `PARTIAL`).

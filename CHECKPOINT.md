# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch — `1.2.0-rc3`)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest:** `RC_MANIFEST.json` — `1.2.0-rc3` (`UNPUBLISHED_RC3_READY_FOR_ASTRA_MAX`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Ready for Bibka review & independent Astra MAX re-audit.
- **Verified 4/4 GREEN CI Run (latest code commit `f8a3979` / `f8a39791c3398a35575ce297a309d6312100ee70`):**
  - Run `53240878463` — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (`ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, includes `12b-tree-1280-scale150-en.png`, Late Bulk Belt safety checks, 10 full-length CI audio WAVs + `ci-audio-mix.wav`)
    - `Web Export & Headless Browser Smoke`: **success** (real `Q7` Playwright round-trip passed with hard assertions & **0 console/page errors**, `DYMOK-web-html5.zip` = `22.43 MB` / `23,520,301 bytes`; `web-qa` artifact = `23.74 MB`)
    - `Export RC Artifacts (windows)`: **success** (`rc-windows` = `48.83 MB`)
    - `Export RC Artifacts (linux)`: **success** (`rc-linux` = `39.75 MB`)
    - (`desktop-qa` artifact = `61.67 MB`)
  - Previous verified runs: `53237774444` (`9c0b8fb`, 4/4, includes `T7` `.pck`-abort error/retry proof), `53234722117` (`515777d`, 4/4), `53231421939` (`7a94c39`, 4/4), `53231104515` (`712157a`, 4/4), `53228443845` (`3128d59`, 4/4).
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 8 Summary (Airtight Web `Q7` Round-Trip, Self-Review UX/150% Polish, Late Belt Safety)
- **Web `Q7` Real `filechooser` Upload Overlay & Hard-Assertion Round-Trip (`web/custom_shell.html`, `scripts/ui/settings_view.gd`, `.github/workflows/audit-checks.yml`):**
  - Wrapped transparent `#dymok-file-input` in full-hitbox `<label id="dymok-file-label" for="dymok-file-input">` positioned via `JavaScriptBridge.eval()` (`window.dymokPlaceUploadOverlay`) directly over `UPLOAD JSON` (`{"x":670,"y":486,"width":210,"height":38}`), with `onerror`, `cancel` focus return, and `inp.value = ''` reset for repeated uploads.
  - Explicit `focus_neighbor_left`/`right` between `CANCEL` and `REPLACE SHIFT` on the import confirmation modal; `clip_text = true` on `row1` buttons.
  - **Verified Web `Q7` log (`53240878463`):**
    - `Q7 DL [base]: {"version":1,"lang":"en","shift":1,"opened":0,"tugriki":0}`
    - `Q7 UPLOAD OVERLAY BOX: {"x":670,"y":486,"width":210,"height":38}`
    - `Q7 DL [after_bad]: {"version":1,"lang":"en","shift":1,"opened":0,"tugriki":0}`
    - `Q7 DL [after_empty]: {"version":1,"lang":"en","shift":1,"opened":0,"tugriki":0}`
    - `Q7 DL [after_cancel]: {"version":1,"lang":"en","shift":1,"opened":0,"tugriki":0}`
    - `Q7 DL [post_import]: {"version":1,"lang":"en","shift":17,"opened":42,"tugriki":123456}`
    - `Q7 DL [after_reload]: {"version":1,"lang":"en","shift":17,"opened":42,"tugriki":123456}`
    - `CONSOLE ERRORS: 0 []`
- **Targeted Self-Review UX & Accessibility Polish (`U5`, `U6`, `U11`, `U13`, `Q6`):**
  - `scripts/ui/hud.gd` + `scripts/core/loc.gd`: added localized RU/EN `tooltip_text` on currencies, shift, goal bar, and station tabs.
  - `scripts/gameplay/shredder_station.gd`: `clip_text = true` + style refresh on `_refresh()`.
  - `scripts/ui/skill_tree_view.gd`: expanded `_info_panel.size.y = 436` + `clip_text = true` on jump/center buttons; verified clean with zero clipping in `12b-tree-1280-scale150-en.png`.
- **Late Bulk Belt Safety Verification (`G10`, `N1`):**
  - Added explicit CI assertions in `tests/run_audit_checks.gd` verifying:
    - `PASS: G10 late belt never adds unseen items (kept 2/2)`
    - `PASS: G10 late belt never consumes featured clues or Crate #001`
    - `PASS: N1 late belt never bypasses Joint Protocol story gate`
- **RC3 Metadata:** `project.godot` (`1.2.0-rc3`), `export_presets.cfg` (`1.2.0.0`), `RC_MANIFEST.json` (`UNPUBLISHED_RC3_READY_FOR_ASTRA_MAX`).

## Verified CI Simulation Metrics (`audit.log` from `53240878463` / `f8a3979`)
> **Honest note:** Zero-pause automated bot simulation — **NOT** a measured human playthrough.

| Profile | T2 | T3 | 777 | T4 | T5 | KRSK | T6 | Goal 001 | Shifts | Packs (Manual / Auto) | Auto % | Obj | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| Active `seed=101` | 3.8m | 6.2m | 6.9m | 10.9m | 14.9m | 16.6m | 26.1m | **30.7m** | 25 | 5013 (`845` / `4168`) | **83.1%** | 39/40 | 17/18 |
| Active `seed=777` | 4.1m | 6.2m | 7.2m | 11.1m | 15.0m | 16.7m | 26.1m | **30.7m** | 25 | 4996 (`844` / `4152`) | **83.1%** | 39/40 | 17/18 |
| Active `seed=2027` | 4.1m | 6.2m | 7.2m | 11.2m | 15.1m | 16.7m | 25.6m | **30.0m** | 25 | 5028 (`825` / `4203`) | **83.6%** | 39/40 | 17/18 |
| Casual (`1.25×` slower) | — | — | — | — | — | — | — | **33.5m** | — | 5451 (`737` / `4714`) | **86.5%** | — | 17/18 |
| Manual-Focus (`preserve_seals`, no belt) | — | — | — | — | — | — | — | **46.2m** | — | 1278 (`1278` / `0`) | **0.0%** | — | 17/18 |

- **Micro-benchmark (`Q9`):** `PERF Q9 (120 late-game sim ticks): p50=7us p95=9us` (`< 16ms` budget).

## Verified CI Audio Pack Metrics (`audit.log` from `53240878463` / `f8a3979`)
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

## Visually Inspected Screenshots
- **`web-qa` (`53240878463`):**
  - `web-screens/web-import-invalid.png`: Real `<label>`/`<input type="file">` rejected `{"hello":1}` cleanly (`Foreign JSON: missing Dym'Ok save fields.`, `Shifts: 1 · Opened: 0` untouched).
  - `web-screens/web-import-preview.png`: Real `filechooser` opened 2-step `CONFIRM SAVE IMPORT?` preview (`Sh.1 · 0₮` → `Sh.17 · 123.5K₮`, `.bak` warning, `CANCEL` / `REPLACE SHIFT`).
  - `web-screens/web-import-valid.png`: Modal dismissed cleanly, `SAVE LOADED!` shown, top HUD displays `123.5K`, `SH.17 · 70s`, `B.2 · 100%`, `TREE !`, Settings header shows `Shifts: 17 · Opened: 42 · Audits: 0 · Time: 00:03`.
- **`desktop-qa` (`53240292141` / Package 7 `53237774444`):**
  - `12b-tree-1280-scale150-en.png`: Zero clipping, all 48 nodes visible, generous `436px` inspector panel.
  - `02b-desk-mid-peel-ru.png`, `02c-desk-result-ru.png`, `02e-desk-1280-ru.png`: Painterly linear-filtered RGBA items (`dym_006`, `dym_030`), clean silhouette-calibrated tear reveal, `STAMP [SPACE]` fits `150%` scale.
  - `13-catalog-late-ru.png`, `13b-catalog-040-ru.png`: Painterly borderless `002`, `003`, `015`, `016`, `022`, `029`, and `040` Hatch Door #156.
  - `17b-ending-a-beat2-ru.png`, `18c-ending-b-beat2-ru.png`: Proportional widescreen Beat 2 panoramas, zero distortion & zero HUD bleed.
  - `25-desk-scale125-ru.png`, `26b-settings-1280-scale150-en.png`: 100% RU and 100% EN at `125%`/`150%` scales.
  - `web-screens/web-error-overlay.png` (`53237774444`): Localized `.pck` load error overlay + Retry recovery.

## Complete Audit ID Tracking Matrix (`AUDIT_ASTRA_V110.md` — 82 individual rows)

### Integrity & Saves (`S1–S7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| S1 | P0 | **DONE** | `parse_save_candidate()` rejects empty/`{}`/foreign/future JSON; preview+confirm verified in desktop & Web (`web-import-invalid.png`, `web-import-preview.png`, `web-import-valid.png`). |
| S2 | P0 | **DONE** | `load_save_detailed()`, `.bak` rotation, `save_locked`, Recovery UI on Title (re-translates on `lang_changed`). |
| S3 | P1 | **DONE** | `commit_slot_spin()` atomic deduct+resolve+save before reel animation. |
| S4 | P1 | **DONE** | `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`, `read_notes`, `cycle_playtime` persisted. |
| S5 | P1 | **DONE** | 2-step Wipe & 2-step Prestige confirmations; `.bak` before reset; settings isolated. |
| S6 | P1 | **DONE** | Honest save-fail banner & SFX gating; Export separated from Copy with read-back check. |
| S7 | P2 | **DONE** | `docs/SAVE_SCHEMA_AND_LICENSES.md` + Web `DOWNLOAD JSON` (`JSON.parse()` verified in CI) & real `filechooser` `UPLOAD JSON`. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| U1 | P1 | **DONE** | Nested `pause_reasons`, non-live tabs pause timers, focus-out pauses, `P → Settings → Esc → Pause` verified. |
| U2 | P0 | **DONE** | `FOCUS_ALL` + cyan focus ring; Title `Enter` start; station `handle_key()` (`Desk`/`777`/`KRSK`/`Tree`); `CANCEL`/`REPLACE SHIFT` focus neighbors. |
| U3 | P1 | **DONE** | Seamless mouse re-entry while holding LMB; silhouette-calibrated clean transparent tear reveal. |
| U4 | P1 | **DONE** | First-discovery card waits with combo paused; duplicates log to bundled `BELT` receipt strip. |
| U5 | P1 | **DONE** | Unified `get_next_goal_info()` shared by HUD & Desk with localized tooltips (`hud.gd`). |
| U6 | P1 | **DONE** | All 48 nodes fit cleanly inside bounds (`05-tree-ru.png`, `22-tree-en.png`, `12b-tree-1280-scale150-en.png`). |
| U7 | P1 | **DONE** | Fixed `s_spd` → `s_spd1` jump target; Tree auto-selects first actionable node; `clip_text` on jump/center buttons. |
| U8 | P1 | **DONE** | `read_notes` set, `Mark All Read`, clean `№XX` prefix, 40 painterly borderless icons (`13-catalog-late-ru.png`, `13b-catalog-040-ru.png`). |
| U9 | P2 | **DONE** | Grounded `777` single Pull Lever + 2 toggles, localized VEIL & currency legend, separated bottom labels. |
| U10 | P2 | **DONE** | KRSK shaded brass gauge, volumetric mist, redline preview, `[V]`/`[C]` keys verified. |
| U11 | P2 | **DONE** | Contextual desk reveal, slim progress/combo pill clear of lamp, de-duplicated `[LMB]` cue, `STAMP [SPACE]` & Shredder labels clipped cleanly at `150%`. |
| U12 | P2 | **DONE** | Full-bleed proportional 3-beat `EndingView` (`0→1→2→post`), idempotent `choose_ending()`, compact summary & 2-step confirm. |
| U13 | P2 | **DONE** | `TEXT: 100% / 125% / 150%` persisted across `wipe_all()`; verified at `1280×720` (`26b-settings-1280-scale150-en.png`, `12b-tree-1280-scale150-en.png`). |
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
| G1 | P0 | **DONE** | Distinct `[R]` actions for all 6 materials + Bulk Duplicate Belt (`83.1–83.6%` auto in active sim; high-tier routine dups at T4+). |
| G2 | P1 | **DONE** | Combo decay bar shown, bump normalized, `КЛАПАН -12!` clear of progress bar. |
| G3 | P1 | **DONE** | Strict `[55, 90)` shredder hot zone & live next-sheet preview. |
| G4 | P1 | **DONE** | Tier-tagged `shred_batches` FIFO dequeue prevents inflating old scrap. |
| G5 | P1 | **DONE** | `_set_buff_no_shrink()`, itemized receipt, dynamic paytable, `1×`/`3×` & currency toggles. |
| G6 | P1 | **DONE** | Slot `777` cash wins pass `count_turnover = false`. |
| G7 | P1 | **DONE** | Unified `get_krsk_condense_preview()` (`<15%` disabled, `[75, 95)` redline, `>=95%` danger). |
| G8 | P1 | **DONE** | Passive mist notifies UI when `sync` becomes affordable; `k_auto_v` thresholds `88%→82%→76% + mist`. |
| G9 | P2 | **DONE** | Switchable `helper_mode` (`auto_dups` / `preserve_seals`) + bundled `BELT` receipt line. |
| G10 | P2 | **DONE** | Routine known duplicates bulk-belted separately; CI explicitly asserts unseen items, featured clues & Crate #001 are never consumed. |
| G11 | P1 | **DONE** | `[F]` exhaust fan (`smoke_leak`), `[R]` pull clip (`clip_jam`), `[X]` write-off (`kkt_audit`), pulsing `CCTV! [SPACE]`, honest `survived = fines == 0`. |

### Balance & Progression (`B1–B5`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| B1 | P0 | **PARTIAL** | 5-profile CI sim (`30.0–30.7m` active, `33.5m` casual, `46.2m` manual-focus); human playthrough NOT yet measured. |
| B2 | P1 | **DONE** | `unlock_slot` & `unlock_krsk` auto-marked owned FREE at turnover threshold. |
| B3 | P1 | **DONE** | `tier_6` prerequisite includes `tier_5`. |
| B4 | P1 | **DONE** | Direct `dup_pct`/`seal_cash`, `k_key` true `×1.75` mist rate, `get_node_effect_preview()`. |
| B5 | P1 | **DONE** | Manual bot volume `825–845` packs (`~83–84%` auto) with intact station unlock order. |

### Narrative & Lore (`N1–N9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| N1 | P0 | **DONE** | `dym_001` excluded from random drops, `Joint Protocol` required (belt-safe asserted in CI), mutually exclusive cycle endings. |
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
| T1 | P1 | **DONE** | Clean Windows (`48.83 MB`), Linux (`39.75 MB`), and Web nothreads (`22.43 MB` zip) exports in CI `53240878463`. |
| T2 | P1 | **DONE** | **0 `SCRIPT ERROR`, 0 `ERROR:`, 0 `ObjectDB` leaks** in both audit & visual smoke logs. |
| T3 | P1 | **DONE** | `step_simulation(dt)` FPS-invariant sub-stepping verified in CI (10fps vs 60fps). |
| T4 | P1 | **DONE** | Web JSON download/upload helpers; `KrskStation` skips hidden `_process()` & caches styles. |
| T5 | P2 | **DONE** | `MaskCanvas` ticks only `_active_cd_indices` & halts redraw when `open_anim >= 1.0`. |
| T6 | P2 | **DONE** | Settings sliders persist on `drag_ended`; `docs/SAVE_SCHEMA_AND_LICENSES.md` documents asset provenance. |
| T7 | P2 | **DONE** | `web/custom_shell.html` real `.pck`-abort error overlay (`web-error-overlay.png` in `53237774444`) + Retry recovery verified in CI. |
| T8 | P3 | **DONE** | Original 256×256 `assets/icon.png` wired into `project.godot`. |

### Localization (`L1–L6`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| L1 | P1 | **DONE** | `SHORT_LABELS_EN` for all 48 Tree nodes + `DataRegistry.format_code()` (`ЛОТ-` ↔ `LOT-`). |
| L2 | P1 | **DONE** | Zero leftover `SCP` references; localized `LOT-???` / `LOCKED · N08` + hints. |
| L3 | P1 | **DONE** | All `Loc.STRINGS` keys non-empty in RU/EN (`351` keys); `ЖЕТ` in `777`; structured receipts (zero mixed `ЛЕНТА`/`BELT`). |
| L4 | P1 | **DONE** | Zero stray unformatted `%%` placeholders. |
| L5 | P1 | **DONE** | Zero unbundled WebGL-missing glyphs (`✦`/`◌`/`↔`/`♨`/`◎`). |
| L6 | P1 | **DONE** | Live RU↔EN switching verified on Result Card, Settings `{}` error, Ending A/B epilogues, `125%`/`150%` scales. |

### QA & CI (`Q1–Q9`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| Q1 | P0 | **DONE** | Negative save/recovery/atomic 777/mid-shift/pause suite green in CI `53240878463`. |
| Q2 | P0 | **DONE** | Real keyboard `Enter`, `Esc` pause nesting, Settings reject `{}` green. |
| Q3 | P0 | **DONE** | Desktop captures at 1280×720, 1600×900, 2560×1440 RU/EN uploaded & inspected. |
| Q4 | P1 | **DONE** | `_check_pack2_mechanics_q4()` covers `B2`, `B3`, `B4`, `G3`, `G4`, `G5`, `G6`, `G7`, `G11`, `N1` — all green. |
| Q5 | P1 | **DONE** | `Cycle1(A) → Prestige → Cycle2(B)` continuity + active/casual/manual-focus sim traces green in CI `53240878463`. |
| Q6 | P2 | **DONE** | `25-desk-scale125-ru.png`, `26-settings-scale150-en.png`, `26b-settings-1280-scale150-en.png`, `02e-desk-1280-ru.png`, `12b-tree-1280-scale150-en.png` verified clean. |
| Q7 | P1 | **DONE** | Full Chromium Playwright round-trip verified in `53240878463` with hard assertions & 0 errors: real `DOWNLOAD JSON` → `<label>`/`<input type="file">` `filechooser` invalid reject (`web-import-invalid.png`) → empty reject → valid `Escape` cancel → re-upload & `REPLACE SHIFT` (`web-import-preview.png` → `web-import-valid.png`) → re-download (`shift:17, opened:42, tugriki:123456`) → `page.reload()` → re-download intact. |
| Q8 | P1 | **PARTIAL** | All 10 WAV loops (`16–48s` music/ambient + `foley_pack.wav`) + `ci-audio-mix.wav` exported & metric-verified; live speaker recording not run (`Dummy` driver). |
| Q9 | P2 | **DONE** | 120-tick late-game sim micro-benchmark green: **`p50=7us, p95=9us`** (`<16ms` budget). |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (GitHub Actions CI only).
- Real human manual playthrough (feel, reading pace, satisfaction) has **not** been performed (`B1` stays `PARTIAL`).
- Real speaker/headphone audio listening of the 9 long WAV loops or live game audio has **not** been performed (`Z6`/`Q8` stay `PARTIAL`).
- **79/82** audit IDs are **DONE** with verified CI evidence; **3/82** (`B1`, `Z6`, `Q8`) remain honestly **PARTIAL** pending human playtest & listening.

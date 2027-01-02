# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch — `1.2.0-rc4`, Pack 1)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **RC Manifest:** `RC_MANIFEST.json` — `1.2.0-rc4` (`UNPUBLISHED_RC4_PACK1_VERIFIED`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Package 1 (Astra RC3 §7.1: P0/P1 continuity, integrity, fault injection, parcel/perk persistence, reading pause, Web Q7) is complete & verified in CI. Packages 2 (narrative/economy) & 3 (UX/audio/profiling) remain next.
- **Verified 4/4 GREEN CI Run (code commit `d673042`):**
  - Run `53249276286` — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (1m24s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, **0 `ObjectDB` leaks**, 0 `SCRIPT ERROR` / `ERROR:`, `PERF Q9: p50=4us p95=7us`, `desktop-qa` = `63.56 MB`)
    - `Web Export & Headless Browser Smoke`: **success** (2m41s, real mouse+E scratch opened parcel #1, `ResizeObserver` 0px overlay alignment at `1440×900` & `1280×720`, empty click ignored, full rich-profile download/import/cancel/confirm/reload round-trip, isolated blocked-IndexedDB warning banner verified, **0 page/console errors**, `web-qa` = `23.82 MB`)
    - `Export RC Artifacts (windows)`: **success** (43s, `PE32+` embedded `.pck` + `unzip -t`, `rc-windows` = `48.85 MB`)
    - `Export RC Artifacts (linux)`: **success** (39s, exported binary booted cleanly in `xvfb-run` on isolated temp slot with 0 script errors, `rc-linux` = `39.77 MB`)
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 1 Summary (Astra RC3 §7.1 — All 3 P0 Blockers + P1 Continuity/Web Gaps)
1. **P0 #1 — Explicit Incident Failure Receipt (`scripts/core/game_state.gd`, `scripts/ui/perk_draft_view.gd`, `scripts/main.gd`):**
   - Failing an incident (`curator_eye` or `kkt_audit`) now records `last_audit_result` (`fines`, `fine_total`, `ok_actions`), clears `pending_perk_choices`, and opens a red-bordered failure receipt (`_mode == "receipt"`) with `CONTINUE [ENTER / ESC]` — never an empty perk draft trap. Empty `show_choices([])` also provides a safe fallback exit.
   - CI verified in real `main.tscn` (`27-audit-fail-receipt-ru.png`), both `curator_eye` (`Enter`) and `kkt_audit` (`Esc`), opening next parcel & next incident cleanly.
2. **P0 #2 — Persistent `pending_perk_choices` Including Consumables (`scripts/core/data_registry.gd`, `scripts/core/save_manager.gd`, `scripts/core/game_state.gd`, `scripts/main.gd`):**
   - Canonicalized `c_tokens`, `c_ash`, `c_surge` in `DataRegistry.get_consumable_perk_def()` / `get_any_choice_def()`.
   - `SaveManager.sanitize()` preserves and deduplicates both permanent perks and consumables across reload/import.
   - `GameState.pick_perk()` is strictly one-shot and transactional (rolls back on write failure). Deterministic Fisher-Yates shuffle via `_rng`.
   - `main.gd` resumes pending draft exactly once after Title/Settings (`_sync_pending_perk_modal()`).
   - CI verified for `0, 10, 11, 12` owned perks + real `main.tscn` reload (`28-perk-draft-resume-ru.png`: `Method A.`, `Token Tin`, `Ash Sack`, `11/12`).
3. **P0 #3 — Safe Validated Backup & Fault Injection (`scripts/core/save_manager.gd`, `scripts/core/game_state.gd`, `scripts/ui/ending_view.gd`, `scripts/ui/settings_view.gd`):**
   - `backup_current_save()` NEVER promotes a corrupt/invalid/future primary over a valid `.bak`; uses `backup_snapshot()` with read-back verification.
   - Transactional `import_save()`, `wipe_all()`, `trigger_prestige()`, `choose_ending()`, `buy_node()`, `krsk_buy()`, and `commit_slot_spin()` roll back / refuse mutation when storage fails and emit `save_status_changed(false, ...)`.
   - CI fault injection (`backup_write`, `primary_write`, `primary_rename` × all 6 operations = **18 failures emitted**): zero live-state mutation and `.bak Shift 9` survived intact; `wipe_all()` persists fresh Shift 1 (no `.bak` resurrection).
4. **P1 — Strict Save Validation, Single-Owner Parcel Persistence (`hp_rle`), Reading Pause, Paperclip Button & Web `Q7`:**
   - `parse_save_candidate()` strictly rejects malformed field types (`{"shift":"не число"}`, `{"tugriki":"abc"}`, `{"catalog":"bad"}`, `{"tree":[]}`).
   - `sanitize()` drops non-positive catalog entries (`0`/`-5`), reconciles legacy `unlock_slot`/`unlock_krsk` thresholds, strips orphan tree nodes without prerequisites, clamps `selected_tier <= max_tier`, clamps `shift_time < SHIFT_DURATION`, migrates legacy `shred_queue` → `shred_batches`, and gates `vault_unlocked` below `GOAL_CLEARANCE`.
   - `MaskCanvas` no longer calls `spawn_parcel(0)` in `_ready()`; persists `hp_rle`, `seal_hp`, `seal_broken`, `latch_left_open/right_open`, and P2 `scratcher_choice_emitted/risk_chosen` across tier switches and 2 scene reloads (CI verified for both P2 and P6!).
   - P2 stops cleanly at 45% choice (`awaiting_scratcher_choice`); mouse drag, `E`-hold, and helpers cannot skip past it.
   - Reading card pushes `"reading"` pause freezing shift & audit timers; manual Pause strictly owns input (blocks `1–6`, `Space`, `R`, `F`, `X`).
   - Added real clickable `_clip_btn` on `ShredderStation` with single `[R]` context (`desk._mat_action_btn` hidden while `clip_jam` owns `[R]`).
   - Fixed stale LMB hold (`mm.button_mask & MOUSE_BUTTON_MASK_LEFT`), focus-out reset, and double-decrement of `_key_peel_cd`.
   - `web/custom_shell.html`: `ResizeObserver` overlay (`0px` error at `1440×900` & `1280×720`), `focus-visible` outlines, `dymokSetHtmlLang`, and boot-time IndexedDB probe with visible `#dymok-storage-warn` banner (`web-storage-fail.png`). Added Title `[S]` shortcut for Settings.
   - Fixed `02d-parcel-p1..p5` captures (`02d-parcel-p1.png`, `p3`, `p5` now pause helpers and match batch labels).

## Verified Web `Q7` Evidence (`53249276286` / `d673042`)
- `Q7 DL [base]: {"version":1,"lang":"en","shift":1,"opened":1,"tugriki":23,"shred_queue":0,"notes":1,"audit":"","perks_pending":[],"parcel_tier":0,"parcel_obj":"dym_007","seal_broken":false}`
- `Q7 OVERLAY [1440x900]: {"actual":{"x":754,"y":592,"w":236,"h":43},"expected":{"x":754,"y":592,"width":236,"height":43}}` (`0px` delta)
- `Q7 HIT [1440x900]: (872, 613.5) -> dymok-file-label`
- `Q7 DL [after_bad]`, `[after_malformed]`, `[after_empty]`, `[after_cancel]`: all preserved `shift:1, opened:1, tugriki:23`
- `Q7 DL [post_import]: {"version":1,"lang":"en","shift":17,"opened":42,"tugriki":123456,"shred_queue":5,"notes":3,"audit":"clip_jam","perks_pending":["p_nail","c_tokens","c_ash"],"parcel_tier":1,"parcel_obj":"dym_006","seal_broken":true}`
- `Q7 DL [after_reload]: {"shift":17,"opened":42,"tugriki":123456,"shred_queue":5,"audit":"clip_jam","perks_pending":["p_nail","c_tokens","c_ash"],"parcel_obj":"dym_006"}`
- `Q7 STORAGE WARN VISIBLE: true` (`web-screens/web-storage-fail.png`; minor UX note: top-right banner overlaps right HUD buttons — to polish in Pack 3)
- `PAGE ERRORS: 0 []`, `CONSOLE ERRORS: 0 []`

## Honest Audit ID Matrix — All 82 Original IDs (Baseline: `AUDIT_ASTRA_RC3.md` = `17 DONE / 58 PARTIAL / 7 OPEN`)
> **RC4 status counts (strictly against Astra's original criteria, no rubber-stamping):** **31 DONE · 45 PARTIAL · 6 OPEN**
> Pack 1 promoted **14 IDs** (`S1–S7`, `U1–U3`, `U10`, `T1`, `Q1`, `Q7`) based on CI `53249276286` evidence. Remaining Pack 2 (story/economy) & Pack 3 (UX/audio/profiling) items stay honestly `PARTIAL` or `OPEN`.

### Integrity & Saves (`S1–S7`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| S1 | P0 | Partial | **DONE** | Strict type checks reject `{"shift":"не число"}`, `{"tugriki":"abc"}`, `{"catalog":"bad"}`, `{"tree":[]}` in desktop & Web CI. |
| S2 | P0 | Partial | **DONE** | Validated `backup_current_save()` never promotes corrupt primary; `.bak Shift 9` survives 18 fault injections. |
| S3 | P1 | Partial | **DONE** | `commit_slot_spin()` rolls back cleanly on save failure (`primary_write`, `primary_rename`, `backup_write`). |
| S4 | P1 | Partial | **DONE** | `pending_perk_choices` (+ consumables) resumes on enter; P2/P6 `hp_rle`/seal/latches survive 2 reloads without Title reroll. |
| S5 | P1 | Partial | **DONE** | 2-step Wipe/Prestige persist atomically before success; reload after `wipe_all()` sees fresh Shift 1 (no `.bak` resurrection). |
| S6 | P1 | Partial | **DONE** | `save_status_changed` wired to `main.gd` & `settings_view.gd` (red warning banner); Web blocked-IndexedDB banner visible. |
| S7 | P2 | Open | **DONE** | Drops `catalog <= 0`, reconciles `unlock_slot`/`unlock_krsk`, strips orphan tree nodes, clamps `shift_time`, migrates `shred_queue`, gates `vault_unlocked`. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| U1 | P1 | Partial | **DONE** | Reading pause freezes shift/audit timers; manual Pause blocks `1–6`/`Space`/`R`/`F`/`X`; import preserves open Settings pause. |
| U2 | P0 | Partial | **DONE** | Focus capture added for `PerkDraftView` (choices/receipt/fallback), `Recovery`, `Loto` bar, and Title `[S]` Settings shortcut. |
| U3 | P1 | Partial | **DONE** | Stale LMB flag fixed (`mm.button_mask & MOUSE_BUTTON_MASK_LEFT` + focus-out reset); P2 choice stops drag/E-hold/helpers. |
| U4 | P1 | Done | **DONE** | First-discovery card waits with combo & threats paused; duplicate goes to receipt strip. |
| U5 | P1 | Partial | **PARTIAL** | Unified goal exists; P4–P6 Desk prompt still falls back to 42M hint (Pack 3). |
| U6 | P1 | Partial | **PARTIAL** | Both tree stars fit cleanly; hitboxes remain 42/48px and 150% text needs zoom/list (Pack 3). |
| U7 | P1 | Done | **DONE** | Tree selects first actionable node and jumps to `s_spd1`. |
| U8 | P1 | Partial | **PARTIAL** | `read_notes` & `Mark All Read` work; `main.gd` mode auto-switch on Catalog open remains (Pack 3). |
| U9 | P2 | Open | **OPEN** | Single toast can overwrite during transitions; note toast uses count rather than note number (Pack 3). |
| U10 | P2 | Open | **DONE** | `_change_tier()` queues next batch without resetting an already-started parcel (`has_progress()` verified in CI for P6). |
| U11 | P2 | Partial | **PARTIAL** | Real clickable `_clip_btn` added; KRSK valve button asymmetry remains (Pack 3). |
| U12 | P2 | Partial | **PARTIAL** | Title summary & 2-time epilogue work; fresh revision entry label polish pending (Pack 3). |
| U13 | P2 | Partial | **PARTIAL** | `TEXT: 100%/125%/150%` persists; `palette.gd` caps buttons/labels unevenly & tree draws fixed px (Pack 3). |
| U14 | P1 | Partial | **PARTIAL** | `reduced_motion` works; camera reaction window stays 4.2s & no paired motion video (Pack 3). |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| A1 | P0 | Done | **DONE** | Standalone doorway Title, Desk, 777, KRSK, and ending scenes preserved intact. |
| A2 | P1 | Partial | **PARTIAL** | Early/late blend works; lighting response per parcel pending (Pack 3). |
| A3 | P0 | Done | **DONE** | 6 wrap sets with inner liner, shadow, and pre-rolled object reveal; P2/P6 persistence now fixed. |
| A4 | P1 | Partial | **PARTIAL** | 40 painterly items integrated; semantic tweaks for `026`/`017`/`037`/`001` pending (Pack 3). |
| A5 | P1 | Done | **DONE** | Foreground FX layer and targeted helper hand preserved. |
| A6 | P2 | Partial | **PARTIAL** | Grounded 777/KRSK art; mid-spin/valve action captures pending (Pack 3). |
| A7 | P2 | Done | **DONE** | Distinct early vs late room progression (scorch, frost, floor seam). |

### Core Mechanics & Incidents (`G1–G11`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| G1 | P0 | Partial | **PARTIAL** | 6 `[R]` actions & P2 choice lock fixed; core repetition loop redesign is Pack 2. |
| G2 | P1 | Partial | **PARTIAL** | Combo decay bar shown; combo bump tuning pending (Pack 2). |
| G3 | P1 | Done | **DONE** | Shredder hot zone `[55, 90)` matches preview and multiplier. |
| G4 | P1 | Partial | **PARTIAL** | Legacy `shred_queue` migration fixed; mixed-batch preview vs consumption rounding is Pack 2. |
| G5 | P1 | Partial | **PARTIAL** | Buff no-shrink & receipt work; rounding mismatch 24s vs 25s pending (Pack 2). |
| G6 | P1 | Done | **DONE** | Slot 777 cash wins excluded from `lifetime_tugriki`. |
| G7 | P1 | Done | **DONE** | KRSK condense/redline/danger thresholds unified. |
| G8 | P1 | Partial | **PARTIAL** | Sync notify works; intermediate mist scaling on 777 payouts pending (Pack 2). |
| G9 | P2 | Partial | **PARTIAL** | `preserve_seals` disables belt; intern still hits unbroken seals (Pack 2). |
| G10 | P2 | Done | **DONE** | Late belt CI test upgraded to real P6 with known clues (`012/023/040`); clues never touched. |
| G11 | P1 | Partial | **PARTIAL** | Failure receipt trap & clickable `_clip_btn` + single `[R]` fixed; passive-wait vs active success distinction pending (Pack 2). |

### Balance & Progression (`B1–B5`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| B1 | P0 | Partial | **PARTIAL** | Bot sim runs (`~30m` active, `33.5m` casual, `46.2m` manual); belt period mismatch & human playthrough unmeasured (Pack 2). |
| B2 | P1 | Partial | **PARTIAL** | Legacy threshold reconciliation fixed in `sanitize()`; 4-policy unified-step verification pending (Pack 2). |
| B3 | P1 | Partial | **PARTIAL** | `tier_6` requires `tier_5`; vault gate still reachable without `tier_6` (Pack 2). |
| B4 | P1 | Partial | **PARTIAL** | Zero-effect purchases (`a_fine` lv3 cap) still possible (Pack 2). |
| B5 | P1 | Partial | **PARTIAL** | Repeat-streak telemetry & stack-handoff belt redesign pending (Pack 2). |

### Narrative & Lore (`N1–N9`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| N1 | P0 | Partial | **PARTIAL** | `dym_001` excluded from random drops; desk fallback still allows skipping KRSK co-op knock (Pack 2). |
| N2 | P1 | Partial | **PARTIAL** | Internal belt counters separated; narrative alignment of 40 crates vs thousands of ops pending (Pack 2). |
| N3 | P2 | Open | **OPEN** | `33,087 ₽` P5 reconcile action does not persist link to L., plan, and ending act (Pack 2). |
| N4 | P2 | Partial | **PARTIAL** | 6 `STORY_BEATS` exist in registry; runtime `trigger_story_beat()` calls pending (Pack 2). |
| N5 | P2 | Partial | **PARTIAL** | 18 hints exist; causal gating for `n14`/`n16`/`n18` pending (Pack 2). |
| N6 | P1 | Partial | **PARTIAL** | Clue tags exist in Catalog; desk reveal clue badge & chain pending (Pack 2). |
| N7 | P1 | Done | **DONE** | Ending A/B panoramas distinct, mutually exclusive per cycle, idempotent. |
| N8 | P1 | Done | **DONE** | Ending summary delta updates accurately (`+1/+1`, `+0/+0`). |
| N9 | P1 | Partial | **PARTIAL** | Prestige compare modal works; copy overstates "all yields" / "18 notes" (Pack 2). |

### Audio & Sound (`Z1–Z6`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| Z1 | P1 | Partial | **PARTIAL** | 5 music + 4 ambient WAVs present; shred-hum response pending (Pack 3). |
| Z2 | P1 | Done | **DONE** | 6 material scratch + dup + A/B SFX wired; subjective listening unperformed. |
| Z3 | P1 | Partial | **PARTIAL** | Ducking exists; overlapping alarms share single player (Pack 3). |
| Z4 | P1 | Partial | **PARTIAL** | Import now calls `AudioSynth.apply_volumes()`; post-ending music restore improved; full alarm/mute overlap test pending (Pack 3). |
| Z5 | P2 | Open | **OPEN** | Shred pitch randomization still uses gameplay `_rng` in `game_state.gd` (Pack 3). |
| Z6 | P2 | Partial | **PARTIAL** | WAV seams & peaks metric-checked; live mixed output & human listening pending (Pack 3). |

### Tech & Build (`T1–T8`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| T1 | P1 | Partial | **DONE** | Web rich-profile persistence across reload + blocked-IndexedDB warning banner verified in CI `53249276286`. |
| T2 | P1 | Done | **DONE** | Import/copy/edit separation; TextEdit blocks hotkeys. |
| T3 | P1 | Partial | **PARTIAL** | `_key_peel_cd` double-decrement fixed; separate desk/helper clocks pending (Pack 2). |
| T4 | P1 | Partial | **PARTIAL** | Hidden `KrskStation` skips `_process()`; hidden `DeskStation` idle redraw pending (Pack 3). |
| T5 | P2 | Done | **DONE** | `MaskCanvas` ticks only active hit-cooldown cells. |
| T6 | P2 | Open | **OPEN** | `CatalogView` grid rebuild caching pending (Pack 3). |
| T7 | P2 | Partial | **PARTIAL** | `focus-visible` outlines & `dymokSetHtmlLang` added in `web/custom_shell.html`; re-run `.pck`-abort screenshot on Pack 3. |
| T8 | P3 | Partial | **PARTIAL** | `project.godot` icon wired; Windows exe icon/html favicon deferred P3. |

### Localization (`L1–L6`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| L1 | P1 | Done | **DONE** | English short Tree node labels. |
| L2 | P1 | Done | **DONE** | `LOT-` / `ЛОТ-` code formatting and locked note keys. |
| L3 | P1 | Partial | **PARTIAL** | Minor `TOK` / `OVERDRIVE 35s` strings left in RU receipt/toast (Pack 3). |
| L4 | P1 | Partial | **PARTIAL** | Slot weight vs percentage wording pending (Pack 3). |
| L5 | P1 | Partial | **PARTIAL** | Syntax error tone & `×10` RU/EN parity pending (Pack 3). |
| L6 | P1 | Partial | **PARTIAL** | Full format-specifier & glyph parity audit pending (Pack 3). |

### QA & CI (`Q1–Q9`)
| ID | Pri | RC3 (Astra) | RC4 Status | Evidence / Remaining Gap |
|---|---|---|---|---|
| Q1 | P0 | Partial | **DONE** | 18 fault-injection scenarios (`backup_write`, `primary_write`, `primary_rename`), `wipe_all()` disk persistence, P0#2 0/10/11/12 perk reloads green. |
| Q2 | P0 | Partial | **PARTIAL** | Focus capture & keyboard modal paths verified; full E2E mouse-only/keyboard-only playthrough pending (Pack 3). |
| Q3 | P0 | Partial | **PARTIAL** | Added `27-audit-fail-receipt-ru.png`, `28-perk-draft-resume-ru.png`, fixed `02d-parcel-p1..p5`; `02e`/`23` rename & heavy 150% RU pending (Pack 3). |
| Q4 | P1 | Partial | **PARTIAL** | Failure receipts & clip button tested; mixed-scrap preview vs dequeue test is Pack 2. |
| Q5 | P1 | Partial | **PARTIAL** | Full organic A/B routes without cash injection & 4-policy unified sim pending (Pack 2). |
| Q6 | P2 | Partial | **PARTIAL** | `1440×900` resize overlay alignment (`0px` delta) & empty-click tested; 150% RU danger/clue screen pending (Pack 3). |
| Q7 | P1 | Partial | **DONE** | Real scratch + full rich-profile (`shred_batches`, `notes`, `read_notes`, `clip_jam`, `pending_perk_choices`, `current_parcel`) download/cancel/confirm/reload + blocked IndexedDB warning verified in Chromium CI `53249276286`. |
| Q8 | P1 | Partial | **PARTIAL** | WAV packs exported; live mixed engine audio capture & human listening pending (Pack 3). |
| Q9 | P2 | Open | **OPEN** | Sim micro-benchmark `p50=4us p95=7us`; full-scene frame cost not yet profiled (Pack 3). |

## Next Steps (Packages 2 & 3 from `AUDIT_ASTRA_RC3.md` §7)
- **Package 2 (Story & Economy):** Unified sim/game time model, 4-policy comparison, mixed-scrap preview/dequeue (`G4`), `preserve_seals` intern behavior (`G9`), `a_fine` cap guard (`B4`), `tier_6` gate (`B3`), 6 live `STORY_BEATS` (`N4`), `33,087 ₽` link (`N3`), KRSK two-knock co-op sequence (`N1`), causal `n14`/`n16`/`n18` gating (`N5`), prestige copy polish (`N9`).
- **Package 3 (UX, Audio & Profiling):** Polish `#dymok-storage-warn` placement so it sits cleanly below the top HUD bar, `U5`/`U6`/`U8`/`U9`/`U11–U14`, `A2`/`A4`/`A6`, `Z1`/`Z3–Z6`, `L3–L6`, `T4`/`T6–T8`, `Q2`/`Q3`/`Q6`/`Q8`/`Q9`.

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (GitHub Actions CI only).
- Real human manual playthrough (`B1`) and speaker/headphone listening (`Z6`/`Q8`) have **not** been performed.
- Minor visual overlap noted on `web-screens/web-storage-fail.png` (the blocked-IndexedDB warning banner overlays the top-right HUD tabs; non-blocking & clear, scheduled for Pack 3 placement polish).

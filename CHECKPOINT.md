# CHECKPOINT — «ДЫМ'ОК: Ночная приёмка» (Overhaul Branch)

## Current State
- **Branch:** `polish/quality-overhaul` (branched from `main` / tag `v1.1.0` at `5765966f245396162af0436a7820bdf873e8d564`)
- **Release Gate:** **NOT merged to `main`, NOT tagged, Pages NOT updated.** Awaiting independent re-audit & Bibka approval.
- **Verified 4/4 Green CI Run (latest code commit `33ed4ae`):**
  - Run `53219696946` (commit `33ed4ae`) — `Audit Checks (Test-Only)`:
    - `Headless Logic & Desktop Visual QA`: **success** (40s, `ALL CHECKS PASSED (0 failures)`, `VISUAL SMOKE: 0 failures`, zero `ObjectDB` leaks, zero `SCRIPT ERROR` / `ERROR:`)
    - `Web Export & Headless Browser Smoke`: **success** (1m24s, Chromium WebGL boot + keyboard `Enter` past title + `E`-key peel + `page.reload()` re-init, 0 page errors)
    - `Export RC Artifacts (windows)`: **success** (37s)
    - `Export RC Artifacts (linux)`: **success** (33s)
  - Previous Package 1 verified run: `53219331433` (commit `a0f2ba5`) — 4/4 success.
  - Visual review verified on downloaded `desktop-qa` artifacts:
    - `53219696946`: `05-tree-ru.png`, `22-tree-en.png`, `10-777-ru.png`, `11-krsk-ru.png`.
    - `53219331433`: `01-title-ru.png`, `02c-desk-result-ru.png`.
    - `53219047073`: `02-desk-ru.png`, `09-desk-late-ru.png`, `19-desk-en.png`.
- **Stash:** Local `stash@{0}` (`local-project-godot-before-release-branch`) preserved intact.

## Package 1 Summary (`АГ-1` + `АГ-2` + `Q1/Q2/Q3`)
- **Original 2.5D Pixel-Art Assets (`assets/art/`):**
  - `title_doorway.png` (1280×720) — standalone Nemirovicha 156 doorway looking out at white plate-less Gazelle van pulling away in -36°C snow, boxes by wet doormat, crumpled waybill, zero gameplay HUD peeking behind.
  - `desk_room_early.png` (1280×720) — early-night concrete wall, frosted winter window, vape bottle shelf, brass lamp cone, scratched wood counter, cutting mat, steaming mug & ashtray.
  - `desk_room_late.png` (1280×720) — same camera angle transformed for late shift: creeping frost, wood scorch ring, crumpled receipts, misty bottles, pried-up linoleum tile leaking cyan-violet mist with coiled coax cable.
  - `shredder_mk2.png` (320×390, transparent) — brushed steel industrial MK-II housing with rivets, LEDs, smoky glass waste window, hazard stripe.
  - `slot_room.png` (1280×720) — warm brick backroom behind the unplugged `ДЫМ'ОК-777` cabinet (`A6`).
  - `krsk_room.png` (1280×720) — frosted Siberian underground relay chamber with giant steel duct feeding `KRSK-01` (`A6`).
  - `items/{coal,receipt,pod,crate001}.png` (256×256) — hero reveal artwork rendered directly **underneath** the tearable scratch mask (`A3`).
- **Save Integrity & Pause Contract (`АГ-1`):**
  - Separate `user://settings_v1.json` (`lang`, `muted`, `sfx_volume`, `reduced_motion`, `one_hand_scratch`) preserved across save wipes/corruption.
  - Strict `parse_save_candidate()` rejecting `""`, `{}`, foreign JSON, non-objects, and future versions (`> 1`); read-back verified atomic writes + `.bak` backup rotation + `save_locked` recovery flow (`needs_recovery` / `recovered_backup`).
  - Import Preview + Confirm/Cancel dialog (default focus Cancel) in `SettingsView`, 2-step Wipe & 2-step Prestige confirmations, honest Export vs Copy feedback.
  - Atomic `GameState.commit_slot_spin()` so Slot `777` never loses a bet or double-pays mid-animation.
  - Mid-shift persistence for `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`, `read_notes`, and `cycle_playtime`.
  - Nested `pause_reasons` (`manual`, `modal`, `menu_tab`, `focus_lost`), freezing shift/audit/buff/KRSK timers on non-live tabs (`tree`, `catalog`, `settings`) and window focus loss. `P → Settings → Esc → Pause → Resume` verified in CI.
- **Core UX & Real Reveal (`АГ-2`):**
  - `Palette.style_button()` switched to `FOCUS_ALL` with high-contrast cyan `focus` StyleBoxFlat; keyboard `Enter` starts game from Title; Settings accessible from Title.
  - Pre-rolled `current_parcel` renders the real object artwork **underneath** the scratch mask at 20%/43%/100%; calibrated `0% → 100%` progress bar; seamless mouse re-entry while holding LMB; accessible `E`-key / button peel.
  - First-time discovery card stays open with explicit `В опись · Дальше [Enter]` button and paused combo; duplicates log cleanly to a 3-line bottom Receipt Strip.
  - Helpers excluded from the central seal zone; foreground `_fx_layer` placed above mask/shredder/helpers.
  - Reduced Motion toggle persisted in Settings.
  - Follow-up layout polish applied after inspecting CI screenshots and verified in run `53219331433`: smooth linear horizontal gradient scrim on Title (no white stop or hard seam), `_stamp_btn` moved to `y=282` (clear of mug/ashtray), `shredder` moved to `y=206` (clear of vape bottles), fixed `№#01` note prefix, localized `DYM` seal text for EN, solid dark pill behind `HEAT: %`, normalized 128px result card icon.

## Complete Audit ID Tracking Matrix (`AUDIT_ASTRA_V110.md`)

### Integrity & Saves (`S1–S7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| S1 | P0 | **DONE** | `parse_save_candidate()` rejects empty/`{}`/foreign/future JSON; preview+confirm in `SettingsView`; backup+verify before mutating live state. CI `Q1` passed. |
| S2 | P0 | **DONE** | `load_save_detailed()` (`new`/`ok`/`recovered_backup`/`needs_recovery`), `.bak` rotation, `save_locked` blocks auto-overwrite, Recovery UI on Title. CI `Q1` passed. |
| S3 | P1 | **DONE** | `commit_slot_spin()` atomic deduct+resolve+save before reel animation in `SlotStation`. CI `Q1` passed. |
| S4 | P1 | **DONE** | `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`, `read_notes`, `cycle_playtime` persisted & restored; audit spawned before save. CI `Q1` passed. |
| S5 | P1 | **DONE** | 2-step Wipe (auto-disarm on hide/replace, default focus Cancel) & 2-step Prestige confirmations; `.bak` before reset; settings isolated. CI `Q2` passed. |
| S6 | P1 | **DONE** | Honest save-fail banner & SFX gating; Export separated from Copy with actual clipboard read-back check. |
| S7 | P2 | OPEN | Package `АГ-8`: full save/schema versioning doc & exportable Web file download helper. |

### UX, Focus & Accessibility (`U1–U14`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| U1 | P1 | **DONE** | Nested `pause_reasons`, non-live tabs (`tree`/`catalog`/`settings`) pause timers, window focus-out pauses, `P → Settings → Esc → Pause` verified in CI `Q1`/`Q2`. |
| U2 | P0 | **DONE** | `FOCUS_ALL` + cyan focus ring across all buttons; Title keyboard nav & Settings before start; `E`-key/button peel; modal blocking verified in CI. |
| U3 | P1 | **DONE** | Seamless mouse re-entry while holding LMB; fiber/tear damage layer; progress calibrated `0% → 100%` of open threshold. |
| U4 | P1 | **DONE** | First-discovery card waits for player with combo paused; duplicates log to 3-line bottom Receipt Strip; right-click/wheel ignored. |
| U5 | P1 | **DONE** | Unified `get_next_goal_info()` shared by HUD & Desk showing Till vs Turnover & prerequisite (`d_rad1` before `tier_2`). |
| U6 | P1 | **DONE** | `SCALE_POS = 1.00` fits all 48 nodes including all 4 keystones with zero clipping; verified in `05-tree-ru.png` & `22-tree-en.png` (run `53219696946`). |
| U7 | P1 | **DONE** | Fixed `s_spd` → `s_spd1` jump target bug in `SkillTreeView`. |
| U8 | P1 | **PARTIAL** | `read_notes` set separated from `notes`, unread dot & click-to-mark-read, clean `№XX` title prefix done; full Catalog filtering/layout polish in `АГ-3`. |
| U9 | P2 | OPEN | Package `АГ-4`: Slot `777` keyboard spin & payoff clarity. |
| U10 | P2 | OPEN | Package `АГ-4`: KRSK pressure/condense keyboard controls & redline affordance. |
| U11 | P2 | OPEN | Package `АГ-5`: Onboarding pacing & in-context mechanic hints. |
| U12 | P2 | OPEN | Package `АГ-6`: Ending/Archive summary polish & post-ending navigation. |
| U13 | P2 | OPEN | Package `АГ-8`: Optional UI scale / font size accessibility control. |
| U14 | P1 | **DONE** | Persisted `reduced_motion` toggle disables shake, flash, parallax, blinking & caps particles; survives `wipe_all()`. |

### Art Direction & 2.5D Assets (`A1–A7`)
| ID | Pri | Status | Evidence / Notes |
|---|---|---|---|
| A1 | P0 | **DONE** | Original 2.5D pixel-art `title_doorway.png`, `desk_room_early.png`, `desk_room_late.png`, `shredder_mk2.png` composited; `01`, `02`, `09` visually verified in CI `53218735822`. |
| A2 | P1 | **PARTIAL** | Early vs late room lighting/wear/seam clearly distinct without HUD; further lighting/color polish on `777`/`KRSK` in `АГ-4`. |
| A3 | P0 | **DONE** | Pre-rolled parcel identity draws actual item artwork (`coal`/`receipt`/`pod`/`crate001` hero art + icon fallback) under scratch mask; visible at 43% in `02b-desk-mid-peel-ru.png`. |
| A4 | P1 | OPEN | Package `АГ-4`: Expand unique illustrated art to more of the 40 objects & parcel wraps. |
| A5 | P1 | **DONE** | Foreground `_fx_layer` placed above mask/shredder/helpers; beetles excluded from central seal zone via `find_uncleared_cell_outside_seal()`. |
| A6 | P2 | **DONE** | Original 2.5D room illustrations `slot_room.png` & `krsk_room.png` composited in `SlotStation` & `KrskStation`; verified in `10-777-ru.png` & `11-krsk-ru.png` (run `53219696946`). |
| A7 | P2 | OPEN | Package `АГ-7`: Cohesive icon set for Tree nodes & HUD currencies. |

### Game Design, Balance, Narrative, Audio, Tech, Localization & CI (`G`, `B`, `N`, `Z`, `T`, `L`, `Q`)
| Group | Status Summary | Remaining Package |
|---|---|---|
| `G1–G11` | Core loop intact; `A3` reveal & `U4` receipt strip reduce interruption friction. ~2,050 simulated packs unchanged until balance/interaction pass. | `АГ-5` (varied active tasks, midgame decisions) |
| `B1–B5` | Active sim green (`102.5–104.6m`, casual `105.5m`, 39/40 obj, 17/18 notes, EV 0.45–0.95). | `АГ-5` (curve smoothing, anti-repetition) |
| `N1–N9` | Original Dym'Ok lore, zero `SCP`, `n01–n18` causal gating, `read_notes` separated, `№XX` header fix. | `АГ-6` (richer 18 notes, 40 objects, ending epilogues) |
| `Z1–Z6` | Volume/mute isolated in `settings_v1.json` (`Z4` partial). Original music bed/ambient loop & mix pass still open. | `АГ-7` (original procedural soundtrack + ambience + SFX mix) |
| `T1–T8` | Windows/Linux/Web RC builds green; Web boots + `Enter` + `E` peel + `reload()` verified in Chromium. | `АГ-8` (Web save file download/import, perf audit) |
| `L1–L6` | **DONE** (`L1` EN Tree codes fixed via `SHORT_LABELS_EN`, verified in `22-tree-en.png`). Zero banned glyphs/SCP/stray `%%`, EN seal `DYM`. | Polish remaining flavor prose in `АГ-6` if needed |
| `Q1–Q9` | `Q1` **DONE** (full negative save/recovery/atomic 777/mid-shift/pause tests green). `Q2`/`Q3` **DONE** (real `Enter` start, `01`/`01b`/`02`/`02b`/`02c`/`07`/`08`/`09`/`19` desktop captures at 1280×720, 1600×900, 2560×1440). `Q7` partial (Web post-click + reload). | `АГ-8` (`Q4–Q9` full cross-station/audio/end-to-end matrix) |

## What Was Not Checked (Honest Limits)
- No local Godot runs, local playtests, or local browser runs were executed (per repo policy — CI only).
- Real human manual playthrough of 90–120 minutes and real speaker/headphone audio listening have not been performed.
- Remaining overhaul packages `АГ-5`..`АГ-8` (expand unique art to more of the 40 objects, balance/anti-repetition, narrative expansion of 18 notes/40 objects, original music/ambience, Web save download & UI scale) remain `OPEN`.

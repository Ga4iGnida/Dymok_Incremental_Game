# CHECKPOINT — ДЫМ’ОК V2 «Вторая подпись» (Package P5a)

- **Branch:** `v2/second-signature` (from base RC7 `68b05c6`; `main`, `polish/quality-overhaul`, tags, Pages, releases, and `stash@{0}` untouched)
- **Version:** `2.0.0-p5a` (`export_presets.cfg` `2.0.0.7`)
- **Verified code commit:** `6ff5019` (`6ff50193a096981fe0e713ad9e5a384dc57839a9`)
- **CI Run (4/4 GREEN, 0 failures, 0 ObjectDB leaks):** `53320496918` (`V2 P5a Checks (Test-Only)`)
  - `V2 Headless Logic & Visual Smoke` — success (`0` audit failures, `0` visual smoke failures, `0` leaks)
  - `V2 Web Export & Chromium Smoke` — success
  - `Export V2 P5a (windows)` — success
  - `Export V2 P5a (linux)` — success

## Verified CI Artifacts (Run `53320496918`)
- `v2-rc-windows`: `54,291,052` bytes (`DYMOK-V2-P5a-windows-x86_64.zip`)
- `v2-rc-linux`: `44,769,743` bytes (`DYMOK-V2-P5a-linux-x86_64.zip`)
- `v2-web-qa`: `27,461,968` bytes (`DYMOK-V2-P5a-web-html5.zip` + Chromium boot PNGs)
- `v2-desktop-qa`: `5,918,005` bytes (14 real-scene PNGs at `1600×934` and `1280×720@150%` RU/EN + logs)

## Completed in P5a (Targeted Art & UX Polish — Economy/Story/777 Odds Unchanged)
1. **Handover Confirmation Modal & Layering (`scripts/v2/ui/v2_meta_view.gd`, `scripts/v2/v2_main.gd`):**
   - Modal overlay raised to `z_index = 25` strictly above `_nav_panel` (`z_index = 5`), with content-tight vertical fit and Escape cancel (`is_confirm_open()` / `close_confirm()`).
   - Verified geometrically in CI: `1600×934` (`y=309..626`) and `1280×720@150% EN` (`y=126..594`), Cancel focused by default, zero empty bottom space, nav bar blocked underneath.
   - `Gear`, `Settings`, and `Case` overlays raised to `z_index = 12` > `5`.
2. **Pinned Handover CTA at Compact `1280×720@150%`:**
   - Moved `Передать смену` CTA outside `ScrollContainer` so it remains permanently visible without scrolling (`y=576..622` verified in CI).
3. **Tactile «Книга подписей» Ledger (`assets/v2/meta_ledger_bg.png`, `tools/gen_v2_p5a_art.py`):**
   - Replaced flat tech panels with stitched pixel ledger backdrop, brass corner brackets, amber/cyan/coral branch ribbons, directional arrowheads, seals, and non-color-only node states (`[+]` owned / `[!]` available / `[×]` locked).
   - Shortened `meta_ctr_zero_writeoff` to `"Ноль списаний (+35% / 0 ош.)"` / `"Zero Write-Offs (+35% / 0 miss)"` so contract buttons fit cleanly inside the 2-column grid at `1600px`.
4. **Grounded `777` Cabinet & Pixel Reel Emblems (`scripts/v2/ui/v2_slot777_view.gd`):**
   - Removed detached oval shadow; regenerated clean shadow-free `slot_cabinet_v2.png` with tight per-foot contact shadows flush on the wood counter (`foot_y_norm = 0.942`).
   - Added curved drum shading, glass sheen, and 4 original pixel-art reel emblems (`reel_7`, `reel_pack`, `reel_bust`, `reel_idle`) without altering odds or optional status.
5. **Grounded `KRSK` Tank & Diegetic Signal Polish (`scripts/v2/ui/v2_krsk_view.gd`):**
   - Regenerated clean shadow-free `krsk_tank_v2.png` with tight under-leg shadows on the steel grate (`foot_y_norm = 0.988`).
   - Added live translucent cyan fluid/vapor and `• —` signal state inside the glass window plus subtle brass plate label `КРСК · ВЗЛЁТКА`.
6. **Framed Endings A/B (`scripts/v2/ui/v2_ending_view.gd`):**
   - Added dark-brass matte `PanelContainer` framing with balanced breathing room and zero stretch.
7. **First-Run Localization Fix (`scripts/v2/ui/v2_first_run.gd`):**
   - Fixed raw key regression spotted in visual QA (`first_title`/`first_sub`/`first_start` → `fr_title`/`fr_sub`/`fr_start`).
8. **CI Visual Smoke Hardening (`tests/v2_visual_smoke.gd`):**
   - Escaped `150%` → `150%%` in `_require(...)` format strings; added modal `z_index`, vertical fit, and pinned CTA assertions across 14 captures.

## Natural Economy Metrics (Carried Forward Unchanged from P4, CI `v2_audit_checks.gd`)
- Zero-injection Night #1 run (`0 ₽`, `0 XP`, `0` gear, `0` clues, `0` `777` spins, `0` prestige) reached **Ending A**:
  - `packs_bought: 19`, `packs_opened: 20` (incl. starter `005`), `losses: 1`, `rescues: 0`, `gear_bought: ["clamp", "loupe"]`, `final_cash: 5649`, `clues: 8`, `items: 16`, `notes: 15`, `slot_used: 0`.
  - **Simulator counts only — NOT human playtest duration.**
- `285` RU/EN keys, `100%` format-specifier parity, `100%` glyph coverage on both Terminus Pixel and Golos Smooth fonts.

## Visually Inspected Real CI PNGs (Run `53320496918` & `53319888611`)
- `v2-p5a-01-firstrun-ru-1600.png` — localized `ВЫБЕРИТЕ ШРИФТ СМЕНЫ`, subtitle, and `Выбрать и начать` (no raw keys).
- `v2-p5a-02-desk-005-ru-1600.png` — crisp kraft envelope with wax seal, barcode, teal drag handle, clear top goal banner.
- `v2-p5a-03-krsk-polished-ru-1600.png` — tank grounded on grate, tight under-leg shadows, live cyan fluid inside glass, brass `КРСК · ВЗЛЁТКА` plate.
- `v2-p5a-04-slot777-polished-ru-1600.png` — per-foot shadows flush on wood counter, bevelled gold `7-7-7` pixel emblems inside shaded drums.
- `v2-p5a-05-ending-a-ru-1600.png` & `v2-p5a-06-ending-b-en-1600.png` — dark-brass matte frame, 3-step epilogue, non-coercive exit buttons.
- `v2-p5a-07-meta-ledger-ru-1600.png` — stitched ledger backdrop, seals, directional arrows, `[!]`/`[+]`/`[×]` states, unclipped contract label `Ноль списаний (+35% / 0 ош.)`.
- `v2-p5a-08-meta-confirm-ru-1600.png` & `v2-p5a-09-meta-confirm-150-en-1280.png` — content-tight modal strictly above nav bar, Reset-vs-Kept columns, Cancel default focus.
- `v2-p5a-10-meta-compact-150-ru-1280.png` — pinned `Передать смену (+3 подп.)` CTA permanently visible without scrolling.
- `v2-p5a-11-gear-ru-1600.png` & `v2-p5a-12-settings-smooth-en-1600.png` — both modals cleanly above nav bar; Smooth (Golos) preview crisp.
- `v2-p5a-13-desk-150-ru-1280.png` & `v2-p5a-14-desk-150-en-1280.png` — all 7 nav tabs fit cleanly inside `1280px`, zero desk/shelf overlap.
- `v2-web-firstrun.png` & `v2-web-desk-005.png` — Chromium WebGL build matches desktop visually.

## Honest Unverified Limits
- **No live human playtest:** subjective fun, tactile pacing, and real-world duration are not proven by CI simulator counts.
- **No non-Dummy audio listening:** CI runs with `--audio-driver Dummy`.
- **No local Windows GPU launch:** all runtime verification ran inside GitHub Actions CI only (zero local Godot/browser execution per repo rules).
- **Pre-existing non-V2 parse warning in export log:** legacy `res://scripts/main.gd` logs `AudioSynth`/`GameState` parse errors during export (unchanged by P5a; V2 entry scene is clean).
- **Reserved for P5b:** any economy/story/777 adjustments pending independent Astra Max review of P4.

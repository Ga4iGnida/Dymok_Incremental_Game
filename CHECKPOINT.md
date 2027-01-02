# CHECKPOINT — ДЫМ’ОК V2 «Вторая подпись» (P2c ImageGen Desk & 4/4 Green CI)

- **Branch:** `v2/second-signature` (`polish/quality-overhaul`, `main`, tags, Pages, and releases untouched)
- **Prior milestones preserved:** P1 (`ec0efb7`, CI `53305389917` 4/4), P2 (`35623ed` / `6da4de3`), P2b (`5035416`)
- **Verified P2c code commit:** `f70e2b8` (`f70e2b83a9190ef52ad40623aec780f6699aa664`)
- **CI run:** `53310114134` (`V2 P2c Checks (Test-Only)`) — **4/4 SUCCESS**
  - `V2 Headless Logic & Visual Smoke` — **SUCCESS** (`38/38` audit checks, `25/25` visual smoke checks, **`0` failures, `0` ObjectDB leaks, `0` resources still in use**, `--verbose` enabled!)
  - `V2 Web Export & Chromium Smoke` — **SUCCESS**
  - `Export V2 P2c (windows)` — **SUCCESS**
  - `Export V2 P2c (linux)` — **SUCCESS**
- **CI preview artifacts (run `53310114134`):**
  - `v2-rc-windows` (`DYMOK-V2-P2c-windows-x86_64.zip`): `52,298,156` bytes
  - `v2-rc-linux` (`DYMOK-V2-P2c-linux-x86_64.zip`): `42,777,266` bytes
  - `v2-desktop-qa`: `9,327,091` bytes
  - `v2-web-qa` (`DYMOK-V2-P2c-web-html5.zip` + Chromium screenshots): `25,468,375` bytes

## Implemented & Verified in P2c
- **Original ImageGen backroom integration (`tools/gen_v2_p2c_art.py`, `docs/ART_PROVENANCE.md`):**
  - `assets/v2/desk_room_v2.png` (`768×512` nearest downsample from original project ImageGen `1536×1024`, zero blur).
  - `assets/v2/prop_auto_opener.png` (`112×136`, harmonized from project-owned `assets/art/shredder_mk2.png` with border cleanup, warm lamp tint, contact shadow).
  - Pixel-quantized & outlined parcel/stack/item sprites from project-owned `assets/art/parcels/` and `assets/art/items/` (`13` unique items harmonized to `48×48 → 96×96` nearest + `L/F/P/C` carriers & stacks).
- **Exact normalized coordinate alignment to `P2B-desk-art-original.png`:**
  - Left 2×2 wooden tray compartments (`L`, `F`, `P`, `C`), center dark-teal cutting mat, right oak Auto-Opener bay with dark-backed queue pill, exterior smoke strictly on the upper-right brick exhaust vent.
- **Harmonized pixel `₽` glyph (`scripts/v2/v2_palette.gd`):**
  - Replaced chunky `PressStart2P` fallback with a pixel-aliased `FontVariation` over `GolosText.ttf` (`wght: 520`, `0.82×0.84` transform) matching `TerminusTTF` digit height & weight cleanly.
- **Jargon-free Supplier Shelf UX (`scripts/v2/v2_loc.gd`, `scripts/v2/v2_main.gd`):**
  - Readable category names (`Крафт-возвраты`, `Бирки-скретч`, `Пломб. ящики`, `Кассовые ленты`), `"Средняя: ~X ₽"` instead of `EV`, visible XP progress bar + bonus percent, pre-click price on `Купить 1 (30 ₽)` / `5` / `10` / `Макс`, separate `На столе: N/25` and `В аппарате: M` counters, and `→ Аппарат (N, 85%)` explaining the trade-off.
  - Responsive `1280×720 @ 150%` RU/EN layout: short `1 (30 ₽)` / `Макс` buttons and stacked `→ Аппарат` button keep every control cleanly inside the `490px` panel.
- **Root-cause fix for ObjectDB exit leaks:**
  - Named signal handlers + clean disconnect in `_exit_tree()` across `V2Main`, `V2DeskCanvas`, `V2GearView`, `V2JournalView`, `V2SettingsView`.
  - Cleared `FontVariation.base_font` in `V2Palette.release_fonts()`.
  - Fixed `v2_visual_smoke.gd` keeping `muted = true` through `update_setting()` calls so Dummy audio mixer releases `amb_desk.wav` / `mus_shift.wav` cleanly (`0` leaks verified with `--verbose`).
- **Inspected real PNGs (`53310114134`):** `v2-p2c-04-desk-stacks-auto-ru-1600.png`, `v2-p2b-13-compact-150-ru-1280.png`, `v2-p2b-14-compact-150-en-1280.png` (plus `02/05/06/07/08/09/10/11/12` from `53309552574`).

## Explicitly Unverified / Remaining
- **Minor cosmetic note for P3:** at `1280×720 @ 150%` RU (`v2-p2b-13`), the `"2"` in `"Очередь: 2"` is slightly clipped by the narrow pill width under the Auto-Opener; EN `"Queue: 2"` fits cleanly.
- **Not yet verified by a human:** owner playtest of P2c feel/enjoyment, live pacing, real non-Dummy audio listening, and local Windows GPU launch of `DYMOK-V2-P2c-windows-x86_64.zip`.
- **Deferred to P3/P4 (after owner P2c approval):** KRSK phone / second city & 777 machine (P3), voluntary meta prestige & remaining 40 items / 18 notes (P4).

## Next Step
Owner previews `v2-rc-windows` (`DYMOK-V2-P2c-windows-x86_64.zip`) from CI run `53310114134` before starting P3.

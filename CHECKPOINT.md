# CHECKPOINT — ДЫМ’ОК V2 «Вторая подпись» (P2b Physical Desk Loop)

- **Branch:** `v2/second-signature` (`polish/quality-overhaul`, `main`, tags, Pages, and releases untouched)
- **Prior milestones preserved:** P1 (`ec0efb7`, CI `53305389917` 4/4), P2 (`35623ed` / `6da4de3`)
- **Verified P2b code commit:** `5035416` (`5035416b4ad8a691982b54bbc818e9c9e40fc62d`)
- **CI run:** `53308400457` (`V2 P2b Checks (Test-Only)`)
  - `Export V2 P2b (windows)` — **SUCCESS**
  - `Export V2 P2b (linux)` — **SUCCESS**
  - `V2 Web Export & Chromium Smoke` — **SUCCESS**
  - `V2 Headless Logic & Visual Smoke` — **38/38 audit checks PASSED (`0` failures), 25/25 visual smoke checks PASSED (`0` failures)**; job exit check flagged `4 ObjectDB instances were leaked at exit` / `2 resources still in use` (non-gameplay exit refcount warning).
- **CI preview artifacts (run `53308400457`):**
  - `v2-rc-windows` (`DYMOK-V2-P2b-windows-x86_64.zip`): `51,687,002` bytes
  - `v2-rc-linux` (`DYMOK-V2-P2b-linux-x86_64.zip`): `42,166,043` bytes
  - `v2-desktop-qa`: `858,804` bytes
  - `v2-web-qa` (`DYMOK-V2-P2b-web-html5.zip` + Chromium screenshots): `24,080,177` bytes

## Implemented & Verified in P2b (per Owner Feedback)
- **High-craft original pixel-art backroom (`tools/gen_v2_p2b_art.py`, 36 PNGs in `assets/v2/`):**
  - Strict §10 palette, Bayer-4×4 dithered amber desk lamp pool over wood grain & dark-teal PVC cutting mat, brick mortar wall, vape bottles/foil/clipboard shelves, snowy street window with white Gazelle & `ДЫМ'ОК` reflection, **left wooden stock tray** for physical stacks, **right steel machine bay** for the Auto-Opener. Zero photo textures/blur/noise.
- **Physical Pack Buying (`1 / 5 / 10 / Max`) & Desk Stacks:**
  - Supplier shelf right panel for `L` (`30 ₽`), `F` (`90 ₽`), `P` (`240 ₽`), `C` (`550 ₽`), clamped to budget and desk stack capacity (`25`, or `60` with Stack Rack).
  - Layered pixel stacks on the left tray show real quantities (`×2`, `×5`, etc.); clicking a stack pulls the top pack onto the center cutting mat.
- **Per-Category XP & Levels (independent from meta prestige):**
  - Every opened pack grants `+12 XP` manual / `+7 XP` auto; value multiplier `+30%/Lv` + shifting dud/rare weights.
  - **Verified in CI (`20` seeded packs each):** `L` **Lv5** net profit **`1,173 ₽`** vs `F` **Lv1** net profit **`−83 ₽`**.
- **Distinct Real Mechanics, ZERO Gesture-Clone Buttons & Real Loss:**
  - `L`: Pull-tab drag (or KB `Enter` → `↑/↓` → `Enter`). Precision upper seam (`+20%` / `+35%` with Clamp) vs quick lower rip (`40%` tag tear → `−40%`). Center clicks, hold `E`, `R`, and double `Enter` never award.
  - `F`: 3 metallic scratch zones right on the card (mouse click or KB `←/→` + `Space`). Hitting trap or scratching a 2nd zone without Copier damages value (`55%`).
  - `P`: 1-shot final seal half match (+ optional `[P]` photo for re-crimped tamper seal). Wrong seal snaps immediately (`45%` payout → real loss, no free retry).
  - `C`: Dynamically generated variable 4-row dual strips per pack seed (unique sole duplicate verified). Wrong row triggers immediate 1-shot audit penalty (`40%` payout → real loss).
- **Auto-Opener (`Аппарат`, `180 ₽`):** Mounts physically on the right steel bay, processes queued packs (`4s/pack`, `85%` payout; `2s`, `92%` with Drive Boost), freezes on pause, and sets `"story"` finds aside on the desk stack for manual inspection.
- **Anti-Exploit Softlock Rescue:** Available only when `cash < 30 ₽` and all stacks/queue/active pack are empty (`+30 ₽`, `0 XP`, no rares).
- **Clean Non-Dashboard UI:** Receipt ledger tab removed; minimal bottom nav is `Стол`, `Оснастка`, `Дело 39/40`, `Настройки`. Story collection (`Дело 39/40`) does not limit regular pack purchases.
- **Deterministic RNG & Fault Rollback:** Pack seed fixed at purchase; mid-`F` peeled state & rolled value persist across save/reload (`0` reroll); RC7 `v1` JSON rejected; `primary_write` fault rolls back purchases cleanly.
- **Inspected final PNGs (`53308400457`):** `v2-p2b-06-carrier-P-crate-ru-1600.png`, `v2-p2b-09-gear-ru-1600.png` (Buy button inside panel, asserted `<= 934px`), `v2-p2b-10-case-39-40-ru-1600.png`, `v2-p2b-13-compact-150-ru-1280.png`, `v2-p2b-14-compact-150-en-1280.png` (plus `02`, `04`, `05`, `07`, `08`, `11`, `12` from `53307937880`).

## Explicitly Unverified / Remaining
- **4 ObjectDB instances / 2 resources still in use at exit** in `v2_visual_smoke.gd` (flagged `V2 Headless Logic & Visual Smoke` job red despite `0` audit failures and `0` visual smoke failures).
- **Not yet verified by a human:** owner playtest of P2b feel/enjoyment, pacing, live non-Dummy audio listening, and local Windows GPU launch of `DYMOK-V2-P2b-windows-x86_64.zip`.
- **Deferred to P3/P4 (after owner P2b approval):** KRSK phone / second city & 777 machine (P3), voluntary meta prestige & remaining 40 items / 18 notes (P4).

## Next Step
Owner previews `v2-rc-windows` (`DYMOK-V2-P2b-windows-x86_64.zip`) from CI run `53308400457` before starting P3.

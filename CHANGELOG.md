# Changelog

## v1.1.0 (release)

### Lore & Identity
- Replaced legacy framing completely with the original local Siberian mystical universe **«ДЫМ'ОК: Ночная приёмка» / `DYM'OK: Night Intake`** (*Немировича, 156* ↔ *Взлётка*).
- Zero leftover external franchise references (`0` SCP strings verified in CI).
- Sanitized personal local paths from project docs; added `assets/fonts/OFL-1.1.txt` and `THIRD_PARTY_LICENSES.md`.

### Gameplay, Progression & Endings
- Rebalanced active first-run pacing to **~90–120 minutes** across 3 deterministic CI seeds (`101`: `102.5m`, `777`: `102.0m`, `2027`: `105.8m`) and casual `1.25×` profile (`105.2m`).
- **Causal story notes (`n01..n18`):** late notes are gated by milestones and triggered deterministically by player actions.
- **Slot `777`:** paytable legend, dangling unplugged cord visual, locked-bet EV fix (`0.579 / 0.586`), and **`ДОРОГОЙ ×3` / `HIGH ROLL ×3`** mode (`×2.5` Ash/Mist, `×1.75` buff duration).
- **KRSK (`Взлётка`):** **Overdrive zone (`75–94%`)** awarding `+25%` Mist and a `15s` **Siberian Surge (`+25% ₮/✦` in NSK)**.
- **Endings A/B & Fresh Audit+:** persistent ending perks (`A`: `+15%` Ash & `−15%` shredder heat; `B`: `+15%` Tugriki & `4` starting `777` tokens), run summary, and explicit **KEPT / RESET** preview.
- **Shredder:** Hot Zone (`55–89%`, `×1.5` Ash), direct click on jammed chute mouth, batch badge (`×N/cycle`), fair auto-shred during KKT audit.

### Visual Polish, Audio & UX
- Fixed full-rect layout sizing across all stations & overlays (verified across 24 real desktop screenshots at `2560×1440` and `1600×900`, RU & EN).
- 2.5D backroom details across Desk (shelf bottles, flickering neon, vent glow, buff chips above shredder, high-contrast tier plate), `777` (ambient halo, brick seams, counter, unplugged cord), `KRSK-01` (hazard pedestal, rivets, pipe pulses, frost rim), and clipped Skill Tree with 4 branch jump buttons, quadrant watermarks, and missing prerequisite names.
- Bottom-center toast pill preventing header collisions; fixed stray `%%` placeholders and `DeskHelpers` pause bug.
- Added persisted `sfx_volume` slider + `TEST` button, per-key SFX throttling, 5 new soft SFX (`tab`, `note_chime`, `krsk_surge`, `pause`, `stamp_idle`), Pause overlay (`[P]`), modal auto-pause, and `TextEdit` hotkey focus guard.

### Saves & CI
- Atomic save writes, live volatile state export/sync, full transient/UI state reset on import/prestige/wipe, legacy `ending_seen` → `endings_unlocked` migration, and cached Catalog rebuilds.
- Switched primary UI/body typography from incomplete `Pixelify Sans` to full Cyrillic **Golos Text** (`assets/fonts/GolosText.ttf`, SIL OFL 1.1) with `Press Start 2P` reserved strictly for pixel display headers and non-letter symbols (`₮`, `♦`, `★`, `▲`), eliminating oversized mixed letters inside Russian words and WebGL tofu boxes.
- Upgraded Skill Tree nodes with distinct short tags on all 48 nodes, 2-line level/MAX display, gold corner pip for affordable nodes, and white selection glow; removed duplicate opening toast; aligned `project.godot` `config/version` to `"1.1.0"`.
- Added subtle 2.5D materiality details (woodgrain on desk & 777 counter, KRSK glass tick marks & top valve wheel, softer `1×1` label shadows) and bumped compact text sizes for crisp `1600×900` / `2560×1440` readability.
- CI (`audit-checks.yml`): `--audio-driver Dummy` for xvfb visual smoke, zero-leak/zero-error log enforcement, real mouse/keyboard/UI interaction checks, pixel color-variety checks, Playwright Chromium WebGL smoke, and Windows/Linux/Web RC artifact builds.

## v1.0.0 (initial prototype on `main`)
- First playable Godot 4.7.2 prototype with 4 stations, 48-node tree, 40 objects, 18 notes, and GitHub Pages/Release workflows.

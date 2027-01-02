# Save Schema, Migration & Third-Party Licenses (`S7` / `T6`)

## 1. Storage Layout
| File | Purpose | Survives `wipe_all()`? |
|---|---|---|
| `user://settings_v1.json` | User preferences: `lang` (`ru`/`en`), `muted`, `sfx_volume`, `music_volume`, `ambient_volume`, `reduced_motion`, `one_hand_scratch`, `ui_scale` (`1.0`/`1.25`/`1.5`). | **Yes** |
| `user://save_v1.json` | Active game progress (`version = 1`), atomically written via `.tmp` + rename + read-back verification. | No (backed up first) |
| `user://save_v1.bak.json` | Rolling backup created before every overwrite, import, wipe, or prestige reset. | Used for recovery |

## 2. Validation & Recovery Contract (`S1–S6`)
- `SaveManager.parse_save_candidate(raw)` rejects empty strings, non-objects, `{}`, foreign JSON (lacking any recognized progress key), and future schema versions (`version > 1`).
- Corrupt primary save falls back to `.bak` (`status = "recovered_backup"`).
- When both primary and `.bak` fail to parse, autosave locks (`save_locked = true`) and Title opens the Recovery modal with raw JSON viewer, retry backup, and 2-step fresh start.
- Every numeric/array/dict field is clamped and stripped against `DataRegistry` allow-lists (`tree`, `catalog`, `notes`, `read_notes`, `perks`, `seen_beats`, `endings_unlocked`).

## 3. Core Save v1 Keys
- **Economy & Progression:** `tugriki`, `lifetime_tugriki`, `ash`, `mist`, `tokens_777`, `shift`, `shift_time`, `cycle_playtime`, `total_playtime`, `prestige`, `selected_tier`.
- **Operations:** `opened_count`, `manual_opened_count`, `auto_opened_count`, `shred_queue`, `shred_batches` (tier-tagged dict), `shred_heat`, `shred_auto`, `shred_jam_clicks`, `shred_progress`, `pending_gold_receipts`, `helper_mode`.
- **Stations & Story:** `slot_spins`, `slot_jackpots`, `krsk_pressure`, `krsk_comp_lv`, `krsk_valve_lv`, `krsk_sync_lv`, `krsk_synced_once`, `vault_ready_for_protocol`, `vault_unlocked`, `ending_seen`, `cycle_ending_chosen`, `endings_unlocked`, `tree`, `perks`, `catalog`, `notes`, `read_notes`, `seen_beats`.
- **Mid-shift Persistence:** `active_buffs`, `active_audit`, `pending_perk_choices`, `current_parcel`.

## 4. Compatibility & Migration Notes
- Legacy saves lacking `endings_unlocked` migrate `ending_seen` automatically.
- Legacy saves lacking `shred_batches` fall back to draining `shred_queue` at `selected_tier`.
- Legacy saves lacking `read_notes` or `seen_beats` initialize cleanly to `[]`.
- Internal technical IDs (`safe/euclid/keter/thaumiel/redacted`, `hub_147`, `curator_eye`) are retained strictly for save compatibility and never exposed as SCP lore in player-facing text.

## 5. Fonts & Assets Licenses
- **Golos Text** (`assets/fonts/GolosText.ttf`) — SIL Open Font License 1.1 (see `THIRD_PARTY_LICENSES.md`).
- **Press Start 2P** (`assets/fonts/PressStart2P-Regular.ttf`) — SIL Open Font License 1.1 (see `THIRD_PARTY_LICENSES.md`).
- **Room/Item/Prop Artwork** (`assets/art/**`, `assets/icon.png`) — original project assets created specifically for *DYM'OK: Night Intake*. Zero third-party game rips or external copyrighted imagery.
  - Package 5 RGBA foreground atlases (`parcels/p0..p5_{wrap,shadow,inner}.png`, `slot_cabinet.png`, `krsk_tank.png`) were extracted from original project-generated RGBA atlases preserving full transparency, silhouette contact shadows, and recessed glass cutouts.
  - Package 6 assets (`ending_a_scene.png`, `ending_b_scene.png`, shaded metallic `krsk_gauge.png`) were derived from original project-commissioned artwork.
  - Package 7 inventory illustrations (`items/dym_005..040.png`, `256×256` RGBA with transparent padding and zero-RGB edge hygiene) were extracted from two original project-generated `1774×887` RGBA inventory atlases (6×3 row-major) retaining painterly `dym_001..004.png`. Zero third-party game rips.
- **Audio & Music** (`scripts/core/audio_synth.gd`, `assets/audio/*.wav`) — 100% original procedural PCM synthesis: 5 multi-phrase music themes (32–48s each), 4 ambient room beds (16–20s each), and 6-material Foley scratch banks. Zero external music samples or licensed recordings.

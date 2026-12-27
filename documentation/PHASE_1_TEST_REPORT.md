# HIRAYA: LIFE IN THE VILLAGE — PHASE 1 TEST REPORT

**Test Suite**: `res://tests/assets/run_phase1_validation.tscn`  
**Godot Version**: `4.8.stable.official.6b1d9928d` (`Dummy` headless & `Metal 4.0 - Forward Mobile`)

## Preview Scene Results (6 / 6 Passed)

| Scene | Result | Screenshot (`documentation/screenshots/phase1/`) | Notes |
|---|---|---|---|
| `res://tests/assets/character_preview.tscn` | **PASS** | `character_preview.png` | Displays all 4 approved characters (`Main Female`, `Main Male`, `Female NPC`, `Male NPC`) side-by-side. |
| `res://tests/assets/building_preview.tscn` | **PASS** | `building_preview.png` | Displays representative Hortus Lyrae buildings, bridge, path, and plaza floor. |
| `res://tests/assets/animation_preview.tscn` | **PASS** | `animation_preview.png` | `KinemIQ_Mannequin.glb` plays remapped KinemIQ clips with 0 warnings. |
| `res://tests/assets/harvest_preview.tscn` | **PASS** | `harvest_preview.png` | `Action_-_harvest.glb` loads (66 bones, 2.50s) and plays cleanly. |
| `res://tests/assets/dialogue_gui_preview.tscn` | **PASS** | `dialogue_gui_preview.png` | Renders `VisualNovelDialogueGUI` PNGs with clean alpha transparency. |
| `res://tests/assets/vrm_addon_test.tscn` | **PASS** | `vrm_addon_test.png` | Reports `Godot-MToon-Shader` (compatible) and `addons/vrm` Godot 4.8 caveats. |

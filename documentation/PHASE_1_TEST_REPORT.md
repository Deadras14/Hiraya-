# HIRAYA: LIFE IN THE VILLAGE — PHASE 1 TEST REPORT

**Test Date**: 2026-12-27  
**Godot Version**: `4.8.stable.official.6b1d9928d`  
**Renderer Tested**: `Forward Mobile` (`Metal 4.0 - Apple M5`) & Headless (`Dummy`)

## 1. Automated Test Suite Results (`res://tests/assets/run_phase1_tests.tscn`)

| Test Scene | Headless Result | Metal 4.0 Render & Screenshot | Verified Behavior |
|---|---|---|---|
| `res://tests/assets/building_asset_test.tscn` | **PASS** | `documentation/screenshots/building_asset_test.png` | `CurioLv1`, `BarnLv1`, `FarmLv1`, `AmberworksLv1`, `BridgeStoneStreet2`, `PathStraight` load and render with textures and directional shadows. |
| `res://tests/assets/animation_asset_test.tscn` | **PASS** | `documentation/screenshots/animation_asset_test.png` | `KinemIQ_Mannequin.glb` loads and plays remapped KinemIQ clips (`Idle_relaxed`, `Walk_forwards`, `Run_jog_forwards`, `Action_interact`, `Action_dance`) with **0 warnings**. |
| `res://tests/assets/harvest_animation_test.tscn` | **PASS** | `documentation/screenshots/harvest_animation_test.png` | `Action_-_harvest.glb` loads (66 bones, 1 clip `Action_-_harvest`, 2.50s) and plays cleanly. |
| `res://tests/assets/vrm_import_test.tscn` | **PASS** | `documentation/screenshots/vrm_import_test.png` | Verifies `Godot-MToon-Shader` and `addons/vrm` presence, reports `import_vrm.gd:40` caveat and 0 production `.vrm` models. |
| `res://tests/assets/dialogue_gui_test.tscn` | **PASS** | `documentation/screenshots/dialogue_gui_test.png` | Renders `statusbox_light_blue.png`, `choice_light_idle.png`, `namebox_blue.png`, `dialoguebox_light_blue.png`, `btn_light_continue_idle.png` with clean alpha. |
| `res://tests/assets/character_asset_test.tscn` | **PASS** | `documentation/screenshots/character_asset_test.png` | Displays `KinemIQ_Mannequin.glb` and documents missing anime character assets. |

**Summary**: **6 / 6 Phase 1 test scenes passed** with **0 script errors** and **0 animation track warnings**.

## 2. Visual Inspection Notes (Screenshots)
- `building_asset_test.png`: All 6 representative Hortus Lyrae assets render with crisp textures and shadows.
- `dialogue_gui_test.png`: Confirmed `dialoguebox_light_blue.png` has an integrated top-left name tab (so `textbox_*` should be used when pairing with standalone `namebox_*`).
- `animation_asset_test.png` & `harvest_animation_test.png`: Mannequin rigs render cleanly in `Idle_relaxed` and `Action_-_harvest` poses.

# HIRAYA: LIFE IN THE VILLAGE — PLAYER MOVEMENT TEST REPORT

**Test Suite**: `res://tests/characters/run_phase3_tests.tscn`  
**Test Scenes**: `res://tests/characters/player_movement_test.tscn`, `res://scenes/world/village/Village.tscn`

## Verified Results (Godot 4.8.stable)
- **Ground Detection**: Player spawned in `Village.tscn` at `(0, 0.1, 6.0)` and settled cleanly (`is_on_floor() == true`).
- **Normalized Movement**:
  - Straight forward input `(0, -1)`: **`4.19 m/s`**
  - Diagonal input `(1, -1)`: **`4.20 m/s`** (properly normalized; no diagonal speed boost).
- **Camera-Relative Direction**: `W`/`S`/`A`/`D` and virtual joystick project onto camera `global_basis.x` and `global_basis.z` flattened to XZ.
- **Building Collision**: Walking North into `LandmarkBellTower` in `Village.tscn` stopped the player cleanly at `Z = -2.00`.
- **Smooth Turning & Jump**: `visual_root.rotation.y` interpolates via `lerp_angle`; jump applies `5.2 m/s` vertical impulse when `is_on_floor()`.

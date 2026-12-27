# HIRAYA: LIFE IN THE VILLAGE — PLAYER CAMERA TEST REPORT

**Script**: `res://scripts/characters/player/player_camera.gd`  
**Test Scene**: `res://tests/characters/player_camera_test.tscn`

## Verified Results
- **Smooth Follow**: `CameraRig` uses `set_as_top_level(true)` and `lerp(desired, follow_smooth * delta)` tracking `Player` at `follow_height = 1.45m`.
- **Collision Avoidance (`SpringArm3D`)**: In `player_camera_test.tscn` with `TestWall` behind the player, `SpringArm3D` automatically retracted from `4.80m` default distance to **`1.58m`**, preventing wall clipping.
- **Controls**: Right-mouse drag / right-half touch drag orbits yaw and clamped pitch (`-45°` to `+20°`); mouse wheel adjusts zoom (`2.4m` to `8.0m`).

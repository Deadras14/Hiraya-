# HIRAYA: LIFE IN THE VILLAGE — PLAYER CHARACTER REPORT

**Scenes**: `res://scenes/characters/player/Player.tscn`, `FemalePlayer.tscn`, `MalePlayer.tscn`  
**Scripts**: `player_controller.gd`, `player_camera.gd`, `player_interaction.gd`, `character_customizer.gd`, `character_selection.gd`

## Implemented Architecture
- **Shared Reusable Controller**: Both `FemalePlayer.tscn` and `MalePlayer.tscn` (and dynamic `Player.tscn`) share the exact same `PlayerController`, `PlayerCamera`, `PlayerInteraction`, and `CharacterCustomizer` scripts.
- **Visual Preservation**: `CharacterCustomizer` preserves the original PBR textures and materials of `anime-girl-in-casual-clothes_rigged.glb` and `anime-man-character_rigged.glb` on the `"default"` preset.
- **Verified Gameplay**: Camera-relative XZ movement (`4.19 m/s` straight, `4.20 m/s` diagonal), smooth turning, ground detection, jump, `SpringArm3D` camera collision (`1.58m` near wall), building collision in `Village.tscn`, and `Interactable` line-of-sight detection.

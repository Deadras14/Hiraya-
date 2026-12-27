# HIRAYA: LIFE IN THE VILLAGE — PROJECT AUDIT

**Audit Date**: 2026-12-27  
**Project Location**: `/Users/emerson/HIRAYA`  
**Godot Version**: `4.8.stable.official.6b1d9928d` (`/Applications/Godot.app/Contents/MacOS/Godot`)

## 1. Project Condition Assessment
- **Status**: **Partially Developed / Playable Foundation** (environment, third-person player controller, character selection, NPC bases, and mobile controls are present; core gameplay systems for Phases 4–11 are not yet implemented).
- **Main Scene (`run/main_scene`)**: `res://scenes/world/village/Village.tscn`
- **Rendering**: `renderer/rendering_method="mobile"` (`Forward Mobile`), `import_etc2_astc=true`, `msaa_3d=1`, `1280×720` `canvas_items`/`expand`.
- **Input Configuration**: `move_forward`, `move_backward`, `move_left`, `move_right`, `sprint`, `jump`, `interact`, `pointing/emulate_touch_from_mouse=true`.
- **Plugins / Addons**:
  - `res://addons/Godot-MToon-Shader/plugin.cfg` — **Enabled** (MIT, compiles cleanly).
  - `res://addons/vrm/` — Present on disk, **disabled** in `project.godot` due to Godot 4.8 compile errors in `addons/vrm/plugin.gd`.
- **Export Settings**: No `export_presets.cfg` exists yet (Android/iOS export presets pending Phase 10).
- **Save Data**: `CharacterSelection` uses `user://player_selection.json` (no full game save system yet; Phase 9).

## 2. Existing Scenes, Scripts & Assets
- **World & Environment (`res://scenes/world/village/`, `res://scenes/environment/`)**: `Village.tscn` + 6 districts (`VillageCenter`, `ResidentialDistrict`, `CommercialDistrict`, `FarmingDistrict`, `NatureDistrict`, `CommunityPark`), 15 building scenes, bridges, paths, modular stylized vegetation/props, and `shaders/cozy_water.gdshader`.
- **Characters & UI (`res://scenes/characters/`, `res://scenes/ui/`)**: `Player.tscn`, `FemalePlayer.tscn`, `MalePlayer.tscn`, `NPCBase.tscn`, `FemaleNPC.tscn`, `MaleNPC.tscn`, `CharacterSelection.tscn`, `MobileControls.tscn`.
- **Scripts (`res://scripts/`)**: `player_controller.gd`, `player_camera.gd`, `player_interaction.gd`, `character_customizer.gd`, `character_selection.gd`, `character_appearance_data.gd`, `npc_base.gd`, `interactable.gd`, `mobile_controls.gd`.
- **Missing Gameplay Systems**: Animation state machine (`AnimationTree`), dialogue/quests/relationships, inventory/items, farming/gathering/fishing, cooking/crafting/shops, day-night cycle/weather, audio manager, full UI/HUD, offline multi-slot saves, and cherry blossom trees.

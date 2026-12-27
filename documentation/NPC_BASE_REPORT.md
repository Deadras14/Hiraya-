# HIRAYA: LIFE IN THE VILLAGE — NPC BASE REPORT

**Scenes**: `res://scenes/characters/npc/NPCBase.tscn`, `res://scenes/characters/npcs/FemaleNPC.tscn`, `res://scenes/characters/npcs/MaleNPC.tscn`  
**Scripts**: `res://scripts/characters/npc/npc_base.gd` (`NPCBase`), `res://scripts/core/interactable.gd` (`Interactable`)

## Implemented Features
- **Approved NPC Models**:
  - `FemaleNPC.tscn`: `anime-woman-character_rigged.glb` (`display_name = "Ate Clara"`, 23 bones).
  - `MaleNPC.tscn`: `anime-style-boy-character_rigged.glb` (`display_name = "Kuya Marco"`, 23 bones).
- **Reusable Foundation**: Capsule collision (`radius=0.35m, height=1.70m`), `CharacterAppearanceData` support, `get_skeleton()` / `get_animation_player()` hooks, and child `Interactable` (`Area3D`, `radius=1.6m`) verified in `npc_base_test.tscn`.
- **Scope Boundary**: No NPC schedules, dialogue, quests, or relationships implemented (Phase 5).

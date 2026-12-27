# HIRAYA: LIFE IN THE VILLAGE — CHARACTER SELECTION REPORT

**Scene**: `res://scenes/ui/CharacterSelection.tscn`  
**Preview Scene**: `res://tests/characters/character_selection_preview.tscn`  
**Script**: `res://scripts/characters/player/character_selection.gd` (`CharacterSelection`)

## Implemented Features
- **3D Live Previews**: Displays the actual rigged 3D `Main Female` (`anime-girl-in-casual-clothes_rigged.glb`) and `Main Male` (`anime-man-character_rigged.glb`) models side-by-side.
- **Selection & Persistence**: `Main Female` (recommended default) and `Main Male` buttons update selection state; `Confirm & Enter Village` saves `selected_character` to `user://player_selection.json` and transitions to `Village.tscn`.
- **Village Spawning**: `PlayerController._ready()` reads `CharacterSelection.load_selected_character()` and mounts the chosen model cleanly in `VisualRoot`.
- **4-Character Preview (`character_selection_preview.tscn`)**: Displays all 4 approved characters (`Main Female`, `Main Male`, `Female NPC`, `Male NPC`) side-by-side on a lit stage.

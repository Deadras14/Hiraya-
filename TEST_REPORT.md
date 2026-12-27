# HIRAYA: Test Report

| Test Suite | Result | Details |
|---|---|---|
| Godot 4.8 Headless Import | **PASS** | 292 steps imported cleanly (`--headless --import`) |
| Scene Loading (5 Core Scenes) | **PASS** | `splash_screen.tscn`, `main_menu.tscn`, `character_creation.tscn`, `player.tscn`, `village_world.tscn` |
| NPC Registry & 12 GLB Models | **PASS** | All 12 NPCs and their Broadside GLB models verified |
| VillageWorld Entity Spawn | **PASS** | 10 RestorableBuildings, 12 NPCs, 6 FarmPlots, 10 GatherNodes |
| Farming Full Cycle | **PASS** | Till -> Plant -> Water -> Grow across days -> Harvest |
| Cooking System | **PASS** | Warm Pandesal cooked from Flour + Sugar |
| Offline Save & Load | **PASS** | Slot 1 save/load round-trip with currency & world state verified |

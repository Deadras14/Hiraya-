# HIRAYA: LIFE IN THE VILLAGE — PROPOSED FOLDER STRUCTURE

## Design Principles
1. **Clean Separation**: Keep raw downloaded archives and unimported source files isolated from Godot's `res://` importer (using `.gdignore` in `source_archives/`).
2. **Modular Organization**: Group assets by domain (`characters`, `buildings`, `ui`, `audio`) and code by architectural layer (`autoload`, `systems`, `player`, `npcs`, `ui`, `data`).
3. **No Premature Moving**: Currently only `assets/` exists in `/Users/emerson/HIRAYA`. In Phase 1, raw archives will be moved/organized into `assets/source_archives/` (with `.gdignore`) and only curated, mobile-ready assets will be extracted into the target folders below.

## Proposed `res://` Structure

```text
res://
  project.godot
  icon.svg
  .gitignore
  addons/
    vrm/                        # Extracted from godot-vrm zip (Phase 1)
    Godot-MToon-Shader/         # Extracted from godot-vrm zip (Phase 1)
  assets/
    source_archives/            # Contains .gdignore; holds original .zip & raw .glb/.svg files
      .gdignore
      Hortus-Lyrae-Assets-02-Buildings-v1.0.zip
      KinemIQ_Free_Animations_CC0_GLB.zip
      VisualNovelDialogueGUI_PNG.zip
      VisualNovelDialogueGUI_SVG.zip
      godot-vrm-7a743c81571592e4d08b3f9995427dada787106b.zip
      Action_-_harvest.glb
    characters/                 # VRM / GLB player & NPC models
    animations/                 # Imported AnimationLibrary .res & retargeted GLBs
    buildings/                  # Curated village houses & shops from Hortus Lyrae
    environment/                # Ground, paths, bridges, water, sky
    vegetation/                 # Trees, bushes, crops, wild plants
    props/                      # Furniture, fences, crates, tools
    items/                      # 3D item pickups & 2D inventory icons
    textures/                   # Shared palettes, ground/UI textures
    materials/                  # MToon & mobile-optimized StandardMaterial3D .tres
    ui/                         # Extracted VisualNovelDialogueGUI PNGs & custom HUD sprites
      dialogue_gui/
    fonts/                      # .ttf / .otf UI fonts
    audio/
      bgm/
      sfx/
  scenes/
    boot/                       # Splash & main menu
    world/                      # Village world, interiors, lighting rigs
    characters/                 # Player.tscn, NPC.tscn
    farming/                    # FarmPlot.tscn, Crop.tscn
    props/                      # Interactable benches, stoves, gather nodes
    ui/                         # HUD, dialogue, inventory, shop, save/load screens
  scripts/
    autoload/                   # Global singletons (GameManager, SaveManager, etc.)
    core/                       # EventBus, StateMachine, Interactable base classes
    player/                     # PlayerController, CameraRig, CharacterCustomizer
    npcs/                       # NPCController, NPCSchedule, RelationshipSystem
    systems/                    # Farming, Gathering, Cooking, Crafting, Shop, Time, Weather
    ui/                         # HUD, VirtualJoystick, DialogueUI, Menus
    data/                       # Resource definitions (ItemData, CropData, QuestData, etc.)
  resources/                    # .tres data instances (items, crops, recipes, quests, NPCs)
  shaders/                      # Custom mobile-friendly shaders (water, wind, outlines)
  data/                         # JSON/CSV localization & dialogue tables
  tests/                        # Automated headless QA & unit test scenes/scripts
  documentation/                # Phase 0–11 architecture, audit, and QA reports
```

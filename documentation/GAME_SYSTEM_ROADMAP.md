# HIRAYA: LIFE IN THE VILLAGE — SYSTEM ROADMAP

Development strictly follows one phase at a time:

| Phase | Name | Key Deliverables |
|---|---|---|
| **0** | **Project Foundation & Audit** *(Current)* | Workspace audit, asset/license inventory, architecture, mobile specs, validation report, Phase 1 plan. |
| **1** | **Asset Integration & Pipeline** | Initialize `project.godot` (Godot 4.8 Mobile), `.gitignore`, `source_archives/.gdignore`, extract & install `godot-vrm` + `MToon`, curate & import Hortus Lyrae buildings/paths, KinemIQ animations, and UI PNGs; verify import & bone retargeting. |
| **2** | **Complete Village Environment** | Build `village_world.tscn` terrain, river/bridge, modular paths, placed buildings, lighting, day/night sky, weather, and mobile occlusion/LODs. |
| **3** | **Player & Character System** | `CharacterBody3D` player, camera rig, touch virtual joystick, character customization & wardrobe, `Interactable` detection. |
| **4** | **Animation System** | `AnimationTree` state machine, retargeted KinemIQ locomotion + `Action_-_harvest.glb` (once license verified), facial expressions/blinking. |
| **5** | **Story & NPC Systems** | NPCs, daily schedules, friendship/gifting, branching dialogue UI (`VisualNovelDialogueGUI`), quest tracker, and main story chapters. |
| **6** | **Farming & Gathering** | Farm plots, tilling/planting/watering/harvesting, multi-day crop growth, wild gather nodes, and inventory integration. |
| **7** | **Cooking, Crafting & Businesses** | Recipe system, cooking/crafting stations, village shops, economy, and restorable building upgrades. |
| **8** | **Premium UI & UX** | Splash, main menu, character creation, polished HUD, inventory/map/quest/settings overlays, safe-area & tablet/phone scaling. |
| **9** | **Offline Save & Persistence** | 3-slot atomic JSON save/load, `.bak` recovery, settings persistence, and save migration tests. |
| **10** | **Android & iOS Optimization** | Texture/mesh profiling, draw-call batching, spring-bone/shader LODs, battery/thermal testing, export presets. |
| **11** | **Complete QA & Release Preparation** | Full automated + manual QA pass, license compliance sign-off, store metadata, and release builds. |

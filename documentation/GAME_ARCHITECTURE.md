# HIRAYA: LIFE IN THE VILLAGE — GAME ARCHITECTURE

## 1. Architectural Principles
- **Modular GDScript**: Strict separation between data (`Resource` subclasses), global state (`autoload/`), world entities (`scenes/` + component scripts), and presentation (`ui/`).
- **Signal-Driven Decoupling**: Systems communicate via typed signals (e.g., `TimeManager.day_changed`, `InventoryManager.inventory_updated`, `QuestManager.quest_progressed`) rather than tight node path lookups.
- **Mobile-First Performance**: Minimal `_process()` polling, object pooling where appropriate, LODs/culling, and low draw-call UI.
- **Offline-First Persistence**: All state serializes cleanly to versioned JSON with atomic `.tmp` -> `.bak` -> `.json` writes.

## 2. Core Autoload Singletons (`scripts/autoload/`)
1. `GameManager`: Game state machine (`BOOT`, `MENU`, `PLAYING`, `DIALOGUE`, `PAUSED`), scene transitions, active save slot.
2. `SaveManager`: 3-slot atomic JSON save/load, schema versioning, `.bak` fallback recovery, auto-save triggers (sleep/scene change).
3. `TimeManager`: In-game clock (minutes, hours, day, season), day/night lighting curve signals, sleep/day-advance hooks.
4. `WeatherManager` (or integrated in `WorldEnvironmentController`): Sunny, overcast, rainy states; notifies farming (auto-water on rain) and audio/VFX.
5. `InventoryManager`: Item stacks, capacity, add/remove/has_item, toolbelt/hotbar selection.
6. `QuestManager`: Active/completed quests, objective tracking, story chapter progression.
7. `DialogueManager`: Dialogue graph/table runner, branching choices, portrait/camera cues, relationship/quest triggers.
8. `RelationshipManager` (or `NPCManager`): Friendship points/hearts, daily gift tracking, NPC schedule registry.
9. `AudioManager`: Pooled SFX players, crossfading BGM player, mute/volume settings.
10. `UIManager`: Stack-based modal overlay management, HUD visibility, input lock coordination.

## 3. Gameplay Systems Design
- **Player Controller (`scripts/player/`)**: `CharacterBody3D` with camera-relative movement, sprint, interact raycast/area (`Interactable` interface), and mobile virtual joystick + action buttons.
- **Character Customization**: VRM/modular mesh attachment (`Skeleton3D` + `BoneAttachment3D` for hair/hats/accessories) and MToon/StandardMaterial3D color parameters stored in `PlayerAppearanceData`.
- **NPC System (`scripts/npcs/`)**: Schedule-driven waypoints (`NPCScheduleEntry`), simple `NavigationAgent3D` or waypoint interpolation, `Interactable` talk/gift prompts.
- **Farming (`scripts/systems/farming/`)**: `FarmPlot` state machine (`UNTILLED`, `TILLED`, `WATERED`, `GROWING`, `HARVESTABLE`) driven by `CropData` resources and `TimeManager.day_changed`.
- **Cooking, Crafting & Businesses**: Data-driven `RecipeData` (`inputs`, `outputs`, `station_type`, `unlock_condition`) and `ShopData` / `RestorableBuilding` upgrade tiers (`lv1`–`lv3`).
- **Mobile Controls**: Responsive `Control` anchors, `HirayaVirtualJoystick` (touch drag), context-sensitive `Interact` button, and optional tap-to-interact.

## 4. Coding & Quality Standards
- **Naming**: `PascalCase` for `class_name` and scene root nodes; `snake_case` for files, folders, functions, and variables; `UPPER_SNAKE_CASE` for constants.
- **Error Handling**: Validate `ResourceLoader.exists()` before loading, use `@export` typed references, log structured warnings via `push_warning()` / `push_error()`, never fail silently on save/load.
- **Testing**: Headless Godot test scenes in `tests/` verifying scene instantiation, save/load round-trips, farming/cooking state transitions, and script parsing.

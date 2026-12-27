# HIRAYA: Technical Architecture

## Overview
HIRAYA is built on Godot 4.8 (Mobile Renderer) with a modular, signal-driven GDScript architecture. All gameplay systems share unified `GameManager`, `InventoryManager`, `QuestManager`, `TimeManager`, and `SaveManager` autoload singletons.

## Core Autoload Singletons (`res://scripts/autoload/`)
1. **GameManager**: Global game state (title, character creation, playing, dialogue, paused), player profile & appearance data, currency (Pesos / `PHP` in-game gold coins), chapter unlocks, building upgrade tiers, and scene transitions.
2. **TimeManager**: Day/season/time-of-day cycle (Dawn, Morning, Afternoon, Golden Hour, Evening, Night), lighting interpolation, and NPC schedule triggers.
3. **InventoryManager**: Unified item registry (seeds, crops, gathered materials, ingredients, cooked dishes, crafted furniture, tools, outfits, gifts), stackable slots, and item lookup.
4. **QuestManager**: Story chapters (8 chapters of *Grandma's Last Letter*), main objectives, side quests, NPC personal quests, and objective tracking via signals.
5. **DialogueManager**: Data-driven branching conversation runner (`res://resources/dialogue/*.json`), English & Filipino localization, relationship-aware and quest-aware conditions, and 3D cinematic camera/animation cues.
6. **SaveManager**: Offline JSON/ConfigFile persistence with 3 manual slots + autosave, schema versioning (`save_version = 1`), atomic write + `.bak` corruption recovery.
7. **AudioManager**: Procedural/streamed cozy BGM and SFX bus management with mobile mute/volume controls.
8. **LocalizationManager**: Runtime `en` (English) and `fil` (Filipino) string lookup and dialogue switching.
9. **MonetizationManager**: Offline-first entitlement state (Chapter 1 Free + Full Game Unlock + optional expansion packs) with platform billing adapter hooks (Google Play Billing / Apple StoreKit) and purchase restoration.

## Scene & System Boundaries
- **Player & Customization**: `PlayerController` (`CharacterBody3D`) with camera-relative movement, virtual joystick + keyboard support, procedural/skeleton-attached wardrobe & material tinting, and `AnimationPlayer` / procedural animation fallback.
- **NPCs**: `NPCController` (`CharacterBody3D`) driven by `NPCData` resources (name, role, personality, schedule waypoints, friendship points, favorite gifts, personal quest ID).
- **World & Buildings**: `VillageWorld` (`Node3D`) hosting `village_meadow.glb`, modular `Hortus-Lyrae` buildings with dynamic `lv1`–`lv5` upgrade swapping, interactive doorways/stations, `toon_trees_lite` with `toon_wind`, river + bridges, and farm plots.
- **Gameplay Stations**: Farming plots (`FarmPlot`), Gathering nodes (`GatherNode`), Cooking station (`CookingSystem`), Crafting bench (`CraftingSystem`), Village Businesses (`BusinessManager` for Bakery, Carinderia, Sari-Sari Store, Flower Shop, Marketplace), and Home/Building Renovation (`BuildingManager`).

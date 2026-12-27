# HIRAYA: LIFE IN THE VILLAGE — ASSET INVENTORY (PHASE 1)

**Audit Date:** 2026-12-27  
**Inspected Directory:** `/Users/emerson/HIRAYA/assets/` (`1,038` non-`.import`/`.uid` files total: `886` PNG, `90` GLB, `38` JPG, `10` `.translation`, `9` ZIP, `2` TXT, `1` MD, `1` CSV, `1` `.gdignore`)

---

## 1. Complete Asset Classification & Inventory

| Category | Asset / Package | Format & Count | Location | Skeleton / Anims | License | Godot 4.8 Status | Intended Use in Hiraya |
|---|---|---|---|---|---|---|---|
| **1. Buildings & Architecture** | Hortus Lyrae Buildings (`village/`) | GLB + PNG/JPG (`693` files in `village/`, `399` total GLBs in `INVENTORY.csv`) | `res://assets/buildings/hortus_lyrae/village/` | 0 rigged, 0 anims | **CC0 1.0** (Motouchi Entertainment) | **Imported & Integrated** (15 building scenes in `scenes/environment/buildings/`) | Residential houses, shops, bakery, courier, barn, windmill, landmarks |
| **2. Environment & Landscape** | Hortus Lyrae `village_ground/`, `planet_ruins/`, `small_ruins/` | GLB + textures (`2` in `village_ground/`, `22` in `planet_ruins/`, `1` in `small_ruins/`) | `res://assets/buildings/hortus_lyrae/` | 0 rigged, 0 anims | **CC0 1.0** | **Imported** (available for reuse) | Meadow ground, atmospheric village ruins |
| **2. Environment & Landscape** | SceneForge Japanese Village Nature Free Sample | ZIP (`15` files) + extracted `3` GLBs (`SM_Wafu_Sakura_Bloom_01.glb`, `SM_Wafu_MossRock_M_01.glb`, `SM_Wafu_Mod_Stream_Straight_01.glb`), `Palette_Wafu.png` | `res://assets/environment/japanese_village_nature/` (ZIP preserved in `assets/`) | Static + `-convcolonly` collision | **SceneForge Standard License v1.0** | **Imported & Integrated** (added to `asset_showcase.tscn`) | Sakura tree, mossy rock, modular stream |
| **3. Trees, Flowers & Vegetation** | Procedural/Custom Vegetation Scenes | `.tscn` (`StylizedTree`, `StylizedPine`, `FlowerCluster`) | `res://scenes/environment/vegetation/` | Static | Project-authored | **Integrated** | Village trees, pines, flower clusters |
| **4. Paths, Roads, Bridges & Props** | Hortus Lyrae `bridges/` (`16`) & `paths_and_floors/` (`72`) + Props | GLB + `.tscn` (`BridgeStoneStreet2`, `FloorFlagstone4x4`, `FloorBrickwork4x4`, `PathStoneStraight`, `StreetLamp`, `VillageBench`, `TimberFence`, `NoticeBoard`, `FarmSoilBed`, `RockFormation`) | `res://assets/buildings/hortus_lyrae/` & `res://scenes/environment/` | Static + `StaticBody3D` | **CC0 1.0** / Project-authored | **Imported & Integrated** | Stone arch bridges, flagstone/brick paths, street furniture |
| **5. Player Characters** | Mint Approved Female & Male (`anime-girl-in-casual-clothes_rigged.glb`, `anime-man-character_rigged.glb`) + unrigged sources | GLB + diffuse/normal/ORM JPG (`16` files in `player/`, plus duplicate raw copies at `assets/`) | `res://assets/characters/player/{female,male}/` | `Skeleton3D` (**23 bones**) | **Mint.gg** (Owner-approved; verify commercial terms) | **Imported & Integrated** (`FemalePlayer.tscn`, `MalePlayer.tscn`, `Player.tscn`) | Playable protagonist models |
| **6. NPC Characters** | Mint Approved Female & Male (`anime-woman-character_rigged.glb`, `anime-style-boy-character_rigged.glb`) + unrigged sources | GLB + diffuse/normal/ORM JPG (`16` files in `npcs/`, plus duplicate raw copies at `assets/`) | `res://assets/characters/npcs/{female,male}/` | `Skeleton3D` (**23 bones**) | **Mint.gg** (Owner-approved; verify commercial terms) | **Imported & Integrated** (`FemaleNPC.tscn`, `MaleNPC.tscn`, `NPCBase.tscn`) | Villager NPCs |
| **7. Character Animations** | KinemIQ Free Animations CC0 (`KinemIQ_Free_Animations_CC0_GLB.zip` + extracted `35` GLBs + `KinemIQ_Mannequin.glb`) | GLB (66-bone Quaternius rig, 30 fps) | `res://assets/animations/kinemiq/` | `AnimationPlayer` | **CC0 1.0** | **Imported & Tested** (20–23 tracks map to 23-bone Mint rigs; `pelvis` bind offset noted) | Idle, walk, run, jump, sit, interact, dance |
| **8. Farming & Harvesting** | `Action_-_harvest.glb` | GLB (`1` animation, 66-joint Verge3D export) | `res://assets/animations/harvest/Action_-_harvest.glb` (duplicate in `assets/` & `source_archives/`) | `AnimationPlayer` (**23** tracks map to Mint rigs) | **UNKNOWN** (no license metadata) | **Imported & Tested** (release-blocked pending license) | Crop harvesting animation |
| **9. Fishing & Aquatic** | `cozy_water.gdshader` + `SM_Wafu_Mod_Stream_Straight_01.glb` | `.gdshader` + GLB | `res://shaders/cozy_water.gdshader` & `assets/environment/japanese_village_nature/` | N/A | Project-authored / SceneForge | **Integrated** | Village river & stream |
| **10–12. Cooking/Food, Interior Furniture, Pets/Animals** | *None present in `assets/`* | 0 | — | — | — | **Missing** | Needed in later phases |
| **13–14. UI & Dialogue Graphics** | `VisualNovelDialogueGUI_PNG.zip` (`102` PNGs) & `VisualNovelDialogueGUI_SVG.zip` (`102` SVGs) + `hiraya_theme.tres` | PNG extracted (`102` in `assets/ui/dialogue/`), SVG preserved in ZIP | `res://assets/ui/dialogue/` & `res://resources/ui/hiraya_theme.tres` | N/A | **UNKNOWN** for DialogueGUI; Project-authored for `hiraya_theme.tres` | **Imported & Integrated** (PNG chosen over SVG for mobile) | Dialogue boxes, buttons, Cream/Sage/Wood/Gold UI theme |
| **15. Audio & SFX** | *None present in `assets/`* | 0 | — | — | — | **Missing** | Cozy BGM & SFX needed in later phases |
| **16. Addons & Source Archives** | `godot-vrm` (`addons/vrm/`, `addons/Godot-MToon-Shader/`) + `source_archives/` | Addon + `.zip` archives | `res://addons/` & `res://assets/source_archives/` (`.gdignore`) | VRM 0.0/1.0 + MToon | **MIT** (`godot-vrm`); `vrm_samples/` excluded | **Installed** (`Godot-MToon-Shader` enabled) | Anime MToon shading & optional VRM support |

---

## 2. Duplicate, Unused & Missing Files Summary

- **Duplicate Raw Files (Preserved per Strict Rules):**
  - Root `assets/` still holds raw copies of `anime-*-main.glb` (+ textures), `Action_-_harvest.glb`, and the `.zip` archives alongside `assets/characters/`, `assets/animations/`, and `assets/source_archives/`. Kept untouched per preservation rules.
  - `assets/buildings/hortus_lyrae/` contains `693` files in `village/` (many unused building variants/tiers available for future village restoration upgrades).
- **Incompatible / Excluded from Production:**
  - `KinemIQ` combat/zombie animations (`Sword_slash`, `Idle_zombie`, `Death_fall_backwards`, etc.) — retained in `assets/animations/kinemiq/other/`, excluded from cozy gameplay.
  - `godot-vrm/vrm_samples/` — excluded due to restricted sample licenses.
- **Missing Categories:** Interior furniture, cooking/food models & 2D icons, multi-stage crop meshes, pets/animals, OFL UI fonts, and BGM/SFX audio.

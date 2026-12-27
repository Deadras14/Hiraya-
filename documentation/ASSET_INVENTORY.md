# HIRAYA: LIFE IN THE VILLAGE — ASSET INVENTORY

**Audit Date**: 2026-12-27  
**Inspected Directory**: `/Users/emerson/HIRAYA/assets/`

> [!NOTE]
> All 6 files listed below are raw, unextracted source assets currently residing in `/Users/emerson/HIRAYA/assets/`. None are imported into an active Godot project yet because `project.godot` is not present in the working directory.

## 1. Top-Level Asset Summary

| # | Filename | File Type | File Size | Asset Category | Source Archive | License Status | Import Status | Godot 4.8 Compatibility |
|---|---|---|---:|---|---|---|---|---|
| 1 | `Hortus-Lyrae-Assets-02-Buildings-v1.0.zip` | ZIP Archive (399 GLBs + docs) | 631 MB (661,xxx,xxx B; 861,632 KB uncompressed GLBs) | Buildings, Paths, Floors, Bridges, Ruins, Terrain | Motouchi Entertainment (Hortus Lyrae) | **Verified: CC0 1.0** | Not extracted / Not imported | Compatible (glTF 2.0 / GLB; mobile decimation/LOD recommended for 57k-tri outliers) |
| 2 | `KinemIQ_Free_Animations_CC0_GLB.zip` | ZIP Archive (36 GLBs + README) | 2.1 MB (4,704,615 B uncompressed) | Character Animations + Mannequin Rig | KinemIQ / Quaternius Universal Animation Library | **Verified: CC0 1.0** | Not extracted / Not imported | Compatible (glTF 2.0 / GLB, 66-bone humanoid skeleton, 30 fps) |
| 3 | `Action_-_harvest.glb` | GLB (glTF 2.0) | 2.4 MB (2,564,592 B) | Character Animation (Harvesting) | Standalone GLB (Verge3D export; 66-bone mannequin rig) | **Unverified / Unknown** | Not imported | Compatible (glTF 2.0, 72 nodes, 2 skins x 66 joints, 1 anim `Action_-_harvest`) |
| 4 | `godot-vrm-7a743c81571592e4d08b3f9995427dada787106b.zip` | ZIP Archive (Godot Addon) | 5.1 MB | Godot Plugin (`vrm` + `Godot-MToon-Shader`) | V-Sekai / godot-vrm | **Verified: MIT** (addons); sample VRM models have separate licenses | Not extracted / Not installed | Compatible with Godot 4.0+ (note `SkeletonModifier3D` behavior in 4.3+) |
| 5 | `VisualNovelDialogueGUI_PNG.zip` | ZIP Archive (102 PNGs) | 465 KB (506,487 B uncompressed) | UI Graphics (Dialogue Boxes, Nameboxes, Buttons, Status Boxes) | Unknown (no README/license in zip) | **Unverified / Unknown** | Not extracted / Not imported | Compatible (standard PNGs; ready for 9-slice `NinePatchRect` / `StyleBoxTexture`) |
| 6 | `VisualNovelDialogueGUI_SVG.zip` | ZIP Archive (102 SVGs) | 947 KB | UI Vector Source Graphics | Unknown (no README/license in zip) | **Unverified / Unknown** | Not extracted / Not imported | Compatible (SVG source; prefer PNGs or rasterize at target DPI for mobile) |

---

## 2. Detailed Archive Breakdown

### 2.1 `Hortus-Lyrae-Assets-02-Buildings-v1.0.zip`
- **Documentation inside archive**: `LICENSE.txt`, `CREDITS.md`, `README.md`, `README.ja.md`, `README.ko.md`, `HOW_TO_USE_IN_UNITY.md`, `INVENTORY.csv`, `00_PLAY_THE_FREE_GAME.html`.
- **3D Models (399 GLBs per `INVENTORY.csv`)**:
  - `village/` (132 GLBs): Village houses, shops, roofs, walls, fences, market/building modules.
  - `village_ground/` (1 GLB): Village ground/meadow terrain mesh.
  - `paths_and_floors/` (69 GLBs): Modular stone/brick/flagstone floors, straight/corner/tee/cross/diagonal paths, and stone arch bridges (`alley`, `street`, `avenue` widths).
  - `small_ruins/` (147 GLBs): Modular ruin walls, pillars, arches, props.
  - `planet_ruins/` (25 GLBs): Large ruin structures.
  - `planet_ruins_ground/` (25 GLBs): Ruin ground tiles.
- **Technical Metrics from `INVENTORY.csv`**:
  - Max triangles in a single asset: **57,038**
  - Max texture resolution: **2048 px** (many path/floor tiles use 160 px textures)
  - Rigged models: **0**, Animations: **0**
- **Potential Use**: Core village buildings, modular stone/brick paths, stone arch bridges, village ground, and atmospheric ruins.
- **Known Problems**: 631 MB zip / 861 MB uncompressed is far too large to import wholesale for mobile; selective extraction and mesh/texture optimization are required in Phase 1.

### 2.2 `KinemIQ_Free_Animations_CC0_GLB.zip`
- **Root files**: `README.txt`, `KinemIQ_Mannequin.glb` (72 nodes, 3 skins of 66 joints, idle pose).
- **Animation GLBs (`GLB/`, 35 files, 30 fps, 66-bone Quaternius Universal skeleton)**:
  - **Locomotion**: `Idle_relaxed.glb`, `Idle_arms_folded_waiting.glb`, `Idle_crouching.glb`, `Idle_sitting.glb`, `Idle_talking.glb`, `Walk_forwards.glb`, `Walk_carrying.glb`, `Walk_crouched_forwards.glb`, `Walk_formal.glb`, `Run_jog_forwards.glb`, `Run_sprint.glb`, `Jump_take_off.glb`, `Jump_in_the_air.glb`, `Jump_landing.glb`, `Move_climb_up_1_m.glb`, `Move_get_up_from_the_ground.glb`, `Dodge_roll.glb`.
  - **Life-Sim / Cozy Actions**: `Action_dance.glb`, `Action_interact.glb`, `Action_pick_up_from_a_table.glb`, `Action_sit_down.glb`, `Action_stand_up_from_sitting.glb`.
  - **Combat / Other (mostly unused for cozy sim)**: `Idle_with_a_sword.glb`, `Idle_zombie.glb`, `Walk_zombie_forwards.glb`, `Block_with_the_sword.glb`, `Sword_slash.glb`, `Punch_cross_right_2.glb`, `Punch_hook_right_2.glb`, `Punch_jab_left_2.glb`, `Hit_knockback.glb`, `Hit_to_the_chest.glb`, `Hit_to_the_head.glb`, `Death_fall_backwards.glb`, `Strike_zombie_scratch.glb`.
- **Potential Use**: Base humanoid locomotion (`Walk_forwards`, `Run_jog_forwards`, `Idle_relaxed`, `Idle_talking`, `Action_interact`, `Action_sit_down`, etc.) retargeted via Godot `SkeletonProfileHumanoid`.

### 2.3 `Action_-_harvest.glb`
- **Structure**: glTF 2.0 exported via `Verge3D`, 72 nodes, 2 meshes, 2 skins (66 joints each), materials `M_Main` & `M_Joints`, 0 embedded images, 1 animation (`Action_-_harvest`, 67 channels, 67 samplers).
- **Bone naming**: `head_leaf`, `Head`, `neck_01`, `index_04_leaf_l`, etc. (matches 66-bone Quaternius/KinemIQ style).
- **Potential Use**: Farming harvest animation.
- **Known Problems**: No license metadata or accompanying license file.

### 2.4 `godot-vrm-7a743c81571592e4d08b3f9995427dada787106b.zip`
- **Contents**: `addons/vrm/` (VRM 0.0 & 1.0 importer/exporter, spring bones, expressions, `SkeletonProfileHumanoid` retargeting) and `addons/Godot-MToon-Shader/` (cel-shaded anime MToon shader), plus `vrm_samples/` and `project.godot`.
- **Potential Use**: Importing anime-style `.vrm` characters and rendering them with MToon cel-shading.
- **Known Problems**: `README.md` notes `VRMC_node_constraint` has known issues when combined with retargeting, `VRMC_springBone` needs optimization (important on mobile), and Godot 4.3+ changed `SkeletonModifier3D` behavior (`update_secondary_fixed` no longer supported).

### 2.5 `VisualNovelDialogueGUI_PNG.zip` & `VisualNovelDialogueGUI_SVG.zip`
- **Contents**: 102 UI assets each (light/dark themes, 7 color variants: blue, green, orange, pink, purple, red, yellow) covering `dialoguebox`, `dialoguebox_2`, `textbox`, `namebox`, `statusbox`, `choice` (idle/hover/disabled), and action buttons (`continue`, `history`, `load`, `options`, `save`, `skip` in idle/hover).
- **Potential Use**: Dialogue UI, choice buttons, status panels, and menu buttons.
- **Known Problems**: No license file inside either archive.

---

## 3. Missing Asset Categories (Required for Full Game)
The current `assets/` directory does **not** yet contain:
- **Anime Character Models (`.vrm` / `.glb`)** for the Player and NPCs (only `KinemIQ_Mannequin.glb` is present).
- **Clothing & Hairstyles** (modular or VRM-based).
- **Trees, Crops, Flowers, & Vegetation** (no `toon_trees_lite`, no crop growth stages, no wild plants).
- **Interior Furniture & Kitchen/Craft Props** (tables, beds, stoves, crafting benches, market stalls).
- **Food, Crop, & Item Icons** (2D inventory icons).
- **Fonts** (no `.ttf`/`.otf` fonts in `assets/`).
- **Audio** (no BGM music tracks or SFX).

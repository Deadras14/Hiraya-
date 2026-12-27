# HIRAYA: LIFE IN THE VILLAGE — BUILDING CATALOG

**Source Archive**: `Hortus-Lyrae-Assets-02-Buildings-v1.0.zip` (CC0 1.0, Motouchi Entertainment)  
**Total Archive Inventory**: **399 GLB models** (861,632 KB uncompressed; documented in `res://assets/buildings/hortus_lyrae/INVENTORY.csv`).

## 1. Full Archive Category Breakdown (`INVENTORY.csv`)
- `village/` — **132 GLBs**: 26+ building families (`amberworks`, `barn`, `beacon`, `boiler`, `condenser`, `courier`, `curio`, `depot`, `dock`, `farm`, etc.), each spanning `lv1`–`lv5`.
- `village_ground/` — **1 GLB**: `village_meadow.glb` (village base terrain).
- `paths_and_floors/` — **69 GLBs**: Modular `path_arch_*` (alley/street/avenue straight, corner, tee, cross, diagonal, end), `floor_brickwork_*`, `floor_flagstone_*`, and 6 `bridge_stone_*` spans.
- `small_ruins/` — **147 GLBs**: Ruin arches, pillars, walls, props.
- `planet_ruins/` — **25 GLBs**: Large ruin structures.
- `planet_ruins_ground/` — **25 GLBs**: Ruin ground tiles.

## 2. Curated Phase 1 Extracted & Imported Subset (`res://assets/buildings/hortus_lyrae/`)
To keep mobile import cache and build size lean, **21 representative GLBs** were extracted and imported:
- **Village Buildings (`village/`)**:
  - `amberworks_lv1__sunlit_hearth.glb` (10,258 tris, 768px)
  - `barn_lv1__thatched_barn.glb` (7,652 tris, 160px)
  - `beacon_lv1__beaconfire_watchtower.glb` (6,028 tris, 160px)
  - `condenser_lv1__mist_catcher_hut.glb` (6,630 tris, 160px)
  - `courier_lv1__couriers_post.glb` (8,714 tris, 256px)
  - `curio_lv1__wanderers_general_store.glb` (8,506 tris, 160px)
  - `depot_lv1__porters_warehouse.glb` (9,406 tris, 160px)
  - `dock_lv2__watergathering_windmill.glb` (13,312 tris, 768px)
  - `farm_lv1__seedling_bed.glb` (16,858 tris, 160px)
  - `farm_lv2__latticed_glass_nursery.glb` (15,226 tris, 160px)
- **Bridges (`bridges/`)**: `bridge_stone_alley_2.glb`, `bridge_stone_street_2.glb`, `bridge_stone_avenue_2.glb` (1,656–1,720 tris, 160px).
- **Paths & Floors (`paths_and_floors/`)**: `floor_brickwork_2x2.glb`, `floor_flagstone_2x2.glb`, `path_arch_street_straight.glb`, `path_arch_street_corner.glb`, `path_arch_street_tee.glb`, `path_arch_street_cross.glb` (48–2,640 tris, 160px).
- **Ground & Ruins**: `village_ground/village_meadow.glb`, plus 1 `small_ruins/` sample and 1 `planet_ruins/` sample.

## 3. Reusable Godot Scenes Created (`res://scenes/assets/buildings/`)
- `building_curio_lv1.tscn`
- `building_barn_lv1.tscn`
- `building_farm_lv1.tscn`
- `bridge_stone_street_2.tscn`

Each wraps the imported GLB with a `StaticBody3D` + `CollisionShape3D` for player collision and navigation baking in Phase 2.

# HIRAYA: LIFE IN THE VILLAGE — ENVIRONMENT ASSET USAGE

## 1. Hortus Lyrae CC0 3D Models (`res://assets/buildings/hortus_lyrae/`)
All Hortus Lyrae buildings, bridges, paths, and plaza floors were measured via AABB and scaled uniformly by **`4.0×`** to match human character scale (`~1.7m–1.8m` player height).

- **Buildings (`res://scenes/environment/buildings/`, 15 reusable scenes)**:
  - `BuildingBeaconLandmark.tscn` (`beacon_lv1__beaconfire_watchtower.glb`, 6,028 tris)
  - `BuildingHallWatchtower.tscn` (`hall_lv1__starwatch_post.glb`, 5,001 tris)
  - `BuildingCourierPost.tscn` (`courier_lv1__couriers_post.glb`, 8,714 tris)
  - `BuildingLodgeHouse.tscn` (`lodge_lv1__travelers_log_cabin.glb`, 6,862 tris)
  - `BuildingRowhomeHouse.tscn` (`rowhome_lv1__artisans_lodgings.glb`, 10,674 tris)
  - `BuildingHerbHouse.tscn` (`house_lv1__herb_drying_rack.glb`, 16,622 tris)
  - `BuildingTerraceHouse.tscn` (`terrace_lv1__field_keepers_thatched_hut.glb`, 18,262 tris)
  - `BuildingAmberworksBakery.tscn` (`amberworks_lv1__sunlit_hearth.glb`, 10,258 tris)
  - `BuildingKitchenRestaurant.tscn` (`kitchen_lv1__hearth_distilling_shed.glb`, 22,395 tris)
  - `BuildingCurioGeneralStore.tscn` (`curio_lv1__wanderers_general_store.glb`, 8,506 tris)
  - `BuildingDepotGrocery.tscn` (`depot_lv1__porters_warehouse.glb`, 9,406 tris)
  - `BuildingFlowerShop.tscn` (`farm_lv2__latticed_glass_nursery.glb`, 15,226 tris)
  - `BuildingBarn.tscn` (`barn_lv1__thatched_barn.glb`, 7,652 tris)
  - `BuildingFarmShed.tscn` (`farm_lv1__seedling_bed.glb`, 16,858 tris)
  - `BuildingWindmill.tscn` (`dock_lv2__watergathering_windmill.glb`, 13,312 tris)
- **Bridges & Paths**: `BridgeStoneStreet2.tscn` (`bridge_stone_street_2.glb`, 1,656 tris), `FloorFlagstone4x4.tscn` (`192 tris`), `FloorBrickwork4x4.tscn` (`640 tris`), `PathStoneStraight.tscn` (`368 tris`), `pier_board_street.glb` (`832 tris`).

## 2. Modular Stylized Godot Props & Vegetation (Created for Missing Asset Categories)
Because Phase 1 confirmed no tree, flower, bench, fence, lamp, or water assets existed in the supplied archives, cohesive low-poly stylized scenes were created:
- **Vegetation (`res://scenes/environment/vegetation/`)**: `StylizedTree.tscn`, `StylizedPine.tscn`, `FlowerCluster.tscn`.
- **Props (`res://scenes/environment/props/`)**: `VillageBench.tscn`, `NoticeBoard.tscn`, `StreetLamp.tscn`, `TimberFence.tscn`, `FarmSoilBed.tscn`, `RockFormation.tscn`.
- **Water Shader (`res://shaders/cozy_water.gdshader`)**: Lightweight animated dual-ripple spatial shader on `RiverWater` (`PlaneMesh`).

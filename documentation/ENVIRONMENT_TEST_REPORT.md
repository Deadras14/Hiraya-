# HIRAYA: LIFE IN THE VILLAGE — ENVIRONMENT TEST REPORT

**Test Suite**: `res://tests/environment/run_village_tests.tscn`  
**Godot Version**: `4.8.stable.official.6b1d9928d`  
**Renderers Tested**: Headless (`Dummy`) & `Metal 4.0 - Forward Mobile`

## 1. Automated Test Results

| Check | Result | Details |
|---|---|---|
| `Village.tscn` Loads | **PASS** | Loaded cleanly with 0 script/scene errors |
| All 6 Districts Present | **PASS** | `VillageCenter`, `ResidentialDistrict`, `CommercialDistrict`, `FarmingDistrict`, `NatureDistrict`, `CommunityPark` |
| Main Bridge Crossing (`Z = 0`) | **PASS** | `CharacterBody3D` probe walked from `X=12` to `X=33.14, Y=0.00` |
| North Bridge Crossing (`Z = -26`) | **PASS** | `CharacterBody3D` probe walked from `X=12` to `X=33.14, Y=0.00` |
| Riverbank Boundary (`Z = 10`) | **PASS** | Probe stopped cleanly at `X=14.85` before river |
| Solid Building Collision | **PASS** | Probe stopped cleanly at `Z=-2.00` against `LandmarkBellTower` |

## 2. Visual Inspection (8 Required Screenshots in `documentation/screenshots/phase2/`)
All 8 screenshots were captured via `Metal 4.0 - Forward Mobile` and visually inspected:
1. `01_full_village_overview.png` — Connected districts, river, bridges, and paths verified.
2. `02_village_center.png` — Plaza, bell tower, hall, courier post, notice board, benches, lamps verified.
3. `03_residential_district.png` — 4 houses, fences, street lamps, and gardens verified.
4. `04_commercial_district.png` — Bakery, Restaurant, General Store, Grocery Store, Flower Shop around brickwork plaza verified.
5. `05_farming_district.png` — Barn, shed, windmill, 6 soil beds, and fences verified.
6. `06_river_and_bridges.png` — Animated water, 2 stone arch bridges, and boardwalk pier verified.
7. `07_nature_and_forest_entrance.png` — East bank path, viewpoint bench, rocks, trees, pines, and flowers verified.
8. `08_community_park.png` — Open festival plaza, benches, lamps, flowers, and trees verified.

# HIRAYA: Asset Usage Map

Maps extracted assets directly to gameplay systems, scenes, and characters in **HIRAYA: LIFE IN THE VILLAGE**.

## 1. Player & Character Creation (`free-3d-anime-characters-glb.zip`)
All characters share a compatible 67-bone humanoid skeleton and 17 facial blendshape expressions, enabling unified animation retargeting and wardrobe/material customization.
- **Player Presets (Gender-Neutral Selection)**:
  - `Massi-Broadside-1589.glb` (Blue hair, t-shirt)
  - `Ximena-Broadside-5392.glb` (Blue hair, hoodie)
  - `Cranberry-Broadside-2271.glb` (Blonde hair, hoodie)
  - `Olim-Broadside-234.glb` (Green hair, t-shirt)
  - `Feiddy-Broadside-1444.glb` (Pink hair, hoodie)
  - `Virgil-Broadside-43.glb` (Blue hair, t-shirt)

## 2. Twelve Major NPCs (`free-3d-anime-characters-glb.zip`)
| NPC Name | Role in San Isidro (Barangay Hiraya) | Character Model | Workplace Building (`Hortus-Lyrae`) |
|---|---|---|---|
| **Lola Elena** *(flashback/spirit/mentor)* / **Tita Marisol** | Village Elder & Grandma's Best Friend | `Mirror-Broadside-681.glb` | `house_lv1__herb_drying_rack.glb` -> `lv3` |
| **Kuya Mateo** | Carpenter & Builder | `Trey-Broadside-7160.glb` | `sawmill_lv1__sawyers_shelter.glb` -> `lv3` |
| **Ate Clara** | Baker (Panaderia Hiraya) | `Neve-Broadside-1833.glb` | `kitchen_lv1__hearth_distilling_shed.glb` -> `lv3` |
| **Mang Tomas** | Fisherman & Dockmaster | `Torm-Broadside-223.glb` | `hatchery_lv1__reed_hatching_hut.glb` -> `lv3` |
| **Sari** | Florist & Herbalist | `Perseus-Broadside-3016.glb` | `herbarium_lv1__seed_records_hut.glb` -> `lv3` |
| **Chef Marco** | Carinderia / Restaurant Owner | `Slicks-Broadside-4778.glb` | `amberworks_lv1__sunlit_hearth.glb` -> `lv3` |
| **Aling Rosa** | Sari-Sari & Grocery Storekeeper | `Dashiell-Broadside-6947.glb` | `curio_lv1__wanderers_general_store.glb` -> `lv3` |
| **Bastian** | Blacksmith & Toolmaker | `Xenom-Broadside-1194.glb` | `boiler_lv1__earthen_charcoal_kiln.glb` -> `lv3` |
| **Lia** | Courier & Postmistress | `Bilge-Broadside-6878.glb` | `courier_lv1__couriers_post.glb` -> `lv3` |
| **Padre Andres / Mang Julio** | Town Historian & Observatory Keeper | `Cue-Broadside-5730.glb` | `observatory_lv1__starreaders_hut.glb` -> `lv3` |
| **Maya** | Young Farmer & Seed Keeper | `Rails-Broadside-1852.glb` | `farm_lv1__seedling_bed.glb` -> `lv3` |
| **Kiko** | Marketplace & Festival Coordinator | `Fleet-Broadside-5998.glb` | `hall_lv1__starwatch_post.glb` -> `lv3` |

## 3. Player Homestead & Village Architecture (`Hortus-Lyrae`)
- **Player Farmhouse (Grandma's Inherited Property)**: `lodge_lv1__travelers_log_cabin.glb` -> upgrades to `lodge_lv2__timberframed_inn.glb` -> `lodge_lv3`
- **Player Barn**: `barn_lv1__thatched_barn.glb` -> `barn_lv2__timberframed_hay_barn.glb` -> `barn_lv3`
- **Roads, Plazas & Bridges**:
  - `paths_and_floors/path_arch_street_*.glb` (village main streets)
  - `paths_and_floors/path_board_alley_*.glb` (farm & riverside boardwalks)
  - `paths_and_floors/bridge_stone_street_2.glb` (river crossing)
  - `paths_and_floors/floor_flagstone_4x4.glb` & `floor_brickwork_4x4.glb` (town plaza)
- **Terrain & Vegetation**:
  - `village_ground/village_meadow.glb` (base village ground)
  - `toon_trees_lite/trees/oak.tscn` & `sakura.tscn` (adapted as tropical/provincial mango, narra, and banaba/cherry-blossom trees with `toon_wind`).

## 4. Cinematic Dialogue & UI (`VisualNovelDialogueGUI_PNG.zip`)
- `dialoguebox_light_2.png` / `dialoguebox_light.png` -> Parchment-style cinematic dialogue box
- `namebox_2.png` -> Speaker name plate
- `choice_light_idle.png` / `choice_light_hover.png` -> Branching dialogue choice buttons
- `btn_light_continue_*`, `btn_light_skip_*`, `btn_light_history_*`, `btn_light_save_*`, `btn_light_load_*`, `btn_light_options_*` -> Dialogue & menu controls

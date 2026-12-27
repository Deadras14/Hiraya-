# HIRAYA: LIFE IN THE VILLAGE — VRM ADDON COMPATIBILITY

**Package**: `godot-vrm-7a743c81571592e4d08b3f9995427dada787106b.zip` (Nov 2024, MIT License)  
**Target Engine**: Godot Engine `4.8.stable.official.6b1d9928d`

## 1. Archive Contents
- `addons/vrm/`: VRM 0.0 / 1.0 importer & exporter (`import_vrm.gd`, `vrm_extension.gd`, `VRMC_springBone`, `VRMC_node_constraint`, `VRMC_vrm`).
- `addons/Godot-MToon-Shader/`: Standalone MToon anime cel-shader (`mtoon.gdshader` + outline/cutout/transparent variants + `inspector_mtoon.gd`).
- `vrm_samples/`: `AliciaSolid_vrm-0.51.vrm` (DWANGO restricted license), `Godette_vrm_v4.vrm` (CC-BY 3.0), `sample_scene.tscn`, `sample_script.gd`.

## 2. Isolated Godot 4.8 Test Results
Tested in `/tmp/vrm_test_env/` before integrating into the project:
1. **`addons/Godot-MToon-Shader`**: **COMPATIBLE** — Loads and compiles with **0 errors** on Godot 4.8 (`Forward Mobile` / Metal 4.0).
2. **`addons/vrm` Importer**: **PARTIALLY COMPATIBLE (Needs Update/Patch before heavy VRM use)**:
   - Successfully imports `.vrm` meshes, skeletons, and materials (`Godette_vrm_v4.vrm`, `AliciaSolid_vrm-0.51.vrm`).
   - **Observed Godot 4.8 Error**: Every `.glb`/`.vrm` import while `vrm` is enabled logs:
     `ERROR: Condition "ext.is_null()" is true. Continuing.` at `modules/gltf/gltf_document.cpp:6736` and `7019` (`addons/vrm/import_vrm.gd:40`).
   - **Observed Sample Scene Breakage**: `vrm_samples/sample_scene.tscn` logs `Node 'Godette_vrm_v4/AnimationPlayer' has vanished` and `sample_script.gd:6` fails with `Attempt to call function 'get_animation' in base 'null instance'` because Godot 4.8 `GLTFDocument` omits `AnimationPlayer` when a VRM has 0 animations.
   - **Known Upstream Caveats (`README.md`)**: `VRMC_node_constraint` has retargeting bugs; `VRMC_springBone` needs mobile optimization; Godot 4.3+ removed `update_secondary_fixed` on `SkeletonModifier3D`.

## 3. Recommendation
- Keep `addons/Godot-MToon-Shader` enabled for anime cel-shading.
- Keep `addons/vrm` available in `res://addons/vrm/`, or update to the latest upstream `godot-vrm` release targeting Godot 4.4–4.8 when `.vrm` character models are supplied in Phase 3. Alternatively, export anime characters as standard `.glb` with `SkeletonProfileHumanoid` + MToon materials to avoid `import_vrm.gd:40` entirely.

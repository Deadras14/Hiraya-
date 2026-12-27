# HIRAYA: LIFE IN THE VILLAGE — ASSET COMPATIBILITY REPORT (PHASE 1)

**Target Engine**: Godot `4.8.stable.official.6b1d9928d` (`Forward Mobile` / Metal 4.0)  
**Target Platforms**: Android & iOS

| Asset Group | Godot 4.8 Import | Mobile Performance Fit | Known Issues & Mitigations |
|---|---|---|---|
| **Hortus Lyrae Buildings & Paths** | **Pass (0 errors)** | **Good (Curated)** — `lv1`–`lv2` buildings are 6k–16k tris, 160–768px textures. | Full 399-GLB archive has 57k-tri / 2048px outliers; keep curated subset in `res://assets/buildings/hortus_lyrae/` and add `StaticBody3D` colliders (started in `scenes/assets/buildings/`). |
| **KinemIQ Animations (35 GLBs + Mannequin)** | **Pass (0 errors)** | **Excellent** — 30 fps, 66-bone rig, 4.7 MB total. | Raw GLB tracks use `<ClipName>/Scene/Armature/root/...` node paths. Verified bone-track remapping to `Skeleton3D:<bone>` plays with **0 warnings** (`animation_asset_test.gd`). Future VRM retargeting needs `SkeletonProfileHumanoid` `BoneMap`. |
| **`Action_-_harvest.glb`** | **Pass (0 errors)** | **Good** — 2.50s, 67 tracks, 66 bones. | Plays cleanly on its own rig (`harvest_animation_test.tscn`). Retargeting to player character deferred until an anime character model exists. **License: UNKNOWN**. |
| **`godot-vrm` & `Godot-MToon-Shader`** | **Partial** | **Moderate** (`MToon` outlines add draw calls; `VRMC_springBone` needs LOD/capping). | `Godot-MToon-Shader` is clean; `addons/vrm` logs `ext.is_null()` at `import_vrm.gd:40` during GLB/VRM imports. |
| **`VisualNovelDialogueGUI` (PNG)** | **Pass (0 errors)** | **Excellent** — 102 crisp PNGs with alpha. | Use 9-slice `NinePatchRect` / `StyleBoxTexture` for mobile aspect ratios. **License: UNKNOWN**. |

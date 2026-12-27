# HIRAYA: LIFE IN THE VILLAGE — CHARACTER RIG COMPATIBILITY

**Date**: 2026-12-27

## 1. Original Downloaded `mint.gg` GLBs
- `anime-girl-in-casual-clothes.glb` — **Static** (`0` skeletons, `0` animations, `0` morph targets)
- `anime-man-character.glb` — **Static** (`0` skeletons, `0` animations, `0` morph targets)
- `anime-woman-character.glb` — **Static** (`0` skeletons, `0` animations, `0` morph targets)
- `anime-style-boy-character.glb` — **Static** (`0` skeletons, `0` animations, `0` morph targets)

## 2. Rigged Derivatives (`*_rigged.glb`) & KinemIQ / Harvest Compatibility
- All 4 models have Blender-fitted 23-bone `Skeleton3D` rigs (`root`, `pelvis`, `spine_01`–`03`, `neck_01`, `Head`, `clavicle_l/r`, `upperarm_l/r`, `lowerarm_l/r`, `hand_l/r`, `thigh_l/r`, `calf_l/r`, `foot_l/r`, `ball_l/r`) with 100% distance-falloff vertex weighting.
- **KinemIQ Compatibility**: `Walk_forwards.glb` mapped **22** bone tracks cleanly onto `anime-girl-in-casual-clothes_rigged.glb` in Godot 4.8. Finger bones (`index_*`, etc.) are omitted on the 23-bone rig.
- **`Action_-_harvest.glb` Compatibility**: Uses the same 66-bone Quaternius naming convention, so core limb/spine tracks map to the 23-bone rig; however, `Action_-_harvest.glb` has **UNKNOWN** license status.
- **Limitation**: `ARMATURE_AUTO` failed on all 4 non-manifold meshes; manual weight cleanup is recommended in Phase 4 for extreme arm/hip poses.

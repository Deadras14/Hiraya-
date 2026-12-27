# HIRAYA: LIFE IN THE VILLAGE — CHARACTER RIG REPORT

**Tooling**: Blender (`/opt/homebrew/bin/blender`) + Godot `4.8.stable`

## 1. Blender Inspection & Rigging Findings
1. **Original State**: All 4 `mint.gg` GLBs are static meshes (`0` armatures, `0` skins, `0` facial blend shapes, `0` animation clips).
2. **Bone Heat Weighting (`ARMATURE_AUTO`)**: Failed on all 4 meshes (`Warning: Bone Heat Weighting: failed to find solution`, `0` weighted vertices) due to non-manifold / disconnected sub-shells inside the single-mesh exports.
3. **Distance-Falloff Skinning (`*_rigged.glb`)**: Built a 23-bone humanoid `Armature` (`root`, `pelvis`, `spine_01`–`03`, `neck_01`, `Head`, `clavicle_l/r`, `upperarm_l/r`, `lowerarm_l/r`, `hand_l/r`, `thigh_l/r`, `calf_l/r`, `foot_l/r`, `ball_l/r`) fitted to each model's limb landmarks and applied inverse-distance falloff skinning (`22` vertex groups, **100% of vertices weighted** on all 4 models).
4. **Honest Limitations**:
   - Because `anime-man-character`, `anime-woman-character`, and `anime-style-boy-character` have arms resting close to the torso/hips (and `anime-style-boy-character` has an asymmetric starting pose), automatic distance-falloff skinning can pull nearby skirt/coat/hip vertices during extreme arm swings without manual weight painting.
   - No facial blend shapes exist (`morph_targets: 0`).

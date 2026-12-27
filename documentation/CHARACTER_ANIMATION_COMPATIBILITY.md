# HIRAYA: LIFE IN THE VILLAGE — CHARACTER ANIMATION COMPATIBILITY

**Source Animations**: `res://assets/animations/kinemiq/` (CC0 1.0, 66-bone Quaternius Universal rig)  
**Target Rigs**: 23-bone humanoid `Skeleton3D` on `*_rigged.glb`

## Compatibility & Test Results
- **Bone Naming**: The 23-bone armature on all 4 `*_rigged.glb` models uses the exact KinemIQ bone names for core humanoid joints (`pelvis`, `spine_01`–`03`, `neck_01`, `Head`, `clavicle_l/r`, `upperarm_l/r`, `lowerarm_l/r`, `hand_l/r`, `thigh_l/r`, `calf_l/r`, `foot_l/r`, `ball_l/r`). Finger bones (`index_*`, `middle_*`, etc.) are omitted on the 23-bone rig.
- **Godot 4.8 Playback Test**: Verified in `res://tests/characters/run_phase3_tests.tscn` by mapping `Walk_forwards.glb` tracks onto `anime-girl-in-casual-clothes_rigged.glb` — **22 tracks** resolved and played cleanly.
- **Limitation**: Full `AnimationTree` locomotion blending, foot-IK, and manual weight cleanup for tight-arm poses belong to Phase 4.

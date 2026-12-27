# HIRAYA: LIFE IN THE VILLAGE — ANIMATION CATALOG

**Sources**: `KinemIQ_Free_Animations_CC0_GLB.zip` (35 clips + Mannequin, 30 fps) & `Action_-_harvest.glb` (1 clip)  
**Skeleton**: 66-bone Quaternius Universal humanoid rig (`root`, `pelvis`, `spine_01`–`03`, `neck_01`, `Head`, `clavicle_l/r`, `upperarm_l/r`, `lowerarm_l/r`, `hand_l/r`, finger chains, `thigh_l/r`, `calf_l/r`, `foot_l/r`, `ball_l/r`).

## 1. KinemIQ Categorized Catalog (`res://assets/animations/kinemiq/`)

| Category | File | Clip Name | Duration | Tracks | Cozy Life-Sim Suitability |
|---|---|---|---:|---:|---|
| **Idle** | `idle/Idle_relaxed.glb` | `Idle_relaxed` | 2.50s | 67 | **High** (Default player/NPC idle) |
| **Idle** | `idle/Idle_arms_folded_waiting.glb` | `Idle_arms_folded_waiting` | 2.50s | 67 | **High** (Shopkeeper / NPC waiting) |
| **Idle** | `idle/Idle_talking.glb` | `Idle_talking` | 2.93s | 67 | **High** (NPC dialogue) |
| **Idle** | `idle/Idle_sitting.glb` | `Idle_sitting` | 1.67s | 67 | **High** (Benches / dining) |
| **Idle** | `idle/Idle_crouching.glb` | `Idle_crouching` | 2.93s | 67 | Medium (Gardening / foraging) |
| **Idle** | `idle/Idle_with_a_sword.glb` | `Idle_with_a_sword` | 1.67s | 67 | Low (Combat unused) |
| **Idle** | `idle/Idle_zombie.glb` | `Idle_zombie` | 1.33s | 67 | Low (Unused) |
| **Walking** | `walking/Walk_forwards.glb` | `Walk_forwards` | 1.30s | 67 | **High** (Default walk) |
| **Walking** | `walking/Walk_carrying.glb` | `Walk_carrying` | 2.00s | 67 | **High** (Carrying crops/crates) |
| **Walking** | `walking/Walk_formal.glb` | `Walk_formal` | 1.30s | 67 | **High** (Townsfolk / mayor) |
| **Walking** | `walking/Walk_crouched_forwards.glb` | `Walk_crouched_forwards` | 2.00s | 67 | Low |
| **Walking** | `walking/Walk_zombie_forwards.glb` | `Walk_zombie_forwards` | 1.27s | 67 | Low (Unused) |
| **Running** | `running/Run_jog_forwards.glb` | `Run_jog_forwards` | 0.87s | 67 | **High** (Default run) |
| **Running** | `running/Run_sprint.glb` | `Run_sprint` | 0.63s | 67 | **High** (Sprint) |
| **Jumping** | `jumping/Jump_take_off.glb` | `Jump_take_off` | 1.23s | 67 | Medium |
| **Jumping** | `jumping/Jump_in_the_air.glb` | `Jump_in_the_air` | 2.50s | 67 | Medium |
| **Jumping** | `jumping/Jump_landing.glb` | `Jump_landing` | 1.23s | 67 | Medium |
| **Sitting** | `sitting/Action_sit_down.glb` | `Action_sit_down` | 1.30s | 67 | **High** (Bench transition) |
| **Standing** | `standing/Action_stand_up_from_sitting.glb` | `Action_stand_up_from_sitting` | 1.03s | 67 | **High** (Bench transition) |
| **Standing** | `standing/Move_get_up_from_the_ground.glb` | `Move_get_up_from_the_ground` | 1.50s | 67 | Low |
| **Interaction** | `interaction/Action_interact.glb` | `Action_interact` | 2.00s | 67 | **High** (Doors, shops, NPCs) |
| **Interaction** | `interaction/Action_pick_up_from_a_table.glb` | `Action_pick_up_from_a_table` | 0.80s | 67 | **High** (Cooking/gathering) |
| **Social** | `social/Action_dance.glb` | `Action_dance` | 1.00s | 67 | **High** (Festival / celebration) |
| **Work** | `work/Move_climb_up_1_m.glb` | `Move_climb_up_1_m` | 0.63s | 67 | Low-Medium |
| **Other** | `other/*.glb` (11 combat/zombie/hit clips) | Various | 0.33s–2.37s | 67 | Unused for cozy life sim |

## 2. Harvest Animation (`res://assets/animations/harvest/`)
- **File**: `Action_-_harvest.glb` (2.4 MB, Verge3D glTF 2.0, 72 nodes, 2 skins × 66 joints, 0 embedded textures).
- **Clip**: `Action_-_harvest` (**2.50s**, 67 tracks).
- **License**: **UNKNOWN** (requires owner verification).

## 3. Godot 4.8 Playback & Retargeting Findings
- **Important Technical Finding**: KinemIQ animation GLBs store raw glTF node hierarchy paths (`<ClipName>/Scene/Armature/root/pelvis/...`) rather than `Skeleton3D:bone_name` paths. When loaded directly into `KinemIQ_Mannequin.glb`'s `AnimationPlayer`, `AnimationMixer` fails to resolve tracks unless:
  1. Leaf bone names are remapped to `Skeleton3D:<bone_name>` (verified in `tests/assets/animation_asset_test.gd` with **0 warnings**), **OR**
  2. Each `.glb` is configured in `.import` with a `BoneMap` targeting `SkeletonProfileHumanoid` (`%GeneralSkeleton`) for cross-character retargeting to future `.vrm` anime characters.
- **Target Character Retargeting**: Cannot be tested against final anime player/NPC models yet because **no anime `.vrm` character models exist in the supplied assets**.

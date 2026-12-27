# HIRAYA: LIFE IN THE VILLAGE — CHARACTER ASSET CATALOG

**Audit Date**: 2026-12-27

## 1. Available Character-Related Assets
| Asset | Source | Rig / Skeleton | Materials | Facial Blend Shapes | Style Fit for Cozy Anime Life Sim |
|---|---|---|---|---|---|
| `KinemIQ_Mannequin.glb` | `KinemIQ_Free_Animations_CC0_GLB.zip` (CC0 1.0) | 66-bone Quaternius Universal rig | Untextured grey mannequin | **None** | **Test Rig Only** — generic anatomical mannequin, not suitable for final anime characters |
| `Action_-_harvest.glb` (mesh) | Standalone GLB (License: UNKNOWN) | 66-bone mannequin rig | `M_Main`, `M_Joints` (orange/purple) | **None** | **Test Rig Only** |
| `godot-vrm` `vrm_samples/` *(Excluded)* | `godot-vrm` zip | VRM Humanoid | MToon | Yes (`AliciaSolid`, `Godette`) | **Do Not Use in Production** (`AliciaSolid` restricted license; `Godette` CC-BY 3.0 sample only) |

## 2. Conclusion
**No usable player or NPC character models exist in the supplied 6 assets.**  
`KinemIQ_Mannequin.glb` is strictly a rig/animation testing proxy. Anime-inspired `.vrm` or `.glb` player/NPC characters, hairstyles, outfits, and facial expression blend shapes must be sourced or created before Phase 3 (Player & Character System) and Phase 5 (Story & NPC Systems).

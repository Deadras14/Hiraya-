# HIRAYA: LIFE IN THE VILLAGE — APPROVED CHARACTER ASSET REPORT

**Date**: 2026-12-27

## 1. Downloaded & Preserved Source Models
All 4 owner-approved GLB models were downloaded from `mint.gg`, verified on disk, and preserved untouched alongside their rigged (`*_rigged.glb`) derivatives:

| Role | Source URL | Preserved Original Path | Size | Triangles | Vertices | Original Rig |
|---|---|---|---:|---:|---:|---|
| **Main Female** | `https://mint.gg/free-3d-models/download/anime-girl-in-casual-clothes.glb` | `res://assets/characters/player/female/anime-girl-in-casual-clothes.glb` | 1.6 MB | 18,852 | 13,139 | Static (`skins: []`, `animations: []`, `morphs: 0`) |
| **Main Male** | `https://mint.gg/free-3d-models/download/anime-man-character.glb` | `res://assets/characters/player/male/anime-man-character.glb` | 1.2 MB | 19,466 | 13,517 | Static (`skins: []`, `animations: []`, `morphs: 0`) |
| **Female NPC** | `https://mint.gg/free-3d-models/download/anime-woman-character.glb` | `res://assets/characters/npcs/female/anime-woman-character.glb` | 1.4 MB | 19,156 | 14,625 | Static (`skins: []`, `animations: []`, `morphs: 0`) |
| **Male NPC** | `https://mint.gg/free-3d-models/download/anime-style-boy-character.glb` | `res://assets/characters/npcs/male/anime-style-boy-character.glb` | 1.5 MB | 18,790 | 15,505 | Static (`skins: []`, `animations: []`, `morphs: 0`) |

## 2. Geometry, Materials & Proportions
- All 4 models are single-mesh PBR glTF 2.0 exports (`pygltflib@v1.16.5`) with 3 embedded JPEG textures (`diffuse`, `orm`, `normal`), `height ~1.90m`, originally centered at `min_z ≈ -0.95m`.
- Rigged derivatives (`*_rigged.glb`) shift the mesh vertically so feet rest at `Y = 0.0` in Godot and preserve all original PBR materials and textures.
- **License Note**: `asset.copyright` in the glTF JSON is `None`; no separate license file is embedded in the GLBs.

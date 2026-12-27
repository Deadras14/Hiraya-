# HIRAYA: LIFE IN THE VILLAGE — CHARACTER PERFORMANCE REPORT

**Target Platforms**: Android & iOS (`Forward Mobile` / Metal 4.0 verified)

## Character Metrics
- **Polygon Counts**: `18,790` – `19,466` triangles per character (within mobile character budget).
- **Materials & Textures**: 1 mesh, 1 PBR material, 3 embedded JPEG textures (`diffuse`, `orm`, `normal`) per character -> **1 draw call** per character mesh.
- **Skeleton Complexity**: `23` humanoid bones per rigged character (low skinning CPU/GPU cost on mobile).
- **Collision**: Lightweight `CapsuleShape3D` (`radius=0.35m, height=1.70m`) + `SphereShape3D` interaction sensor.

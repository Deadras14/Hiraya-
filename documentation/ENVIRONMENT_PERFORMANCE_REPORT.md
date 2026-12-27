# HIRAYA: LIFE IN THE VILLAGE — ENVIRONMENT PERFORMANCE REPORT

**Target Renderer**: `Forward Mobile` (`renderer/rendering_method="mobile"`, ETC2/ASTC)  
**Desktop Verification Hardware**: Apple M5 (`Metal 4.0 - Forward Mobile`)

## 1. Mobile Optimizations Applied
- **Curated Building Selection**: Used `lv1`–`lv2` Hortus Lyrae buildings (5,001–22,395 tris each; 160px–768px textures) and avoided 57k-tri `lv5` outliers.
- **Primitive Colliders**: All 15 building scenes, bridges, fences, trees, benches, and terrain banks use lightweight `BoxShape3D`, `CylinderShape3D`, or `SphereShape3D` colliders instead of expensive `ConcavePolygonShape3D` trimesh colliders.
- **Single Shadow-Casting Light**: One `DirectionalLight3D` (`directional_shadow_mode = 1` two-split PSSM, `max_distance = 120m`) + `ProceduralSkyMaterial` ambient light; street lamps use unlit emissive spheres instead of real-time `OmniLight3D`s.
- **Lightweight Water Shader**: `cozy_water.gdshader` uses simple trigonometric UV ripples without screen-reading refraction or planar reflections.
- **Modular Instancing**: Repeated paths, trees, pines, flowers, benches, lamps, and fences are instanced from shared `.tscn` scenes.

## 2. Limitations
- Physical Android and iOS device frame-time profiling has not yet been run (scheduled for Phase 10).
- All 6 districts are currently loaded simultaneously under `Village.tscn`; if draw calls exceed mobile budgets on low-end devices, `VisibleOnScreenNotifier3D` / distance culling or district streaming can be added in Phase 10.

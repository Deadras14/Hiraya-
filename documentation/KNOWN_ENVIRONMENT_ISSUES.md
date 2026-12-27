# HIRAYA: LIFE IN THE VILLAGE — KNOWN ENVIRONMENT ISSUES

**Date**: 2026-12-27

## Resolved During Phase 2 QA
1. **Bridge Step Blocking Probe**: `BridgeStoneStreet2.tscn` initially had a `0.60m` vertical step at `X = 13.4` that blocked the `CharacterBody3D` probe (`X = 13.05`). **Fixed** by adding sloped entry ramps (`RampWest`, `RampEast`) and aligning deck height.
2. **Riverbank Collider Gap**: `WestBankSouth` / `EastBankSouth` initially left a gap at `Z = +1.0..+13.5` allowing the probe into the river at `Z = 10`. **Fixed** by extending bank colliders to cover `Z = +1.3..+56.0`.

## Open / Deferred Items
1. **Modular Stylized Vegetation & Props**: Trees, pines, flower clusters, benches, lamps, fences, notice board, and soil beds use cohesive modular Godot meshes because no dedicated vegetation/prop 3D assets were included in the owner's 6 starting archives.
2. **Flat Terrain Elevation**: West and East banks currently sit at uniform `Y = 0.0` (with river depressed at `Y = -1.6`); gentle hill/cliff sculpting around the perimeter can be added if desired.
3. **No Interior Scenes**: Building exteriors and accessible storefronts are in place; functional interiors belong to Phase 7.
4. **No Physical Mobile Device Benchmark Yet**: Tested on macOS `Metal 4.0 - Forward Mobile`; Android/iOS hardware profiling is scheduled for Phase 10.

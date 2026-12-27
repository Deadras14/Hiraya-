# HIRAYA: LIFE IN THE VILLAGE — GODOT VALIDATION REPORT

**Validation Date**: 2026-12-27  
**Godot Version**: `4.8.stable.official.6b1d9928d`  
**Project Path**: `/Users/emerson/HIRAYA`

## Baseline Validation Results
1. **Project Open & Main Scene (`--headless --path /Users/emerson/HIRAYA --quit`)**:
   - **PASS** (exit code `0`) — `project.godot` opens cleanly and `run/main_scene` (`res://scenes/world/village/Village.tscn`) loads with 0 script errors.
2. **Environment Validation (`res://tests/environment/run_village_tests.tscn`)**:
   - **PASS** — All 6 districts present, main & north bridge crossings (`X=33.14, Y=0.00`), riverbank boundary (`X=14.85`), and building collision (`Z=-2.00`) verified.
3. **Character & Player Validation (`res://tests/characters/run_phase3_tests.tscn`)**:
   - **PASS** — All 4 rigged character GLBs (`23` bones), KinemIQ `Walk_forwards` mapping (`22` tracks), `Village.tscn` player movement (`4.19` vs `4.20 m/s`), `SpringArm3D` wall collision (`1.58m`), `CharacterSelection.tscn`, and `FemaleNPC` interaction (`Ate Clara`) verified.
4. **Known Non-Fatal Logs**:
   - Sandbox macOS CA certificate log (`get_system_ca_certificates`) when run inside sandbox.
   - `addons/vrm/` remains disabled in `project.godot` due to Godot 4.8 compile errors in `addons/vrm/plugin.gd`.

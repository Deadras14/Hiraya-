# HIRAYA: LIFE IN THE VILLAGE — ASSET IMPORT REPORT (PHASE 1)

**Date**: 2026-12-27  
**Engine**: Godot Engine `4.8.stable.official.6b1d9928d` (`Forward Mobile`)

## 1. Source Archive Preservation
All 6 original owner-supplied archives/files were moved untouched into `res://assets/source_archives/` with a `.gdignore` file so Godot's importer ignores raw archives:
- `Action_-_harvest.glb` (2.4 MB)
- `Hortus-Lyrae-Assets-02-Buildings-v1.0.zip` (631 MB)
- `KinemIQ_Free_Animations_CC0_GLB.zip` (2.1 MB)
- `VisualNovelDialogueGUI_PNG.zip` (465 KB)
- `VisualNovelDialogueGUI_SVG.zip` (947 KB)
- `godot-vrm-7a743c81571592e4d08b3f9995427dada787106b.zip` (5.1 MB)

## 2. Extraction & Import Summary

| Category | Destination | Extracted Files | Import Status | Notes |
|---|---|---:|---|---|
| **VRM & MToon Addons** | `res://addons/vrm/`, `res://addons/Godot-MToon-Shader/` | 46 files | **Imported** | `Godot-MToon-Shader` clean; `addons/vrm` emits non-fatal `ext.is_null()` at `import_vrm.gd:40` on Godot 4.8. `vrm_samples/` excluded from production. |
| **Hortus Lyrae Buildings** | `res://assets/buildings/hortus_lyrae/` | 21 GLBs + `LICENSE.txt`, `CREDITS.md`, `INVENTORY.csv` | **Imported (0 errors)** | Curated mobile subset extracted from 399-model archive (`village/`, `village_ground/`, `paths_and_floors/`, `bridges/`, `small_ruins/`, `planet_ruins/`). |
| **KinemIQ Animations** | `res://assets/animations/kinemiq/` | 36 GLBs + `README.txt` | **Imported (0 errors)** | `KinemIQ_Mannequin.glb` + 35 clips organized into 10 categories. |
| **Harvest Animation** | `res://assets/animations/harvest/` | 1 GLB (`Action_-_harvest.glb`) | **Imported (0 errors)** | 66-bone mannequin rig + `Action_-_harvest` clip (2.50s). |
| **Dialogue GUI (PNG)** | `res://assets/ui/dialogue/` | 102 PNGs | **Imported (0 errors)** | Clean alpha transparency; SVG zip kept in `source_archives/` only. |

## 3. Failed Imports
- **None** of the extracted production assets failed to import.
- **Caveat**: `addons/vrm` logs `ERROR: Condition "ext.is_null()" is true. Continuing.` during GLB import when enabled in `project.godot` (documented in `VRM_ADDON_COMPATIBILITY.md`).

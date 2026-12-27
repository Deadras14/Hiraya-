# HIRAYA: LIFE IN THE VILLAGE — ASSET INTEGRATION REPORT (PHASE 1)

**Date:** 2026-12-27  
**Engine:** `Godot Engine v4.8.stable.official.6b1d9928d`  
**Renderer:** `Forward Mobile` (`Metal 4.0` on macOS validation host; ETC2/ASTC enabled for Android)

---

## 1. Integration Summary Counts

- **Total non-meta files discovered in `assets/`:** `1,038` (`886` PNG, `90` GLB, `38` JPG, `10` `.translation`, `9` ZIP, `5` docs/ignore)
- **Successfully imported into Godot (`.godot/imported/`):** All active `.glb`, `.png`, `.jpg`, `.svg`, and `.csv` resources imported cleanly via `Godot --headless --import` with `0` errors.
- **Integrated into usable `.tscn` / `.tres` resources:**
  - `15` Hortus Lyrae building scenes (`scenes/environment/buildings/`)
  - `4` bridge/path scenes (`BridgeStoneStreet2`, `FloorFlagstone4x4`, `FloorBrickwork4x4`, `PathStoneStraight`)
  - `3` SceneForge Japanese Village Nature GLBs extracted to `assets/environment/japanese_village_nature/` and integrated into `asset_showcase.tscn`
  - `9` environment prop/vegetation scenes (`StylizedTree`, `StylizedPine`, `FlowerCluster`, `StreetLamp`, `VillageBench`, `TimberFence`, `NoticeBoard`, `FarmSoilBed`, `RockFormation`)
  - `4` approved Mint rigged character models (`FemalePlayer`, `MalePlayer`, `FemaleNPC`, `MaleNPC`)
  - `1` UI visual design theme (`res://resources/ui/hiraya_theme.tres`) + `VisualNovelDialogueGUI` PNGs
  - `1` Phase 1 showcase scene (`res://scenes/development/asset_showcase.tscn`)
- **Awaiting integration:** Additional Hortus Lyrae `lv2`/`lv3` building tiers, `planet_ruins/`, `small_ruins/`, and remaining KinemIQ social/sitting animations.
- **Incompatible / excluded from cozy gameplay:** KinemIQ combat/zombie clips; `godot-vrm/vrm_samples/` (restricted license).

---

## 2. Character & Animation Compatibility Results

Verified via [validate_hortus_lyrae.gd](file:///Users/emerson/HIRAYA/tests/asset_validation/validate_hortus_lyrae.gd) on all 4 Mint rigged models (`23`-bone `Skeleton3D`):
- **Mapped Bone Tracks:** `Idle_relaxed` = `20`, `Walk_forwards` = `22`, `Run_jog_forwards` = `20`, `Jump_take_off` = `22`, `Action_sit_down` = `23`, `Action_interact` = `20`, `Action_-_harvest` = `23`.
- **Key Technical Finding:** KinemIQ animations export with a `pelvis` root orientation (`TYPE_POSITION_3D` + Z-up/Y-up `-90°` X bind rotation) that differs from the 23-bone Mint rigged models. Skipping `TYPE_POSITION_3D` and `pelvis` root rotation during direct track mapping keeps characters standing upright on `y=0` (verified visually in `asset_showcase.png`). Full `SkeletonProfileHumanoid` retargeting or cleaned animation libraries should be used in gameplay.
- **Turning:** KinemIQ has no dedicated turn-in-place GLBs; character turning is handled smoothly via `PlayerController` rotation + locomotion blend.

---

## 3. UI Asset & Design System Results

- **PNG vs SVG (`VisualNovelDialogueGUI`):** Extracted `102` PNGs in `res://assets/ui/dialogue/` were selected over SVG for Godot 4.8 mobile performance (avoids runtime vector rasterization overhead and supports crisp `NinePatchRect` / `StyleBoxTexture` scaling). Original SVG archive is preserved in `assets/source_archives/`.
- **Hiraya Visual Design System (`res://resources/ui/hiraya_theme.tres`):**
  - Cream / Warm Ivory panels (`#FAF4E8`)
  - Sage Green (`#6E8B74`) & Forest Green (`#2F5233`) interactive buttons
  - Natural Wood (`#8C5E3C`) borders & Subtle Gold (`#D4AF37`) hover/focus highlights
  - Rounded corners (`10–14 px`) and dark forest readable typography (`#243828`).

---

## 4. Android & Mobile Optimization Findings

- **Hortus Lyrae (`INVENTORY.csv`, 399 GLBs):** Triangle counts range from `12` to `57,038` (average `11,440`); `217` assets exceed `10,000` triangles (largest: `kitchen_lv3__moonrise_distilling_workshop.glb` at `57,038` tris / `13.3 MB`). Max texture size is `2048 px`.
  - **Recommendation:** Use `lv1` buildings where possible, apply LOD/mesh decimation for `>15k`-tri `lv2`/`lv3` buildings, and cap imported textures to `1024 px` with `ETC2/ASTC` VRAM compression (`import_etc2_astc=true` is already enabled).
- **Mint Characters:** `~1.2–1.8 MB` GLBs with `diffuse`, `normal`, `orm` JPGs — lightweight and mobile-friendly.
- **SceneForge Nature:** `13–162 KB` GLBs sharing a single `256 px` `Palette_Wafu.png` — extremely mobile-efficient.

---

## 5. Validation & Screenshots

- `res://tests/asset_validation/validate_hortus_lyrae.tscn`: **Passed (`errors=0`)**
- `res://tests/assets/run_phase1_tests.tscn`: **6/6 Passed**
- `res://tests/environment/run_village_tests.tscn`: **All checks passed**
- `res://tests/characters/run_phase3_tests.tscn`: **All checks passed**
- `res://scenes/development/asset_showcase.tscn`: Launched cleanly (`0` errors, `0` warnings) and captured live screenshot at [asset_showcase.png](file:///Users/emerson/HIRAYA/documentation/screenshots/phase1/asset_showcase.png).

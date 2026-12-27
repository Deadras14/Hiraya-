# HIRAYA: LIFE IN THE VILLAGE — EXISTING BUGS & RISKS

**Audit Date**: 2026-12-27

## 1. Active Workspace Findings (`/Users/emerson/HIRAYA`)
1. **Missing `project.godot` and Project Files (Critical Blocker for Validation)**:
   - All previously committed project files (`project.godot`, `scenes/`, `scripts/`, `addons/`, `tests/`) are currently deleted (unstaged) in the working directory. Only `.git/` and `assets/` (6 raw files) exist on disk.
2. **Unverified Asset Licenses (Legal / Release Blocker)**:
   - `Action_-_harvest.glb` has no embedded copyright or license file.
   - `VisualNovelDialogueGUI_PNG.zip` and `VisualNovelDialogueGUI_SVG.zip` contain no `LICENSE` or `README` file.
3. **Missing Core Asset Categories**:
   - No `.vrm` anime character models, vegetation/crops, furniture/props, 2D item icons, fonts, or audio files exist in `assets/`.

## 2. Prior `HEAD` (`4f5cd65`) Findings (Observed via Read-Only Audit Copy)
When the prior committed project (`HEAD` `4f5cd65`) was tested in `/tmp/hiraya_head_audit`:
1. **Cold-Start Script Parse Error Before Editor Import**:
   - Running Godot headless before `--editor` import fails with:
     `SCRIPT ERROR: Parse Error: Identifier "HirayaUITheme" not declared in the current scope` at `res://scripts/ui/splash_screen.gd:23,29` because `class_name` globals require `.godot/global_script_class_cache.cfg` to be generated first.
2. **macOS Sandbox CA Certificate Error**:
   - Headless Godot logs `ERROR: Condition "ret != noErr" is true` at `get_system_ca_certificates (platform/macos/os_macos.mm:1015)` when run inside a restricted environment.
3. **Addon Compatibility Notes (`godot-vrm`)**:
   - `godot-vrm` README documents known `VRMC_node_constraint` issues with retargeting, `VRMC_springBone` performance overhead, and Godot 4.3+ `SkeletonModifier3D` changes (`update_secondary_fixed` removed).

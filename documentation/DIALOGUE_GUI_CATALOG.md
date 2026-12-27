# HIRAYA: LIFE IN THE VILLAGE — DIALOGUE GUI CATALOG

**Sources**: `VisualNovelDialogueGUI_PNG.zip` (102 PNGs) & `VisualNovelDialogueGUI_SVG.zip` (102 SVGs)  
**Comparison**: Both archives contain the exact same 102 asset names (0 PNG-only or SVG-only files).

## 1. Asset Breakdown (102 Files in `res://assets/ui/dialogue/`)
- **Dialogue Boxes (`dialoguebox_*`, `dialoguebox_2_*`)**: Light & Dark themes × 7 colors (`blue`, `green`, `orange`, `pink`, `purple`, `red`, `yellow`) — includes integrated name tab.
- **Text Boxes (`textbox_*`)**: Light & Dark × 7 colors — clean rounded panel without integrated name tab.
- **Name Boxes (`namebox_*`)**: 7 solid color pill tabs (`blue`–`yellow`) for pairing with `textbox_*`.
- **Status Boxes (`statusbox_*`)**: Light & Dark × 7 colors — compact HUD/portrait status frames.
- **Choice Buttons (`choice_*`)**: Light & Dark × 3 states (`idle`, `hover`, `disabled`).
- **Action Buttons (`btn_*`)**: `continue`, `history`, `load`, `options`, `save`, `skip` × Light & Dark × 2 states (`idle`, `hover`).

## 2. Format & Mobile Scaling Findings
- **Selected Format**: **PNG** (`res://assets/ui/dialogue/`), keeping SVGs in `assets/source_archives/`. PNGs import directly as `CompressedTexture2D` with clean alpha transparency and zero runtime vector rasterization cost on mobile.
- **9-Slice Readiness**: Panels (`dialoguebox_*`, `textbox_*`, `choice_*`, `statusbox_*`) have clean rounded borders suitable for `NinePatchRect` or `StyleBoxTexture` so they scale cleanly across 16:9, 20:9, and 4:3 mobile screens.
- **UI Layout Note**: `dialoguebox_*` already includes a built-in top-left name tab; use `textbox_*` + `namebox_*` when a separate name pill is desired.
- **License Blocker**: Neither zip contains a `LICENSE` or `README` file (**License: UNKNOWN**).

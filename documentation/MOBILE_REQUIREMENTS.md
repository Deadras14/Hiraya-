# HIRAYA: LIFE IN THE VILLAGE — MOBILE REQUIREMENTS

**Target Platforms**: Android (Primary), iOS (Secondary)  
**Target Engine**: Godot 4.8 (`Forward Mobile` renderer)

## 1. Rendering & Graphics Budgets
- **Renderer**: `renderer/rendering_method="mobile"` (`Forward Mobile`).
- **Texture Compression**: `textures/vram_compression/import_etc2_astc=true` (ETC2 for Android, ASTC for iOS/modern Android).
- **Texture Size Limits**:
  - Environment / Buildings: max `1024×1024` (downscale Hortus Lyrae `2048×2048` textures on import).
  - Props / Foliage / UI icons: `256×256` to `512×512`.
  - Character Textures: `1024×1024` max.
- **3D Complexity Budgets**:
  - Target visible scene triangles: **< 150,000–250,000** per frame.
  - Individual buildings: **< 15,000–25,000** triangles (decimate or LOD Hortus Lyrae outliers up to 57,038 tris).
  - Draw calls: **< 150–250** per frame via material sharing, static mesh merging/gridmaps, and `MultimeshInstance3D` for grass/props.
- **Lighting & Shadows**:
  - Single directional sun/moon light with mobile-friendly shadow map (`2048` or `1024`, `2` cascades max).
  - Avoid real-time shadows on small props and distant NPCs; use baked/blob shadows where appropriate.
  - Limit dynamic point/spot lights; avoid expensive screen-space effects (SSAO, SSR, heavy DoF) on base mobile tier.

## 2. Memory, Loading & Battery
- **RAM Target**: Keep peak resident memory **< 1.2 GB** (safe for 3–4 GB RAM Android/iOS devices).
- **Storage / APK Size**: Keep initial install **< 150–250 MB** by extracting only curated Hortus Lyrae assets (never bundle the 631 MB raw zip).
- **Framerate & Thermals**: Target steady **30 FPS** default (optional 60 FPS toggle on high-end devices) to preserve battery and prevent thermal throttling.
- **Spring Bones & Shaders**: Cap `VRMC_springBone` simulation to player + nearby NPCs; disable MToon outline passes at medium/far distance.

## 3. Touch Controls & Responsive UI
- **Input**: `pointing/emulate_touch_from_mouse=true` for desktop testing; floating or anchored virtual joystick (left thumb) + context action/interact buttons (right thumb).
- **Minimum Touch Target**: **48×48 dp** (at least `72×72 px` at 1080p) for all interactive buttons.
- **Safe Areas**: Respect `DisplayServer.get_display_safe_area()` for notches, Dynamic Island, and rounded corners.
- **Aspect Ratios**: Support 16:9, 19.5:9 / 20:9 (modern phones), and 4:3 (iPads) via `canvas_items` stretch mode with `expand` aspect.

## 4. Offline Save Data Reliability
- Store saves in `user://saves/slot_<n>.json` (maps to app-private internal storage on Android/iOS).
- Use atomic write (`write .tmp` -> `flush` -> copy existing to `.bak` -> `rename .tmp` to `.json`) to prevent corruption if the app is backgrounded or killed mid-save.

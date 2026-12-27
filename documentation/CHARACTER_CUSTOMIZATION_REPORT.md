# HIRAYA: LIFE IN THE VILLAGE — CHARACTER CUSTOMIZATION REPORT

**Scripts**: `res://scripts/data/character_appearance_data.gd` (`CharacterAppearanceData`), `res://scripts/characters/character_customizer.gd` (`CharacterCustomizer`)

## 1. Exposed Options (Verified Assets Only)
- **Character Name**: `character_name` string field.
- **Color Presets & Material Tinting**: `default` (Warm Cream), `meadow` (Meadow Sage), `sunset` (Sunset Coral), `sky` (Sky Indigo) — applied via `StandardMaterial3D` surface overrides on `VisualRoot` meshes.
- **Extensible Cosmetic Slots**: `hairstyle_id`, `outfit_id`, `accessory_id` exist on `CharacterAppearanceData`, and `get_available_hairstyles()`, `get_available_outfits()`, `get_available_accessories()` intentionally return `[]` because no hairstyle/clothing/accessory 3D assets exist yet.

## 2. Limitations
No fake or placeholder hairstyles/clothing were invented. Once anime `.vrm`/`.glb` character parts are supplied, `CharacterCustomizer` can mount them onto `VisualRoot` / `BoneAttachment3D` without modifying `PlayerController`.

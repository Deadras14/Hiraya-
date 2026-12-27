class_name CharacterAppearanceData
extends Resource

## Modular appearance configuration for player and NPC characters.
## Cosmetic IDs remain empty until compatible anime hair/clothing assets exist.

@export var character_name: String = "Hiraya"
@export var preset_id: String = "default"
@export var primary_color: Color = Color(0.92, 0.88, 0.84, 1.0)
@export var accent_color: Color = Color(0.38, 0.62, 0.78, 1.0)
@export var hairstyle_id: String = ""
@export var outfit_id: String = ""
@export var accessory_id: String = ""


static func get_available_presets() -> Array[Dictionary]:
	return [
		{"id": "default", "name": "Warm Cream", "primary": Color(0.92, 0.88, 0.84), "accent": Color(0.38, 0.62, 0.78)},
		{"id": "meadow", "name": "Meadow Sage", "primary": Color(0.76, 0.88, 0.76), "accent": Color(0.45, 0.68, 0.42)},
		{"id": "sunset", "name": "Sunset Coral", "primary": Color(0.96, 0.78, 0.70), "accent": Color(0.85, 0.48, 0.42)},
		{"id": "sky", "name": "Sky Indigo", "primary": Color(0.78, 0.86, 0.96), "accent": Color(0.32, 0.46, 0.76)},
	]


static func get_available_hairstyles() -> Array[String]:
	return []


static func get_available_outfits() -> Array[String]:
	return []


static func get_available_accessories() -> Array[String]:
	return []

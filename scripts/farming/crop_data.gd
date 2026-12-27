class_name CropData
extends Resource

## Typed data representation for a Hiraya crop or flower.

@export var crop_id: String = ""
@export var display_name: String = ""
@export var seed_id: String = ""
@export var harvest_id: String = ""
@export var growth_days: int = 3
@export var harvest_min: int = 1
@export var harvest_max: int = 2
@export var unlock_tier: int = 1
@export var bloom_color: Color = Color(0.9, 0.7, 0.3, 1.0)

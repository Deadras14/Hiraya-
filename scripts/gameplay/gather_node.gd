class_name GatherNode
extends StaticBody3D
## Gatherable wood, river stone, bamboo, herbs, mangoes, or river fishing spot.

@export var resource_id: String = "wood"
@export var display_name: String = "Narra Timber"
@export var amount_per_gather: int = 2
@export var respawn_days: int = 1

var is_available: bool = true
var _days_left: int = 0
var _visual: MeshInstance3D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	add_to_group("gather_nodes")

	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.75
	col.shape = sph
	col.position = Vector3(0, 0.5, 0)
	add_child(col)

	_visual = MeshInstance3D.new()
	var m: PrimitiveMesh = CylinderMesh.new() if resource_id in ["wood", "bamboo"] else SphereMesh.new()
	if m is CylinderMesh:
		m.top_radius = 0.22
		m.bottom_radius = 0.30
		m.height = 0.9
	else:
		m.radius = 0.42
		m.height = 0.65
	_visual.mesh = m
	_visual.position = Vector3(0, 0.4, 0)
	var mat := StandardMaterial3D.new()
	match resource_id:
		"wood": mat.albedo_color = Color(0.50, 0.32, 0.18)
		"stone": mat.albedo_color = Color(0.58, 0.60, 0.63)
		"bamboo": mat.albedo_color = Color(0.45, 0.72, 0.34)
		"fresh_fish": mat.albedo_color = Color(0.32, 0.68, 0.88)
		"mango": mat.albedo_color = Color(0.95, 0.78, 0.20)
		_: mat.albedo_color = Color(0.38, 0.76, 0.38)
	_visual.material_override = mat
	add_child(_visual)

	TimeManager.day_changed.connect(_on_day_changed)

func get_prompt_text() -> String:
	if not is_available:
		return LocalizationManager.pick("Regrowing...", "Tumutubo pa...")
	return LocalizationManager.tr_key("gather") + " " + InventoryManager.get_item_display_name(resource_id)

func interact(player: Node) -> void:
	if not is_available:
		return
	InventoryManager.add_item(resource_id, amount_per_gather)
	if player and player.has_method("play_action_anim"):
		player.play_action_anim("gather", 0.6)
	AudioManager.play_harvest()
	GameManager.notify("Gathered", "%dx %s" % [amount_per_gather, InventoryManager.get_item_display_name(resource_id)])
	is_available = false
	_days_left = respawn_days
	_visual.visible = false

func _on_day_changed(_d: int, _s: String, _y: int) -> void:
	if not is_available:
		_days_left -= 1
		if _days_left <= 0:
			is_available = true
			_visual.visible = true

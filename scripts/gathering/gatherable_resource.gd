class_name GatherableResource
extends Node3D

## Reusable village gatherable node (wildflowers, mushrooms, berries, branches, stones, herbs)
## with inventory integration and day-based renewal.

@export var resource_id: String = "res_wildflowers"
@export var display_name: String = "Wildflowers"
@export var quantity: int = 1
@export var respawn_days: int = 2
@export var tint_color: Color = Color(0.92, 0.72, 0.84, 1.0)

@onready var mesh_node: MeshInstance3D = $Mesh
@onready var interactable: Interactable = $Interactable

var is_collected: bool = false
var collected_day: int = 0


func _ready() -> void:
	if mesh_node != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint_color
		mat.roughness = 0.85
		mesh_node.material_override = mat
	if interactable != null:
		interactable.display_name = display_name
		interactable.prompt_text = "Gather " + display_name
		interactable.interacted.connect(_on_interacted)

	var fm := get_node_or_null("/root/FarmManager")
	if fm != null and not (self in fm.gatherables_registry):
		fm.gatherables_registry.append(self)


func _on_interacted(actor: Node) -> void:
	if is_collected:
		return
	var inv := get_node_or_null("/root/InventoryManager")
	var fm := get_node_or_null("/root/FarmManager")
	if inv == null:
		return

	if actor != null:
		var inter_anim := actor.get_node_or_null("InteractionAnimation")
		if inter_anim != null and inter_anim.has_method("start_interaction"):
			inter_anim.start_interaction("pickup", global_position)

	inv.add_item(resource_id, quantity)
	is_collected = true
	collected_day = fm.current_day if fm != null else 1
	visible = false
	if interactable != null:
		interactable.enabled = false


func on_day_advanced(current_day: int) -> void:
	if not is_collected:
		return
	if current_day - collected_day >= respawn_days:
		is_collected = false
		visible = true
		if interactable != null:
			interactable.enabled = true

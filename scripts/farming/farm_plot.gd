class_name FarmPlot
extends StaticBody3D

## Interactive soil plot supporting Empty -> Prepared -> Planted -> Watered
## -> 5 visual growth stages (0..4) -> Harvested.

enum State { EMPTY, PREPARED, PLANTED, MATURE }

@export var plot_id: String = "plot_01"
@export var required_garden_tier: int = 1

@onready var soil_mesh: MeshInstance3D = $SoilMesh
@onready var crop_visual: Node3D = $CropVisual
@onready var interactable: Interactable = $Interactable

var state: State = State.EMPTY
var crop_id: String = ""
var growth_stage: int = 0
var growth_days_elapsed: int = 0
var is_watered: bool = false

var _soil_mat: StandardMaterial3D
var _plant_mesh: MeshInstance3D
var _plant_mat: StandardMaterial3D


func _ready() -> void:
	_soil_mat = StandardMaterial3D.new()
	_soil_mat.roughness = 0.95
	if soil_mesh != null:
		soil_mesh.material_override = _soil_mat

	_plant_mesh = MeshInstance3D.new()
	_plant_mat = StandardMaterial3D.new()
	_plant_mat.roughness = 0.85
	_plant_mesh.material_override = _plant_mat
	if crop_visual != null:
		crop_visual.add_child(_plant_mesh)

	if interactable != null:
		interactable.interacted.connect(_on_interacted)

	var fm := get_node_or_null("/root/FarmManager")
	if fm != null and not (self in fm.plots_registry):
		fm.plots_registry.append(self)

	_refresh_visuals()


func _on_interacted(actor: Node) -> void:
	var fm := get_node_or_null("/root/FarmManager")
	var inv := get_node_or_null("/root/InventoryManager")
	if fm == null or inv == null:
		return
	if fm.garden_tier < required_garden_tier:
		fm.harvest_notification.emit("Unlock Garden Tier %d to use this plot." % required_garden_tier)
		return

	if state == State.MATURE:
		harvest(actor)
		return

	match fm.active_tool:
		"tool_hoe":
			prepare_soil()
		"tool_watering_can":
			water_plot()
		"tool_sickle":
			if state == State.MATURE:
				harvest(actor)
		_:
			plant_seed(fm.active_seed)

	# Convenience: if soil is already prepared and active_tool is hoe, allow planting active_seed if user switches or calls plant_seed
	_refresh_visuals()


func prepare_soil() -> bool:
	if state != State.EMPTY:
		return false
	state = State.PREPARED
	is_watered = false
	_refresh_visuals()
	return true


func plant_seed(seed_id: String) -> bool:
	if state != State.PREPARED or not crop_id.is_empty():
		return false
	var fm := get_node_or_null("/root/FarmManager")
	var inv := get_node_or_null("/root/InventoryManager")
	if fm == null or inv == null:
		return false
	var cdef: Dictionary = fm.get_crop_by_seed(seed_id)
	if cdef.is_empty() or not inv.has_item(seed_id, 1):
		return false
	inv.remove_item(seed_id, 1)
	crop_id = str(cdef["id"])
	state = State.PLANTED
	growth_stage = 0
	growth_days_elapsed = 0
	is_watered = false
	_refresh_visuals()
	return true


func water_plot() -> bool:
	if state != State.PLANTED or is_watered:
		return false
	is_watered = true
	_refresh_visuals()
	return true


func on_day_advanced() -> void:
	if state != State.PLANTED or not is_watered:
		return
	var fm := get_node_or_null("/root/FarmManager")
	if fm == null or not fm.crop_defs.has(crop_id):
		return
	var req_days := maxi(1, int(fm.crop_defs[crop_id].get("growth_days", 3)))
	growth_days_elapsed += 1
	is_watered = false
	var ratio := float(growth_days_elapsed) / float(req_days)
	growth_stage = clampi(int(round(ratio * 4.0)), 1, 4)
	if growth_days_elapsed >= req_days:
		growth_stage = 4
		state = State.MATURE
	_refresh_visuals()


func harvest(actor: Node = null) -> bool:
	if state != State.MATURE or crop_id.is_empty():
		return false
	var fm := get_node_or_null("/root/FarmManager")
	var inv := get_node_or_null("/root/InventoryManager")
	if fm == null or inv == null or not fm.crop_defs.has(crop_id):
		return false

	# Play Action_-_harvest.glb via CharacterInteractionAnimation if actor supports it
	if actor != null:
		var inter_anim := actor.get_node_or_null("InteractionAnimation")
		var anim_ctrl := actor.get_node_or_null("AnimationController")
		if inter_anim != null and inter_anim.has_method("start_interaction"):
			inter_anim.start_interaction("harvest_crop", global_position)
		elif anim_ctrl != null and anim_ctrl.has_method("play_action"):
			anim_ctrl.play_action("harvest")

	var cdef: Dictionary = fm.crop_defs[crop_id]
	var min_q := int(cdef.get("harvest_min", 1))
	var max_q := int(cdef.get("harvest_max", 2))
	var qty := randi_range(min_q, max_q)
	inv.add_item(str(cdef["harvest_id"]), qty)
	fm.record_harvest(str(cdef["name"]), qty)

	crop_id = ""
	growth_stage = 0
	growth_days_elapsed = 0
	is_watered = false
	state = State.PREPARED
	_refresh_visuals()
	return true


func _refresh_visuals() -> void:
	if _soil_mat != null:
		if state == State.EMPTY:
			_soil_mat.albedo_color = Color(0.54, 0.45, 0.34, 1.0)
		elif is_watered:
			_soil_mat.albedo_color = Color(0.24, 0.16, 0.10, 1.0)
		else:
			_soil_mat.albedo_color = Color(0.38, 0.27, 0.18, 1.0)

	if _plant_mesh != null:
		if state == State.EMPTY or state == State.PREPARED or crop_id.is_empty():
			_plant_mesh.visible = false
		else:
			_plant_mesh.visible = true
			var mesh_prim: PrimitiveMesh = BoxMesh.new() if growth_stage < 2 else CylinderMesh.new()
			var scale_y := 0.12 + float(growth_stage) * 0.18
			var scale_xz := 0.12 + float(growth_stage) * 0.08
			if mesh_prim is BoxMesh:
				(mesh_prim as BoxMesh).size = Vector3(scale_xz, scale_y, scale_xz)
			else:
				var cm := mesh_prim as CylinderMesh
				cm.top_radius = scale_xz * 0.65
				cm.bottom_radius = scale_xz * 0.45
				cm.height = scale_y
			_plant_mesh.mesh = mesh_prim
			_plant_mesh.position = Vector3(0.0, 0.08 + scale_y * 0.5, 0.0)

			var fm := get_node_or_null("/root/FarmManager")
			var bloom_col := Color(0.32, 0.72, 0.28, 1.0)
			if growth_stage >= 4 and fm != null and fm.crop_defs.has(crop_id):
				var arr: Array = fm.crop_defs[crop_id].get("color", [0.9, 0.7, 0.3, 1.0])
				bloom_col = Color(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))
			elif growth_stage >= 2:
				bloom_col = Color(0.26, 0.64, 0.24, 1.0)
			else:
				bloom_col = Color(0.48, 0.74, 0.34, 1.0)
			_plant_mat.albedo_color = bloom_col

	if interactable != null:
		match state:
			State.EMPTY:
				interactable.prompt_text = "Prepare Soil (Hoe)"
			State.PREPARED:
				interactable.prompt_text = "Plant Seed"
			State.PLANTED:
				interactable.prompt_text = "Watered (Growing)" if is_watered else "Water Crop"
			State.MATURE:
				interactable.prompt_text = "Harvest " + crop_id.capitalize()


func serialize() -> Dictionary:
	return {
		"state": int(state),
		"crop_id": crop_id,
		"growth_stage": growth_stage,
		"growth_days_elapsed": growth_days_elapsed,
		"is_watered": is_watered,
	}


func deserialize(data: Dictionary) -> void:
	state = int(data.get("state", 0)) as State
	crop_id = str(data.get("crop_id", ""))
	growth_stage = int(data.get("growth_stage", 0))
	growth_days_elapsed = int(data.get("growth_days_elapsed", 0))
	is_watered = bool(data.get("is_watered", false))
	_refresh_visuals()

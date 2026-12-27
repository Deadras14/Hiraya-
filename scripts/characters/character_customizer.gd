class_name CharacterCustomizer
extends Node

## Applies CharacterAppearanceData to a character's VisualRoot.
## Preserves original model PBR materials/textures on "default" preset.

@export var visual_root: Node3D
@export var appearance: CharacterAppearanceData

var _mesh_instances: Array[MeshInstance3D] = []
var _original_materials: Dictionary = {}


func _ready() -> void:
	if appearance == null:
		appearance = CharacterAppearanceData.new()
	_cache_meshes()
	apply_appearance(appearance)


func _cache_meshes() -> void:
	_mesh_instances.clear()
	_original_materials.clear()
	if visual_root == null:
		return
	for node in visual_root.find_children("*", "MeshInstance3D", true, false):
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			_mesh_instances.append(mi)
			var mats: Array[Material] = []
			if mi.mesh != null:
				for i in range(mi.mesh.get_surface_count()):
					mats.append(mi.get_active_material(i))
			_original_materials[mi] = mats


func apply_appearance(data: CharacterAppearanceData) -> void:
	if data == null:
		return
	appearance = data
	if _mesh_instances.is_empty():
		_cache_meshes()

	for mi in _mesh_instances:
		if mi.mesh == null:
			continue
		var orig_mats: Array = _original_materials.get(mi, [])
		for surf_idx in range(mi.mesh.get_surface_count()):
			if data.preset_id == "default":
				mi.set_surface_override_material(surf_idx, null)
			else:
				var base_mat: Material = orig_mats[surf_idx] if surf_idx < orig_mats.size() else null
				if base_mat is StandardMaterial3D:
					var dup := (base_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					dup.albedo_color = data.primary_color
					mi.set_surface_override_material(surf_idx, dup)
				else:
					var mat := StandardMaterial3D.new()
					mat.albedo_color = data.primary_color
					mat.roughness = 0.72
					mi.set_surface_override_material(surf_idx, mat)


func apply_preset(preset_id: String) -> void:
	if appearance == null:
		appearance = CharacterAppearanceData.new()
	for p in CharacterAppearanceData.get_available_presets():
		if p["id"] == preset_id:
			appearance.preset_id = preset_id
			appearance.primary_color = p["primary"]
			appearance.accent_color = p["accent"]
			apply_appearance(appearance)
			return

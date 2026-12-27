class_name CharacterCustomizer
extends Node
## Inspects Broadside 3D anime GLB rigs, applies wardrobe/material customization,
## attaches accessories to the 67-bone skeleton, and drives facial blendshape expressions.

static func apply_appearance(character_root: Node3D, appearance: Dictionary) -> void:
	if character_root == null:
		return
	var hair_col := Color.from_string(str(appearance.get("hair_tint", "#3B2F4A")), Color(0.23, 0.18, 0.29))
	var top_col := Color.from_string(str(appearance.get("top_tint", "#4F8A5B")), Color(0.31, 0.54, 0.36))
	var bottom_col := Color.from_string(str(appearance.get("bottom_tint", "#3D5A80")), Color(0.24, 0.35, 0.50))
	var skin_col := Color.from_string(str(appearance.get("skin_tint", "#F5D0B5")), Color(0.96, 0.82, 0.71))

	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(character_root, meshes)
	for mi in meshes:
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(s)
			if mat == null:
				continue
			var mat_name := mat.resource_name.to_lower()
			var mesh_name := mi.name.to_lower()
			var new_mat := mat.duplicate() as StandardMaterial3D
			if new_mat == null:
				continue
			# Subtle tinting while preserving hand-painted texture details
			if "hair" in mat_name or "hair" in mesh_name:
				new_mat.albedo_color = hair_col.lerp(Color.WHITE, 0.35)
			elif "shirt" in mat_name or "hoodie" in mat_name or "top" in mat_name or "jacket" in mat_name:
				new_mat.albedo_color = top_col.lerp(Color.WHITE, 0.25)
			elif "pants" in mat_name or "short" in mat_name or "skirt" in mat_name or "bottom" in mat_name:
				new_mat.albedo_color = bottom_col.lerp(Color.WHITE, 0.25)
			elif "skin" in mat_name or "body" in mat_name or "face" in mat_name:
				new_mat.albedo_color = skin_col.lerp(Color.WHITE, 0.55)
			mi.set_surface_override_material(s, new_mat)

	_attach_accessory(character_root, str(appearance.get("accessory", "none")))

static func _attach_accessory(character_root: Node3D, acc_id: String) -> void:
	var skel := _find_skeleton(character_root)
	if skel == null:
		return
	var old := skel.get_node_or_null("HirayaAccessoryMount")
	if old:
		old.queue_free()
	if acc_id == "none" or acc_id.is_empty():
		return
	var head_idx := skel.find_bone("Head")
	if head_idx == -1:
		head_idx = skel.find_bone("head")
	if head_idx == -1:
		return
	var bone_att := BoneAttachment3D.new()
	bone_att.name = "HirayaAccessoryMount"
	bone_att.bone_idx = head_idx
	skel.add_child(bone_att)

	if acc_id == "salakot":
		var hat := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.03
		cone.bottom_radius = 0.28
		cone.height = 0.11
		hat.mesh = cone
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.84, 0.68, 0.42)
		hat.material_override = mat
		hat.position = Vector3(0, 0.18, 0.0)
		bone_att.add_child(hat)
	elif acc_id == "flower_pin":
		var pin := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.045
		sph.height = 0.04
		pin.mesh = sph
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.98, 0.96, 0.90)
		pin.material_override = mat
		pin.position = Vector3(0.11, 0.12, 0.04)
		bone_att.add_child(pin)

static func set_expression(character_root: Node3D, expr_name: String) -> void:
	if character_root == null:
		return
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(character_root, meshes)
	for mi in meshes:
		if mi.mesh == null or mi.mesh.get_blend_shape_count() == 0:
			continue
		for i in range(mi.mesh.get_blend_shape_count()):
			var bs_name := str(mi.mesh.get_blend_shape_name(i)).to_lower()
			var weight := 0.0
			if expr_name == "smile" and ("happy" in bs_name or "smile" in bs_name or "joy" in bs_name):
				weight = 0.85
			elif expr_name == "surprised" and ("surpris" in bs_name or "shock" in bs_name):
				weight = 0.85
			elif expr_name == "sad" and ("sad" in bs_name or "sorrow" in bs_name):
				weight = 0.85
			mi.set_blend_shape_value(i, weight)

static func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node)
	for c in node.get_children():
		_collect_meshes(c, out)

static func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for c in node.get_children():
		var res := _find_skeleton(c)
		if res != null:
			return res
	return null

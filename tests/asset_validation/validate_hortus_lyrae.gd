extends Node

const BUILDING_SCENES := [
	"res://scenes/environment/buildings/BuildingLodgeHouse.tscn",
	"res://scenes/environment/buildings/BuildingRowhomeHouse.tscn",
	"res://scenes/environment/buildings/BuildingCurioGeneralStore.tscn",
	"res://scenes/environment/buildings/BuildingAmberworksBakery.tscn",
	"res://scenes/environment/buildings/BuildingBarn.tscn",
	"res://scenes/environment/buildings/BuildingWindmill.tscn",
	"res://scenes/environment/bridges/BridgeStoneStreet2.tscn",
	"res://scenes/environment/paths/FloorFlagstone4x4.tscn",
]

const SCENEFORGE_GLBS := [
	"res://assets/environment/japanese_village_nature/GLB/SM_Wafu_Sakura_Bloom_01.glb",
	"res://assets/environment/japanese_village_nature/GLB/SM_Wafu_MossRock_M_01.glb",
	"res://assets/environment/japanese_village_nature/GLB/SM_Wafu_Mod_Stream_Straight_01.glb",
]

const RIGGED_CHARACTERS := {
	"FemalePlayer": "res://assets/characters/player/female/anime-girl-in-casual-clothes_rigged.glb",
	"MalePlayer": "res://assets/characters/player/male/anime-man-character_rigged.glb",
	"FemaleNPC": "res://assets/characters/npcs/female/anime-woman-character_rigged.glb",
	"MaleNPC": "res://assets/characters/npcs/male/anime-style-boy-character_rigged.glb",
}

const ANIMATION_CLIPS := {
	"Idle": "res://assets/animations/kinemiq/idle/Idle_relaxed.glb",
	"Walk": "res://assets/animations/kinemiq/walking/Walk_forwards.glb",
	"Run": "res://assets/animations/kinemiq/running/Run_jog_forwards.glb",
	"Jump": "res://assets/animations/kinemiq/jumping/Jump_take_off.glb",
	"Sit": "res://assets/animations/kinemiq/sitting/Action_sit_down.glb",
	"Interact": "res://assets/animations/kinemiq/interaction/Action_interact.glb",
	"Harvest": "res://assets/animations/harvest/Action_-_harvest.glb",
}


func _ready() -> void:
	var errors := 0
	print("=== HIRAYA PHASE 1 DEEP ASSET VALIDATION ===")

	for path in BUILDING_SCENES:
		var packed := load(path) as PackedScene
		if packed == null:
			push_error("Failed to load building scene: " + path)
			errors += 1
			continue
		var inst := packed.instantiate()
		add_child(inst)
		var meshes := _count_type(inst, "MeshInstance3D")
		var bodies := _count_type(inst, "StaticBody3D")
		var shapes := _count_type(inst, "CollisionShape3D")
		print("[BUILDING] %s | meshes=%d bodies=%d shapes=%d" % [path.get_file(), meshes, bodies, shapes])
		inst.queue_free()

	for path in SCENEFORGE_GLBS:
		var packed := load(path) as PackedScene
		if packed == null:
			push_error("Failed to load SceneForge GLB: " + path)
			errors += 1
			continue
		var inst := packed.instantiate()
		add_child(inst)
		var meshes := _count_type(inst, "MeshInstance3D")
		var shapes := _count_type(inst, "CollisionShape3D")
		print("[SCENEFORGE] %s | meshes=%d collision_shapes=%d" % [path.get_file(), meshes, shapes])
		inst.queue_free()

	for char_name in RIGGED_CHARACTERS.keys():
		var char_path: String = RIGGED_CHARACTERS[char_name]
		var char_packed := load(char_path) as PackedScene
		if char_packed == null:
			push_error("Failed to load character: " + char_path)
			errors += 1
			continue
		var char_inst := char_packed.instantiate()
		add_child(char_inst)
		var skel := char_inst.find_child("Skeleton3D", true, false) as Skeleton3D
		var mesh := char_inst.find_child("MeshInstance3D", true, false) as MeshInstance3D
		var bone_count := skel.get_bone_count() if skel != null else 0
		var mat_count := mesh.get_surface_override_material_count() if mesh != null else 0
		var results := []
		for anim_key in ANIMATION_CLIPS.keys():
			var mapped := _test_anim_mapping(skel, ANIMATION_CLIPS[anim_key])
			results.append("%s=%d" % [anim_key, mapped])
		print("[CHAR] %s | bones=%d surf_mats=%d | mapped_tracks: %s" % [
			char_name, bone_count, mat_count, ", ".join(results)
		])
		char_inst.queue_free()

	print("=== VALIDATION COMPLETE (errors=%d) ===" % errors)
	get_tree().quit(0 if errors == 0 else 1)


func _test_anim_mapping(skel: Skeleton3D, anim_path: String) -> int:
	if skel == null:
		return 0
	var packed := load(anim_path) as PackedScene
	if packed == null:
		return -1
	var inst := packed.instantiate()
	var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		inst.queue_free()
		return 0
	var list := ap.get_animation_list()
	var anim: Animation = null
	for an in list:
		if an != "RESET":
			anim = ap.get_animation(an)
			break
	if anim == null:
		inst.queue_free()
		return 0
	var mapped := 0
	for i in range(anim.get_track_count()):
		var track_path := String(anim.track_get_path(i))
		var bone_name := track_path.get_file()
		var colon := bone_name.find(":")
		if colon != -1:
			bone_name = bone_name.substr(colon + 1)
		if skel.find_bone(bone_name) != -1:
			mapped += 1
	if mapped == 0 and anim.get_track_count() > 0:
		print("  [DEBUG] %s -> track0=%s (count=%d)" % [anim_path.get_file(), String(anim.track_get_path(0)), anim.get_track_count()])
	inst.queue_free()
	return mapped


func _count_type(root: Node, type_name: String) -> int:
	var count := 1 if root.is_class(type_name) else 0
	for child in root.get_children():
		count += _count_type(child, type_name)
	return count

extends Node

const TEST_SCENES: Array[String] = [
	"res://tests/characters/character_selection_preview.tscn",
	"res://scenes/ui/CharacterSelection.tscn",
	"res://tests/characters/player_character_test.tscn",
	"res://tests/characters/player_movement_test.tscn",
	"res://tests/characters/player_camera_test.tscn",
	"res://tests/characters/customization_test.tscn",
	"res://tests/characters/npc_base_test.tscn",
]

const RIGGED_MODELS: Array[String] = [
	"res://assets/characters/player/female/anime-girl-in-casual-clothes_rigged.glb",
	"res://assets/characters/player/male/anime-man-character_rigged.glb",
	"res://assets/characters/npcs/female/anime-woman-character_rigged.glb",
	"res://assets/characters/npcs/male/anime-style-boy-character_rigged.glb",
]


func _ready() -> void:
	print("=== HIRAYA PHASE 3 APPROVED CHARACTER VALIDATION ===")
	var is_headless := DisplayServer.get_name() == "headless"
	var out_dir := "/Users/emerson/HIRAYA/documentation/screenshots/phase3"
	if not is_headless:
		DirAccess.make_dir_recursive_absolute(out_dir)

	# Ensure default female is selected at start
	CharacterSelection.save_selected_character("female")

	# 1. Verify all 4 rigged models have valid Skeleton3D (23 bones) & test KinemIQ playback
	for mp in RIGGED_MODELS:
		var inst := (load(mp) as PackedScene).instantiate()
		var skel := inst.find_child("Skeleton3D", true, false) as Skeleton3D
		var bones := skel.get_bone_count() if skel != null else 0
		print("[TEST] Rigged model %s -> Skeleton3D bones = %d" % [mp.get_file(), bones])
		if bones != 23:
			push_error("Expected 23 bones on " + mp)
			get_tree().quit(1)
			return
		inst.queue_free()

	# Test KinemIQ Walk_forwards playback on Female rigged model
	var fem_inst := (load(RIGGED_MODELS[0]) as PackedScene).instantiate()
	add_child(fem_inst)
	var f_skel := fem_inst.find_child("Skeleton3D", true, false) as Skeleton3D
	var ap := AnimationPlayer.new()
	fem_inst.add_child(ap)
	var walk_scene := (load("res://assets/animations/kinemiq/walking/Walk_forwards.glb") as PackedScene).instantiate()
	var walk_ap := walk_scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var lib := AnimationLibrary.new()
	var mapped_tracks := 0
	for an in walk_ap.get_animation_list():
		if an == "RESET":
			continue
		var anim := walk_ap.get_animation(an).duplicate() as Animation
		var skel_rel := String(fem_inst.get_path_to(f_skel))
		for t in range(anim.get_track_count() - 1, -1, -1):
			var np := String(anim.track_get_path(t))
			var bone := np.get_file()
			if f_skel.find_bone(bone) != -1:
				anim.track_set_path(t, NodePath(skel_rel + ":" + bone))
				mapped_tracks += 1
			else:
				anim.remove_track(t)
		lib.add_animation("Walk_forwards", anim)
	walk_scene.queue_free()
	ap.add_animation_library("kinemiq", lib)
	ap.play("kinemiq/Walk_forwards")
	await get_tree().process_frame
	print("[TEST] KinemIQ Walk_forwards mapped %d tracks onto Female character" % mapped_tracks)
	if mapped_tracks < 15:
		push_error("KinemIQ animation mapping failed!")
		get_tree().quit(1)
		return
	fem_inst.queue_free()
	await get_tree().process_frame

	# 2. Test Player inside Village.tscn
	var village := (load("res://scenes/world/village/Village.tscn") as PackedScene).instantiate()
	add_child(village)
	for i in range(15):
		await get_tree().physics_frame

	var player := village.get_node("Player") as PlayerController
	var skel := player.get_skeleton()
	var bone_count := skel.get_bone_count() if skel != null else 0
	print("[TEST] Player in Village skeleton bones = %d, on_floor = %s" % [bone_count, str(player.is_on_floor())])
	if bone_count != 23 or not player.is_on_floor():
		push_error("Invalid player skeleton or ground state in Village!")
		get_tree().quit(1)
		return

	# Straight vs Diagonal speed test
	player.set_test_move_input(Vector2(0, -1))
	for i in range(25):
		await get_tree().physics_frame
	var straight_speed := Vector2(player.velocity.x, player.velocity.z).length()
	player.set_test_move_input(Vector2(1, -1))
	for i in range(25):
		await get_tree().physics_frame
	var diag_speed := Vector2(player.velocity.x, player.velocity.z).length()
	player.set_test_move_input(Vector2.ZERO)
	print("[TEST] Straight speed = %.2f m/s | Diagonal speed = %.2f m/s" % [straight_speed, diag_speed])
	if absf(straight_speed - diag_speed) > 0.35 or straight_speed < 3.5:
		push_error("Diagonal movement not normalized!")
		get_tree().quit(1)
		return

	# Building collision test
	player.global_position = Vector3(0.0, 0.1, 1.0)
	player.set_test_move_input(Vector2(0, -1))
	for i in range(45):
		await get_tree().physics_frame
	player.set_test_move_input(Vector2.ZERO)
	print("[TEST] Building collision in Village stopped player at Z=%.2f" % player.global_position.z)
	if player.global_position.z <= -3.5:
		push_error("Player walked through LandmarkBellTower!")
		get_tree().quit(1)
		return

	# Test switching to MalePlayer model & back
	player.set_character_model("male")
	await get_tree().process_frame
	print("[TEST] Switched Player model to male -> bones = %d" % player.get_skeleton().get_bone_count())
	player.set_character_model("female")
	await get_tree().process_frame

	if not is_headless:
		player.global_position = Vector3(0.0, 0.1, 5.5)
		player.visual_root.rotation.y = PI
		for i in range(30):
			await get_tree().physics_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("01_player_in_village.png"))
		print("[SCREENSHOT] Saved: 01_player_in_village.png")

	village.queue_free()
	await get_tree().process_frame

	# 3. Test all 7 scenes (5 test scenes + character_selection_preview + CharacterSelection)
	for sp in TEST_SCENES:
		var inst := (load(sp) as PackedScene).instantiate()
		add_child(inst)
		for i in range(6):
			await get_tree().physics_frame

		if sp.ends_with("player_camera_test.tscn"):
			var p := inst.get_node("Player") as PlayerController
			var cam_dist := p.camera_rig.camera.global_position.distance_to(p.camera_rig.global_position)
			print("[TEST] Camera SpringArm distance near wall = %.2fm (default %.2fm)" % [cam_dist, p.camera_rig.default_distance])
			if cam_dist >= p.camera_rig.default_distance - 0.5:
				push_error("Camera SpringArm did not pull in!")
				get_tree().quit(1)
				return

		if sp.ends_with("npc_base_test.tscn"):
			var p := inst.get_node("Player") as PlayerController
			var target := p.interaction.get_current_target()
			print("[TEST] NPC Interaction target = %s" % [target.display_name if target != null else "NONE"])
			if target == null:
				push_error("PlayerInteraction did not detect FemaleNPC/MaleNPC!")
				get_tree().quit(1)
				return

		if sp.ends_with("CharacterSelection.tscn"):
			var cs := inst as CharacterSelection
			cs.select_character("male")
			cs.select_character("female")
			print("[TEST] CharacterSelection UI toggled male/female cleanly")

		if not is_headless:
			await get_tree().process_frame
			await get_tree().process_frame
			var shot := sp.get_file().get_basename() + ".png"
			get_viewport().get_texture().get_image().save_png(out_dir.path_join(shot))
			print("[SCREENSHOT] Saved: ", shot)

		print("[PASS] Verified: ", sp)
		inst.queue_free()
		await get_tree().process_frame

	print("=== PHASE 3 APPROVED CHARACTER VALIDATION COMPLETE: ALL PASSED ===")
	get_tree().quit(0)

extends Node

const VILLAGE_SCENE := "res://scenes/world/village/Village.tscn"

const CAMERA_SHOTS: Array[Dictionary] = [
	{"name": "01_full_village_overview", "pos": Vector3(-5.0, 48.0, 68.0), "target": Vector3(0.0, 0.0, -4.0)},
	{"name": "02_village_center", "pos": Vector3(11.0, 9.0, 14.0), "target": Vector3(0.0, 2.0, -3.0)},
	{"name": "03_residential_district", "pos": Vector3(-16.0, 9.0, 12.0), "target": Vector3(-31.0, 2.0, -1.0)},
	{"name": "04_commercial_district", "pos": Vector3(-14.0, 10.0, -18.0), "target": Vector3(-32.0, 2.0, -34.0)},
	{"name": "05_farming_district", "pos": Vector3(10.0, 9.0, -16.0), "target": Vector3(-4.0, 2.0, -34.0)},
	{"name": "06_river_and_bridges", "pos": Vector3(22.0, 14.0, 22.0), "target": Vector3(22.0, 0.0, -8.0)},
	{"name": "07_nature_and_forest_entrance", "pos": Vector3(24.0, 10.0, 14.0), "target": Vector3(44.0, 2.0, -2.0)},
	{"name": "08_community_park", "pos": Vector3(12.0, 9.0, 48.0), "target": Vector3(0.0, 1.5, 33.0)},
]


func _ready() -> void:
	print("=== HIRAYA PHASE 2 ENVIRONMENT VALIDATION ===")
	var packed := load(VILLAGE_SCENE) as PackedScene
	assert(packed != null, "Failed to load Village.tscn")
	var village := packed.instantiate()
	add_child(village)

	# 1. Verify all 6 districts exist
	var required_districts := [
		"VillageCenter", "ResidentialDistrict", "CommercialDistrict",
		"FarmingDistrict", "NatureDistrict", "CommunityPark"
	]
	var districts_node := village.get_node("Districts")
	for d in required_districts:
		assert(districts_node.has_node(d), "Missing district: " + d)
	print("[PASS] All 6 districts present in Village.tscn")

	# 2. Physics & Collision Probe
	var probe := _create_test_probe()
	village.add_child(probe)
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Test A: Bridge crossing at Z = 0 (X = 12 -> X = 32)
	probe.global_position = Vector3(12.0, 0.2, 0.0)
	await _walk_probe(probe, Vector3(1, 0, 0), 8.0, 160)
	print("[TEST] Main bridge crossing X=%.2f Y=%.2f" % [probe.global_position.x, probe.global_position.y])
	if probe.global_position.x <= 29.0 or probe.global_position.y <= -0.2:
		push_error("Main bridge crossing failed!")
		get_tree().quit(1)
		return

	# Test B: North bridge crossing at Z = -26 (X = 12 -> X = 32)
	probe.global_position = Vector3(12.0, 0.2, -26.0)
	await _walk_probe(probe, Vector3(1, 0, 0), 8.0, 160)
	print("[TEST] North bridge crossing X=%.2f Y=%.2f" % [probe.global_position.x, probe.global_position.y])
	if probe.global_position.x <= 29.0 or probe.global_position.y <= -0.2:
		push_error("North bridge crossing failed!")
		get_tree().quit(1)
		return

	# Test C: Riverbank boundary at Z = 10 (no bridge) blocks entry at X ~ 15.6
	probe.global_position = Vector3(13.0, 0.2, 10.0)
	await _walk_probe(probe, Vector3(1, 0, 0), 6.0, 40)
	print("[TEST] Riverbank boundary stopped probe at X=%.2f" % probe.global_position.x)
	if probe.global_position.x >= 16.0:
		push_error("Probe crossed into river without a bridge!")
		get_tree().quit(1)
		return

	# Test D: Solid building collision (LandmarkBellTower at (0, 0, -5.2))
	probe.global_position = Vector3(0.0, 0.2, 1.5)
	await _walk_probe(probe, Vector3(0, 0, -1), 6.0, 40)
	print("[TEST] Building collision stopped probe at Z=%.2f" % probe.global_position.z)
	if probe.global_position.z <= -4.0:
		push_error("Probe walked through LandmarkBellTower!")
		get_tree().quit(1)
		return

	probe.queue_free()

	# 3. Capture 8 Required Screenshots if running with renderer
	var is_headless := DisplayServer.get_name() == "headless"
	if not is_headless:
		var out_dir := "/Users/emerson/HIRAYA/documentation/screenshots/phase2"
		DirAccess.make_dir_recursive_absolute(out_dir)
		var cam := Camera3D.new()
		cam.far = 250.0
		village.add_child(cam)
		cam.current = true
		for shot in CAMERA_SHOTS:
			cam.global_position = shot["pos"]
			cam.look_at(shot["target"], Vector3.UP)
			await get_tree().process_frame
			await get_tree().process_frame
			var img := get_viewport().get_texture().get_image()
			var path := out_dir.path_join(shot["name"] + ".png")
			img.save_png(path)
			print("[SCREENSHOT] Saved: ", shot["name"] + ".png")
		cam.queue_free()

	print("=== PHASE 2 ENVIRONMENT VALIDATION COMPLETE: ALL CHECKS PASSED ===")
	get_tree().quit(0)


func _create_test_probe() -> CharacterBody3D:
	var body := CharacterBody3D.new()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	col.shape = cap
	col.position = Vector3(0, 0.85, 0)
	body.add_child(col)
	return body


func _walk_probe(probe: CharacterBody3D, dir: Vector3, speed: float, steps: int) -> bool:
	for i in range(steps):
		probe.velocity = dir.normalized() * speed + Vector3(0, -4.0, 0)
		probe.move_and_slide()
		await get_tree().physics_frame
	return true

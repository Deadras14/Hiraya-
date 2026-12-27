extends Node

const VILLAGE_SCENE := "res://scenes/world/village/Village.tscn"


func _ready() -> void:
	print("=== HIRAYA PHASE 6 FARMING, CROP GROWTH & GATHERING VALIDATION ===")
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate()
	add_child(village)
	await get_tree().process_frame
	await get_tree().physics_frame

	var res_dist := village.get_node("Districts/ResidentialDistrict")
	var plots_root := res_dist.get_node("GrandmasGardenPlots")
	var p1 := plots_root.get_node("Plot1") as FarmPlot
	var p2 := plots_root.get_node("Plot2") as FarmPlot
	var p3 := plots_root.get_node("Plot3") as FarmPlot
	var p4 := plots_root.get_node("Plot4") as FarmPlot
	var p5 := plots_root.get_node("Plot5") as FarmPlot
	var player := village.get_node("Player") as PlayerController

	# 1. Invalid watering / immature harvest guards
	assert(not p1.water_plot(), "Should not water empty plot")
	assert(not p1.harvest(player), "Should not harvest empty plot")

	# 2. Prepare soil & plant 4 starter plots (carrot, sunflower, radish, tulip)
	for p in [p1, p2, p3, p4]:
		assert(p.prepare_soil(), "Failed prepare_soil")
	assert(p1.plant_seed("seed_carrot"), "Failed plant carrot")
	assert(not p1.plant_seed("seed_tomato"), "Should not allow double-planting on same plot")
	assert(p2.plant_seed("seed_sunflower"), "Failed plant sunflower")
	assert(p3.plant_seed("seed_radish"), "Failed plant radish")
	assert(p4.plant_seed("seed_tulip"), "Failed plant tulip")
	print("[PASS] Soil preparation, planting, and double-plant guard verified")

	# Capture early-stage screenshot if rendering
	var is_headless := DisplayServer.get_name() == "headless"
	var cam: Camera3D = null
	var out_dir := "/Users/emerson/HIRAYA/documentation/screenshots/phase6"
	if not is_headless:
		DirAccess.make_dir_recursive_absolute(out_dir)
		cam = Camera3D.new()
		cam.far = 250.0
		village.add_child(cam)
		cam.current = true
		cam.global_position = Vector3(-12.5, 4.2, -1.2)
		cam.look_at(Vector3(-16.5, 0.4, -5.8), Vector3.UP)
		await get_tree().process_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("01_garden_planted.png"))
		print("[SCREENSHOT] Saved: 01_garden_planted.png")

	# 3. Water & advance days through visible growth stages
	for d in range(3):
		for p in [p1, p2, p3, p4]:
			if p.state == FarmPlot.State.PLANTED:
				assert(p.water_plot(), "Failed water_plot")
				assert(not p.water_plot(), "Should not double-water same day")
		FarmManager.advance_day()

	assert(p1.state == FarmPlot.State.MATURE and p1.growth_stage == 4, "Carrot should be mature at Day 4")
	assert(p2.state == FarmPlot.State.MATURE and p2.growth_stage == 4, "Sunflower should be mature at Day 4")
	assert(p3.state == FarmPlot.State.MATURE, "Radish should be mature")
	assert(p4.state == FarmPlot.State.MATURE, "Tulip should be mature")
	print("[PASS] Watering & 5-stage crop growth progression verified")

	if not is_headless and cam != null:
		await get_tree().process_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(out_dir.path_join("02_garden_mature.png"))
		print("[SCREENSHOT] Saved: 02_garden_mature.png")
		cam.queue_free()

	# 4. Harvest crops & verify inventory + garden tier 2 unlock + quest flag hook
	for p in [p1, p2, p3, p4]:
		assert(p.harvest(player), "Failed harvest")
		assert(p.state == FarmPlot.State.PREPARED, "Plot should reset to PREPARED after harvest")
	assert(InventoryManager.get_count("crop_carrot") >= 1, "Carrot missing from inventory")
	assert(InventoryManager.get_count("flower_sunflower") >= 1, "Sunflower missing from inventory")
	assert(StoryManager.has_flag("aiko_yuna_flowers"), "Flower harvest did not trigger quest flag")
	assert(FarmManager.garden_tier >= 2, "Garden Tier 2 did not unlock after harvests")
	assert(p5.prepare_soil(), "Tier 2 expansion plot should now be usable")
	print("[PASS] Harvesting, Inventory rewards, Quest hook & Tier 2 expansion verified")

	# 5. Gathering & day-based renewal
	var wf := plots_root.get_node("WildflowersGather") as GatherableResource
	wf._on_interacted(player)
	assert(wf.is_collected and not wf.visible, "Wildflowers should be collected")
	assert(InventoryManager.get_count("res_wildflowers") >= 1, "Wildflowers not added to inventory")
	FarmManager.advance_day()
	FarmManager.advance_day()
	assert(not wf.is_collected and wf.visible, "Wildflowers did not respawn after 2 days")
	print("[PASS] Gathering & 2-day resource renewal verified")

	village.queue_free()
	print("=== PHASE 6 FARMING & GATHERING VALIDATION COMPLETE: ALL PASSED ===")
	get_tree().quit(0)

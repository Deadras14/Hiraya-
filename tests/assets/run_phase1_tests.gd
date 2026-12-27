extends Node

const TEST_SCENES: Array[String] = [
	"res://tests/assets/building_asset_test.tscn",
	"res://tests/assets/animation_asset_test.tscn",
	"res://tests/assets/harvest_animation_test.tscn",
	"res://tests/assets/vrm_import_test.tscn",
	"res://tests/assets/dialogue_gui_test.tscn",
	"res://tests/assets/character_asset_test.tscn",
]


func _ready() -> void:
	print("=== HIRAYA PHASE 1 ASSET VALIDATION ===")
	var is_headless := DisplayServer.get_name() == "headless"
	var out_dir := "/Users/emerson/HIRAYA/documentation/screenshots"
	if not is_headless:
		DirAccess.make_dir_recursive_absolute(out_dir)

	var passed := 0
	for scene_path in TEST_SCENES:
		if not ResourceLoader.exists(scene_path):
			push_error("MISSING TEST SCENE: " + scene_path)
			continue
		var packed := load(scene_path) as PackedScene
		if packed == null:
			push_error("FAILED TO LOAD SCENE: " + scene_path)
			continue
		var inst := packed.instantiate()
		add_child(inst)
		await get_tree().process_frame
		await get_tree().process_frame

		if not is_headless:
			var img := get_viewport().get_texture().get_image()
			var shot_name := scene_path.get_file().get_basename() + ".png"
			img.save_png(out_dir.path_join(shot_name))
			print("[SCREENSHOT] Saved: ", shot_name)

		print("[PASS] Instantiated & verified: ", scene_path)
		passed += 1
		inst.queue_free()
		await get_tree().process_frame

	print("=== SUMMARY: %d/%d Phase 1 test scenes passed ===" % [passed, TEST_SCENES.size()])
	get_tree().quit(0 if passed == TEST_SCENES.size() else 1)

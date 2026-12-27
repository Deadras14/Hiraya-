extends Node

const PREVIEW_SCENES: Array[String] = [
	"res://tests/assets/character_preview.tscn",
	"res://tests/assets/building_preview.tscn",
	"res://tests/assets/animation_preview.tscn",
	"res://tests/assets/harvest_preview.tscn",
	"res://tests/assets/dialogue_gui_preview.tscn",
	"res://tests/assets/vrm_addon_test.tscn",
]


func _ready() -> void:
	print("=== HIRAYA PHASE 1 VALIDATION ===")
	var is_headless := DisplayServer.get_name() == "headless"
	var out_dir := "/Users/emerson/HIRAYA/documentation/screenshots/phase1"
	if not is_headless:
		DirAccess.make_dir_recursive_absolute(out_dir)

	var passed := 0
	for sp in PREVIEW_SCENES:
		if not ResourceLoader.exists(sp):
			push_error("Missing preview scene: " + sp)
			continue
		var inst := (load(sp) as PackedScene).instantiate()
		add_child(inst)
		await get_tree().process_frame
		await get_tree().process_frame

		if not is_headless:
			var shot := sp.get_file().get_basename() + ".png"
			get_viewport().get_texture().get_image().save_png(out_dir.path_join(shot))
			print("[SCREENSHOT] Saved: ", shot)

		print("[PASS] Verified: ", sp)
		passed += 1
		inst.queue_free()
		await get_tree().process_frame

	print("=== PHASE 1 VALIDATION SUMMARY: %d/%d PASSED ===" % [passed, PREVIEW_SCENES.size()])
	get_tree().quit(0 if passed == PREVIEW_SCENES.size() else 1)

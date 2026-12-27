extends Node
## Launches rendered scenes and saves screenshots for visual QA inspection.

const OUT_DIR := "/Users/emerson/.gemini/antigravity/brain/70c9bd85-ed67-4d39-9a85-9986b6efb346/scratch"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)

	# 1. Capture Character Creation
	var cc_res := load("res://scenes/ui/character_creation.tscn") as PackedScene
	var cc := cc_res.instantiate()
	get_tree().root.add_child.call_deferred(cc)
	for i in range(15):
		await get_tree().process_frame
	await _save_shot("01_character_creation.png")
	cc.queue_free()
	await get_tree().process_frame

	# 2. Capture Village World (with HUD)
	GameManager.is_new_game = false
	var vw_res := load("res://scenes/environments/village_world.tscn") as PackedScene
	var vw := vw_res.instantiate()
	get_tree().root.add_child.call_deferred(vw)
	for i in range(20):
		await get_tree().process_frame
	await _save_shot("02_village_world_hud.png")

	# 3. Capture 3D Cinematic Dialogue with Tita Marisol
	var npcs := get_tree().get_nodes_in_group("npcs")
	if not npcs.is_empty():
		var marisol := npcs[0] as NPCController
		vw.player.global_position = marisol.global_position + Vector3(0, 0, 1.8)
		marisol.interact(vw.player)
		for i in range(35):
			await get_tree().process_frame
		await _save_shot("03_cinematic_dialogue.png")
		DialogueManager.end_dialogue()

	vw.queue_free()
	print("VISUAL_INSPECT_DONE")
	get_tree().quit(0)

func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png(OUT_DIR + "/" + filename)
		print("Saved screenshot: ", filename)

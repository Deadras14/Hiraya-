extends Node

const VILLAGE_SCENE := "res://scenes/world/village/Village.tscn"


func _ready() -> void:
	print("=== HIRAYA PHASE 5 STORY, NPC, DIALOGUE, FRIENDSHIP & QUEST VALIDATION ===")
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate()
	add_child(village)
	await get_tree().process_frame
	await get_tree().physics_frame

	var spawner := village.get_node("VillageNPCs") as VillageNPCSpawner
	var player := village.get_node("Player") as PlayerController
	var dlg_ui := village.get_node("DialogueUI") as DialogueUI

	# 1. Verify all 10 named residents spawned
	assert(spawner.spawned_npcs.size() == 10, "Expected 10 villagers, got %d" % spawner.spawned_npcs.size())
	for id in ["aiko", "haru", "mei", "ren", "yuna", "kenji", "sora", "hana", "taro", "emi"]:
		assert(spawner.spawned_npcs.has(id), "Missing NPC: " + id)
	print("[PASS] 10 named residents spawned in Village.tscn")

	# 2. Verify NPC daily schedule & navigation movement
	var emi: NPCBase = spawner.spawned_npcs["emi"]
	var start_pos := emi.global_position
	spawner.set_all_time_slot("evening")
	for i in range(20):
		await get_tree().physics_frame
	assert(emi.global_position.distance_to(start_pos) > 0.1, "Emi did not move along evening schedule")
	assert(emi.is_on_floor(), "Emi is not grounded on floor")
	print("[PASS] NPC schedule navigation & grounding verified (Emi moved %.2fm)" % emi.global_position.distance_to(start_pos))

	# 3. Verify Interaction -> DialogueUI -> Duplicate Guard -> Choices -> History -> Close
	var aiko: NPCBase = spawner.spawned_npcs["aiko"]
	player.global_position = aiko.global_position + Vector3(0, 0, 1.4)
	aiko.interactable.interact(player)
	await get_tree().process_frame
	assert(DialogueManager.is_open and dlg_ui.visible, "DialogueUI did not open on NPC interaction")
	assert(not DialogueManager.start_dialogue("haru"), "Duplicate dialogue window was allowed")
	assert(DialogueManager.dialogue_history.size() >= 1, "Dialogue history empty")
	print("[PASS] NPC interaction opened DialogueUI, duplicate guard & history verified")

	# Capture live screenshot with DialogueUI open in Village if rendering
	if DisplayServer.get_name() != "headless":
		var out_dir := "/Users/emerson/HIRAYA/documentation/screenshots/phase5"
		DirAccess.make_dir_recursive_absolute(out_dir)
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(out_dir.path_join("village_dialogue.png"))
			print("[SCREENSHOT] Saved: village_dialogue.png")

	# 4. Play through Aiko -> Yuna -> Aiko quest & verify Friendship + Chapter progression
	DialogueManager.choose(0)  # Aiko offers quest_aiko_garden + sets met_three_villagers
	assert(QuestManager.is_quest_active("quest_aiko_garden"), "quest_aiko_garden not started")
	assert(2 in StoryManager.unlocked_chapters, "Chapter 2 did not unlock")
	DialogueManager.close_dialogue()
	assert(not dlg_ui.visible, "DialogueUI did not close")

	DialogueManager.start_dialogue("yuna")
	DialogueManager.choose(0)  # Yuna gives wildflower seeds (sets aiko_yuna_flowers)
	DialogueManager.close_dialogue()

	DialogueManager.start_dialogue("aiko")
	DialogueManager.choose(0)  # Offer branch
	DialogueManager.choose(0)  # Complete quest_aiko_garden
	DialogueManager.close_dialogue()
	assert(QuestManager.is_quest_completed("quest_aiko_garden"), "quest_aiko_garden did not complete")
	assert(RelationshipManager.get_score("aiko") >= 25, "Aiko friendship did not increase")
	assert(RelationshipManager.get_hearts("aiko") >= 1, "Aiko 1-heart milestone not reached")
	print("[PASS] Personal quest completion, friendship milestone (%d pts / %d hearts), and Chapter 2 unlock verified" % [
		RelationshipManager.get_score("aiko"), RelationshipManager.get_hearts("aiko")
	])

	# 5. Verify full 10-quest -> Chapter 8 progression offline
	for qid in [
		"quest_haru_recipe", "quest_mei_tea", "quest_ren_keepsake",
		"quest_yuna_garden", "quest_kenji_pier", "quest_sora_records",
		"quest_hana_memories", "quest_taro_past", "quest_emi_festival"
	]:
		QuestManager.start_quest(qid)
		QuestManager.complete_quest(qid)
	StoryManager.set_flag("visited_community_park", true)
	StoryManager.set_flag("taro_hint_revealed", true)
	StoryManager.set_flag("festival_ready", true)
	assert(StoryManager.current_chapter == 8, "Expected Chapter 8 unlocked, got %d" % StoryManager.current_chapter)
	print("[PASS] All 8 Story Chapters unlocked cleanly (current_chapter=%d)" % StoryManager.current_chapter)

	village.queue_free()
	print("=== PHASE 5 VALIDATION COMPLETE: ALL PASSED ===")
	get_tree().quit(0)

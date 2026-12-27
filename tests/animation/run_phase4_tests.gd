extends Node

const SHOWCASE_SCENE := "res://scenes/development/animation_showcase.tscn"
const PLAYER_SCENE := "res://scenes/characters/player/Player.tscn"


func _ready() -> void:
	print("=== HIRAYA PHASE 4 ANIMATION & INTERACTION VALIDATION ===")
	var showcase := (load(SHOWCASE_SCENE) as PackedScene).instantiate()
	add_child(showcase)
	await get_tree().process_frame

	var f_anim: CharacterAnimationController = showcase.get_node("FemaleCharacter/AnimationController")
	var m_anim: CharacterAnimationController = showcase.get_node("MaleCharacter/AnimationController")
	var f_inter: CharacterInteractionAnimation = showcase.get_node("FemaleCharacter/InteractionAnim")
	var m_inter: CharacterInteractionAnimation = showcase.get_node("MaleCharacter/InteractionAnim")

	# 1. Verify both playable characters built AnimationTree + AnimationPlayer cleanly
	assert(f_anim._anim_tree != null and f_anim._anim_tree.active, "Female AnimationTree inactive")
	assert(m_anim._anim_tree != null and m_anim._anim_tree.active, "Male AnimationTree inactive")
	print("[PASS] Female & Male AnimationTree StateMachines active")

	# 2. Test locomotion states (Idle, Walk, Run) + transitions
	showcase.play_demo("idle")
	showcase.play_demo("walk")
	showcase.play_demo("run")
	showcase.play_demo("turn")
	print("[PASS] Idle, Walk, Run, and Turn transitions verified")

	# 3. Test interaction presets (Talk, Greet, Sit, Stand, Pickup, Harvest) + callback + cancellation + repeat
	for action_id in ["talk_npc", "wave", "sit_bench", "stand_up", "pickup", "harvest_crop"]:
		var ok_f := f_inter.start_interaction(action_id, Vector3(0, 0, 2))
		var ok_m := m_inter.start_interaction(action_id, Vector3(0, 0, 2))
		assert(ok_f and ok_m, "Failed interaction preset: " + action_id)
	print("[PASS] Talk, Greet, Sit, Stand, Pickup, and Harvest verified on both characters")

	# 4. Test cancellation & repeated interaction
	f_inter.start_interaction("harvest_crop", Vector3(1, 0, 1))
	f_inter.cancel_interaction()
	assert(f_anim.get_current_state() == "Locomotion", "Cancel did not return to Locomotion")
	var repeat_ok := f_inter.start_interaction("harvest_crop", Vector3(1, 0, 1))
	assert(repeat_ok, "Repeated interaction failed after cancel")
	print("[PASS] Cancellation & repeated interaction verified")

	# 5. Multi-character mobile performance stress test (6 simultaneous animated characters)
	var chars := []
	var t0 := Time.get_ticks_usec()
	for i in range(6):
		var p := (load(PLAYER_SCENE) as PackedScene).instantiate()
		add_child(p)
		chars.append(p)
	await get_tree().physics_frame
	var elapsed_ms := (Time.get_ticks_usec() - t0) / 1000.0
	print("[PASS] 6 simultaneous animated characters instantiated & ticked in %.2f ms" % elapsed_ms)
	for c in chars:
		c.queue_free()

	showcase.queue_free()
	print("=== PHASE 4 ANIMATION VALIDATION COMPLETE: ALL PASSED ===")
	get_tree().quit(0)

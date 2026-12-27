extends Node3D

@onready var female_anim: CharacterAnimationController = $FemaleCharacter/AnimationController
@onready var male_anim: CharacterAnimationController = $MaleCharacter/AnimationController
@onready var female_inter: CharacterInteractionAnimation = $FemaleCharacter/InteractionAnim
@onready var male_inter: CharacterInteractionAnimation = $MaleCharacter/InteractionAnim
@onready var status_label: Label = $UILayer/Panel/VBox/StatusLabel


func _ready() -> void:
	_wire_buttons()
	_update_status("idle (AnimationTree Locomotion)")
	var capture_path := OS.get_environment("HIRAYA_CAPTURE_PATH")
	if not capture_path.is_empty():
		play_demo("harvest")
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		if img != null:
			var err := img.save_png(capture_path)
			print("[ANIM_SHOWCASE] Saved screenshot to %s (err=%d)" % [capture_path, err])
		get_tree().quit(0)


func _wire_buttons() -> void:
	var row := $UILayer/Panel/VBox/Buttons
	for btn in row.get_children():
		if btn is Button:
			var action_id := String(btn.name).to_lower()
			btn.pressed.connect(func(): play_demo(action_id))


func play_demo(action_id: String) -> void:
	if action_id == "cancel":
		female_anim.cancel_action()
		male_anim.cancel_action()
		_update_status("cancelled -> Locomotion")
		return
	if action_id == "turn":
		$FemaleCharacter/VisualRoot.rotate_y(PI * 0.5)
		$MaleCharacter/VisualRoot.rotate_y(PI * 0.5)
		_update_status("turned +90 deg")
		return
	if action_id in ["idle", "walk", "run"]:
		female_anim.cancel_action()
		male_anim.cancel_action()
		var blend := 0.0 if action_id == "idle" else (0.5 if action_id == "walk" else 1.0)
		female_anim._anim_tree.set("parameters/Locomotion/blend_position", blend)
		male_anim._anim_tree.set("parameters/Locomotion/blend_position", blend)
		_update_status("Locomotion: " + action_id)
		return

	var target := global_position + Vector3(0, 0, 2)
	female_inter.start_interaction(action_id, target)
	male_inter.start_interaction(action_id, target)
	_update_status("Action: " + action_id)


func _update_status(txt: String) -> void:
	if status_label != null:
		status_label.text = "Hiraya Phase 4 Animation Showcase | State: " + txt

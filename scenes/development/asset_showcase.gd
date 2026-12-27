extends Node3D

const IDLE_CLIP := "res://assets/animations/kinemiq/idle/Idle_relaxed.glb"


func _ready() -> void:
	_apply_idle_to_characters()
	var capture_path := OS.get_environment("HIRAYA_CAPTURE_PATH")
	if not capture_path.is_empty():
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		if img != null:
			var err := img.save_png(capture_path)
			print("[SHOWCASE] Saved screenshot to %s (err=%d)" % [capture_path, err])
		get_tree().quit(0)


func _apply_idle_to_characters() -> void:
	var clip_scene := load(IDLE_CLIP) as PackedScene
	if clip_scene == null:
		return
	var clip_inst := clip_scene.instantiate()
	var clip_ap := clip_inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var source_anim: Animation = null
	if clip_ap != null:
		for an in clip_ap.get_animation_list():
			if an != "RESET":
				source_anim = clip_ap.get_animation(an)
				break
	if source_anim == null:
		clip_inst.queue_free()
		return

	var char_root := get_node_or_null("CharactersZone")
	if char_root != null:
		for child in char_root.get_children():
			var skel := child.find_child("Skeleton3D", true, false) as Skeleton3D
			if skel == null:
				continue
			var ap := AnimationPlayer.new()
			child.add_child(ap)
			var anim := source_anim.duplicate() as Animation
			var skel_rel := String(child.get_path_to(skel))
			for t in range(anim.get_track_count() - 1, -1, -1):
				var np := String(anim.track_get_path(t))
				var bone := np.get_file()
				var colon := bone.find(":")
				if colon != -1:
					bone = bone.substr(colon + 1)
				if anim.track_get_type(t) == Animation.TYPE_POSITION_3D or bone == "pelvis":
					anim.remove_track(t)
				elif skel.find_bone(bone) != -1:
					anim.track_set_path(t, NodePath(skel_rel + ":" + bone))
				else:
					anim.remove_track(t)
			anim.loop_mode = Animation.LOOP_LINEAR
			var lib := AnimationLibrary.new()
			lib.add_animation("idle", anim)
			ap.add_animation_library("showcase", lib)
			ap.play("showcase/idle")

	clip_inst.queue_free()

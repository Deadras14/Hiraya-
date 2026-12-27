extends Node

const CHAR_GLB := "res://assets/characters/player/female/anime-girl-in-casual-clothes_rigged.glb"

const CLIPS := [
	"res://assets/animations/kinemiq/idle/Idle_relaxed.glb",
	"res://assets/animations/kinemiq/idle/Idle_arms_folded_waiting.glb",
	"res://assets/animations/kinemiq/idle/Idle_crouching.glb",
	"res://assets/animations/kinemiq/idle/Idle_sitting.glb",
	"res://assets/animations/kinemiq/idle/Idle_talking.glb",
	"res://assets/animations/kinemiq/walking/Walk_forwards.glb",
	"res://assets/animations/kinemiq/walking/Walk_carrying.glb",
	"res://assets/animations/kinemiq/walking/Walk_crouched_forwards.glb",
	"res://assets/animations/kinemiq/walking/Walk_formal.glb",
	"res://assets/animations/kinemiq/running/Run_jog_forwards.glb",
	"res://assets/animations/kinemiq/running/Run_sprint.glb",
	"res://assets/animations/kinemiq/jumping/Jump_take_off.glb",
	"res://assets/animations/kinemiq/jumping/Jump_in_the_air.glb",
	"res://assets/animations/kinemiq/jumping/Jump_landing.glb",
	"res://assets/animations/kinemiq/interaction/Action_interact.glb",
	"res://assets/animations/kinemiq/interaction/Action_pick_up_from_a_table.glb",
	"res://assets/animations/kinemiq/sitting/Action_sit_down.glb",
	"res://assets/animations/kinemiq/standing/Action_stand_up_from_sitting.glb",
	"res://assets/animations/kinemiq/standing/Move_get_up_from_the_ground.glb",
	"res://assets/animations/kinemiq/social/Action_dance.glb",
	"res://assets/animations/kinemiq/work/Move_climb_up_1_m.glb",
	"res://assets/animations/harvest/Action_-_harvest.glb",
]


func _ready() -> void:
	var char_inst := (load(CHAR_GLB) as PackedScene).instantiate()
	add_child(char_inst)
	var skel := char_inst.find_child("Skeleton3D", true, false) as Skeleton3D
	print("=== ANIMATION INVENTORY INSPECTION (23-bone Mint Rig) ===")
	for path in CLIPS:
		var inst := (load(path) as PackedScene).instantiate()
		var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var clip_skel := inst.find_child("Skeleton3D", true, false) as Skeleton3D
		var src_bones := clip_skel.get_bone_count() if clip_skel != null else 0
		if ap == null:
			print("[NONE] %s" % path.get_file())
			inst.queue_free()
			continue
		for an in ap.get_animation_list():
			if an == "RESET":
				continue
			var anim := ap.get_animation(an)
			var mapped := 0
			var pos_tracks := 0
			for t in range(anim.get_track_count()):
				var np := String(anim.track_get_path(t))
				var bone := np.get_file()
				var c := bone.find(":")
				if c != -1:
					bone = bone.substr(c + 1)
				if anim.track_get_type(t) == Animation.TYPE_POSITION_3D:
					pos_tracks += 1
				elif bone != "pelvis" and skel.find_bone(bone) != -1:
					mapped += 1
			print("[CLIP] %-32s | anim=%-20s | dur=%.2fs | src_bones=%d | tracks=%d (pos=%d, mapped_rot=%d)" % [
				path.get_file(), an, anim.length, src_bones, anim.get_track_count(), pos_tracks, mapped
			])
		inst.queue_free()
	char_inst.queue_free()
	get_tree().quit(0)

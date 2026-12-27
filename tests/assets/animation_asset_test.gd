extends Node3D

@onready var status_label: Label = $HUD/StatusLabel

const SAMPLE_CLIPS: Array[String] = [
	"res://assets/animations/kinemiq/idle/Idle_relaxed.glb",
	"res://assets/animations/kinemiq/walking/Walk_forwards.glb",
	"res://assets/animations/kinemiq/running/Run_jog_forwards.glb",
	"res://assets/animations/kinemiq/interaction/Action_interact.glb",
	"res://assets/animations/kinemiq/social/Action_dance.glb",
]

var loaded_clips: Array[String] = []
var current_idx: int = 0
var anim_player: AnimationPlayer = null


func _ready() -> void:
	var mannequin: Node = $Mannequin
	anim_player = mannequin.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var skel := mannequin.find_child("Skeleton3D", true, false) as Skeleton3D
	if anim_player == null or skel == null:
		status_label.text = "ERROR: No AnimationPlayer or Skeleton3D found on KinemIQ_Mannequin.glb"
		return
	var skel_rel := String(anim_player.get_node(anim_player.root_node).get_path_to(skel))
	var root_prefix := mannequin.name + "/"
	if anim_player.get_animation_list().size() > 0:
		for an in anim_player.get_animation_list():
			if an != "RESET":
				var sample_a := anim_player.get_animation(an)
				if sample_a.get_track_count() > 0:
					var p0 := String(sample_a.track_get_path(0))
					var slash := p0.find("/")
					if slash != -1:
						root_prefix = p0.substr(0, slash + 1)
				break

	var lib := AnimationLibrary.new()
	for clip_path in SAMPLE_CLIPS:
		if not ResourceLoader.exists(clip_path):
			push_warning("Missing animation clip: " + clip_path)
			continue
		var packed := load(clip_path) as PackedScene
		if packed == null:
			continue
		var inst := packed.instantiate()
		var clip_ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if clip_ap != null:
			for anim_name in clip_ap.get_animation_list():
				if anim_name == "RESET":
					continue
				var anim: Animation = clip_ap.get_animation(anim_name).duplicate()
				anim.loop_mode = Animation.LOOP_LINEAR
				for t_idx in range(anim.get_track_count()):
					var np := String(anim.track_get_path(t_idx))
					var colon_idx := np.find(":")
					if colon_idx != -1:
						anim.track_set_path(t_idx, NodePath(skel_rel + np.substr(colon_idx)))
					else:
						var bone_name := np.get_file()
						if bone_name != "" and skel.find_bone(bone_name) != -1:
							anim.track_set_path(t_idx, NodePath(skel_rel + ":" + bone_name))
				var key := clip_path.get_file().get_basename()
				lib.add_animation(key, anim)
				loaded_clips.append(key)
		inst.queue_free()

	if anim_player.has_animation_library("kinemiq"):
		anim_player.remove_animation_library("kinemiq")
	anim_player.add_animation_library("kinemiq", lib)

	if loaded_clips.size() > 0:
		_play_clip(0)
	else:
		status_label.text = "ERROR: No KinemIQ clips loaded"


func _play_clip(idx: int) -> void:
	current_idx = idx % loaded_clips.size()
	var clip_name := loaded_clips[current_idx]
	anim_player.play("kinemiq/" + clip_name)
	status_label.text = "Playing KinemIQ Clip (%d/%d): %s" % [current_idx + 1, loaded_clips.size(), clip_name]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE and loaded_clips.size() > 0:
		_play_clip(current_idx + 1)

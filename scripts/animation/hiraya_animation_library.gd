class_name HirayaAnimationLibrary
extends RefCounted

## Central catalog and retargeting builder for KinemIQ CC0 + Harvest animations
## onto the 23-bone Mint Skeleton3D used by both Player and NPCs.

const CLIP_DEFS := {
	"idle": {"path": "res://assets/animations/kinemiq/idle/Idle_relaxed.glb", "loop": true},
	"idle_wait": {"path": "res://assets/animations/kinemiq/idle/Idle_arms_folded_waiting.glb", "loop": true},
	"talk": {"path": "res://assets/animations/kinemiq/idle/Idle_talking.glb", "loop": true},
	"walk": {"path": "res://assets/animations/kinemiq/walking/Walk_forwards.glb", "loop": true},
	"walk_formal": {"path": "res://assets/animations/kinemiq/walking/Walk_formal.glb", "loop": true},
	"carry": {"path": "res://assets/animations/kinemiq/walking/Walk_carrying.glb", "loop": true},
	"run": {"path": "res://assets/animations/kinemiq/running/Run_jog_forwards.glb", "loop": true},
	"sprint": {"path": "res://assets/animations/kinemiq/running/Run_sprint.glb", "loop": true},
	"jump": {"path": "res://assets/animations/kinemiq/jumping/Jump_take_off.glb", "loop": false},
	"jump_air": {"path": "res://assets/animations/kinemiq/jumping/Jump_in_the_air.glb", "loop": true},
	"land": {"path": "res://assets/animations/kinemiq/jumping/Jump_landing.glb", "loop": false},
	"sit_down": {"path": "res://assets/animations/kinemiq/sitting/Action_sit_down.glb", "loop": false},
	"sit_idle": {"path": "res://assets/animations/kinemiq/idle/Idle_sitting.glb", "loop": true},
	"stand_up": {"path": "res://assets/animations/kinemiq/standing/Action_stand_up_from_sitting.glb", "loop": false},
	"interact": {"path": "res://assets/animations/kinemiq/interaction/Action_interact.glb", "loop": false},
	"pickup": {"path": "res://assets/animations/kinemiq/interaction/Action_pick_up_from_a_table.glb", "loop": false},
	"dance": {"path": "res://assets/animations/kinemiq/social/Action_dance.glb", "loop": true},
	"harvest": {"path": "res://assets/animations/harvest/Action_-_harvest.glb", "loop": false},
}

static var _source_cache: Dictionary = {}


static func build_library_for_skeleton(visual_root: Node3D, skel: Skeleton3D) -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	if visual_root == null or skel == null:
		return lib
	var skel_rel := String(visual_root.get_path_to(skel))

	for key in CLIP_DEFS.keys():
		var def: Dictionary = CLIP_DEFS[key]
		var src := _get_source_animation(def["path"])
		if src == null:
			continue
		var anim := src.duplicate() as Animation
		for t in range(anim.get_track_count() - 1, -1, -1):
			var np := String(anim.track_get_path(t))
			var bone := np.get_file()
			var colon := bone.find(":")
			if colon != -1:
				bone = bone.substr(colon + 1)
			# Skip root pelvis/position tracks whose bind orientation differs from Mint 23-bone rigs
			if anim.track_get_type(t) == Animation.TYPE_POSITION_3D or bone == "pelvis":
				anim.remove_track(t)
			elif skel.find_bone(bone) != -1:
				anim.track_set_path(t, NodePath(skel_rel + ":" + bone))
			else:
				anim.remove_track(t)
		anim.loop_mode = Animation.LOOP_LINEAR if def["loop"] else Animation.LOOP_NONE
		lib.add_animation(key, anim)

	return lib


static func get_clip_duration(clip_name: String) -> float:
	if not CLIP_DEFS.has(clip_name):
		return 0.0
	var anim := _get_source_animation(CLIP_DEFS[clip_name]["path"])
	return anim.length if anim != null else 0.0


static func has_clip(clip_name: String) -> bool:
	return CLIP_DEFS.has(clip_name)


static func _get_source_animation(path: String) -> Animation:
	if _source_cache.has(path):
		return _source_cache[path] as Animation
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate()
	var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var found: Animation = null
	if ap != null:
		for an in ap.get_animation_list():
			if an != "RESET":
				found = ap.get_animation(an).duplicate() as Animation
				break
	inst.queue_free()
	if found != null:
		_source_cache[path] = found
	return found

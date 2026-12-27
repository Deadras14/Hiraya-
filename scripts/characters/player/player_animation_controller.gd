class_name PlayerAnimationController
extends Node

## Retargets KinemIQ CC0 animations onto the active 23-bone Mint Skeleton3D
## and drives smooth crossfade transitions (idle, walk, run, jump, interact).

const CLIP_PATHS := {
	"idle": "res://assets/animations/kinemiq/idle/Idle_relaxed.glb",
	"walk": "res://assets/animations/kinemiq/walking/Walk_forwards.glb",
	"run": "res://assets/animations/kinemiq/running/Run_jog_forwards.glb",
	"jump": "res://assets/animations/kinemiq/jumping/Jump_take_off.glb",
	"interact": "res://assets/animations/kinemiq/interaction/Action_interact.glb",
}

const LOOPING_CLIPS := ["idle", "walk", "run"]

@export var visual_root_path: NodePath = NodePath("../VisualRoot")
@export var blend_time: float = 0.18
@export var walk_threshold: float = 0.25
@export var run_threshold: float = 5.2

var _player: CharacterBody3D
var _visual_root: Node3D
var _anim_player: AnimationPlayer
var _current_state: String = ""
var _interact_timer: float = 0.0

static var _cached_source_anims: Dictionary = {}


func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	_visual_root = get_node_or_null(visual_root_path) as Node3D
	rebuild_for_current_model()


func rebuild_for_current_model() -> void:
	if _visual_root == null:
		return
	var skel := _visual_root.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return
	if _anim_player != null and is_instance_valid(_anim_player):
		_anim_player.queue_free()

	_anim_player = AnimationPlayer.new()
	_anim_player.name = "HirayaAnimPlayer"
	_visual_root.add_child(_anim_player)

	var lib := AnimationLibrary.new()
	var skel_rel := String(_visual_root.get_path_to(skel))

	for key in CLIP_PATHS.keys():
		var src := _get_source_animation(CLIP_PATHS[key])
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
		anim.loop_mode = Animation.LOOP_LINEAR if key in LOOPING_CLIPS else Animation.LOOP_NONE
		lib.add_animation(key, anim)

	_anim_player.add_animation_library("hiraya", lib)
	_current_state = ""
	_play_state("idle")


func _physics_process(delta: float) -> void:
	if _player == null or _anim_player == null:
		return
	if _interact_timer > 0.0:
		_interact_timer -= delta
		return

	var horiz_speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	var next_state := "idle"
	if not _player.is_on_floor():
		next_state = "jump"
	elif horiz_speed >= run_threshold:
		next_state = "run"
	elif horiz_speed >= walk_threshold:
		next_state = "walk"

	_play_state(next_state)


func trigger_interact() -> void:
	if _anim_player == null or not _anim_player.has_animation("hiraya/interact"):
		return
	_interact_timer = 0.6
	_current_state = "interact"
	_anim_player.play("hiraya/interact", blend_time)


func get_current_state() -> String:
	return _current_state


func _play_state(state: String) -> void:
	if state == _current_state or _anim_player == null:
		return
	var full_name := "hiraya/" + state
	if _anim_player.has_animation(full_name):
		_current_state = state
		_anim_player.play(full_name, blend_time)


static func _get_source_animation(path: String) -> Animation:
	if _cached_source_anims.has(path):
		return _cached_source_anims[path] as Animation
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
		_cached_source_anims[path] = found
	return found

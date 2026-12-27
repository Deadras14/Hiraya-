class_name CharacterAnimationController
extends Node

## Reusable AnimationTree + AnimationPlayer controller for Player and NPCs.
## Supports smooth Locomotion BlendSpace1D (idle/walk/run), jump/land,
## exclusive one-shot/looping interactions, cancellation, head look-at,
## and distance-based mobile animation throttling.

signal action_finished(action_name: String)
signal action_cancelled(action_name: String)

@export var visual_root_path: NodePath = NodePath("../VisualRoot")
@export var blend_time: float = 0.18
@export var walk_threshold: float = 0.25
@export var run_speed_ref: float = 7.2
@export var max_active_distance: float = 38.0
@export var far_update_interval: float = 0.1

var _body: CharacterBody3D
var _visual_root: Node3D
var _skeleton: Skeleton3D
var _anim_player: AnimationPlayer
var _anim_tree: AnimationTree
var _playback: AnimationNodeStateMachinePlayback

var _current_state: String = "Locomotion"
var _active_action: String = ""
var _action_timer: float = 0.0
var _is_sitting: bool = false
var _is_carrying: bool = false
var _look_target: Vector3 = Vector3.ZERO
var _has_look_target: bool = false
var _lod_accum: float = 0.0


func _ready() -> void:
	_body = get_parent() as CharacterBody3D
	_visual_root = get_node_or_null(visual_root_path) as Node3D
	rebuild_for_current_model()


func rebuild_for_current_model() -> void:
	if _visual_root == null:
		_visual_root = get_node_or_null(visual_root_path) as Node3D
	if _visual_root == null:
		return
	_skeleton = _visual_root.find_child("Skeleton3D", true, false) as Skeleton3D
	if _skeleton == null:
		return

	if _anim_tree != null and is_instance_valid(_anim_tree):
		_anim_tree.active = false
		_anim_tree.queue_free()
	if _anim_player != null and is_instance_valid(_anim_player):
		_anim_player.queue_free()

	_anim_player = AnimationPlayer.new()
	_anim_player.name = "HirayaAnimPlayer"
	_visual_root.add_child(_anim_player)

	var lib := HirayaAnimationLibrary.build_library_for_skeleton(_visual_root, _skeleton)
	_anim_player.add_animation_library("hiraya", lib)

	_anim_tree = AnimationTree.new()
	_anim_tree.name = "HirayaAnimTree"
	_anim_tree.tree_root = _build_state_machine()
	_visual_root.add_child(_anim_tree)
	_anim_tree.anim_player = _anim_tree.get_path_to(_anim_player)
	_anim_tree.active = true
	_playback = _anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if _playback != null:
		_playback.start("Locomotion")
	_current_state = "Locomotion"


func _physics_process(delta: float) -> void:
	if _anim_tree == null or _playback == null:
		return

	# Mobile distance-based animation throttling
	if _should_throttle(delta):
		return

	if _has_look_target:
		_apply_head_look(delta)

	if not _active_action.is_empty():
		if _action_timer > 0.0:
			_action_timer -= delta
			if _action_timer <= 0.0:
				var finished := _active_action
				_active_action = ""
				if finished == "sit_down":
					_is_sitting = true
					_travel("sit_idle")
				elif finished == "stand_up":
					_is_sitting = false
					_travel("Locomotion")
				else:
					_travel("Locomotion")
				action_finished.emit(finished)
		return

	if _is_sitting:
		_travel("sit_idle")
		return

	var horiz_speed := 0.0
	var on_floor := true
	if _body != null:
		horiz_speed = Vector2(_body.velocity.x, _body.velocity.z).length()
		on_floor = _body.is_on_floor()

	if not on_floor:
		_travel("jump")
		return

	_travel("Locomotion")
	var blend_val := clampf(horiz_speed / maxf(run_speed_ref, 0.1), 0.0, 1.0)
	if horiz_speed < walk_threshold:
		blend_val = 0.0
	elif _is_carrying and _anim_player.has_animation("hiraya/carry"):
		_travel("carry")
		return
	_anim_tree.set("parameters/Locomotion/blend_position", blend_val)


func play_action(action_name: String, duration_override: float = -1.0) -> bool:
	if _anim_player == null or _playback == null:
		return false
	var mapped := _resolve_action_clip(action_name)
	if not _anim_player.has_animation("hiraya/" + mapped):
		return false
	_active_action = mapped
	if duration_override > 0.0:
		_action_timer = duration_override
	elif mapped in ["talk", "sit_idle", "carry"]:
		_action_timer = -1.0  # looping until cancelled
	else:
		var clip_len := HirayaAnimationLibrary.get_clip_duration(mapped)
		_action_timer = clip_len if clip_len > 0.05 else 1.0
	_travel(mapped)
	return true


func cancel_action() -> void:
	if _active_action.is_empty() and not _is_sitting:
		return
	var prev := _active_action if not _active_action.is_empty() else "sit_idle"
	_active_action = ""
	_action_timer = 0.0
	_is_sitting = false
	_travel("Locomotion")
	action_cancelled.emit(prev)


func set_carrying(carrying: bool) -> void:
	_is_carrying = carrying


func set_look_target(world_pos: Vector3) -> void:
	_look_target = world_pos
	_has_look_target = true


func clear_look_target() -> void:
	_has_look_target = false


func trigger_interact() -> void:
	play_action("interact", 0.65)


func get_current_state() -> String:
	return _active_action if not _active_action.is_empty() else _current_state


func _resolve_action_clip(action_name: String) -> String:
	match action_name:
		"wave", "greeting", "fishing", "cooking", "crafting":
			return "interact"
		"sit":
			return "sit_down"
		"stand":
			return "stand_up"
		_:
			return action_name


func _travel(state_name: String) -> void:
	if _playback == null or state_name == _current_state:
		return
	_playback.travel(state_name)
	_current_state = state_name


func _should_throttle(delta: float) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _visual_root == null:
		return false
	var dist := cam.global_position.distance_to(_visual_root.global_position)
	if dist <= max_active_distance:
		return false
	_lod_accum += delta
	if _lod_accum < far_update_interval:
		return true
	_lod_accum = 0.0
	return false


func _apply_head_look(delta: float) -> void:
	if _skeleton == null or _visual_root == null:
		return
	var head_idx := _skeleton.find_bone("head")
	if head_idx == -1:
		return
	var to_target := _look_target - _visual_root.global_position
	to_target.y = 0.0
	if to_target.length_squared() < 0.01:
		return
	var desired_yaw := atan2(to_target.x, to_target.z)
	var local_yaw := wrapf(desired_yaw - _visual_root.global_rotation.y, -PI, PI)
	local_yaw = clampf(local_yaw, -0.65, 0.65)
	var q := Quaternion.from_euler(Vector3(0.0, local_yaw, 0.0))
	var cur := _skeleton.get_bone_pose_rotation(head_idx)
	_skeleton.set_bone_pose_rotation(head_idx, cur.slerp(q, clampf(8.0 * delta, 0.0, 1.0)))


func _build_state_machine() -> AnimationNodeStateMachine:
	var sm := AnimationNodeStateMachine.new()

	var loco := AnimationNodeBlendSpace1D.new()
	loco.min_space = 0.0
	loco.max_space = 1.0
	var p_idle := AnimationNodeAnimation.new()
	p_idle.animation = &"hiraya/idle"
	var p_walk := AnimationNodeAnimation.new()
	p_walk.animation = &"hiraya/walk"
	var p_run := AnimationNodeAnimation.new()
	p_run.animation = &"hiraya/run"
	loco.add_blend_point(p_idle, 0.0, -1, &"idle")
	loco.add_blend_point(p_walk, 0.5, -1, &"walk")
	loco.add_blend_point(p_run, 1.0, -1, &"run")
	sm.add_node(&"Locomotion", loco, Vector2(200, 100))

	var action_states := ["jump", "land", "sit_down", "sit_idle", "stand_up", "talk", "interact", "pickup", "carry", "harvest"]
	var y_off := 0
	for st in action_states:
		var node := AnimationNodeAnimation.new()
		node.animation = StringName("hiraya/" + st)
		sm.add_node(StringName(st), node, Vector2(480, y_off))
		var t_to := AnimationNodeStateMachineTransition.new()
		t_to.xfade_time = blend_time
		sm.add_transition(&"Locomotion", StringName(st), t_to)
		var t_back := AnimationNodeStateMachineTransition.new()
		t_back.xfade_time = blend_time
		sm.add_transition(StringName(st), &"Locomotion", t_back)
		y_off += 55

	var t_sit := AnimationNodeStateMachineTransition.new()
	t_sit.xfade_time = blend_time
	sm.add_transition(&"sit_down", &"sit_idle", t_sit)

	var t_stand := AnimationNodeStateMachineTransition.new()
	t_stand.xfade_time = blend_time
	sm.add_transition(&"sit_idle", &"stand_up", t_stand)

	return sm

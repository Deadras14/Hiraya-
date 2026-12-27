class_name CharacterInteractionAnimation
extends Node

## Reusable interaction animation runner for talking, sitting, entering shops,
## harvesting crops, fishing, cooking, and crafting.

signal interaction_started(interaction_id: String)
signal interaction_completed(interaction_id: String)
signal interaction_cancelled(interaction_id: String)

const PRESETS := {
	"talk_npc": {"anim": "talk", "duration": 2.5, "cancellable": true},
	"sit_bench": {"anim": "sit_down", "duration": 1.3, "cancellable": true},
	"enter_shop": {"anim": "interact", "duration": 0.8, "cancellable": false},
	"harvest_crop": {"anim": "harvest", "duration": 2.5, "cancellable": true},
	"fishing": {"anim": "interact", "duration": 2.0, "cancellable": true},
	"cooking": {"anim": "interact", "duration": 2.0, "cancellable": true},
	"crafting": {"anim": "interact", "duration": 2.0, "cancellable": true},
	"pickup": {"anim": "pickup", "duration": 0.8, "cancellable": true},
	"wave": {"anim": "interact", "duration": 1.2, "cancellable": true},
}

@export var anim_controller_path: NodePath = NodePath("../AnimationController")
@export var visual_root_path: NodePath = NodePath("../VisualRoot")

var _anim_ctrl: CharacterAnimationController
var _visual_root: Node3D
var _active_id: String = ""
var _callback: Callable
var _cancellable: bool = true


func _ready() -> void:
	_anim_ctrl = get_node_or_null(anim_controller_path) as CharacterAnimationController
	_visual_root = get_node_or_null(visual_root_path) as Node3D
	if _anim_ctrl != null:
		_anim_ctrl.action_finished.connect(_on_action_finished)
		_anim_ctrl.action_cancelled.connect(_on_action_cancelled)


func start_interaction(interaction_id: String, target_pos: Vector3, on_complete: Callable = Callable()) -> bool:
	if _anim_ctrl == null:
		return false
	var preset: Dictionary = PRESETS.get(interaction_id, {"anim": "interact", "duration": 1.2, "cancellable": true})
	_align_toward(target_pos)
	_active_id = interaction_id
	_callback = on_complete
	_cancellable = bool(preset.get("cancellable", true))
	var ok := _anim_ctrl.play_action(preset["anim"], float(preset["duration"]))
	if ok:
		interaction_started.emit(interaction_id)
	else:
		_active_id = ""
	return ok


func cancel_interaction() -> void:
	if _active_id.is_empty() or not _cancellable:
		return
	var id := _active_id
	_active_id = ""
	_callback = Callable()
	if _anim_ctrl != null:
		_anim_ctrl.cancel_action()
	interaction_cancelled.emit(id)


func _align_toward(target_pos: Vector3) -> void:
	if _visual_root == null:
		return
	var dir := target_pos - _visual_root.global_position
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		_visual_root.rotation.y = atan2(dir.x, dir.z)


func _on_action_finished(_anim_name: String) -> void:
	if _active_id.is_empty():
		return
	var id := _active_id
	var cb := _callback
	_active_id = ""
	_callback = Callable()
	interaction_completed.emit(id)
	if cb.is_valid():
		cb.call()


func _on_action_cancelled(_anim_name: String) -> void:
	if _active_id.is_empty():
		return
	var id := _active_id
	_active_id = ""
	_callback = Callable()
	interaction_cancelled.emit(id)

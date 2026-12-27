class_name NPCScheduleController
extends Node

## Drives an NPC's daily routine across morning/midday/evening/night slots
## using obstacle-aware CharacterBody3D movement and safe destination fallback.

@export var walk_speed: float = 2.0
@export var arrival_distance: float = 0.7
@export var stuck_timeout: float = 1.5

var schedule: Dictionary = {}
var current_slot: String = "morning"
var current_activity: String = "idle"
var target_position: Vector3 = Vector3.ZERO
var has_destination: bool = false
var is_paused_for_dialogue: bool = false

var _npc: CharacterBody3D
var _visual_root: Node3D
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO


func _ready() -> void:
	_npc = get_parent() as CharacterBody3D
	if _npc != null:
		_visual_root = _npc.get_node_or_null("VisualRoot") as Node3D
		_last_pos = _npc.global_position


func configure_schedule(sched: Dictionary) -> void:
	schedule = sched.duplicate(true)
	set_time_slot(current_slot)


func set_time_slot(slot: String) -> void:
	current_slot = slot
	if not schedule.has(slot):
		has_destination = false
		return
	var entry: Dictionary = schedule[slot]
	var pos_arr: Array = entry.get("pos", [0.0, 0.0, 0.0])
	if pos_arr.size() >= 3:
		target_position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
		has_destination = true
		_stuck_timer = 0.0
	current_activity = str(entry.get("activity", "idle"))


func _physics_process(delta: float) -> void:
	if _npc == null:
		return
	if not _npc.is_on_floor():
		_npc.velocity.y -= 18.0 * delta
	else:
		_npc.velocity.y = 0.0

	if is_paused_for_dialogue or not has_destination:
		_npc.velocity.x = 0.0
		_npc.velocity.z = 0.0
		_npc.move_and_slide()
		return

	var to_target := target_position - _npc.global_position
	to_target.y = 0.0
	var dist := to_target.length()
	if dist <= arrival_distance:
		has_destination = false
		_npc.velocity.x = 0.0
		_npc.velocity.z = 0.0
		_npc.move_and_slide()
		return

	var dir := to_target / dist
	_npc.velocity.x = dir.x * walk_speed
	_npc.velocity.z = dir.z * walk_speed
	if _visual_root != null:
		var target_yaw := atan2(dir.x, dir.z)
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, clampf(8.0 * delta, 0.0, 1.0))

	_npc.move_and_slide()

	# Safe fallback if blocked by a building or obstacle
	var moved := _npc.global_position.distance_to(_last_pos)
	_last_pos = _npc.global_position
	if moved < 0.005:
		_stuck_timer += delta
		if _stuck_timer >= stuck_timeout:
			has_destination = false
	else:
		_stuck_timer = 0.0

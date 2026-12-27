class_name PlayerCamera
extends Node3D

## Third-person camera rig with SpringArm3D collision avoidance, smooth follow, and zoom.

@export var target_path: NodePath
@export var follow_height: float = 1.45
@export var follow_smooth: float = 12.0
@export var default_distance: float = 4.8
@export var min_distance: float = 2.4
@export var max_distance: float = 8.0
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 20.0
@export var sensitivity: float = 0.005

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

var _target: Node3D
var _yaw: float = 0.0
var _pitch: float = -0.32
var _dragging_mouse: bool = false


func _ready() -> void:
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	if _target == null and get_parent() is Node3D:
		_target = get_parent() as Node3D
	if spring_arm != null:
		spring_arm.spring_length = clampf(default_distance, min_distance, max_distance)
	set_as_top_level(true)
	if _target != null:
		global_position = _target.global_position + Vector3(0.0, follow_height, 0.0)
	_apply_rotation()


func _physics_process(delta: float) -> void:
	if _target == null:
		return
	var desired := _target.global_position + Vector3(0.0, follow_height, 0.0)
	global_position = global_position.lerp(desired, clampf(follow_smooth * delta, 0.0, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging_mouse = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			adjust_zoom(-0.4)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			adjust_zoom(0.4)
	elif event is InputEventMouseMotion and _dragging_mouse:
		var mm := event as InputEventMouseMotion
		rotate_camera(mm.relative)


func rotate_camera(delta_px: Vector2) -> void:
	_yaw -= delta_px.x * sensitivity
	_pitch = clampf(_pitch - delta_px.y * sensitivity, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	_apply_rotation()


func adjust_zoom(delta_dist: float) -> void:
	if spring_arm == null:
		return
	spring_arm.spring_length = clampf(spring_arm.spring_length + delta_dist, min_distance, max_distance)


func set_camera_active(active: bool) -> void:
	if camera != null:
		camera.current = active


func _apply_rotation() -> void:
	rotation = Vector3(_pitch, _yaw, 0.0)

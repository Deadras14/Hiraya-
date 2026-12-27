class_name PlayerController
extends CharacterBody3D

## Camera-relative third-person player controller with walk/run, jump,
## smooth turning, ground detection, and mobile virtual joystick support.

@export var walk_speed: float = 4.2
@export var run_speed: float = 7.2
@export var acceleration: float = 14.0
@export var deceleration: float = 16.0
@export var turn_speed: float = 10.0
@export var jump_velocity: float = 5.2
@export var gravity: float = 18.0

@onready var visual_root: Node3D = $VisualRoot
@onready var camera_rig: PlayerCamera = $CameraRig
@onready var interaction: PlayerInteraction = $InteractionSensor
@onready var customizer: CharacterCustomizer = $CharacterCustomizer
@onready var anim_controller: PlayerAnimationController = get_node_or_null("AnimationController") as PlayerAnimationController

var mobile_move_vector: Vector2 = Vector2.ZERO
var mobile_sprint: bool = false
var _external_move_override: Vector2 = Vector2.ZERO


func _ready() -> void:
	floor_snap_length = 0.25
	floor_max_angle = deg_to_rad(46.0)
	_apply_selected_character()


func _apply_selected_character() -> void:
	var char_id := CharacterSelection.load_selected_character()
	set_character_model(char_id)


func set_character_model(char_id: String) -> void:
	if visual_root == null:
		return
	var target_path := CharacterSelection.get_character_model_path(char_id)
	var existing := visual_root.get_node_or_null("Model")
	if existing != null and existing.scene_file_path == target_path:
		return
	if existing != null:
		visual_root.remove_child(existing)
		existing.queue_free()
	var packed := load(target_path) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		inst.name = "Model"
		visual_root.add_child(inst)
		if customizer != null:
			customizer._cache_meshes()
			customizer.apply_appearance(customizer.appearance)
		if anim_controller != null:
			anim_controller.rebuild_for_current_model()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if anim_controller != null:
			anim_controller.trigger_interact()
		if interaction != null:
			interaction.try_interact()


func _physics_process(delta: float) -> void:
	# Gravity & Jump
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	# Combined normalized input (keyboard + mobile joystick + test override)
	var input_vec := _get_move_input()
	var move_dir := _to_camera_relative_direction(input_vec)

	var is_sprinting := Input.is_action_pressed("sprint") or mobile_sprint
	var target_speed := run_speed if is_sprinting else walk_speed

	if move_dir.length_squared() > 0.001:
		var target_vel := move_dir * target_speed
		velocity.x = lerpf(velocity.x, target_vel.x, clampf(acceleration * delta, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, target_vel.z, clampf(acceleration * delta, 0.0, 1.0))
		_rotate_visual_toward(move_dir, delta)
	else:
		velocity.x = lerpf(velocity.x, 0.0, clampf(deceleration * delta, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(deceleration * delta, 0.0, 1.0))

	move_and_slide()


func set_mobile_move(vec: Vector2) -> void:
	mobile_move_vector = vec.limit_length(1.0)


func set_mobile_sprint(active: bool) -> void:
	mobile_sprint = active


func set_test_move_input(vec: Vector2) -> void:
	_external_move_override = vec.limit_length(1.0)


func trigger_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity


func get_skeleton() -> Skeleton3D:
	if visual_root == null:
		return null
	return visual_root.find_child("Skeleton3D", true, false) as Skeleton3D


func _get_move_input() -> Vector2:
	if _external_move_override.length_squared() > 0.001:
		return _external_move_override
	var kb := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var combined := kb + mobile_move_vector
	if combined.length() > 1.0:
		combined = combined.normalized()
	return combined


func _to_camera_relative_direction(input_vec: Vector2) -> Vector3:
	if input_vec.length_squared() < 0.001:
		return Vector3.ZERO
	var cam_basis := Basis.IDENTITY
	if camera_rig != null and camera_rig.camera != null:
		cam_basis = camera_rig.camera.global_basis
	elif camera_rig != null:
		cam_basis = camera_rig.global_basis

	var forward := cam_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right := cam_basis.x
	right.y = 0.0
	right = right.normalized()

	# input_vec.y is negative for move_forward (W/Up) and positive for move_backward (S/Down)
	var dir := (right * input_vec.x) + (forward * input_vec.y)
	if dir.length_squared() > 1.0:
		dir = dir.normalized()
	return dir


func _rotate_visual_toward(dir: Vector3, delta: float) -> void:
	if visual_root == null:
		return
	var target_yaw := atan2(dir.x, dir.z)
	visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

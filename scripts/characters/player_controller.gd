extends CharacterBody3D
## Third-person camera-relative player controller with mobile virtual joystick, smooth acceleration,
## interaction detection, and dynamic anime character model + wardrobe loading.

signal nearby_interactable_changed(interactable: Node)

@export var walk_speed: float = 4.6
@export var run_speed: float = 7.2
@export var jump_velocity: float = 5.4
@export var rotation_speed: float = 10.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var virtual_move_input: Vector2 = Vector2.ZERO
var is_running: bool = false
var _cam_yaw: float = 0.0
var _cam_pitch: float = -0.38
var _model_root: Node3D = null
var _animator: CharacterAnimator = null
var _nearby_interactables: Array[Node] = []
var _current_target: Node = null

@onready var model_mount: Node3D = $ModelMount
@onready var cam_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var interact_area: Area3D = $InteractArea

func _ready() -> void:
	add_to_group("player")
	_animator = CharacterAnimator.new()
	add_child(_animator)
	GameManager.player_appearance_changed.connect(reload_character_model)
	interact_area.body_entered.connect(_on_interact_entered)
	interact_area.body_exited.connect(_on_interact_exited)
	interact_area.area_entered.connect(_on_interact_entered)
	interact_area.area_exited.connect(_on_interact_exited)
	reload_character_model()

func reload_character_model() -> void:
	for c in model_mount.get_children():
		c.queue_free()
	var path := str(GameManager.player_appearance.get("model_path", "res://assets_extracted/characters/Massi-Broadside-1589.glb"))
	var packed := load(path) as PackedScene
	if packed:
		_model_root = packed.instantiate()
		# Broadside characters face +Z; rotate 180 deg so local -Z is forward
		_model_root.rotation.y = PI
		model_mount.add_child(_model_root)
		CharacterCustomizer.apply_appearance(_model_root, GameManager.player_appearance)
		_animator.setup(_model_root)

func _unhandled_input(event: InputEvent) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotate_camera(-event.relative.x * 0.005, -event.relative.y * 0.004)
	elif event is InputEventScreenDrag:
		# Right half of screen orbits camera smoothly on mobile
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
			rotate_camera(-event.relative.x * 0.005, -event.relative.y * 0.004)
	elif event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_E):
		trigger_interact()

func rotate_camera(dyaw: float, dpitch: float) -> void:
	_cam_yaw += dyaw
	_cam_pitch = clampf(_cam_pitch + dpitch, -1.05, 0.25)

func _physics_process(delta: float) -> void:
	cam_pivot.rotation = Vector3(_cam_pitch, _cam_yaw, 0.0)

	if GameManager.current_state != GameManager.GameState.PLAYING:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		if _animator:
			_animator.set_state(CharacterAnimator.AnimState.TALK if GameManager.current_state == GameManager.GameState.DIALOGUE else CharacterAnimator.AnimState.IDLE)
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	# Jump (Spacebar)
	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity

	# Combine keyboard + virtual joystick
	var input_vec := virtual_move_input
	if input_vec.length() < 0.05:
		var kx := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		var ky := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		input_vec = Vector2(kx, ky)
		if input_vec.length() > 1.0:
			input_vec = input_vec.normalized()

	var run_held := is_running or Input.is_key_pressed(KEY_SHIFT) or input_vec.length() > 0.85
	var speed := run_speed if run_held else walk_speed

	# Camera-relative movement direction
	var cam_basis := Basis(Vector3.UP, _cam_yaw)
	var dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y))
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
		velocity.x = move_toward(velocity.x, dir.x * speed, 28.0 * delta)
		velocity.z = move_toward(velocity.z, dir.z * speed, 28.0 * delta)
		var target_yaw := atan2(-dir.x, -dir.z)
		model_mount.rotation.y = lerp_angle(model_mount.rotation.y, target_yaw, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 24.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 24.0 * delta)

	move_and_slide()
	_update_animation(dir.length() > 0.05, run_held)
	_update_closest_interactable()

func _update_animation(moving: bool, running: bool) -> void:
	if _animator == null:
		return
	if _animator.state in [CharacterAnimator.AnimState.FARM, CharacterAnimator.AnimState.COOK, CharacterAnimator.AnimState.GATHER]:
		return
	if not is_on_floor():
		_animator.set_state(CharacterAnimator.AnimState.JUMP)
	elif moving:
		_animator.set_state(CharacterAnimator.AnimState.RUN if running else CharacterAnimator.AnimState.WALK)
	else:
		_animator.set_state(CharacterAnimator.AnimState.IDLE)

func play_action_anim(anim_name: String, duration: float = 0.8) -> void:
	if _animator == null:
		return
	match anim_name:
		"farm": _animator.set_state(CharacterAnimator.AnimState.FARM, duration)
		"cook": _animator.set_state(CharacterAnimator.AnimState.COOK, duration)
		"gather": _animator.set_state(CharacterAnimator.AnimState.GATHER, duration)

func trigger_interact() -> void:
	if _current_target and is_instance_valid(_current_target) and _current_target.has_method("interact"):
		_current_target.interact(self)

func _on_interact_entered(node: Node) -> void:
	var target := _resolve_interactable(node)
	if target and not (target in _nearby_interactables):
		_nearby_interactables.append(target)

func _on_interact_exited(node: Node) -> void:
	var target := _resolve_interactable(node)
	if target in _nearby_interactables:
		_nearby_interactables.erase(target)

func _resolve_interactable(node: Node) -> Node:
	if node.has_method("interact"):
		return node
	if node.get_parent() and node.get_parent().has_method("interact"):
		return node.get_parent()
	return null

func _update_closest_interactable() -> void:
	var best: Node = null
	var best_dist := INF
	for n in _nearby_interactables:
		if not is_instance_valid(n) or not (n is Node3D):
			continue
		var d := global_position.distance_squared_to((n as Node3D).global_position)
		if d < best_dist:
			best_dist = d
			best = n
	if best != _current_target:
		_current_target = best
		nearby_interactable_changed.emit(_current_target)

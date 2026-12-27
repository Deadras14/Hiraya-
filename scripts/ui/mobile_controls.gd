class_name MobileControls
extends CanvasLayer

## Multitouch mobile overlay: virtual movement joystick (left),
## camera touch drag (right), plus Sprint, Jump, and context Interact buttons.

@export var player_path: NodePath

@onready var safe_root: MarginContainer = $SafeRoot
@onready var joystick_base: Control = $SafeRoot/BottomRow/JoystickPad/JoystickBase
@onready var joystick_knob: ColorRect = $SafeRoot/BottomRow/JoystickPad/JoystickBase/Knob
@onready var sprint_btn: Button = $SafeRoot/BottomRow/ActionButtons/SprintButton
@onready var jump_btn: Button = $SafeRoot/BottomRow/ActionButtons/JumpButton
@onready var interact_btn: Button = $SafeRoot/BottomRow/ActionButtons/InteractButton
@onready var prompt_label: Label = $SafeRoot/PromptLabel

var _player: PlayerController = null
var _joy_touch_idx: int = -1
var _cam_touch_idx: int = -1
var _joy_radius: float = 64.0
var _joy_deadzone: float = 0.14
var _joy_center: Vector2 = Vector2.ZERO


func _ready() -> void:
	_apply_safe_area()
	if not player_path.is_empty():
		_player = get_node_or_null(player_path) as PlayerController
	if _player != null and _player.interaction != null:
		_player.interaction.target_changed.connect(_on_interaction_target_changed)
	interact_btn.pressed.connect(_on_interact_pressed)
	jump_btn.pressed.connect(_on_jump_pressed)
	sprint_btn.toggled.connect(_on_sprint_toggled)
	interact_btn.disabled = true
	prompt_label.visible = false


func bind_player(player: PlayerController) -> void:
	_player = player
	if _player != null and _player.interaction != null:
		if not _player.interaction.target_changed.is_connected(_on_interaction_target_changed):
			_player.interaction.target_changed.connect(_on_interaction_target_changed)


func _unhandled_input(event: InputEvent) -> void:
	if _player == null:
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		var vp_half := get_viewport().get_visible_rect().size.x * 0.5
		if st.pressed:
			if _joy_touch_idx == -1 and st.position.x < vp_half:
				_joy_touch_idx = st.index
				_joy_center = joystick_base.global_position + joystick_base.size * 0.5
				_update_joystick(st.position)
			elif _cam_touch_idx == -1 and st.position.x >= vp_half:
				_cam_touch_idx = st.index
		else:
			if st.index == _joy_touch_idx:
				_joy_touch_idx = -1
				_reset_joystick()
			elif st.index == _cam_touch_idx:
				_cam_touch_idx = -1
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _joy_touch_idx:
			_update_joystick(sd.position)
		elif sd.index == _cam_touch_idx and _player.camera_rig != null:
			_player.camera_rig.rotate_camera(sd.relative)


func _update_joystick(touch_pos: Vector2) -> void:
	var offset := touch_pos - _joy_center
	var clamped := offset.limit_length(_joy_radius)
	joystick_knob.position = (joystick_base.size * 0.5) - (joystick_knob.size * 0.5) + clamped
	var norm := clamped / _joy_radius
	if norm.length() < _joy_deadzone:
		norm = Vector2.ZERO
	if _player != null:
		_player.set_mobile_move(norm)


func _reset_joystick() -> void:
	joystick_knob.position = (joystick_base.size * 0.5) - (joystick_knob.size * 0.5)
	if _player != null:
		_player.set_mobile_move(Vector2.ZERO)


func _on_sprint_toggled(toggled_on: bool) -> void:
	if _player != null:
		_player.set_mobile_sprint(toggled_on)


func _on_jump_pressed() -> void:
	if _player != null:
		_player.trigger_jump()


func _on_interact_pressed() -> void:
	if _player != null and _player.interaction != null:
		_player.interaction.try_interact()


func _on_interaction_target_changed(target: Interactable) -> void:
	if target == null:
		interact_btn.disabled = true
		interact_btn.text = "Interact"
		prompt_label.visible = false
	else:
		interact_btn.disabled = false
		interact_btn.text = target.prompt_text
		prompt_label.text = "[E] " + target.prompt_text
		prompt_label.visible = true


func _apply_safe_area() -> void:
	var safe := DisplayServer.get_display_safe_area()
	var win := DisplayServer.window_get_size()
	if win.x <= 0 or win.y <= 0:
		return
	var left := maxi(24, safe.position.x)
	var top := maxi(20, safe.position.y)
	var right := maxi(24, win.x - (safe.position.x + safe.size.x))
	var bottom := maxi(24, win.y - (safe.position.y + safe.size.y))
	safe_root.add_theme_constant_override("margin_left", left)
	safe_root.add_theme_constant_override("margin_top", top)
	safe_root.add_theme_constant_override("margin_right", right)
	safe_root.add_theme_constant_override("margin_bottom", bottom)

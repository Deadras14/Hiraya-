class_name VirtualJoystick
extends Control
## Touch-friendly mobile virtual joystick with mouse emulation support.

signal vector_changed(vec: Vector2)

@export var max_radius: float = 54.0

var _dragging: bool = false
var _touch_index: int = -1
var _knob_offset: Vector2 = Vector2.ZERO
var output: Vector2 = Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(140, 140)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_dragging = true
			_update_stick(event.position)
		elif not event.pressed and event.index == _touch_index:
			_reset_stick()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_stick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_update_stick(event.position)
		else:
			_reset_stick()
	elif event is InputEventMouseMotion and _dragging:
		_update_stick(event.position)

func _update_stick(local_pos: Vector2) -> void:
	var center := size * 0.5
	var delta := local_pos - center
	if delta.length() > max_radius:
		delta = delta.normalized() * max_radius
	_knob_offset = delta
	output = delta / max_radius
	vector_changed.emit(output)
	queue_redraw()

func _reset_stick() -> void:
	_dragging = false
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	output = Vector2.ZERO
	vector_changed.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, max_radius + 8.0, Color(0.98, 0.95, 0.88, 0.28))
	draw_arc(center, max_radius + 8.0, 0, TAU, 32, Color(0.49, 0.32, 0.20, 0.65), 3.0)
	draw_circle(center + _knob_offset, 26.0, Color(0.98, 0.95, 0.88, 0.88))
	draw_arc(center + _knob_offset, 26.0, 0, TAU, 24, Color(0.49, 0.32, 0.20, 0.90), 2.5)

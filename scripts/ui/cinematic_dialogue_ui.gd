class_name CinematicDialogueUI
extends CanvasLayer
## Parchment-style 3D cinematic dialogue overlay using VisualNovelDialogueGUI_PNG assets
## and smooth 3D camera framing + depth of field.

var _root: Control
var _panel: TextureRect
var _name_plate: TextureRect
var _name_lbl: Label
var _body_lbl: RichTextLabel
var _next_indicator: Label
var _choices_box: VBoxContainer
var _skip_btn: Button
var _cinematic_cam: Camera3D
var _prev_cam: Camera3D = null
var _typing_tween: Tween = null
var _is_typing: bool = false
var _full_text: String = ""

func _ready() -> void:
	layer = 20
	visible = false
	_build_ui()
	_setup_cinematic_camera()
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.line_displayed.connect(_on_line_displayed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.gui_input.connect(_on_bg_input)
	add_child(_root)

	# Bottom parchment dialogue box
	_panel = TextureRect.new()
	_panel.texture = load("res://assets_extracted/ui/dialogue_gui/dialoguebox_light_2_yellow.png")
	_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_panel.stretch_mode = TextureRect.STRETCH_SCALE
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 90
	_panel.offset_right = -90
	_panel.offset_top = -230
	_panel.offset_bottom = -20
	_root.add_child(_panel)

	# Name plate
	_name_plate = TextureRect.new()
	_name_plate.texture = load("res://assets_extracted/ui/dialogue_gui/namebox_2_yellow.png")
	_name_plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_name_plate.stretch_mode = TextureRect.STRETCH_SCALE
	_name_plate.position = Vector2(36, -46)
	_name_plate.size = Vector2(280, 56)
	_panel.add_child(_name_plate)

	_name_lbl = Label.new()
	_name_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(_name_lbl, 22, HirayaUITheme.COL_INK)
	_name_plate.add_child(_name_lbl)

	# Body text
	_body_lbl = RichTextLabel.new()
	_body_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_body_lbl.offset_left = 48
	_body_lbl.offset_right = -70
	_body_lbl.offset_top = 48
	_body_lbl.offset_bottom = -30
	_body_lbl.bbcode_enabled = true
	_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_lbl.add_theme_font_size_override("normal_font_size", 22)
	_body_lbl.add_theme_color_override("default_color", HirayaUITheme.COL_INK)
	_panel.add_child(_body_lbl)

	# Animated next indicator
	_next_indicator = Label.new()
	_next_indicator.text = "▼"
	_next_indicator.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_next_indicator.offset_left = -54
	_next_indicator.offset_top = -46
	_next_indicator.offset_right = -24
	_next_indicator.offset_bottom = -16
	HirayaUITheme.style_label(_next_indicator, 20, HirayaUITheme.COL_WOOD_BORDER)
	_panel.add_child(_next_indicator)

	# Skip button
	_skip_btn = Button.new()
	_skip_btn.text = LocalizationManager.tr_key("skip") + " >>"
	_skip_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_skip_btn.offset_left = -160
	_skip_btn.offset_top = 24
	_skip_btn.offset_right = -28
	_skip_btn.offset_bottom = 68
	HirayaUITheme.style_button(_skip_btn, HirayaUITheme.COL_WOOD_BORDER)
	_skip_btn.pressed.connect(func(): DialogueManager.skip_dialogue())
	_root.add_child(_skip_btn)

	# Choices container above dialogue box
	_choices_box = VBoxContainer.new()
	_choices_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_choices_box.offset_left = -480
	_choices_box.offset_right = -110
	_choices_box.offset_top = -400
	_choices_box.offset_bottom = -245
	_choices_box.alignment = BoxContainer.ALIGNMENT_END
	_choices_box.add_theme_constant_override("separation", 10)
	_root.add_child(_choices_box)

func _setup_cinematic_camera() -> void:
	_cinematic_cam = Camera3D.new()
	_cinematic_cam.fov = 42.0
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = true
	attrs.dof_blur_far_distance = 7.5
	attrs.dof_blur_far_transition = 4.0
	attrs.dof_blur_amount = 0.08
	_cinematic_cam.attributes = attrs
	add_child(_cinematic_cam)

func _process(delta: float) -> void:
	if visible and _next_indicator.visible:
		_next_indicator.position.y = _panel.size.y - 44.0 + sin(Time.get_ticks_msec() * 0.008) * 4.0

func _on_dialogue_started(_speaker: String, npc_node: Node3D) -> void:
	visible = true
	_skip_btn.text = LocalizationManager.tr_key("skip") + " >>"
	if npc_node != null and is_instance_valid(npc_node):
		_prev_cam = get_viewport().get_camera_3d()
		var player := get_tree().get_first_node_in_group("player") as Node3D
		var npc_pos := npc_node.global_position + Vector3(0, 1.32, 0)
		var cam_offset := Vector3(1.1, 0.2, 2.2)
		if player:
			var mid := (npc_node.global_position + player.global_position) * 0.5
			var dir := (player.global_position - npc_node.global_position)
			dir.y = 0.0
			if dir.length() > 0.1:
				dir = dir.normalized()
				var side := Vector3(-dir.z, 0, dir.x)
				var cam_pos := mid + side * 2.3 + Vector3(0, 1.48, 0)
				_cinematic_cam.global_position = cam_pos
				_cinematic_cam.look_at(npc_pos, Vector3.UP)
			else:
				_cinematic_cam.global_position = npc_pos + cam_offset
				_cinematic_cam.look_at(npc_pos, Vector3.UP)
		else:
			_cinematic_cam.global_position = npc_pos + cam_offset
			_cinematic_cam.look_at(npc_pos, Vector3.UP)
		_cinematic_cam.current = true

func _on_line_displayed(speaker: String, text: String, choices: Array, expression: String) -> void:
	_name_lbl.text = speaker
	_full_text = text
	if DialogueManager.current_npc_node and DialogueManager.current_npc_node.has_method("set_expression"):
		DialogueManager.current_npc_node.set_expression(expression)

	for c in _choices_box.get_children():
		c.queue_free()

	if _typing_tween and _typing_tween.is_valid():
		_typing_tween.kill()
	_body_lbl.text = text
	_body_lbl.visible_ratio = 0.0
	_is_typing = true
	_next_indicator.visible = false

	var dur := clampf(float(text.length()) * 0.022, 0.25, 2.0)
	_typing_tween = create_tween()
	_typing_tween.tween_property(_body_lbl, "visible_ratio", 1.0, dur)
	_typing_tween.finished.connect(func():
		_is_typing = false
		_populate_choices(choices)
	)

func _populate_choices(choices: Array) -> void:
	if choices.is_empty():
		_next_indicator.visible = true
		return
	_next_indicator.visible = false
	for i in range(choices.size()):
		var ch: Dictionary = choices[i]
		var btn := Button.new()
		btn.text = LocalizationManager.pick(str(ch.get("label", "Continue")), str(ch.get("label_fil", "")))
		HirayaUITheme.style_button(btn, HirayaUITheme.COL_PARCHMENT_DARK, HirayaUITheme.COL_INK)
		var idx := i
		btn.pressed.connect(func():
			AudioManager.play_ui_click()
			DialogueManager.choose_option(idx)
		)
		_choices_box.add_child(btn)

func _on_bg_input(event: InputEvent) -> void:
	if not visible:
		return
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		if _is_typing:
			if _typing_tween and _typing_tween.is_valid():
				_typing_tween.kill()
			_body_lbl.visible_ratio = 1.0
			_is_typing = false
			var line: Dictionary = DialogueManager.current_lines[DialogueManager.current_index]
			_populate_choices(line.get("choices", []))
		else:
			DialogueManager.advance_line()

func _on_dialogue_ended() -> void:
	visible = false
	if _prev_cam and is_instance_valid(_prev_cam):
		_prev_cam.current = true
	_prev_cam = null

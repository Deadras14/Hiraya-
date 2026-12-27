extends Control
## Cozy animated splash screen transitioning to the Main Menu.

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.SPLASH)
	var bg := ColorRect.new()
	bg.color = Color(0.176, 0.353, 0.298) # Deep provincial emerald
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	center.add_child(vbox)

	var title := Label.new()
	title.text = "H I R A Y A"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(title, 58, Color(0.984, 0.953, 0.878))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "LIFE IN THE VILLAGE"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(sub, 22, HirayaUITheme.COL_GOLD)
	vbox.add_child(sub)

	vbox.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(vbox, "modulate:a", 1.0, 0.65)
	tw.tween_interval(0.9)
	tw.tween_property(vbox, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func(): get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn"))

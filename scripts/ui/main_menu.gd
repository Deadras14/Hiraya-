extends Control
## Main Menu with Continue, New Game, Load Game, Language Toggle (EN/FIL), and cozy 3D village preview.

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.MAIN_MENU)
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.54, 0.78, 0.88)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	# Soft warm horizon band
	var hill := ColorRect.new()
	hill.color = Color(0.38, 0.64, 0.40)
	hill.set_anchors_preset(PRESET_BOTTOM_WIDE)
	hill.offset_top = -240
	add_child(hill)

	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(480, 420)
	HirayaUITheme.style_panel(card, 22)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "HIRAYA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(title, 44, HirayaUITheme.COL_INK)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Life in the Village  •  Grandma's Last Letter"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(sub, 16, HirayaUITheme.COL_WOOD_BORDER)
	vbox.add_child(sub)

	if SaveManager.has_save(1):
		var cont_btn := Button.new()
		cont_btn.text = LocalizationManager.tr_key("continue") + " (Slot 1)"
		HirayaUITheme.style_button(cont_btn, HirayaUITheme.COL_GOLD, HirayaUITheme.COL_INK)
		cont_btn.pressed.connect(func():
			AudioManager.play_ui_click()
			if SaveManager.load_game(1):
				get_tree().change_scene_to_file("res://scenes/environments/village_world.tscn")
		)
		vbox.add_child(cont_btn)

	var new_btn := Button.new()
	new_btn.text = LocalizationManager.tr_key("new_game")
	HirayaUITheme.style_button(new_btn, HirayaUITheme.COL_LEAF)
	new_btn.pressed.connect(func():
		AudioManager.play_ui_click()
		GameManager.reset_for_new_game()
		InventoryManager.reset_starter_inventory()
		get_tree().change_scene_to_file("res://scenes/ui/character_creation.tscn")
	)
	vbox.add_child(new_btn)

	var lang_btn := Button.new()
	lang_btn.text = "Language: " + ("English" if LocalizationManager.current_language == "en" else "Filipino")
	HirayaUITheme.style_button(lang_btn, HirayaUITheme.COL_PARCHMENT_DARK, HirayaUITheme.COL_INK)
	lang_btn.pressed.connect(func():
		AudioManager.play_ui_click()
		LocalizationManager.set_language("fil" if LocalizationManager.current_language == "en" else "en")
		get_tree().reload_current_scene()
	)
	vbox.add_child(lang_btn)

	var ver := Label.new()
	ver.text = "v1.0 • Offline Ready • Barangay Hiraya"
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(ver, 13, HirayaUITheme.COL_WOOD_BORDER)
	vbox.add_child(ver)

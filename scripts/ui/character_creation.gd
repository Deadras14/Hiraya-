extends Control
## Gender-neutral 3D Character Creation screen with live rotating anime character preview.

const PRESETS := [
	{"id": "Massi", "path": "res://assets_extracted/characters/Massi-Broadside-1589.glb"},
	{"id": "Ximena", "path": "res://assets_extracted/characters/Ximena-Broadside-5392.glb"},
	{"id": "Cranberry", "path": "res://assets_extracted/characters/Cranberry-Broadside-2271.glb"},
	{"id": "Olim", "path": "res://assets_extracted/characters/Olim-Broadside-234.glb"},
	{"id": "Feiddy", "path": "res://assets_extracted/characters/Feiddy-Broadside-1444.glb"},
	{"id": "Virgil", "path": "res://assets_extracted/characters/Virgil-Broadside-43.glb"}
]

var _preview_mount: Node3D
var _preview_model: Node3D
var _animator: CharacterAnimator
var _preset_idx: int = 0
var _name_edit: LineEdit

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.CHARACTER_CREATION)
	_build_ui()
	_reload_preview()

func _process(delta: float) -> void:
	if _preview_mount:
		_preview_mount.rotation.y += delta * 0.45

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.24, 0.42, 0.36)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(PRESET_FULL_RECT)
	hbox.offset_left = 36
	hbox.offset_right = -36
	hbox.offset_top = 28
	hbox.offset_bottom = -28
	hbox.add_theme_constant_override("separation", 24)
	add_child(hbox)

	# Left: Live 3D Character Viewport
	var vp_panel := PanelContainer.new()
	vp_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	HirayaUITheme.style_panel(vp_panel, 20)
	hbox.add_child(vp_panel)

	var svc := SubViewportContainer.new()
	svc.stretch = true
	vp_panel.add_child(svc)

	var svp := SubViewport.new()
	svp.own_world_3d = true
	svp.transparent_bg = false
	svp.size = Vector2i(480, 560)
	svc.add_child(svp)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.85, 0.92, 0.96)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.environment = e
	svp.add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	sun.light_energy = 1.2
	svp.add_child(sun)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.02, 2.05)
	cam.look_at(Vector3(0, 0.92, 0), Vector3.UP)
	svp.add_child(cam)

	_preview_mount = Node3D.new()
	svp.add_child(_preview_mount)
	_animator = CharacterAnimator.new()
	svp.add_child(_animator)

	# Right: Customization Controls
	var ctrl_panel := PanelContainer.new()
	ctrl_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	HirayaUITheme.style_panel(ctrl_panel, 20)
	hbox.add_child(ctrl_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	ctrl_panel.add_child(v)

	var hdr := Label.new()
	hdr.text = "Create Your Character"
	HirayaUITheme.style_label(hdr, 26, HirayaUITheme.COL_INK)
	v.add_child(hdr)

	_name_edit = LineEdit.new()
	_name_edit.text = GameManager.player_name
	_name_edit.placeholder_text = "Enter your name..."
	_name_edit.custom_minimum_size = Vector2(0, 46)
	_name_edit.add_theme_stylebox_override("normal", HirayaUITheme.create_button_style(HirayaUITheme.COL_PARCHMENT_DARK, 10))
	_name_edit.add_theme_stylebox_override("focus", HirayaUITheme.create_button_style(Color.WHITE, 10))
	_name_edit.add_theme_color_override("font_color", HirayaUITheme.COL_INK)
	_name_edit.add_theme_font_size_override("font_size", 18)
	v.add_child(_name_edit)

	var style_btn := Button.new()
	style_btn.text = "Switch Character Style"
	HirayaUITheme.style_button(style_btn, HirayaUITheme.COL_PARCHMENT_DARK, HirayaUITheme.COL_INK)
	style_btn.pressed.connect(func():
		_preset_idx = (_preset_idx + 1) % PRESETS.size()
		GameManager.player_appearance["preset_id"] = PRESETS[_preset_idx]["id"]
		GameManager.player_appearance["model_path"] = PRESETS[_preset_idx]["path"]
		_reload_preview()
	)
	v.add_child(style_btn)

	# Hair colors
	_add_color_row(v, "Hair:", {"Midnight": "#3B2F4A", "Chestnut": "#6B4226", "Golden": "#D4A373", "Sakura": "#D980FA"}, "hair_tint")
	_add_color_row(v, "Outfit Top:", {"Leaf": "#4F8A5B", "Coral": "#E76F51", "Ocean": "#3D5A80", "Cream": "#EAE2B7"}, "top_tint")
	_add_color_row(v, "Accessory:", {"None": "none", "Salakot": "salakot", "Flower Pin": "flower_pin"}, "accessory", true)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)

	var start_btn := Button.new()
	start_btn.text = "Arrive in Barangay Hiraya  →"
	HirayaUITheme.style_button(start_btn, HirayaUITheme.COL_GOLD, HirayaUITheme.COL_INK)
	start_btn.pressed.connect(_on_start_pressed)
	v.add_child(start_btn)

func _add_color_row(parent: VBoxContainer, label_txt: String, opts: Dictionary, key: String, is_acc: bool = false) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(100, 0)
	HirayaUITheme.style_label(lbl, 16, HirayaUITheme.COL_INK)
	row.add_child(lbl)
	for k in opts:
		var val: String = opts[k]
		var btn := Button.new()
		btn.text = k
		HirayaUITheme.style_button(btn, HirayaUITheme.COL_PARCHMENT_DARK if is_acc else Color.from_string(val, Color.GRAY), HirayaUITheme.COL_INK if is_acc else Color.WHITE)
		btn.pressed.connect(func():
			GameManager.player_appearance[key] = val
			_reload_preview()
		)
		row.add_child(btn)
	parent.add_child(row)

func _reload_preview() -> void:
	for c in _preview_mount.get_children():
		c.queue_free()
	var path := str(GameManager.player_appearance["model_path"])
	var packed := load(path) as PackedScene
	if packed:
		_preview_model = packed.instantiate()
		_preview_mount.add_child(_preview_model)
		CharacterCustomizer.apply_appearance(_preview_model, GameManager.player_appearance)
		_animator.setup(_preview_model)
		_animator.set_state(CharacterAnimator.AnimState.IDLE)

func _on_start_pressed() -> void:
	AudioManager.play_success()
	var nm := _name_edit.text.strip_edges()
	if not nm.is_empty():
		GameManager.player_name = nm
	get_tree().change_scene_to_file("res://scenes/environments/village_world.tscn")

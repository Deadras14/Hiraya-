class_name GameHUD
extends CanvasLayer
## Cozy mobile-friendly gameplay HUD with Virtual Joystick, context-sensitive Interact button,
## Time/Gold/Quest/Restoration status, and quick-access buttons to all modal screens.

signal overlay_requested(mode: String)

var _time_lbl: Label
var _gold_lbl: Label
var _quest_lbl: Label
var _interact_btn: Button
var _toast_panel: PanelContainer
var _toast_lbl: Label
const HirayaJoystickScript := preload("res://scripts/ui/virtual_joystick.gd")
var _joystick: HirayaJoystickScript
var _player: Node = null

func _ready() -> void:
	layer = 10
	_build_hud()
	TimeManager.time_tick.connect(func(_h, _m): _refresh_top())
	TimeManager.day_changed.connect(func(_d, _s, _y): _refresh_top())
	GameManager.currency_changed.connect(func(_c): _refresh_top())
	GameManager.village_restoration_changed.connect(func(_p): _refresh_top())
	GameManager.notification_requested.connect(_show_toast)
	GameManager.state_changed.connect(_on_state_changed)
	QuestManager.quest_started.connect(func(_q): _refresh_quest())
	QuestManager.quest_updated.connect(func(_q): _refresh_quest())
	QuestManager.quest_completed.connect(func(_q): _refresh_quest())
	_refresh_top()
	_refresh_quest()

func bind_player(p: Node) -> void:
	_player = p
	if _player.has_signal("nearby_interactable_changed"):
		_player.nearby_interactable_changed.connect(_on_nearby_changed)

func _process(_delta: float) -> void:
	if is_instance_valid(_player) and is_instance_valid(_joystick):
		_player.virtual_move_input = _joystick.output

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Top-left status card
	var status_panel := PanelContainer.new()
	status_panel.position = Vector2(20, 18)
	HirayaUITheme.style_panel(status_panel, 14)
	root.add_child(status_panel)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 4)
	status_panel.add_child(sv)

	_time_lbl = Label.new()
	HirayaUITheme.style_label(_time_lbl, 16, HirayaUITheme.COL_INK)
	sv.add_child(_time_lbl)

	_gold_lbl = Label.new()
	HirayaUITheme.style_label(_gold_lbl, 17, HirayaUITheme.COL_WOOD_BORDER)
	sv.add_child(_gold_lbl)

	_quest_lbl = Label.new()
	HirayaUITheme.style_label(_quest_lbl, 14, HirayaUITheme.COL_LEAF)
	sv.add_child(_quest_lbl)

	# Top-right quick menu bar
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bar.offset_left = -640
	bar.offset_top = 18
	bar.offset_right = -20
	bar.offset_bottom = 68
	bar.alignment = BoxContainer.ALIGNMENT_END
	bar.add_theme_constant_override("separation", 8)
	root.add_child(bar)

	for item in [
		["Bag", "inventory"],
		["Journal", "quests"],
		["Villagers", "relationships"],
		["Map", "map"],
		["Wardrobe", "wardrobe"],
		["Craft", "crafting"],
		["Menu", "pause"]
	]:
		var btn := Button.new()
		btn.text = item[0]
		var mode: String = item[1]
		HirayaUITheme.style_button(btn, HirayaUITheme.COL_PARCHMENT_DARK, HirayaUITheme.COL_INK)
		btn.pressed.connect(func(): AudioManager.play_ui_click(); overlay_requested.emit(mode))
		bar.add_child(btn)

	# Bottom-left Virtual Joystick
	_joystick = HirayaJoystickScript.new()
	_joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_joystick.offset_left = 28
	_joystick.offset_bottom = -28
	_joystick.offset_top = -168
	_joystick.offset_right = 168
	root.add_child(_joystick)

	# Bottom-right Interact + Jump buttons
	var act_box := HBoxContainer.new()
	act_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	act_box.offset_left = -310
	act_box.offset_top = -100
	act_box.offset_right = -28
	act_box.offset_bottom = -28
	act_box.alignment = BoxContainer.ALIGNMENT_END
	act_box.add_theme_constant_override("separation", 12)
	root.add_child(act_box)

	_interact_btn = Button.new()
	_interact_btn.text = "Interact"
	_interact_btn.visible = false
	HirayaUITheme.style_button(_interact_btn, HirayaUITheme.COL_GOLD, HirayaUITheme.COL_INK)
	_interact_btn.pressed.connect(func():
		if is_instance_valid(_player) and _player.has_method("trigger_interact"):
			_player.trigger_interact()
	)
	act_box.add_child(_interact_btn)

	var jump_btn := Button.new()
	jump_btn.text = "Jump"
	HirayaUITheme.style_button(jump_btn, HirayaUITheme.COL_LEAF)
	jump_btn.pressed.connect(func():
		if is_instance_valid(_player) and _player is CharacterBody3D and (_player as CharacterBody3D).is_on_floor():
			(_player as CharacterBody3D).velocity.y = 5.4
	)
	act_box.add_child(jump_btn)

	# Toast notification banner
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_left = -220
	_toast_panel.offset_right = 220
	_toast_panel.offset_top = 84
	_toast_panel.offset_bottom = 136
	_toast_panel.visible = false
	HirayaUITheme.style_panel(_toast_panel, 12)
	root.add_child(_toast_panel)

	_toast_lbl = Label.new()
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	HirayaUITheme.style_label(_toast_lbl, 16, HirayaUITheme.COL_INK)
	_toast_panel.add_child(_toast_lbl)

func _refresh_top() -> void:
	_time_lbl.text = "Day %d • %s • %s" % [TimeManager.day, TimeManager.get_season_name().split(" ")[0], TimeManager.get_formatted_time()]
	_gold_lbl.text = "₱%d   |   Village: %.0f%%" % [GameManager.currency, GameManager.get_restoration_percent()]

func _refresh_quest() -> void:
	if QuestManager.active_quests.is_empty():
		_quest_lbl.text = "All active chapter quests complete!"
		return
	var qid: String = QuestManager.active_quests.keys()[0]
	var q: Dictionary = QuestManager.quest_db[qid]
	_quest_lbl.text = "Quest: " + LocalizationManager.pick(q["title"], q.get("title_fil", ""))

func _on_nearby_changed(target: Node) -> void:
	if target != null and is_instance_valid(target) and target.has_method("get_prompt_text"):
		_interact_btn.text = target.get_prompt_text()
		_interact_btn.visible = true
	else:
		_interact_btn.visible = false

func _show_toast(title: String, msg: String) -> void:
	_toast_lbl.text = "%s: %s" % [title, msg]
	_toast_panel.visible = true
	var tw := create_tween()
	tw.tween_interval(2.8)
	tw.tween_callback(func(): _toast_panel.visible = false)

func _on_state_changed(st: GameManager.GameState) -> void:
	visible = (st == GameManager.GameState.PLAYING)

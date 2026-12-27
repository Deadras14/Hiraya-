class_name NPCController
extends CharacterBody3D
## Reusable NPC with Broadside 3D anime model, procedural animation, daily schedule,
## friendship progression, gift reactions, and branching EN/FIL dialogue.

signal friendship_changed(npc_id: String, points: int)

var npc_data: Dictionary = {}
var npc_id: String = ""
var npc_name: String = "Villager"
var friendship_points: int = 50
var talked_today: bool = false
var gifted_today: bool = false

var _model_root: Node3D = null
var _animator: CharacterAnimator = null
var _label: Label3D = null
var _target_pos: Vector3 = Vector3.ZERO
var _move_speed: float = 2.0

func setup_npc(data: Dictionary) -> void:
	npc_data = data
	npc_id = str(data.get("id", "villager"))
	npc_name = str(data.get("name", "Villager"))
	position = data.get("work", Vector3.ZERO)
	_target_pos = position

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	add_to_group("npcs")

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.65
	col.shape = cap
	col.position = Vector3(0, 0.85, 0)
	add_child(col)

	_label = Label3D.new()
	_label.position = Vector3(0, 2.05, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 28
	_label.outline_size = 6
	_label.text = npc_name
	_label.modulate = Color(1.0, 0.95, 0.80)
	add_child(_label)

	var model_path := str(npc_data.get("model", "res://assets_extracted/characters/Mirror-Broadside-681.glb"))
	var packed := load(model_path) as PackedScene
	if packed:
		_model_root = packed.instantiate()
		_model_root.rotation.y = PI
		add_child(_model_root)
		CharacterCustomizer.apply_appearance(_model_root, npc_data)
		_animator = CharacterAnimator.new()
		add_child(_animator)
		_animator.setup(_model_root)

	TimeManager.period_changed.connect(_on_period_changed)
	TimeManager.day_changed.connect(func(_d, _s, _y): talked_today = false; gifted_today = false)
	_update_schedule_target()

func _physics_process(delta: float) -> void:
	if _label:
		_label.visible = (GameManager.current_state == GameManager.GameState.PLAYING)
	if GameManager.current_state != GameManager.GameState.PLAYING:
		if _animator:
			var is_talking := DialogueManager.is_active and DialogueManager.current_npc_node == self
			_animator.set_state(CharacterAnimator.AnimState.TALK if is_talking else CharacterAnimator.AnimState.IDLE)
		return

	var to_target := _target_pos - global_position
	to_target.y = 0.0
	if to_target.length() > 0.35:
		var dir := to_target.normalized()
		velocity.x = dir.x * _move_speed
		velocity.z = dir.z * _move_speed
		var yaw := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, yaw, 6.0 * delta)
		if _animator:
			_animator.set_state(CharacterAnimator.AnimState.WALK)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		if _animator:
			_animator.set_state(CharacterAnimator.AnimState.IDLE)

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()

func _on_period_changed(_p: String) -> void:
	_update_schedule_target()

func _update_schedule_target() -> void:
	var p := TimeManager.get_period()
	if p in ["evening", "dawn"]:
		_target_pos = npc_data.get("home", global_position)
	else:
		_target_pos = npc_data.get("work", global_position)

func get_prompt_text() -> String:
	return LocalizationManager.tr_key("talk") + ": " + npc_name

func get_hearts() -> int:
	return clampi(friendship_points / 100, 0, 10)

func add_friendship(pts: int) -> void:
	friendship_points = clampi(friendship_points + pts, 0, 1000)
	friendship_changed.emit(npc_id, friendship_points)

func set_expression(expr: String) -> void:
	if _model_root:
		CharacterCustomizer.set_expression(_model_root, expr)

func interact(player: Node) -> void:
	if player is Node3D:
		var look_dir := ((player as Node3D).global_position - global_position)
		look_dir.y = 0.0
		if look_dir.length() > 0.05:
			rotation.y = atan2(-look_dir.x, -look_dir.z)

	if not talked_today:
		talked_today = true
		add_friendship(15)

	var lines := _build_dialogue()
	DialogueManager.start_dialogue(lines, self, npc_id)

func _build_dialogue() -> Array:
	var role := str(npc_data.get("role", "Villager"))
	var period := TimeManager.get_period()
	var hearts := get_hearts()
	var lines: Array = []

	# Chapter 1 Tita Marisol special intro
	if npc_id == "tita_marisol" and QuestManager.active_quests.has("ch1_welcome"):
		lines = [
			{
				"speaker": "Tita Marisol",
				"en": "Ah, %s! You look just like your Lola Elena when she first arrived in San Isidro." % GameManager.player_name,
				"fil": "Ay, %s! Kamukha mo talaga si Lola Elena noong unang dumating siya sa San Isidro." % GameManager.player_name,
				"expression": "smile"
			},
			{
				"speaker": "Tita Marisol",
				"en": "Her last letter asked you to breathe life back into our quiet barangay. Start by tending the soil on your homestead!",
				"fil": "Hiniling ng huli niyang liham na ibalik mo ang sigla ng ating tahimik na barangay. Magsimula ka sa pagtatanim sa iyong bakuran!",
				"expression": "neutral",
				"quest_trigger": "talk_marisol",
				"choices": [
					{
						"label": "I'll restore Grandma's legacy.",
						"label_fil": "Ibabalik ko ang pamana ni Lola.",
						"friendship": 25,
						"reply": "That's the spirit, anak! Every shop and neighbor will remember your kindness.",
						"reply_fil": "Iyan ang diwa, anak! Maaalala ng bawat tindahan at kapitbahay ang kabutihan mo.",
						"expression": "smile"
					},
					{
						"label": "Where should I start?",
						"label_fil": "Saan ako dapat magsimula?",
						"friendship": 15,
						"reply": "Plant calamansi or tomato seeds on your farm plots, and talk to Ate Clara at the bakery!",
						"reply_fil": "Magtanim ng kalamansi o kamatis sa bukid mo, at kausapin si Ate Clara sa panaderia!",
						"expression": "neutral"
					}
				]
			}
		]
		return lines

	# Time-of-day & friendship-aware dynamic greeting
	var greeting_en := "Magandang araw, %s! " % GameManager.player_name
	var greeting_fil := "Magandang araw, %s! " % GameManager.player_name
	if period == "evening":
		greeting_en = "Good evening, %s. The lantern light looks lovely tonight." % GameManager.player_name
		greeting_fil = "Magandang gabi, %s. Kay gandang tingnan ng mga parol ngayong gabi." % GameManager.player_name
	elif hearts >= 3:
		greeting_en = "It always brightens my day to see you, %s!" % GameManager.player_name
		greeting_fil = "Laging gumagaan ang araw ko kapag nakikita kita, %s!" % GameManager.player_name
	else:
		greeting_en = "Hello, %s. As the %s, there is always plenty to do here." % [GameManager.player_name, role]
		greeting_fil = "Kumusta, %s. Bilang %s, laging maraming gawain dito." % [GameManager.player_name, role]

	lines.append({
		"speaker": npc_name,
		"en": greeting_en,
		"fil": greeting_fil,
		"expression": "smile" if hearts >= 2 else "neutral",
		"choices": [
			{
				"label": "How is the village doing?",
				"label_fil": "Kumusta ang ating barangay?",
				"friendship": 10,
				"reply": "With your help, San Isidro is at %.0f%% restoration. Keep going!" % GameManager.get_restoration_percent(),
				"reply_fil": "Sa tulong mo, nasa %.0f%% na ang pagbangon ng San Isidro. Tuloy lang!" % GameManager.get_restoration_percent(),
				"expression": "smile"
			},
			{
				"label": "See you around!",
				"label_fil": "Hanggang sa muli!",
				"friendship": 5,
				"reply": "Ingat ka lagi, %s!" % GameManager.player_name,
				"reply_fil": "Ingat ka lagi, %s!" % GameManager.player_name,
				"expression": "smile"
			}
		]
	})
	return lines

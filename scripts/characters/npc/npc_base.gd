class_name NPCBase
extends CharacterBody3D

## Reusable NPC character foundation with display name, appearance data,
## skeleton/animation player references, collision, and Interactable point.

@export var npc_id: String = "npc_villager"
@export var display_name: String = "Villager"
@export var dialogue_id: String = ""
@export var appearance: CharacterAppearanceData

@onready var visual_root: Node3D = $VisualRoot
@onready var customizer: CharacterCustomizer = $CharacterCustomizer
@onready var interactable: Interactable = $Interactable
@onready var anim_controller: CharacterAnimationController = get_node_or_null("AnimationController") as CharacterAnimationController
@onready var schedule_controller: NPCScheduleController = get_node_or_null("ScheduleController") as NPCScheduleController

var skeleton: Skeleton3D = null
var animation_player: AnimationPlayer = null


func _ready() -> void:
	skeleton = visual_root.find_child("Skeleton3D", true, false) as Skeleton3D
	animation_player = visual_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		animation_player = visual_root.find_child("HirayaAnimPlayer", true, false) as AnimationPlayer
	if appearance != null and customizer != null:
		customizer.apply_appearance(appearance)
	if interactable != null:
		interactable.display_name = display_name
		interactable.prompt_text = "Talk to " + display_name
		if not interactable.interacted.is_connected(_on_interacted):
			interactable.interacted.connect(_on_interacted)


func _on_interacted(actor: Node) -> void:
	var dm := get_node_or_null("/root/DialogueManager")
	if dm == null:
		return
	if actor is Node3D and visual_root != null:
		var dir := (actor as Node3D).global_position - global_position
		dir.y = 0.0
		if dir.length_squared() > 0.001:
			visual_root.rotation.y = atan2(dir.x, dir.z)
	if schedule_controller != null:
		schedule_controller.is_paused_for_dialogue = true
		if not dm.dialogue_closed.is_connected(_on_dialogue_closed):
			dm.dialogue_closed.connect(_on_dialogue_closed)
	if anim_controller != null:
		anim_controller.play_action("talk", -1.0)
	dm.start_dialogue(npc_id, dialogue_id)


func _on_dialogue_closed() -> void:
	if schedule_controller != null:
		schedule_controller.is_paused_for_dialogue = false
	if anim_controller != null:
		anim_controller.cancel_action()


func get_skeleton() -> Skeleton3D:
	return skeleton


func get_animation_player() -> AnimationPlayer:
	return animation_player

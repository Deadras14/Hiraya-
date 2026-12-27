class_name NPCBase
extends CharacterBody3D

## Reusable NPC character foundation with display name, appearance data,
## skeleton/animation player references, collision, and Interactable point.

@export var npc_id: String = "npc_villager"
@export var display_name: String = "Villager"
@export var appearance: CharacterAppearanceData

@onready var visual_root: Node3D = $VisualRoot
@onready var customizer: CharacterCustomizer = $CharacterCustomizer
@onready var interactable: Interactable = $Interactable
@onready var anim_controller: CharacterAnimationController = get_node_or_null("AnimationController") as CharacterAnimationController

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


func get_skeleton() -> Skeleton3D:
	return skeleton


func get_animation_player() -> AnimationPlayer:
	return animation_player

class_name Interactable
extends Area3D

## Reusable interaction target component for NPCs, doors, signs, and props.

signal interacted(actor: Node)

@export var display_name: String = "Object"
@export var prompt_text: String = "Interact"
@export var enabled: bool = true


func can_interact(_actor: Node) -> bool:
	return enabled


func interact(actor: Node) -> void:
	if not can_interact(actor):
		return
	interacted.emit(actor)

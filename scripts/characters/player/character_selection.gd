class_name CharacterSelection
extends Node3D

## Interactive 3D Character Selection scene for Female & Male protagonists.
## Persists choice to user://player_selection.json and spawns into Village.tscn.

const SAVE_PATH := "user://player_selection.json"
const FEMALE_GLB := "res://assets/characters/player/female/anime-girl-in-casual-clothes_rigged.glb"
const MALE_GLB := "res://assets/characters/player/male/anime-man-character_rigged.glb"

signal character_confirmed(character_id: String)
signal selection_cancelled()

@onready var female_btn: Button = $UI/Panel/VBox/Buttons/FemaleButton
@onready var male_btn: Button = $UI/Panel/VBox/Buttons/MaleButton
@onready var confirm_btn: Button = $UI/Panel/VBox/ActionRow/ConfirmButton
@onready var return_btn: Button = get_node_or_null("UI/Panel/VBox/ActionRow/ReturnButton") as Button
@onready var rotate_left_btn: Button = get_node_or_null("UI/Panel/VBox/Buttons/RotateLeftButton") as Button
@onready var rotate_right_btn: Button = get_node_or_null("UI/Panel/VBox/Buttons/RotateRightButton") as Button
@onready var info_label: Label = $UI/Panel/VBox/InfoLabel
@onready var female_preview: Node3D = get_node_or_null("FemalePreview") as Node3D
@onready var male_preview: Node3D = get_node_or_null("MalePreview") as Node3D

var selected_character: String = "female"
var _dragging: bool = false


func _ready() -> void:
	selected_character = load_selected_character()
	_update_ui()
	female_btn.pressed.connect(func(): select_character("female"))
	male_btn.pressed.connect(func(): select_character("male"))
	confirm_btn.pressed.connect(confirm_selection)
	if return_btn != null:
		return_btn.pressed.connect(return_to_previous)
	if rotate_left_btn != null:
		rotate_left_btn.pressed.connect(func(): _rotate_active_preview(-0.45))
	if rotate_right_btn != null:
		rotate_right_btn.pressed.connect(func(): _rotate_active_preview(0.45))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
	elif event is InputEventMouseMotion and _dragging:
		_rotate_active_preview((event as InputEventMouseMotion).relative.x * 0.01)


func _rotate_active_preview(yaw_delta: float) -> void:
	var target := female_preview if selected_character == "female" else male_preview
	if target != null:
		target.rotate_y(yaw_delta)


func return_to_previous() -> void:
	selection_cancelled.emit()
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file("res://scenes/world/village/Village.tscn")


func select_character(char_id: String) -> void:
	if char_id != "female" and char_id != "male":
		return
	selected_character = char_id
	_update_ui()


func confirm_selection() -> void:
	save_selected_character(selected_character)
	character_confirmed.emit(selected_character)
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file("res://scenes/world/village/Village.tscn")


func _update_ui() -> void:
	if info_label == null:
		return
	if selected_character == "female":
		info_label.text = "Selected: Main Female Protagonist (Recommended Default)"
	else:
		info_label.text = "Selected: Main Male Protagonist"
	if female_preview != null:
		female_preview.scale = Vector3.ONE * (1.06 if selected_character == "female" else 0.94)
	if male_preview != null:
		male_preview.scale = Vector3.ONE * (1.06 if selected_character == "male" else 0.94)


static func save_selected_character(char_id: String) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"selected_character": char_id}))


static func load_selected_character() -> String:
	if not FileAccess.file_exists(SAVE_PATH):
		return "female"
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return "female"
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary and parsed.has("selected_character"):
		var val := str(parsed["selected_character"])
		if val == "female" or val == "male":
			return val
	return "female"


static func get_character_model_path(char_id: String) -> String:
	return MALE_GLB if char_id == "male" else FEMALE_GLB

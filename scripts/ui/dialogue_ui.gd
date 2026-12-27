class_name DialogueUI
extends CanvasLayer

## Mobile-first Dialogue UI displaying speaker name, dialogue text,
## touch-friendly choice buttons, and a collapsible dialogue history log.

@onready var root_panel: PanelContainer = $RootPanel
@onready var speaker_label: Label = $RootPanel/VBox/Header/SpeakerLabel
@onready var hearts_label: Label = $RootPanel/VBox/Header/HeartsLabel
@onready var body_label: Label = $RootPanel/VBox/BodyLabel
@onready var choices_box: VBoxContainer = $RootPanel/VBox/ChoicesBox
@onready var history_btn: Button = $RootPanel/VBox/Header/HistoryButton
@onready var close_btn: Button = $RootPanel/VBox/Header/CloseButton
@onready var history_panel: PanelContainer = $HistoryPanel
@onready var history_label: RichTextLabel = $HistoryPanel/VBox/HistoryText


func _ready() -> void:
	visible = false
	if history_panel != null:
		history_panel.visible = false
	if history_btn != null:
		history_btn.pressed.connect(_toggle_history)
	if close_btn != null:
		close_btn.pressed.connect(_on_close_pressed)

	var dm := get_node_or_null("/root/DialogueManager")
	if dm != null:
		dm.dialogue_opened.connect(_on_dialogue_opened)
		dm.dialogue_closed.connect(_on_dialogue_closed)


func _on_dialogue_opened(speaker: String, text: String, choices: Array) -> void:
	visible = true
	if speaker_label != null:
		speaker_label.text = speaker
	if body_label != null:
		body_label.text = text

	var dm := get_node_or_null("/root/DialogueManager")
	var rm := get_node_or_null("/root/RelationshipManager")
	if hearts_label != null and dm != null and rm != null:
		var h: int = rm.get_hearts(dm.current_npc_id)
		hearts_label.text = "Hearts: %d/5" % h

	if choices_box != null:
		for c in choices_box.get_children():
			c.queue_free()
		for i in range(choices.size()):
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(0, 44)
			btn.text = str(choices[i].get("text", "Continue"))
			var idx := i
			btn.pressed.connect(func():
				if dm != null:
					dm.choose(idx)
			)
			choices_box.add_child(btn)
		if choices.is_empty():
			var cont := Button.new()
			cont.custom_minimum_size = Vector2(0, 44)
			cont.text = "Continue"
			cont.pressed.connect(_on_close_pressed)
			choices_box.add_child(cont)


func _on_dialogue_closed() -> void:
	visible = false
	if history_panel != null:
		history_panel.visible = false


func _on_close_pressed() -> void:
	var dm := get_node_or_null("/root/DialogueManager")
	if dm != null:
		dm.close_dialogue()


func _toggle_history() -> void:
	if history_panel == null:
		return
	history_panel.visible = not history_panel.visible
	if history_panel.visible and history_label != null:
		var dm := get_node_or_null("/root/DialogueManager")
		if dm != null:
			var lines := PackedStringArray()
			for entry in dm.dialogue_history:
				lines.append("[b]%s:[/b] %s" % [entry["speaker"], entry["text"]])
			history_label.text = "\n".join(lines)

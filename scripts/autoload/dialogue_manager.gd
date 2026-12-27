extends Node
## Data-driven 3D cinematic dialogue manager supporting branching choices, EN/FIL text, and NPC relationship updates.

signal dialogue_started(speaker_name: String, npc_node: Node3D)
signal line_displayed(speaker: String, text: String, choices: Array, expression: String)
signal dialogue_ended()

var is_active: bool = false
var current_lines: Array = []
var current_index: int = 0
var current_npc_node: Node3D = null
var current_npc_id: String = ""
var dialogue_history: Array[Dictionary] = []

func start_dialogue(lines: Array, npc_node: Node3D = null, npc_id: String = "") -> void:
	if lines.is_empty():
		return
	current_lines = lines
	current_index = 0
	current_npc_node = npc_node
	current_npc_id = npc_id
	is_active = true
	GameManager.set_state(GameManager.GameState.DIALOGUE)
	var first_speaker := str(lines[0].get("speaker", "Villager"))
	dialogue_started.emit(first_speaker, npc_node)
	_show_current_line()

func advance_line() -> void:
	if not is_active:
		return
	var line: Dictionary = current_lines[current_index]
	# If line has choices, wait for choose_option()
	if line.has("choices") and not line["choices"].is_empty():
		return
	if line.has("quest_trigger"):
		QuestManager.advance_objective(str(line["quest_trigger"]), 1)
	current_index += 1
	if current_index >= current_lines.size():
		end_dialogue()
	else:
		_show_current_line()

func choose_option(choice_index: int) -> void:
	if not is_active:
		return
	var line: Dictionary = current_lines[current_index]
	var choices: Array = line.get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		return
	var choice: Dictionary = choices[choice_index]
	if choice.has("friendship") and current_npc_node and current_npc_node.has_method("add_friendship"):
		current_npc_node.add_friendship(int(choice["friendship"]))
	if choice.has("quest_trigger"):
		QuestManager.advance_objective(str(choice["quest_trigger"]), 1)
	if choice.has("reply"):
		var reply_line := {
			"speaker": line.get("speaker", "Villager"),
			"en": choice.get("reply", ""),
			"fil": choice.get("reply_fil", choice.get("reply", "")),
			"expression": choice.get("expression", "smile")
		}
		current_lines.insert(current_index + 1, reply_line)
	current_index += 1
	if current_index >= current_lines.size():
		end_dialogue()
	else:
		_show_current_line()

func skip_dialogue() -> void:
	for i in range(current_index, current_lines.size()):
		var l: Dictionary = current_lines[i]
		if l.has("quest_trigger"):
			QuestManager.advance_objective(str(l["quest_trigger"]), 1)
	end_dialogue()

func end_dialogue() -> void:
	is_active = false
	current_lines.clear()
	current_npc_node = null
	GameManager.set_state(GameManager.GameState.PLAYING)
	dialogue_ended.emit()

func _show_current_line() -> void:
	var line: Dictionary = current_lines[current_index]
	var speaker := str(line.get("speaker", "Villager"))
	var text := LocalizationManager.pick(str(line.get("en", "")), str(line.get("fil", "")))
	var choices: Array = line.get("choices", [])
	var expr := str(line.get("expression", "neutral"))
	dialogue_history.append({"speaker": speaker, "text": text})
	if dialogue_history.size() > 50:
		dialogue_history.pop_front()
	line_displayed.emit(speaker, text, choices, expr)

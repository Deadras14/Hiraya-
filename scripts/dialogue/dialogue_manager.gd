extends Node

## Manages local branching dialogue trees, choices, history, and story/quest triggers.

signal dialogue_opened(speaker: String, text: String, choices: Array)
signal dialogue_closed()

const DIALOGUES_PATH := "res://data/dialogue/dialogues.json"

var dialogues: Dictionary = {}
var is_open: bool = false
var current_npc_id: String = ""
var current_dialogue_id: String = ""
var current_node_id: String = ""
var dialogue_history: Array[Dictionary] = []


func _ready() -> void:
	_load_dialogues()


func _load_dialogues() -> void:
	if not FileAccess.file_exists(DIALOGUES_PATH):
		return
	var f := FileAccess.open(DIALOGUES_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		dialogues = parsed.get("dialogues", {})


func start_dialogue(npc_id: String, dialogue_id: String = "") -> bool:
	if is_open:
		return false  # prevent multiple dialogue windows simultaneously
	var dlg_id := dialogue_id if not dialogue_id.is_empty() else ("dlg_" + npc_id)
	if not dialogues.has(dlg_id):
		return false

	is_open = true
	current_npc_id = npc_id
	current_dialogue_id = dlg_id
	var rm := get_node_or_null("/root/RelationshipManager")
	if rm != null:
		rm.record_daily_talk(npc_id)
	_enter_node("start")
	return true


func choose(choice_index: int) -> void:
	if not is_open:
		return
	var visible := _get_visible_choices()
	if choice_index < 0 or choice_index >= visible.size():
		close_dialogue()
		return
	var choice: Dictionary = visible[choice_index]
	_apply_effects(choice)
	var next_id := str(choice.get("next", "end"))
	if next_id == "end" or next_id.is_empty():
		close_dialogue()
	else:
		_enter_node(next_id)


func close_dialogue() -> void:
	if not is_open:
		return
	is_open = false
	current_npc_id = ""
	current_dialogue_id = ""
	current_node_id = ""
	dialogue_closed.emit()


func _enter_node(node_id: String) -> void:
	var dlg: Dictionary = dialogues.get(current_dialogue_id, {})
	var nodes: Dictionary = dlg.get("nodes", {})
	if not nodes.has(node_id):
		close_dialogue()
		return
	current_node_id = node_id
	var node: Dictionary = nodes[node_id]
	_apply_effects(node)
	var speaker := str(dlg.get("speaker", current_npc_id.capitalize()))
	var text := str(node.get("text", ""))
	dialogue_history.append({"speaker": speaker, "text": text})
	dialogue_opened.emit(speaker, text, _get_visible_choices())


func _get_visible_choices() -> Array:
	var dlg: Dictionary = dialogues.get(current_dialogue_id, {})
	var node: Dictionary = dlg.get("nodes", {}).get(current_node_id, {})
	var raw: Array = node.get("choices", [])
	var out: Array = []
	var sm := get_node_or_null("/root/StoryManager")
	var qm := get_node_or_null("/root/QuestManager")
	for c in raw:
		var req_flag := str(c.get("requires_flag", ""))
		if not req_flag.is_empty() and (sm == null or not sm.has_flag(req_flag)):
			continue
		var req_quest := str(c.get("requires_quest", ""))
		if not req_quest.is_empty() and (qm == null or not qm.is_quest_active(req_quest)):
			continue
		out.append(c)
	return out


func _apply_effects(data: Dictionary) -> void:
	var sm := get_node_or_null("/root/StoryManager")
	var qm := get_node_or_null("/root/QuestManager")
	var rm := get_node_or_null("/root/RelationshipManager")

	var s_flag := str(data.get("set_flag", ""))
	if not s_flag.is_empty() and sm != null:
		sm.set_flag(s_flag, true)

	var start_q := str(data.get("start_quest", ""))
	if not start_q.is_empty() and qm != null:
		qm.start_quest(start_q)

	var comp_q := str(data.get("complete_quest", ""))
	if not comp_q.is_empty() and qm != null:
		qm.complete_quest(comp_q)

	var f_delta := int(data.get("friendship", 0))
	if f_delta != 0 and rm != null:
		rm.add_friendship(current_npc_id, f_delta)

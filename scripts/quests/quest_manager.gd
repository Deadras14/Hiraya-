extends Node

## Manages personal NPC quests, objective tracking, completion, and rewards.

signal quest_started(quest_id: String, title: String)
signal quest_completed(quest_id: String, title: String)

const QUESTS_PATH := "res://data/quests/quests.json"

var quest_defs: Dictionary = {}
var active_quests: Array[String] = []
var completed_quests: Array[String] = []


func _ready() -> void:
	_load_quests()


func _load_quests() -> void:
	if not FileAccess.file_exists(QUESTS_PATH):
		return
	var f := FileAccess.open(QUESTS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for q in parsed.get("quests", []):
			quest_defs[str(q.get("id", ""))] = q


func start_quest(quest_id: String) -> bool:
	if not quest_defs.has(quest_id) or quest_id in active_quests or quest_id in completed_quests:
		return false
	active_quests.append(quest_id)
	quest_started.emit(quest_id, str(quest_defs[quest_id].get("title", quest_id)))
	return true


func complete_quest(quest_id: String) -> bool:
	if not quest_defs.has(quest_id) or quest_id in completed_quests:
		return false
	if quest_id in active_quests:
		active_quests.erase(quest_id)
	completed_quests.append(quest_id)
	var def: Dictionary = quest_defs[quest_id]
	var rm := get_node_or_null("/root/RelationshipManager")
	if rm != null:
		rm.add_friendship(str(def.get("npc_id", "")), int(def.get("reward_friendship", 15)))
	var sm := get_node_or_null("/root/StoryManager")
	if sm != null:
		var r_flag := str(def.get("reward_flag", ""))
		if not r_flag.is_empty():
			sm.set_flag(r_flag, true)
		sm.check_chapter_progression()
	quest_completed.emit(quest_id, str(def.get("title", quest_id)))
	return true


func is_quest_active(quest_id: String) -> bool:
	return quest_id in active_quests


func is_quest_completed(quest_id: String) -> bool:
	return quest_id in completed_quests


func get_completed_count() -> int:
	return completed_quests.size()


func serialize() -> Dictionary:
	return {
		"active_quests": active_quests.duplicate(),
		"completed_quests": completed_quests.duplicate(),
	}


func deserialize(data: Dictionary) -> void:
	active_quests.clear()
	for q in data.get("active_quests", []):
		active_quests.append(str(q))
	completed_quests.clear()
	for q in data.get("completed_quests", []):
		completed_quests.append(str(q))

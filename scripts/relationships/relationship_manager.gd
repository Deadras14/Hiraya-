extends Node

## Manages independent NPC friendship scores (0-100), hearts (0-5),
## daily conversation bonuses (non-punitive), gifts, and milestone rewards.

signal friendship_changed(npc_id: String, new_score: int, hearts: int)
signal milestone_unlocked(npc_id: String, hearts: int, reward_text: String)

const MILESTONE_HEARTS := [1, 2, 3, 4, 5]

var scores: Dictionary = {}
var talked_today: Dictionary = {}
var unlocked_milestones: Dictionary = {}


func get_score(npc_id: String) -> int:
	return int(scores.get(npc_id, 0))


func get_hearts(npc_id: String) -> int:
	return clampi(get_score(npc_id) / 20, 0, 5)


func add_friendship(npc_id: String, amount: int) -> void:
	if npc_id.is_empty() or amount == 0:
		return
	var prev_hearts := get_hearts(npc_id)
	var next_score := clampi(get_score(npc_id) + amount, 0, 100)
	scores[npc_id] = next_score
	var next_hearts := get_hearts(npc_id)
	friendship_changed.emit(npc_id, next_score, next_hearts)
	if next_hearts > prev_hearts:
		for h in MILESTONE_HEARTS:
			if h > prev_hearts and h <= next_hearts:
				_unlock_milestone(npc_id, h)


func record_daily_talk(npc_id: String) -> void:
	if bool(talked_today.get(npc_id, false)):
		return
	talked_today[npc_id] = true
	add_friendship(npc_id, 5)


func give_gift(npc_id: String, item_id: String, likes: Array, dislikes: Array) -> int:
	var delta := 5
	if item_id in likes:
		delta = 15
	elif item_id in dislikes:
		delta = -5
	add_friendship(npc_id, delta)
	return delta


func reset_daily_flags() -> void:
	talked_today.clear()


func _unlock_milestone(npc_id: String, hearts: int) -> void:
	var list: Array = unlocked_milestones.get(npc_id, [])
	if hearts in list:
		return
	list.append(hearts)
	unlocked_milestones[npc_id] = list
	var reward_text := "Unlocked %d-heart memory with %s" % [hearts, npc_id.capitalize()]
	milestone_unlocked.emit(npc_id, hearts, reward_text)


func serialize() -> Dictionary:
	return {
		"scores": scores.duplicate(),
		"talked_today": talked_today.duplicate(),
		"unlocked_milestones": unlocked_milestones.duplicate(true),
	}


func deserialize(data: Dictionary) -> void:
	scores = data.get("scores", {}).duplicate()
	talked_today = data.get("talked_today", {}).duplicate()
	unlocked_milestones = data.get("unlocked_milestones", {}).duplicate(true)

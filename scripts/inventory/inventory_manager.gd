extends Node

## Offline-first InventoryManager for tools, seeds, crops, flowers, and natural resources.

signal inventory_changed(item_id: String, new_count: int)
signal item_acquired(item_id: String, amount: int, display_name: String)

const ITEMS_PATH := "res://data/items/items.json"

var item_defs: Dictionary = {}
var stacks: Dictionary = {}


func _ready() -> void:
	_load_items()
	_grant_starter_kit()


func _load_items() -> void:
	if not FileAccess.file_exists(ITEMS_PATH):
		return
	var f := FileAccess.open(ITEMS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for item in parsed.get("items", []):
			item_defs[str(item.get("id", ""))] = item


func _grant_starter_kit() -> void:
	if not stacks.is_empty():
		return
	for tid in ["tool_hoe", "tool_watering_can", "tool_sickle", "tool_basket"]:
		add_item(tid, 1, false)
	for sid in ["seed_carrot", "seed_tomato", "seed_radish", "seed_sunflower", "seed_tulip"]:
		add_item(sid, 6, false)


func add_item(item_id: String, amount: int = 1, notify: bool = true) -> bool:
	if not item_defs.has(item_id) or amount <= 0:
		return false
	var limit := int(item_defs[item_id].get("stack_limit", 99))
	var cur := get_count(item_id)
	var next := mini(cur + amount, limit)
	stacks[item_id] = next
	inventory_changed.emit(item_id, next)
	if notify:
		item_acquired.emit(item_id, next - cur, get_item_name(item_id))
	_check_quest_item_hooks(item_id)
	return true


func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or get_count(item_id) < amount:
		return false
	var next := get_count(item_id) - amount
	if next <= 0:
		stacks.erase(item_id)
	else:
		stacks[item_id] = next
	inventory_changed.emit(item_id, maxi(next, 0))
	return true


func has_item(item_id: String, amount: int = 1) -> bool:
	return get_count(item_id) >= amount


func get_count(item_id: String) -> int:
	return int(stacks.get(item_id, 0))


func get_item_name(item_id: String) -> String:
	return str(item_defs.get(item_id, {}).get("name", item_id))


func _check_quest_item_hooks(item_id: String) -> void:
	var sm := get_node_or_null("/root/StoryManager")
	if sm == null:
		return
	if item_id == "res_wildflowers" or item_id.begins_with("flower_"):
		sm.set_flag("aiko_yuna_flowers", true)


func serialize() -> Dictionary:
	return {"stacks": stacks.duplicate()}


func deserialize(data: Dictionary) -> void:
	stacks = data.get("stacks", {}).duplicate()

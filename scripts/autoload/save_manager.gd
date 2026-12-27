extends Node
## Offline local save/load system with 3 slots, autosave, schema versioning, and backup recovery.

signal game_saved(slot: int)
signal game_loaded(slot: int)

const SAVE_VERSION := 1
const SAVE_DIR := "user://saves/"

# Registered world state providers (e.g., FarmManager, NPCManager)
var _providers: Dictionary = {}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func register_provider(key: String, node: Node) -> void:
	_providers[key] = node

func get_slot_path(slot: int) -> String:
	return "%sslot_%d.json" % [SAVE_DIR, slot]

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(get_slot_path(slot)) or FileAccess.file_exists(get_slot_path(slot) + ".bak")

func get_slot_summary(slot: int) -> Dictionary:
	var data := _read_json_safe(get_slot_path(slot))
	if data.is_empty():
		return {}
	return {
		"player_name": data.get("game", {}).get("player_name", "Hiraya"),
		"day": data.get("time", {}).get("day", 1),
		"season": TimeManager.SEASONS[int(data.get("time", {}).get("season_index", 0)) % 4],
		"chapter": data.get("quests", {}).get("current_chapter", 1),
		"saved_at": data.get("saved_at", "")
	}

func save_game(slot: int = 1) -> bool:
	var payload := {
		"save_version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"game": GameManager.to_save_dict(),
		"time": TimeManager.to_save_dict(),
		"inventory": InventoryManager.to_save_dict(),
		"quests": QuestManager.to_save_dict(),
		"monetization": MonetizationManager.to_save_dict(),
		"providers": {}
	}
	for k in _providers:
		var p: Node = _providers[k]
		if is_instance_valid(p) and p.has_method("to_save_dict"):
			payload["providers"][k] = p.to_save_dict()

	var path := get_slot_path(slot)
	# Write backup of previous valid save first
	if FileAccess.file_exists(path):
		var old_txt := FileAccess.get_file_as_string(path)
		var bak := FileAccess.open(path + ".bak", FileAccess.WRITE)
		if bak:
			bak.store_string(old_txt)
			bak.close()

	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	GameManager.current_save_slot = slot
	game_saved.emit(slot)
	return true

func load_game(slot: int = 1) -> bool:
	var data := _read_json_safe(get_slot_path(slot))
	if data.is_empty():
		data = _read_json_safe(get_slot_path(slot) + ".bak")
	if data.is_empty():
		return false

	GameManager.from_save_dict(data.get("game", {}))
	TimeManager.from_save_dict(data.get("time", {}))
	InventoryManager.from_save_dict(data.get("inventory", {}))
	QuestManager.from_save_dict(data.get("quests", {}))
	MonetizationManager.from_save_dict(data.get("monetization", {}))

	var prov_data: Dictionary = data.get("providers", {})
	for k in _providers:
		if prov_data.has(k) and is_instance_valid(_providers[k]) and _providers[k].has_method("from_save_dict"):
			_providers[k].from_save_dict(prov_data[k])

	GameManager.current_save_slot = slot
	game_loaded.emit(slot)
	return true

func _read_json_safe(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var txt := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}

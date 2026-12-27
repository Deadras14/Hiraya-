extends Node

## Manages Grandma's Last Letter story chapters (1-8) and persistent story flags.

signal flag_changed(flag_name: String, value: bool)
signal chapter_unlocked(chapter_id: int, title: String)

const CHAPTERS_PATH := "res://data/story/chapters.json"

var chapters: Array = []
var grandmas_letter: String = ""
var current_chapter: int = 1
var unlocked_chapters: Array[int] = [1]
var story_flags: Dictionary = {}


func _ready() -> void:
	_load_chapters()


func _load_chapters() -> void:
	if not FileAccess.file_exists(CHAPTERS_PATH):
		return
	var f := FileAccess.open(CHAPTERS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		chapters = parsed.get("chapters", [])
		grandmas_letter = str(parsed.get("grandmas_letter", ""))


func set_flag(flag_name: String, value: bool = true) -> void:
	if flag_name.is_empty():
		return
	story_flags[flag_name] = value
	flag_changed.emit(flag_name, value)
	check_chapter_progression()


func has_flag(flag_name: String) -> bool:
	return bool(story_flags.get(flag_name, false))


func check_chapter_progression() -> void:
	var completed_count := 0
	var qm := get_node_or_null("/root/QuestManager")
	if qm != null and qm.has_method("get_completed_count"):
		completed_count = qm.get_completed_count()

	for ch in chapters:
		var cid := int(ch.get("id", 1))
		if cid in unlocked_chapters:
			continue
		var min_q := int(ch.get("min_quests_completed", 0))
		if completed_count < min_q:
			continue
		var req_flags: Array = ch.get("unlock_flags", [])
		var all_ok := true
		for rf in req_flags:
			if not has_flag(str(rf)):
				all_ok = false
				break
		if all_ok:
			unlocked_chapters.append(cid)
			if cid > current_chapter:
				current_chapter = cid
			chapter_unlocked.emit(cid, str(ch.get("title", "")))


func get_current_chapter_info() -> Dictionary:
	for ch in chapters:
		if int(ch.get("id", 0)) == current_chapter:
			return ch
	return {}


func serialize() -> Dictionary:
	return {
		"current_chapter": current_chapter,
		"unlocked_chapters": unlocked_chapters.duplicate(),
		"story_flags": story_flags.duplicate(),
	}


func deserialize(data: Dictionary) -> void:
	current_chapter = int(data.get("current_chapter", 1))
	unlocked_chapters.clear()
	for c in data.get("unlocked_chapters", [1]):
		unlocked_chapters.append(int(c))
	story_flags = data.get("story_flags", {}).duplicate()

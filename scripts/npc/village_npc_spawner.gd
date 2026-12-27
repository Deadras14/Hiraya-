class_name VillageNPCSpawner
extends Node3D

## Spawns the 10 named Hiraya residents from res://data/npcs/villagers.json
## using the approved FemaleNPC / MaleNPC scenes and attaches NPCScheduleController.

const VILLAGERS_PATH := "res://data/npcs/villagers.json"
const FEMALE_NPC_SCENE := "res://scenes/characters/npcs/FemaleNPC.tscn"
const MALE_NPC_SCENE := "res://scenes/characters/npcs/MaleNPC.tscn"

var spawned_npcs: Dictionary = {}


func _ready() -> void:
	spawn_all_villagers()


func spawn_all_villagers() -> void:
	if not FileAccess.file_exists(VILLAGERS_PATH):
		return
	var f := FileAccess.open(VILLAGERS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return

	var female_packed := load(FEMALE_NPC_SCENE) as PackedScene
	var male_packed := load(MALE_NPC_SCENE) as PackedScene

	for entry in parsed.get("villagers", []):
		var id := str(entry.get("id", ""))
		if id.is_empty() or spawned_npcs.has(id):
			continue
		var is_male := str(entry.get("gender", "female")) == "male"
		var packed := male_packed if is_male else female_packed
		if packed == null:
			continue
		var npc := packed.instantiate() as NPCBase
		npc.name = "NPC_" + id.capitalize()
		npc.npc_id = id
		npc.display_name = str(entry.get("name", id.capitalize()))
		npc.dialogue_id = str(entry.get("dialogue_id", "dlg_" + id))

		var app := CharacterAppearanceData.new()
		app.character_name = npc.display_name
		var hc: Array = entry.get("hair_color", [0.92, 0.88, 0.84, 1.0])
		var oc: Array = entry.get("outfit_color", [0.6, 0.6, 0.6, 1.0])
		app.primary_color = Color(float(hc[0]), float(hc[1]), float(hc[2]), float(hc[3]))
		app.accent_color = Color(float(oc[0]), float(oc[1]), float(oc[2]), float(oc[3]))
		npc.appearance = app

		var sched_ctrl := NPCScheduleController.new()
		sched_ctrl.name = "ScheduleController"
		npc.add_child(sched_ctrl)

		var pos_arr: Array = entry.get("work_pos", [0.0, 0.0, 0.0])
		if pos_arr.size() >= 3:
			npc.position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))

		add_child(npc)
		sched_ctrl.configure_schedule(entry.get("schedule", {}))
		spawned_npcs[id] = npc


func set_all_time_slot(slot: String) -> void:
	for id in spawned_npcs.keys():
		var npc: NPCBase = spawned_npcs[id]
		if npc != null and npc.schedule_controller != null:
			npc.schedule_controller.set_time_slot(slot)

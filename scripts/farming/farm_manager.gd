extends Node

## Central offline-first manager for crops, active tool/seed selection,
## garden progression tiers, and day-based crop/resource growth.

signal day_advanced(new_day: int)
signal tool_changed(tool_id: String)
signal seed_changed(seed_id: String)
signal garden_tier_changed(new_tier: int)
signal harvest_notification(message: String)

const CROPS_PATH := "res://data/crops/crops.json"

var crop_defs: Dictionary = {}
var current_day: int = 1
var garden_tier: int = 1
var active_tool: String = "tool_hoe"
var active_seed: String = "seed_carrot"
var total_harvests: int = 0
var plots_registry: Array[Node] = []
var gatherables_registry: Array[Node] = []


func _ready() -> void:
	_load_crops()


func _load_crops() -> void:
	if not FileAccess.file_exists(CROPS_PATH):
		return
	var f := FileAccess.open(CROPS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for c in parsed.get("crops", []):
			crop_defs[str(c.get("id", ""))] = c


func set_active_tool(tool_id: String) -> void:
	active_tool = tool_id
	tool_changed.emit(tool_id)


func set_active_seed(seed_id: String) -> void:
	active_seed = seed_id
	seed_changed.emit(seed_id)


func get_crop_by_seed(seed_id: String) -> Dictionary:
	for cid in crop_defs.keys():
		if str(crop_defs[cid].get("seed_id", "")) == seed_id:
			return crop_defs[cid]
	return {}


func advance_day() -> void:
	current_day += 1
	for plot in plots_registry:
		if is_instance_valid(plot) and plot.has_method("on_day_advanced"):
			plot.on_day_advanced()
	for g in gatherables_registry:
		if is_instance_valid(g) and g.has_method("on_day_advanced"):
			g.on_day_advanced(current_day)
	var rm := get_node_or_null("/root/RelationshipManager")
	if rm != null and rm.has_method("reset_daily_flags"):
		rm.reset_daily_flags()
	day_advanced.emit(current_day)


func record_harvest(crop_name: String, qty: int) -> void:
	total_harvests += qty
	harvest_notification.emit("Harvested %dx %s!" % [qty, crop_name])
	if total_harvests >= 3 and garden_tier < 2:
		garden_tier = 2
		garden_tier_changed.emit(garden_tier)
	elif total_harvests >= 8 and garden_tier < 3:
		garden_tier = 3
		garden_tier_changed.emit(garden_tier)


func serialize() -> Dictionary:
	var plot_states := {}
	for p in plots_registry:
		if is_instance_valid(p) and p.has_method("serialize"):
			plot_states[str(p.plot_id)] = p.serialize()
	return {
		"current_day": current_day,
		"garden_tier": garden_tier,
		"total_harvests": total_harvests,
		"plots": plot_states,
	}


func deserialize(data: Dictionary) -> void:
	current_day = int(data.get("current_day", 1))
	garden_tier = int(data.get("garden_tier", 1))
	total_harvests = int(data.get("total_harvests", 0))
	var plot_states: Dictionary = data.get("plots", {})
	for p in plots_registry:
		if is_instance_valid(p) and plot_states.has(str(p.plot_id)):
			p.deserialize(plot_states[str(p.plot_id)])

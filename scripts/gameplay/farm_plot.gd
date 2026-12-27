class_name FarmPlot
extends StaticBody3D
## Interactive farm plot supporting soil tilling, seed planting, watering, growth across days, and harvesting.

enum PlotState { UNTILLED, TILLED, GROWING, READY }

@export var plot_index: int = 0

var state: PlotState = PlotState.UNTILLED
var seed_id: String = ""
var crop_id: String = ""
var days_grown: int = 0
var days_needed: int = 2
var is_watered: bool = false

var _soil_mesh: MeshInstance3D
var _crop_mesh: MeshInstance3D
var _soil_mat: StandardMaterial3D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	add_to_group("farm_plots")

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.6, 0.25, 1.6)
	col.shape = box
	col.position = Vector3(0, 0.1, 0)
	add_child(col)

	_soil_mesh = MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(1.5, 0.12, 1.5)
	_soil_mesh.mesh = sm
	_soil_mesh.position = Vector3(0, 0.05, 0)
	_soil_mat = StandardMaterial3D.new()
	_soil_mesh.material_override = _soil_mat
	add_child(_soil_mesh)

	_crop_mesh = MeshInstance3D.new()
	_crop_mesh.position = Vector3(0, 0.25, 0)
	_crop_mesh.visible = false
	add_child(_crop_mesh)

	TimeManager.day_changed.connect(_on_day_changed)
	_refresh_visuals()

func get_prompt_text() -> String:
	match state:
		PlotState.UNTILLED:
			return LocalizationManager.pick("Till Soil", "Bungkalin ang Lupa")
		PlotState.TILLED:
			return LocalizationManager.pick("Plant Seed", "Magtanim ng Binhi")
		PlotState.GROWING:
			if not is_watered:
				return LocalizationManager.pick("Water Crop", "Diligan")
			return LocalizationManager.pick("Growing (%d/%d days)" % [days_grown, days_needed], "Lumalaki (%d/%d araw)" % [days_grown, days_needed])
		PlotState.READY:
			return LocalizationManager.tr_key("harvest")
	return ""

func interact(player: Node) -> void:
	match state:
		PlotState.UNTILLED:
			state = PlotState.TILLED
			if player.has_method("play_action_anim"):
				player.play_action_anim("farm", 0.6)
			AudioManager.play_ui_click()
			_refresh_visuals()
		PlotState.TILLED:
			var chosen_seed := _pick_available_seed()
			if chosen_seed.is_empty():
				GameManager.notify("No Seeds", "Visit Aling Rosa's Sari-Sari Store or Sari's Flower Shop for seeds!")
				return
			plant_seed(chosen_seed, player)
		PlotState.GROWING:
			if not is_watered:
				is_watered = true
				if player.has_method("play_action_anim"):
					player.play_action_anim("farm", 0.6)
				AudioManager.play_ui_click()
				_refresh_visuals()
		PlotState.READY:
			harvest(player)

func plant_seed(s_id: String, player: Node = null) -> bool:
	if state != PlotState.TILLED or InventoryManager.get_count(s_id) <= 0:
		return false
	var info := InventoryManager.get_item_info(s_id)
	InventoryManager.remove_item(s_id, 1)
	seed_id = s_id
	crop_id = str(info.get("crop", "calamansi"))
	days_needed = int(info.get("growth_days", 2))
	days_grown = 0
	is_watered = false
	state = PlotState.GROWING
	if player and player.has_method("play_action_anim"):
		player.play_action_anim("farm", 0.6)
	AudioManager.play_success()
	_refresh_visuals()
	return true

func harvest(player: Node = null) -> void:
	if state != PlotState.READY:
		return
	var qty := 2 if is_watered else 1
	InventoryManager.add_item(crop_id, qty)
	QuestManager.advance_objective("harvest_crop", 1)
	GameManager.notify("Harvested!", "%dx %s" % [qty, InventoryManager.get_item_display_name(crop_id)])
	if player and player.has_method("play_action_anim"):
		player.play_action_anim("gather", 0.6)
	AudioManager.play_harvest()
	state = PlotState.TILLED
	seed_id = ""
	crop_id = ""
	days_grown = 0
	is_watered = false
	_refresh_visuals()

func _on_day_changed(_day: int, _season: String, _year: int) -> void:
	if state == PlotState.GROWING and is_watered:
		days_grown += 1
		is_watered = false
		if days_grown >= days_needed:
			state = PlotState.READY
		_refresh_visuals()

func _pick_available_seed() -> String:
	var seeds := InventoryManager.get_items_by_category("seed")
	if seeds.is_empty():
		return ""
	return seeds[0]

func _refresh_visuals() -> void:
	match state:
		PlotState.UNTILLED:
			_soil_mat.albedo_color = Color(0.45, 0.36, 0.25)
			_crop_mesh.visible = false
		PlotState.TILLED:
			_soil_mat.albedo_color = Color(0.32, 0.22, 0.14)
			_crop_mesh.visible = false
		PlotState.GROWING, PlotState.READY:
			_soil_mat.albedo_color = Color(0.22, 0.15, 0.09) if is_watered else Color(0.35, 0.24, 0.15)
			_crop_mesh.visible = true
			var sph := SphereMesh.new()
			var mat := StandardMaterial3D.new()
			if state == PlotState.READY:
				sph.radius = 0.34
				sph.height = 0.55
				mat.albedo_color = _get_crop_color(crop_id)
			else:
				var ratio := clampf(float(days_grown + 0.4) / float(max(1, days_needed)), 0.25, 0.9)
				sph.radius = 0.18 * ratio + 0.08
				sph.height = 0.32 * ratio + 0.1
				mat.albedo_color = Color(0.32, 0.70, 0.30)
			_crop_mesh.mesh = sph
			_crop_mesh.material_override = mat

func _get_crop_color(c_id: String) -> Color:
	match c_id:
		"calamansi": return Color(0.55, 0.85, 0.25)
		"tomato": return Color(0.90, 0.26, 0.22)
		"sampaguita": return Color(0.98, 0.97, 0.92)
		"ube": return Color(0.55, 0.28, 0.72)
		"rice": return Color(0.92, 0.78, 0.30)
	return Color(0.45, 0.80, 0.35)

func to_save_dict() -> Dictionary:
	return {
		"state": int(state), "seed_id": seed_id, "crop_id": crop_id,
		"days_grown": days_grown, "days_needed": days_needed, "is_watered": is_watered
	}

func from_save_dict(d: Dictionary) -> void:
	state = int(d.get("state", 0)) as PlotState
	seed_id = str(d.get("seed_id", ""))
	crop_id = str(d.get("crop_id", ""))
	days_grown = int(d.get("days_grown", 0))
	days_needed = int(d.get("days_needed", 2))
	is_watered = bool(d.get("is_watered", false))
	_refresh_visuals()

extends Node
## Global game state, player profile, currency, building tiers, and scene transitions.

signal state_changed(new_state: GameState)
signal currency_changed(new_amount: int)
signal player_appearance_changed()
signal building_upgraded(building_id: String, new_level: int)
signal village_restoration_changed(percent: float)
signal notification_requested(title: String, message: String)

enum GameState {
	SPLASH,
	MAIN_MENU,
	CHARACTER_CREATION,
	PLAYING,
	DIALOGUE,
	UI_OVERLAY,
	PAUSED
}

var current_state: GameState = GameState.SPLASH
var player_name: String = "Hiraya"
var currency: int = 500 # Starting Pesos (G)

# Player appearance & wardrobe data
var player_appearance: Dictionary = {
	"preset_id": "Massi",
	"model_path": "res://assets_extracted/characters/Massi-Broadside-1589.glb",
	"pronouns": "They/Them",
	"skin_tint": "#F5D0B5",
	"hair_tint": "#3B2F4A",
	"eye_tint": "#4A3525",
	"top_style": "casual_tee",
	"top_tint": "#4F8A5B",
	"bottom_style": "denim_shorts",
	"bottom_tint": "#3D5A80",
	"shoes_style": "sneakers",
	"shoes_tint": "#EAE2B7",
	"accessory": "none",
	"saved_outfits": []
}

# Building upgrade levels (1 = rundown/starter, 2 = restored, 3 = thriving)
var building_levels: Dictionary = {
	"player_house": 1,
	"player_barn": 1,
	"bakery": 1,
	"restaurant": 1,
	"grocery": 1,
	"flower_shop": 1,
	"marketplace": 1,
	"carpenter": 1,
	"dock": 1,
	"observatory": 1
}

# Village restoration progress (0.0 to 100.0)
var unlocked_areas: Array[String] = ["homestead", "plaza", "riverbank"]
var collected_lore: Array[String] = []
var current_save_slot: int = 1
var is_new_game: bool = true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func set_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	current_state = new_state
	get_tree().paused = (new_state == GameState.PAUSED)
	state_changed.emit(new_state)

func add_currency(amount: int) -> void:
	currency = max(0, currency + amount)
	currency_changed.emit(currency)

func spend_currency(amount: int) -> bool:
	if currency < amount:
		return false
	currency -= amount
	currency_changed.emit(currency)
	return true

func upgrade_building(building_id: String, max_level: int = 3) -> bool:
	var cur: int = building_levels.get(building_id, 1)
	if cur >= max_level:
		return false
	building_levels[building_id] = cur + 1
	building_upgraded.emit(building_id, cur + 1)
	village_restoration_changed.emit(get_restoration_percent())
	return true

func get_building_level(building_id: String) -> int:
	return building_levels.get(building_id, 1)

func get_restoration_percent() -> float:
	var total_possible := building_levels.size() * 2 # lv1 -> lv3 is 2 upgrades each
	var done := 0
	for k in building_levels:
		done += clampi(building_levels[k] - 1, 0, 2)
	if total_possible <= 0:
		return 0.0
	return (float(done) / float(total_possible)) * 100.0

func notify(title: String, message: String) -> void:
	notification_requested.emit(title, message)

func reset_for_new_game() -> void:
	currency = 500
	is_new_game = true
	for k in building_levels:
		building_levels[k] = 1
	collected_lore.clear()
	currency_changed.emit(currency)
	village_restoration_changed.emit(0.0)

func to_save_dict() -> Dictionary:
	return {
		"player_name": player_name,
		"currency": currency,
		"player_appearance": player_appearance.duplicate(true),
		"building_levels": building_levels.duplicate(true),
		"unlocked_areas": unlocked_areas.duplicate(),
		"collected_lore": collected_lore.duplicate()
	}

func from_save_dict(data: Dictionary) -> void:
	player_name = data.get("player_name", "Hiraya")
	currency = int(data.get("currency", 500))
	if data.has("player_appearance"):
		player_appearance = data["player_appearance"].duplicate(true)
	if data.has("building_levels"):
		for k in data["building_levels"]:
			building_levels[k] = int(data["building_levels"][k])
	if data.has("unlocked_areas"):
		unlocked_areas.assign(data["unlocked_areas"])
	if data.has("collected_lore"):
		collected_lore.assign(data["collected_lore"])
	is_new_game = false
	currency_changed.emit(currency)
	player_appearance_changed.emit()
	village_restoration_changed.emit(get_restoration_percent())

class_name SystemsManager
extends Node
## Unified Cooking, Crafting, Business Shop, and Building Renovation logic.

const COOKING_RECIPES := [
	{"id": "pandesal", "reqs": {"flour": 2, "sugar": 1}, "quest_trigger": "cook_pandesal"},
	{"id": "calamansi_juice", "reqs": {"calamansi": 2, "sugar": 1}, "quest_trigger": ""},
	{"id": "sinigang", "reqs": {"fresh_fish": 1, "tomato": 2, "calamansi": 1}, "quest_trigger": "cook_sinigang"},
	{"id": "mango_rice", "reqs": {"mango": 1, "rice": 1, "sugar": 1}, "quest_trigger": ""},
	{"id": "ube_halaya", "reqs": {"ube": 2, "sugar": 2}, "quest_trigger": "cook_ube_halaya"}
]

const CRAFTING_RECIPES := [
	{"id": "wooden_chair", "reqs": {"wood": 4}},
	{"id": "bamboo_lantern", "reqs": {"bamboo": 3, "wood": 2}},
	{"id": "flower_vase", "reqs": {"stone": 2, "sampaguita": 1}}
]

const SHOP_STOCK := {
	"grocery": ["seed_calamansi", "seed_tomato", "seed_rice", "flour", "sugar"],
	"flower_shop": ["seed_sampaguita", "seed_ube", "sampaguita"],
	"bakery": ["pandesal", "flour", "sugar"],
	"restaurant": ["sinigang", "calamansi_juice", "mango_rice", "ube_halaya"],
	"marketplace": ["seed_calamansi", "seed_tomato", "seed_sampaguita", "seed_ube", "wood", "stone", "bamboo"]
}

var discovered_recipes: Array[String] = ["pandesal", "calamansi_juice", "sinigang", "mango_rice", "ube_halaya"]

static func cook_recipe(recipe_id: String, player: Node = null) -> bool:
	for r in COOKING_RECIPES:
		if r["id"] == recipe_id:
			if not InventoryManager.consume_items(r["reqs"]):
				return false
			InventoryManager.add_item(recipe_id, 1)
			if not str(r.get("quest_trigger", "")).is_empty():
				QuestManager.advance_objective(str(r["quest_trigger"]), 1)
			if player and player.has_method("play_action_anim"):
				player.play_action_anim("cook", 0.9)
			AudioManager.play_success()
			GameManager.notify("Cooked!", InventoryManager.get_item_display_name(recipe_id))
			return true
	return false

static func craft_recipe(recipe_id: String, player: Node = null) -> bool:
	for r in CRAFTING_RECIPES:
		if r["id"] == recipe_id:
			if not InventoryManager.consume_items(r["reqs"]):
				return false
			InventoryManager.add_item(recipe_id, 1)
			if player and player.has_method("play_action_anim"):
				player.play_action_anim("gather", 0.8)
			AudioManager.play_success()
			GameManager.notify("Crafted!", InventoryManager.get_item_display_name(recipe_id))
			return true
	return false

static func buy_item(item_id: String, qty: int = 1) -> bool:
	var info := InventoryManager.get_item_info(item_id)
	var price := int(info.get("buy", 0)) * qty
	if price <= 0 or not GameManager.spend_currency(price):
		return false
	InventoryManager.add_item(item_id, qty)
	AudioManager.play_ui_click()
	return true

static func sell_item(item_id: String, qty: int = 1) -> bool:
	var info := InventoryManager.get_item_info(item_id)
	var price := int(info.get("sell", 0)) * qty
	if price <= 0 or not InventoryManager.remove_item(item_id, qty):
		return false
	GameManager.add_currency(price)
	AudioManager.play_success()
	return true

static func renovate_building(building: RestorableBuilding) -> bool:
	if building == null:
		return false
	var cur_lv := GameManager.get_building_level(building.building_id)
	if cur_lv >= 3:
		return false
	var gold := building.upgrade_cost_gold * cur_lv
	var wood := building.upgrade_cost_wood * cur_lv
	var stone := building.upgrade_cost_stone * cur_lv
	if GameManager.currency < gold:
		return false
	if not InventoryManager.has_items({"wood": wood, "stone": stone}):
		return false
	GameManager.spend_currency(gold)
	InventoryManager.consume_items({"wood": wood, "stone": stone})
	GameManager.upgrade_building(building.building_id)
	QuestManager.advance_objective("restore_" + building.building_id, 1)
	AudioManager.play_success()
	GameManager.notify("Building Restored!", "%s is now Level %d!" % [building.display_name, cur_lv + 1])
	return true

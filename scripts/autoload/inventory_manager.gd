extends Node
## Unified inventory & item registry shared by Farming, Gathering, Cooking, Crafting, Shops, and Quests.

signal inventory_changed()
signal item_added(item_id: String, amount: int)
signal item_removed(item_id: String, amount: int)

# Item categories: seed, crop, material, ingredient, food, furniture, tool, gift, outfit
var item_db: Dictionary = {
	# Tools
	"watering_can": {"name": "Watering Can", "name_fil": "Regadera", "category": "tool", "sell": 0, "buy": 0, "desc": "Waters tilled soil and thirsty crops."},
	"hoe": {"name": "Garden Hoe", "name_fil": "Asarol", "category": "tool", "sell": 0, "buy": 0, "desc": "Prepares soil for planting seeds."},
	# Seeds
	"seed_calamansi": {"name": "Calamansi Seeds", "name_fil": "Buto ng Kalamansi", "category": "seed", "crop": "calamansi", "growth_days": 2, "sell": 10, "buy": 25, "desc": "Grows into fragrant Philippine lime."},
	"seed_tomato": {"name": "Tomato Seeds", "name_fil": "Buto ng Kamatis", "category": "seed", "crop": "tomato", "growth_days": 2, "sell": 12, "buy": 30, "desc": "Juicy red tomatoes for cooking."},
	"seed_sampaguita": {"name": "Sampaguita Cutting", "name_fil": "Tanim ng Sampaguita", "category": "seed", "crop": "sampaguita", "growth_days": 3, "sell": 20, "buy": 45, "desc": "Sweet-scented national flower."},
	"seed_ube": {"name": "Ube Tuber", "name_fil": "Binhi ng Ube", "category": "seed", "crop": "ube", "growth_days": 3, "sell": 25, "buy": 55, "desc": "Vibrant purple yam prized for desserts."},
	"seed_rice": {"name": "Palay Seeds", "name_fil": "Binhi ng Palay", "category": "seed", "crop": "rice", "growth_days": 3, "sell": 15, "buy": 35, "desc": "Golden rice grains."},
	# Crops
	"calamansi": {"name": "Fresh Calamansi", "name_fil": "Kalamansi", "category": "crop", "sell": 45, "buy": 70, "desc": "Zesty citrus harvested from the farm."},
	"tomato": {"name": "Ripe Tomato", "name_fil": "Kamatis", "category": "crop", "sell": 55, "buy": 85, "desc": "Sun-ripened village tomato."},
	"sampaguita": {"name": "Sampaguita Garland", "name_fil": "Kwintas ng Sampaguita", "category": "crop", "sell": 90, "buy": 130, "desc": "Fragrant white blossoms."},
	"ube": {"name": "Purple Ube", "name_fil": "Ube", "category": "crop", "sell": 110, "buy": 160, "desc": "Sweet earthy purple yam."},
	"rice": {"name": "Harvested Rice", "name_fil": "Bigas", "category": "crop", "sell": 65, "buy": 95, "desc": "Staple grain of Barangay Hiraya."},
	# Gathered Materials
	"wood": {"name": "Narra Timber", "name_fil": "Kahoy na Narra", "category": "material", "sell": 15, "buy": 40, "desc": "Sturdy local wood for building and furniture."},
	"stone": {"name": "River Stone", "name_fil": "Bato sa Ilog", "category": "material", "sell": 12, "buy": 35, "desc": "Smooth stone for paths and foundations."},
	"bamboo": {"name": "Kawayan (Bamboo)", "name_fil": "Kawayan", "category": "material", "sell": 18, "buy": 45, "desc": "Flexible bamboo for traditional crafts."},
	"wild_herb": {"name": "Tanglad Herb", "name_fil": "Tanglad", "category": "ingredient", "sell": 20, "buy": 45, "desc": "Aromatic lemongrass."},
	"mango": {"name": "Sweet Mango", "name_fil": "Mangga", "category": "ingredient", "sell": 40, "buy": 75, "desc": "Golden ripe Philippine mango."},
	"fresh_fish": {"name": "Bangus (Milkfish)", "name_fil": "Bangus", "category": "ingredient", "sell": 55, "buy": 90, "desc": "Fresh catch from San Isidro River."},
	"flour": {"name": "Baking Flour", "name_fil": "Harina", "category": "ingredient", "sell": 15, "buy": 30, "desc": "Fine flour for pandesal and pastries."},
	"sugar": {"name": "Muscovado Sugar", "name_fil": "Asukal na Muscovado", "category": "ingredient", "sell": 18, "buy": 35, "desc": "Rich unrefined cane sugar."},
	# Cooked Dishes
	"pandesal": {"name": "Warm Pandesal", "name_fil": "Mainit na Pandesal", "category": "food", "sell": 85, "buy": 120, "desc": "Soft, golden breakfast bread rolls."},
	"sinigang": {"name": "Bangus Sinigang", "name_fil": "Sinigang na Bangus", "category": "food", "sell": 160, "buy": 220, "desc": "Comforting sour broth with fresh milkfish and tomato."},
	"ube_halaya": {"name": "Ube Halaya", "name_fil": "Ube Halaya", "category": "food", "sell": 180, "buy": 250, "desc": "Creamy purple yam jam, Lola Elena's favorite."},
	"calamansi_juice": {"name": "Honey Calamansi Juice", "name_fil": "Kalamansi Juice", "category": "food", "sell": 75, "buy": 100, "desc": "Refreshing citrus drink."},
	"mango_rice": {"name": "Mango Sticky Rice", "name_fil": "Suman at Mangga", "category": "food", "sell": 145, "buy": 195, "desc": "Sweet rice paired with ripe golden mango."},
	# Crafted Furniture & Gifts
	"wooden_chair": {"name": "Capiz Wooden Chair", "name_fil": "Silyang Kahoy", "category": "furniture", "sell": 120, "buy": 200, "desc": "Handcrafted provincial chair."},
	"bamboo_lantern": {"name": "Parol Bamboo Lantern", "name_fil": "Parol na Kawayan", "category": "furniture", "sell": 150, "buy": 240, "desc": "Warm glowing lantern for the porch."},
	"flower_vase": {"name": "Sampaguita Vase", "name_fil": "Plorera ng Sampaguita", "category": "furniture", "sell": 140, "buy": 210, "desc": "Brings fresh fragrance indoors."},
	"grandma_keepsake": {"name": "Lola's Brass Key", "name_fil": "Susi ni Lola", "category": "gift", "sell": 0, "buy": 0, "desc": "A tarnished key mentioned in Grandma's last letter."}
}

# item_id -> quantity
var items: Dictionary = {}

func _ready() -> void:
	reset_starter_inventory()

func reset_starter_inventory() -> void:
	items.clear()
	add_item("watering_can", 1, false)
	add_item("hoe", 1, false)
	add_item("seed_calamansi", 4, false)
	add_item("seed_tomato", 3, false)
	add_item("wood", 5, false)
	add_item("stone", 4, false)
	inventory_changed.emit()

func add_item(item_id: String, amount: int = 1, emit_sig: bool = true) -> void:
	if amount <= 0 or not item_db.has(item_id):
		return
	items[item_id] = items.get(item_id, 0) + amount
	if emit_sig:
		item_added.emit(item_id, amount)
		inventory_changed.emit()

func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return true
	var cur: int = items.get(item_id, 0)
	if cur < amount:
		return false
	cur -= amount
	if cur <= 0:
		items.erase(item_id)
	else:
		items[item_id] = cur
	item_removed.emit(item_id, amount)
	inventory_changed.emit()
	return true

func get_count(item_id: String) -> int:
	return items.get(item_id, 0)

func has_items(reqs: Dictionary) -> bool:
	for k in reqs:
		if get_count(k) < int(reqs[k]):
			return false
	return true

func consume_items(reqs: Dictionary) -> bool:
	if not has_items(reqs):
		return false
	for k in reqs:
		remove_item(k, int(reqs[k]))
	return true

func get_item_info(item_id: String) -> Dictionary:
	return item_db.get(item_id, {"name": item_id, "name_fil": item_id, "category": "misc", "sell": 0, "buy": 0, "desc": ""})

func get_item_display_name(item_id: String) -> String:
	var info := get_item_info(item_id)
	return LocalizationManager.pick(info.get("name", item_id), info.get("name_fil", ""))

func get_items_by_category(cat: String) -> Array[String]:
	var res: Array[String] = []
	for id in items:
		if get_item_info(id).get("category", "") == cat:
			res.append(id)
	return res

func to_save_dict() -> Dictionary:
	return items.duplicate(true)

func from_save_dict(data: Dictionary) -> void:
	items.clear()
	for k in data:
		if item_db.has(k) and int(data[k]) > 0:
			items[k] = int(data[k])
	inventory_changed.emit()

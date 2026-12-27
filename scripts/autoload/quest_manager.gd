extends Node
## Story chapters (8 chapters of Grandma's Last Letter), main objectives, and side quests.

signal quest_started(quest_id: String)
signal quest_updated(quest_id: String)
signal quest_completed(quest_id: String)
signal chapter_unlocked(chapter_num: int)

var current_chapter: int = 1
var max_unlocked_chapter: int = 1

# Quest definitions
var quest_db: Dictionary = {
	"ch1_welcome": {
		"chapter": 1, "type": "main",
		"title": "Grandma's Last Letter", "title_fil": "Ang Huling Liham ni Lola",
		"desc": "Read Grandma Elena's letter and speak with Tita Marisol at the village plaza.",
		"desc_fil": "Basahin ang liham ni Lola Elena at kausapin si Tita Marisol sa plaza.",
		"objectives": [{"id": "talk_marisol", "label": "Talk to Tita Marisol", "target": 1, "current": 0}],
		"reward_gold": 150, "reward_items": {"seed_sampaguita": 2}
	},
	"ch1_first_harvest": {
		"chapter": 1, "type": "main",
		"title": "Roots in the Soil", "title_fil": "Ugat sa Lupa",
		"desc": "Plant and harvest your first crop on Grandma's homestead.",
		"desc_fil": "Magtanim at mag-ani ng unang pananim sa bakuran ni Lola.",
		"objectives": [{"id": "harvest_crop", "label": "Harvest any crop", "target": 1, "current": 0}],
		"reward_gold": 200, "reward_items": {"wood": 5}
	},
	"ch2_bakery": {
		"chapter": 2, "type": "main",
		"title": "Warmth of the Panaderia", "title_fil": "Init ng Panaderia",
		"desc": "Help Ate Clara restore the village bakery and bake Warm Pandesal.",
		"desc_fil": "Tulungan si Ate Clara na ayusin ang panaderia at magluto ng Pandesal.",
		"objectives": [{"id": "restore_bakery", "label": "Restore the Bakery", "target": 1, "current": 0}, {"id": "cook_pandesal", "label": "Bake Warm Pandesal", "target": 1, "current": 0}],
		"reward_gold": 300, "reward_items": {"flour": 4}
	},
	"ch3_river": {
		"chapter": 3, "type": "main",
		"title": "Whispers by the River", "title_fil": "Bulong ng Ilog",
		"desc": "Mend the rift between Mang Tomas and Kuya Mateo by repairing the riverside dock.",
		"desc_fil": "Pag-ayusin sina Mang Tomas at Kuya Mateo sa pamamagitan ng pagkumpuni ng pantalan.",
		"objectives": [{"id": "restore_dock", "label": "Restore the River Dock", "target": 1, "current": 0}],
		"reward_gold": 350, "reward_items": {"fresh_fish": 2}
	},
	"ch4_garden": {
		"chapter": 4, "type": "main",
		"title": "Petals of Memory", "title_fil": "Mga Talulot ng Alaala",
		"desc": "Help Sari reopen the Flower Shop and grow Sampaguita.",
		"desc_fil": "Tulungan si Sari na muling buksan ang Tindahan ng Bulaklak.",
		"objectives": [{"id": "restore_flower_shop", "label": "Restore Flower Shop", "target": 1, "current": 0}],
		"reward_gold": 400, "reward_items": {"sampaguita": 2}
	},
	"ch5_feast": {
		"chapter": 5, "type": "main",
		"title": "The Carinderia Table", "title_fil": "Hapag ng Carinderia",
		"desc": "Reopen Chef Marco's Carinderia and serve Bangus Sinigang to the villagers.",
		"desc_fil": "Buksan muli ang Carinderia ni Chef Marco at maghain ng Sinigang.",
		"objectives": [{"id": "restore_restaurant", "label": "Restore Carinderia", "target": 1, "current": 0}, {"id": "cook_sinigang", "label": "Cook Bangus Sinigang", "target": 1, "current": 0}],
		"reward_gold": 450, "reward_items": {"ube": 2}
	},
	"ch6_market": {
		"chapter": 6, "type": "main",
		"title": "Heart of the Poblacion", "title_fil": "Puso ng Poblacion",
		"desc": "Restore Aling Rosa's Sari-Sari Store and the Village Marketplace.",
		"desc_fil": "Ayusin ang Tindahan ni Aling Rosa at ang Pamilihan ng Barangay.",
		"objectives": [{"id": "restore_grocery", "label": "Restore Sari-Sari Store", "target": 1, "current": 0}, {"id": "restore_marketplace", "label": "Restore Marketplace", "target": 1, "current": 0}],
		"reward_gold": 600, "reward_items": {"bamboo_lantern": 1}
	},
	"ch7_observatory": {
		"chapter": 7, "type": "main",
		"title": "The Locked Keepsake", "title_fil": "Ang Nakakandadong Alaala",
		"desc": "Restore the Observatory with Mang Julio to uncover Grandma Elena's secret.",
		"desc_fil": "Ayusin ang Observatory kasama si Mang Julio upang matuklasan ang lihim ni Lola.",
		"objectives": [{"id": "restore_observatory", "label": "Restore Observatory", "target": 1, "current": 0}],
		"reward_gold": 750, "reward_items": {"grandma_keepsake": 1}
	},
	"ch8_festival": {
		"chapter": 8, "type": "main",
		"title": "Fiesta ng Hiraya", "title_fil": "Fiesta ng Hiraya",
		"desc": "Celebrate the restored village with Ube Halaya and unite every resident.",
		"desc_fil": "Ipagdiwang ang bagong sigla ng barangay kasama ang lahat ng kabarangay.",
		"objectives": [{"id": "cook_ube_halaya", "label": "Prepare Ube Halaya", "target": 1, "current": 0}],
		"reward_gold": 1000, "reward_items": {}
	}
}

var active_quests: Dictionary = {} # quest_id -> {objectives: Array}
var completed_quests: Array[String] = []

func _ready() -> void:
	start_quest("ch1_welcome")

func start_quest(quest_id: String) -> void:
	if active_quests.has(quest_id) or quest_id in completed_quests or not quest_db.has(quest_id):
		return
	var q: Dictionary = quest_db[quest_id]
	var objs := []
	for o in q["objectives"]:
		objs.append(o.duplicate(true))
	active_quests[quest_id] = {"objectives": objs}
	quest_started.emit(quest_id)

func advance_objective(obj_id: String, amount: int = 1) -> void:
	var to_complete: Array[String] = []
	for qid in active_quests:
		var objs: Array = active_quests[qid]["objectives"]
		var changed := false
		var all_done := true
		for o in objs:
			if o["id"] == obj_id and o["current"] < o["target"]:
				o["current"] = min(int(o["target"]), int(o["current"]) + amount)
				changed = true
			if int(o["current"]) < int(o["target"]):
				all_done = false
		if changed:
			quest_updated.emit(qid)
		if all_done:
			to_complete.append(qid)
	for qid in to_complete:
		complete_quest(qid)

func complete_quest(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	active_quests.erase(quest_id)
	if not (quest_id in completed_quests):
		completed_quests.append(quest_id)
	var q: Dictionary = quest_db[quest_id]
	GameManager.add_currency(int(q.get("reward_gold", 0)))
	var items: Dictionary = q.get("reward_items", {})
	for item_id in items:
		InventoryManager.add_item(item_id, int(items[item_id]))
	AudioManager.play_success()
	GameManager.notify("Quest Complete!", q.get("title", quest_id))
	quest_completed.emit(quest_id)
	_check_chapter_progression(quest_id)

func _check_chapter_progression(completed_id: String) -> void:
	match completed_id:
		"ch1_welcome":
			start_quest("ch1_first_harvest")
		"ch1_first_harvest":
			unlock_chapter(2)
			start_quest("ch2_bakery")
		"ch2_bakery":
			unlock_chapter(3)
			start_quest("ch3_river")
		"ch3_river":
			unlock_chapter(4)
			start_quest("ch4_garden")
		"ch4_garden":
			unlock_chapter(5)
			start_quest("ch5_feast")
		"ch5_feast":
			unlock_chapter(6)
			start_quest("ch6_market")
		"ch6_market":
			unlock_chapter(7)
			start_quest("ch7_observatory")
		"ch7_observatory":
			unlock_chapter(8)
			start_quest("ch8_festival")

func unlock_chapter(ch: int) -> void:
	if ch > max_unlocked_chapter:
		max_unlocked_chapter = ch
	current_chapter = ch
	chapter_unlocked.emit(ch)

func to_save_dict() -> Dictionary:
	return {
		"current_chapter": current_chapter,
		"max_unlocked_chapter": max_unlocked_chapter,
		"active_quests": active_quests.duplicate(true),
		"completed_quests": completed_quests.duplicate()
	}

func from_save_dict(data: Dictionary) -> void:
	current_chapter = int(data.get("current_chapter", 1))
	max_unlocked_chapter = int(data.get("max_unlocked_chapter", 1))
	active_quests = data.get("active_quests", {}).duplicate(true)
	completed_quests.assign(data.get("completed_quests", []))

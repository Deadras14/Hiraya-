extends Node
## Runtime English (en) and Filipino (fil) localization manager.

signal language_changed(lang: String)

var current_language: String = "en" # "en" or "fil"

var strings: Dictionary = {
	"en": {
		"new_game": "New Game",
		"continue": "Continue",
		"load_game": "Load Game",
		"settings": "Settings",
		"save_game": "Save Game",
		"resume": "Resume",
		"main_menu": "Main Menu",
		"inventory": "Bag",
		"quests": "Journal",
		"map": "Map",
		"relationships": "Villagers",
		"wardrobe": "Wardrobe",
		"cooking": "Cook",
		"crafting": "Craft",
		"renovate": "Restore",
		"skip": "Skip",
		"talk": "Talk",
		"interact": "Interact",
		"plant": "Plant",
		"water": "Water",
		"harvest": "Harvest",
		"gather": "Gather",
		"sleep": "Rest Until Morning",
		"chapter": "Chapter",
		"friendship": "Friendship"
	},
	"fil": {
		"new_game": "Bagong Laro",
		"continue": "Ipagpatuloy",
		"load_game": "Buksan ang Save",
		"settings": "Mga Setting",
		"save_game": "I-save ang Laro",
		"resume": "Bumalik",
		"main_menu": "Pangunahing Menu",
		"inventory": "Bag",
		"quests": "Talaarawan",
		"map": "Mapa",
		"relationships": "Mga Kabarangay",
		"wardrobe": "Damit",
		"cooking": "Magluto",
		"crafting": "Gumawa",
		"renovate": "Ayusin",
		"skip": "Laktawan",
		"talk": "Kausapin",
		"interact": "Gamitin",
		"plant": "Itanim",
		"water": "Diligan",
		"harvest": "Anihin",
		"gather": "Kumuha",
		"sleep": "Magpahinga Hanggang Umaga",
		"chapter": "Kabanata",
		"friendship": "Pagkakaibigan"
	}
}

func set_language(lang: String) -> void:
	if lang in ["en", "fil"] and lang != current_language:
		current_language = lang
		language_changed.emit(lang)

func tr_key(key: String) -> String:
	var table: Dictionary = strings.get(current_language, strings["en"])
	return table.get(key, key)

func pick(en_text: String, fil_text: String) -> String:
	if current_language == "fil" and not fil_text.is_empty():
		return fil_text
	return en_text

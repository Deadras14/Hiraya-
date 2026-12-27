class_name NPCRegistry
## Data registry for all 12 major NPCs in Barangay Hiraya (San Isidro).

static func get_all_npcs() -> Array[Dictionary]:
	return [
		{
			"id": "tita_marisol", "name": "Tita Marisol", "role": "Village Elder",
			"model": "res://assets_extracted/characters/Mirror-Broadside-681.glb",
			"hair_tint": "#5C4B6B", "top_tint": "#D4A373", "bottom_tint": "#6B4E3D",
			"home": Vector3(12, 0, -6), "work": Vector3(4, 0, 2),
			"fav_gift": "ube_halaya", "quest_id": "ch1_welcome",
			"bio": "Grandma Elena's lifelong confidante who remembers the village's golden years."
		},
		{
			"id": "kuya_mateo", "name": "Kuya Mateo", "role": "Master Carpenter",
			"model": "res://assets_extracted/characters/Trey-Broadside-7160.glb",
			"hair_tint": "#7C3626", "top_tint": "#C87D55", "bottom_tint": "#3D405B",
			"home": Vector3(-14, 0, 12), "work": Vector3(-12, 0, 8),
			"fav_gift": "wood", "quest_id": "ch3_river",
			"bio": "Skilled woodworker who builds and restores Barangay Hiraya's homes."
		},
		{
			"id": "ate_clara", "name": "Ate Clara", "role": "Village Baker",
			"model": "res://assets_extracted/characters/Neve-Broadside-1833.glb",
			"hair_tint": "#4E8098", "top_tint": "#F4A261", "bottom_tint": "#6D597A",
			"home": Vector3(10, 0, 8), "work": Vector3(10, 0, 5),
			"fav_gift": "pandesal", "quest_id": "ch2_bakery",
			"bio": "Warm-hearted baker determined to fill the plaza with fresh pandesal again."
		},
		{
			"id": "mang_tomas", "name": "Mang Tomas", "role": "River Fisherman",
			"model": "res://assets_extracted/characters/Torm-Broadside-223.glb",
			"hair_tint": "#3A5A78", "top_tint": "#457B9D", "bottom_tint": "#2A3D45",
			"home": Vector3(-18, 0, -14), "work": Vector3(-16, 0, -18),
			"fav_gift": "sinigang", "quest_id": "ch3_river",
			"bio": "Quiet fisherman who has watched over San Isidro River for forty years."
		},
		{
			"id": "sari", "name": "Sari", "role": "Florist & Herbalist",
			"model": "res://assets_extracted/characters/Perseus-Broadside-3016.glb",
			"hair_tint": "#D980FA", "top_tint": "#70A288", "bottom_tint": "#52796F",
			"home": Vector3(15, 0, -10), "work": Vector3(13, 0, -8),
			"fav_gift": "sampaguita", "quest_id": "ch4_garden",
			"bio": "Gentle botanist tending heirloom sampaguita and healing herbs."
		},
		{
			"id": "chef_marco", "name": "Chef Marco", "role": "Carinderia Chef",
			"model": "res://assets_extracted/characters/Slicks-Broadside-4778.glb",
			"hair_tint": "#9E3B3B", "top_tint": "#E76F51", "bottom_tint": "#264653",
			"home": Vector3(4, 0, 14), "work": Vector3(2, 0, 11),
			"fav_gift": "calamansi", "quest_id": "ch5_feast",
			"bio": "Passionate cook who believes every family feud can be healed over hot sinigang."
		},
		{
			"id": "aling_rosa", "name": "Aling Rosa", "role": "Sari-Sari Storekeeper",
			"model": "res://assets_extracted/characters/Dashiell-Broadside-6947.glb",
			"hair_tint": "#6D597A", "top_tint": "#E9C46A", "bottom_tint": "#5C4742",
			"home": Vector3(-5, 0, 12), "work": Vector3(-6, 0, 9),
			"fav_gift": "calamansi_juice", "quest_id": "ch6_market",
			"bio": "Knows every recipe, rumor, and seed price in the province."
		},
		{
			"id": "bastian", "name": "Bastian", "role": "Village Blacksmith",
			"model": "res://assets_extracted/characters/Xenom-Broadside-1194.glb",
			"hair_tint": "#3B6E52", "top_tint": "#6C757D", "bottom_tint": "#343A40",
			"home": Vector3(-16, 0, 4), "work": Vector3(-14, 0, 2),
			"fav_gift": "stone", "quest_id": "",
			"bio": "Crafts sturdy farming tools and wrought-iron lanterns."
		},
		{
			"id": "lia", "name": "Lia", "role": "Courier & Postmistress",
			"model": "res://assets_extracted/characters/Bilge-Broadside-6878.glb",
			"hair_tint": "#E07A9B", "top_tint": "#56CFE1", "bottom_tint": "#4EA8DE",
			"home": Vector3(8, 0, -14), "work": Vector3(6, 0, -10),
			"fav_gift": "mango_rice", "quest_id": "",
			"bio": "Delivered Grandma Elena's final letter and connects the village to the outside world."
		},
		{
			"id": "mang_julio", "name": "Mang Julio", "role": "Historian & Stargazer",
			"model": "res://assets_extracted/characters/Cue-Broadside-5730.glb",
			"hair_tint": "#4A7C59", "top_tint": "#5E548E", "bottom_tint": "#231942",
			"home": Vector3(18, 0, 2), "work": Vector3(18, 0, 6),
			"fav_gift": "grandma_keepsake", "quest_id": "ch7_observatory",
			"bio": "Keeps the old town archives and the hilltop observatory."
		},
		{
			"id": "maya", "name": "Maya", "role": "Young Agronomist",
			"model": "res://assets_extracted/characters/Rails-Broadside-1852.glb",
			"hair_tint": "#D4A373", "top_tint": "#8AB17D", "bottom_tint": "#4A5759",
			"home": Vector3(-8, 0, -10), "work": Vector3(-6, 0, -8),
			"fav_gift": "tomato", "quest_id": "ch1_first_harvest",
			"bio": "Helps new farmers learn soil care and seasonal crops."
		},
		{
			"id": "kiko", "name": "Kiko", "role": "Festival Coordinator",
			"model": "res://assets_extracted/characters/Fleet-Broadside-5998.glb",
			"hair_tint": "#3D5A80", "top_tint": "#F4A261", "bottom_tint": "#2A9D8F",
			"home": Vector3(0, 0, 16), "work": Vector3(0, 0, 4),
			"fav_gift": "bamboo_lantern", "quest_id": "ch8_festival",
			"bio": "Dreams of bringing back the grand Fiesta ng Hiraya."
		}
	]

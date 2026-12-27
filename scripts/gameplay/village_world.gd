extends Node3D
## Main playable 3D village world: Barangay Hiraya (San Isidro).
## Combines Hortus-Lyrae buildings/paths/meadow, Toon Trees Lite + ToonWind,
## 12 Broadside anime NPCs, FarmPlots, GatherNodes, HUD, Overlays, and Cinematic Dialogue.

@onready var sun_light: DirectionalLight3D = $DirectionalLight3D
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var player: CharacterBody3D = $Player

var _hud: GameHUD
var _overlays: OverlayScreens
var _dialogue_ui: CinematicDialogueUI
var _farm_plots: Array[FarmPlot] = []

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.PLAYING)
	SaveManager.register_provider("farm", self)

	var wind := ToonWind.new()
	add_child(wind)

	_build_environment_and_paths()
	_build_trees()
	_build_buildings()
	_build_farm_and_gathering()
	_spawn_npcs()

	# Face South (+Z) toward the Village Plaza & shops on spawn
	player._cam_yaw = PI
	player.model_mount.rotation.y = PI

	_hud = GameHUD.new()
	add_child(_hud)
	_hud.bind_player(player)

	_overlays = OverlayScreens.new()
	add_child(_overlays)
	_hud.overlay_requested.connect(func(mode): _overlays.open_overlay(mode))

	_dialogue_ui = CinematicDialogueUI.new()
	add_child(_dialogue_ui)

	TimeManager.time_tick.connect(func(_h, _m): _update_lighting())
	_update_lighting()

	if GameManager.is_new_game:
		GameManager.is_new_game = false
		call_deferred("_play_opening_letter")

func _play_opening_letter() -> void:
	var intro_lines := [
		{
			"speaker": "Lola Elena's Letter",
			"en": "\"My dearest %s, if you are reading this, you have arrived in Barangay Hiraya.\"" % GameManager.player_name,
			"fil": "\"Mahal kong %s, kung binabasa mo ito, nakarating ka na sa Barangay Hiraya.\"" % GameManager.player_name,
			"expression": "neutral"
		},
		{
			"speaker": "Lola Elena's Letter",
			"en": "\"Our quiet town has lost some of its warmth, and old friendships have faded. Restore our home, plant the earth, and listen to our neighbors' stories.\"",
			"fil": "\"Medyo nawalan ng sigla ang ating bayan, at lumamig ang dating pagkakaibigan. Ayusin mo ang ating tahanan, magtanim sa lupa, at pakinggan ang kwento ng mga kabarangay.\"",
			"expression": "neutral"
		},
		{
			"speaker": "Lia (Courier)",
			"en": "Welcome home! Tita Marisol is waiting for you near the plaza just ahead.",
			"fil": "Maligayang pagdating! Naghihintay sa iyo si Tita Marisol malapit sa plaza sa unahan.",
			"expression": "smile"
		}
	]
	DialogueManager.start_dialogue(intro_lines, null, "letter")

func _update_lighting() -> void:
	var p := TimeManager.get_sun_energy_and_color()
	sun_light.light_energy = p["energy"]
	sun_light.light_color = p["color"]
	sun_light.rotation_degrees.x = p["pitch"]
	if world_env.environment:
		world_env.environment.ambient_light_color = p["ambient"]

func _build_environment_and_paths() -> void:
	# Base meadow visual from Hortus-Lyrae
	var meadow_res := load("res://assets_extracted/buildings/village_ground/village_meadow.glb") as PackedScene
	if meadow_res:
		var m := meadow_res.instantiate()
		m.scale = Vector3(2.8, 1.0, 2.8)
		m.position = Vector3(0, -0.05, 0)
		add_child(m)

	# Solid ground collision plane
	var ground_body := StaticBody3D.new()
	ground_body.collision_layer = 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(140, 1.0, 140)
	col.shape = box
	col.position = Vector3(0, -0.5, 0)
	ground_body.add_child(col)
	add_child(ground_body)

	# Plaza flagstones
	var flag_res := load("res://assets_extracted/buildings/paths_and_floors/floor_flagstone_4x4.glb") as PackedScene
	if flag_res:
		for pos in [Vector3(0, 0.02, 2), Vector3(0, 0.02, 6.7), Vector3(4.7, 0.02, 2), Vector3(-4.7, 0.02, 2)]:
			var f := flag_res.instantiate()
			f.scale = Vector3(1.1, 1.0, 1.1)
			f.position = pos
			add_child(f)

	# Main street stone paths (2.14 * 2.0 = 4.28 units per segment, rotated 90 deg along Z)
	var path_res := load("res://assets_extracted/buildings/paths_and_floors/path_arch_street_straight.glb") as PackedScene
	if path_res:
		for i in range(7):
			var p := path_res.instantiate()
			p.scale = Vector3(2.0, 1.0, 2.0)
			p.rotation.y = PI * 0.5
			p.position = Vector3(0, 0.02, -15.5 + i * 4.28)
			add_child(p)

	# San Isidro River (scenic water strip along z = -20)
	var river := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 7.5)
	river.mesh = plane
	river.position = Vector3(0, 0.08, -20.0)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.24, 0.62, 0.80, 0.86)
	wmat.roughness = 0.15
	wmat.metallic = 0.12
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	river.material_override = wmat
	add_child(river)

	# Stone bridge over the river
	var bridge_res := load("res://assets_extracted/buildings/paths_and_floors/bridge_stone_street_2.glb") as PackedScene
	if bridge_res:
		var br := bridge_res.instantiate()
		br.scale = Vector3(2.4, 2.2, 2.4)
		br.position = Vector3(0, 0.05, -20.0)
		add_child(br)

func _build_trees() -> void:
	var oak_res := load("res://addons/toon_trees_lite/trees/oak.tscn") as PackedScene
	var sakura_res := load("res://addons/toon_trees_lite/trees/sakura.tscn") as PackedScene
	var oak_positions := [
		Vector3(-22, 0, -8), Vector3(-20, 0, 14), Vector3(20, 0, -12),
		Vector3(22, 0, 12), Vector3(-12, 0, -16), Vector3(14, 0, 18),
		Vector3(-24, 0, 2), Vector3(24, 0, -2)
	]
	for pos in oak_positions:
		if oak_res:
			var t := oak_res.instantiate()
			t.position = pos
			t.scale = Vector3.ONE * randf_range(0.95, 1.3)
			t.rotation.y = randf_range(0, TAU)
			add_child(t)
	var sakura_positions := [Vector3(7, 0, -3), Vector3(-7, 0, 5), Vector3(16, 0, -4), Vector3(-15, 0, -6)]
	for pos in sakura_positions:
		if sakura_res:
			var s := sakura_res.instantiate()
			s.position = pos
			s.scale = Vector3.ONE * randf_range(0.9, 1.2)
			s.rotation.y = randf_range(0, TAU)
			add_child(s)

func _build_buildings() -> void:
	var defs := [
		{
			"id": "player_house", "name": "Grandma's Cottage", "fil": "Bahay ni Lola",
			"pos": Vector3(-11, 0, -5), "rot": 0.4, "mode": "decorate",
			"lv1": "res://assets_extracted/buildings/village/lodge_lv1__travelers_log_cabin.glb",
			"lv2": "res://assets_extracted/buildings/village/lodge_lv2__timberframed_inn.glb",
			"lv3": "res://assets_extracted/buildings/village/lodge_lv3__wayfarers_stone_inn.glb"
		},
		{
			"id": "player_barn", "name": "Homestead Barn", "fil": "Kamalig",
			"pos": Vector3(-18, 0, -2), "rot": 0.0, "mode": "renovate",
			"lv1": "res://assets_extracted/buildings/village/barn_lv1__thatched_barn.glb",
			"lv2": "res://assets_extracted/buildings/village/barn_lv2__timberframed_hay_barn.glb",
			"lv3": "res://assets_extracted/buildings/village/barn_lv3__arched_ranch_gallery.glb"
		},
		{
			"id": "bakery", "name": "Panaderia Hiraya", "fil": "Panaderia ng Hiraya",
			"pos": Vector3(11, 0, 6), "rot": -0.5, "mode": "shop",
			"lv1": "res://assets_extracted/buildings/village/kitchen_lv1__hearth_distilling_shed.glb",
			"lv2": "res://assets_extracted/buildings/village/kitchen_lv2__tincture_brewhouse.glb",
			"lv3": "res://assets_extracted/buildings/village/kitchen_lv3__apothecary_workshop.glb"
		},
		{
			"id": "restaurant", "name": "Marco's Carinderia", "fil": "Carinderia ni Marco",
			"pos": Vector3(3, 0, 14), "rot": PI, "mode": "shop",
			"lv1": "res://assets_extracted/buildings/village/amberworks_lv1__sunlit_hearth.glb",
			"lv2": "res://assets_extracted/buildings/village/amberworks_lv2__brass_reflector_furnace.glb",
			"lv3": "res://assets_extracted/buildings/village/amberworks_lv3__sun_mirror_pavilion.glb"
		},
		{
			"id": "grocery", "name": "Aling Rosa's Sari-Sari", "fil": "Tindahan ni Aling Rosa",
			"pos": Vector3(-8, 0, 10), "rot": 0.5, "mode": "shop",
			"lv1": "res://assets_extracted/buildings/village/curio_lv1__wanderers_general_store.glb",
			"lv2": "res://assets_extracted/buildings/village/curio_lv2__sheet_music_attic.glb",
			"lv3": "res://assets_extracted/buildings/village/curio_lv3__clockwork_curiosity_shop.glb"
		},
		{
			"id": "flower_shop", "name": "Sari's Flower Shop", "fil": "Tindahan ng Bulaklak",
			"pos": Vector3(14, 0, -9), "rot": -0.6, "mode": "shop",
			"lv1": "res://assets_extracted/buildings/village/herbarium_lv1__seed_records_hut.glb",
			"lv2": "res://assets_extracted/buildings/village/herbarium_lv2__herb_specimen_room.glb",
			"lv3": "res://assets_extracted/buildings/village/herbarium_lv3__botanical_conservatory.glb"
		},
		{
			"id": "marketplace", "name": "Barangay Plaza Hall", "fil": "Pamilihan ng Barangay",
			"pos": Vector3(0, 0, 18), "rot": PI, "mode": "shop",
			"lv1": "res://assets_extracted/buildings/village/hall_lv1__starwatch_post.glb",
			"lv2": "res://assets_extracted/buildings/village/hall_lv2__navigators_pavilion.glb",
			"lv3": "res://assets_extracted/buildings/village/hall_lv3__grand_astrolabe_hall.glb"
		},
		{
			"id": "carpenter", "name": "Mateo's Carpentry", "fil": "Gawaan ni Mateo",
			"pos": Vector3(-15, 0, 9), "rot": 0.8, "mode": "crafting",
			"lv1": "res://assets_extracted/buildings/village/sawmill_lv1__sawyers_shelter.glb",
			"lv2": "res://assets_extracted/buildings/village/sawmill_lv2__winch_carpentry_shop.glb",
			"lv3": "res://assets_extracted/buildings/village/sawmill_lv3__waterpowered_lumbermill.glb"
		},
		{
			"id": "dock", "name": "San Isidro River Dock", "fil": "Pantalan ng Ilog",
			"pos": Vector3(-16, 0, -16), "rot": 0.0, "mode": "renovate",
			"lv1": "res://assets_extracted/buildings/village/hatchery_lv1__reed_hatching_hut.glb",
			"lv2": "res://assets_extracted/buildings/village/hatchery_lv2__wooden_fish_nursery.glb",
			"lv3": "res://assets_extracted/buildings/village/hatchery_lv3__tiled_aquarium_hatchery.glb"
		},
		{
			"id": "observatory", "name": "Hilltop Observatory", "fil": "Observatory ng Bayan",
			"pos": Vector3(19, 0, 4), "rot": -1.2, "mode": "renovate",
			"lv1": "res://assets_extracted/buildings/village/observatory_lv1__starreaders_hut.glb",
			"lv2": "res://assets_extracted/buildings/village/observatory_lv2__astrologers_study.glb",
			"lv3": "res://assets_extracted/buildings/village/observatory_lv3__domed_astronomical_observatory.glb"
		}
	]

	for d in defs:
		var b := RestorableBuilding.new()
		b.building_id = d["id"]
		b.display_name = d["name"]
		b.display_name_fil = d["fil"]
		b.model_lv1_path = d["lv1"]
		b.model_lv2_path = d["lv2"]
		b.model_lv3_path = d["lv3"]
		b.interaction_mode = d["mode"]
		b.position = d["pos"]
		b.rotation.y = d["rot"]
		b.interacted.connect(_on_building_interacted)
		add_child(b)

func _on_building_interacted(b: RestorableBuilding) -> void:
	match b.interaction_mode:
		"decorate": _overlays.open_overlay("decorate", b)
		"shop": _overlays.open_overlay("shop", b)
		"crafting": _overlays.open_overlay("crafting", b)
		_: _overlays.open_overlay("renovate", b)

func _build_farm_and_gathering() -> void:
	# 6 Farm plots right in front of Grandma's Cottage
	for row in range(2):
		for col in range(3):
			var fp := FarmPlot.new()
			fp.plot_index = row * 3 + col
			fp.position = Vector3(-11.0 + col * 2.1, 0.0, -0.5 + row * 2.1)
			add_child(fp)
			_farm_plots.append(fp)

	# Gatherable resources around the village & riverbank
	var nodes := [
		["wood", Vector3(-20, 0, -10)], ["wood", Vector3(21, 0, -6)],
		["stone", Vector3(-19, 0, 5)], ["stone", Vector3(17, 0, 12)],
		["bamboo", Vector3(-8, 0, -16)], ["bamboo", Vector3(9, 0, -16)],
		["mango", Vector3(8, 0, -4)], ["wild_herb", Vector3(11, 0, -12)],
		["fresh_fish", Vector3(-6, 0, -16.5)], ["fresh_fish", Vector3(6, 0, -16.5)]
	]
	for n in nodes:
		var gn := GatherNode.new()
		gn.resource_id = n[0]
		gn.position = n[1]
		add_child(gn)

func _spawn_npcs() -> void:
	for data in NPCRegistry.get_all_npcs():
		var npc := NPCController.new()
		npc.setup_npc(data)
		add_child(npc)

func to_save_dict() -> Dictionary:
	var plots := []
	for fp in _farm_plots:
		plots.append(fp.to_save_dict())
	return {"plots": plots}

func from_save_dict(d: Dictionary) -> void:
	var plots: Array = d.get("plots", [])
	for i in range(min(plots.size(), _farm_plots.size())):
		_farm_plots[i].from_save_dict(plots[i])

class_name OverlayScreens
extends CanvasLayer
## Manages all modal parchment overlays: Bag, Journal, Relationships, Map, Wardrobe,
## Cooking, Crafting, Shop, Renovation, Home Decoration, Settings, Save/Load, Pause, and Full-Game Unlock.

var _dim_bg: ColorRect
var _panel: PanelContainer
var _title_lbl: Label
var _content_vbox: VBoxContainer
var _close_btn: Button
var _current_mode: String = ""
var _context_obj: Variant = null

func _ready() -> void:
	layer = 15
	visible = false
	_build_shell()

func _build_shell() -> void:
	_dim_bg = ColorRect.new()
	_dim_bg.color = HirayaUITheme.COL_OVERLAY_BG
	_dim_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim_bg)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.custom_minimum_size = Vector2(760, 500)
	_panel.offset_left = -380
	_panel.offset_right = 380
	_panel.offset_top = -250
	_panel.offset_bottom = 250
	HirayaUITheme.style_panel(_panel, 20)
	add_child(_panel)

	var main_v := VBoxContainer.new()
	main_v.add_theme_constant_override("separation", 12)
	_panel.add_child(main_v)

	var header := HBoxContainer.new()
	main_v.add_child(header)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	HirayaUITheme.style_label(_title_lbl, 24, HirayaUITheme.COL_INK)
	header.add_child(_title_lbl)

	_close_btn = Button.new()
	_close_btn.text = "✕"
	HirayaUITheme.style_button(_close_btn, HirayaUITheme.COL_CORAL)
	_close_btn.pressed.connect(close_overlay)
	header.add_child(_close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_v.add_child(scroll)

	_content_vbox = VBoxContainer.new()
	_content_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(_content_vbox)

func open_overlay(mode: String, context: Variant = null) -> void:
	_current_mode = mode
	_context_obj = context
	visible = true
	if mode == "pause":
		GameManager.set_state(GameManager.GameState.PAUSED)
	else:
		GameManager.set_state(GameManager.GameState.UI_OVERLAY)
	_refresh()

func close_overlay() -> void:
	AudioManager.play_ui_click()
	visible = false
	GameManager.set_state(GameManager.GameState.PLAYING)

func _clear_content() -> void:
	for c in _content_vbox.get_children():
		c.queue_free()

func _refresh() -> void:
	_clear_content()
	match _current_mode:
		"inventory": _build_inventory()
		"quests": _build_quests()
		"relationships": _build_relationships()
		"map": _build_map()
		"wardrobe": _build_wardrobe()
		"cooking": _build_cooking()
		"crafting": _build_crafting()
		"shop": _build_shop()
		"renovate": _build_renovate()
		"decorate": _build_decorate()
		"settings": _build_settings()
		"saveload": _build_saveload()
		"pause": _build_pause()

func _add_row(left_text: String, right_btn_text: String, cb: Callable, btn_col: Color = HirayaUITheme.COL_LEAF, disabled: bool = false) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var lbl := Label.new()
	lbl.text = left_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	HirayaUITheme.style_label(lbl, 17, HirayaUITheme.COL_INK)
	row.add_child(lbl)
	if not right_btn_text.is_empty():
		var btn := Button.new()
		btn.text = right_btn_text
		btn.disabled = disabled
		HirayaUITheme.style_button(btn, btn_col)
		btn.pressed.connect(cb)
		row.add_child(btn)
	_content_vbox.add_child(row)

func _build_inventory() -> void:
	_title_lbl.text = LocalizationManager.tr_key("inventory") + " (₱%d)" % GameManager.currency
	if InventoryManager.items.is_empty():
		_add_row("Your bag is empty.", "", Callable())
		return
	for id in InventoryManager.items:
		var qty: int = InventoryManager.items[id]
		var info := InventoryManager.get_item_info(id)
		var sell := int(info.get("sell", 0))
		var txt := "%s  x%d\n%s" % [InventoryManager.get_item_display_name(id), qty, info.get("desc", "")]
		if sell > 0:
			_add_row(txt, "Sell (₱%d)" % sell, func(): SystemsManager.sell_item(id, 1); _refresh(), HirayaUITheme.COL_GOLD)
		else:
			_add_row(txt, "", Callable())

func _build_quests() -> void:
	_title_lbl.text = "%s — %s %d" % [LocalizationManager.tr_key("quests"), LocalizationManager.tr_key("chapter"), QuestManager.current_chapter]
	for qid in QuestManager.active_quests:
		var q: Dictionary = QuestManager.quest_db[qid]
		var title := LocalizationManager.pick(q["title"], q.get("title_fil", ""))
		var desc := LocalizationManager.pick(q["desc"], q.get("desc_fil", ""))
		var obj_str := ""
		for o in QuestManager.active_quests[qid]["objectives"]:
			obj_str += "\n  • %s: %d/%d" % [o["label"], o["current"], o["target"]]
		_add_row("[ACTIVE] %s\n%s%s" % [title, desc, obj_str], "", Callable())
	for qid in QuestManager.completed_quests:
		var q: Dictionary = QuestManager.quest_db[qid]
		_add_row("[DONE] %s" % q["title"], "", Callable())
	if not MonetizationManager.full_game_unlocked:
		_add_row("Chapter 1 is Free! Unlock Chapters 2–8 & full village restoration (%s one-time)." % MonetizationManager.PRICE_PHP_DISPLAY, "Unlock Full Game", func(): MonetizationManager.request_full_game_unlock(); _refresh(), HirayaUITheme.COL_GOLD)

func _build_relationships() -> void:
	_title_lbl.text = LocalizationManager.tr_key("relationships")
	for npc in get_tree().get_nodes_in_group("npcs"):
		if npc is NPCController:
			var hearts := "♥".repeat(npc.get_hearts()) + "♡".repeat(10 - npc.get_hearts())
			var fav := str(npc.npc_data.get("fav_gift", ""))
			var txt := "%s (%s)\n%s  (%d/1000) | Likes: %s" % [npc.npc_name, npc.npc_data.get("role", ""), hearts, npc.friendship_points, InventoryManager.get_item_display_name(fav)]
			var has_fav: bool = InventoryManager.get_count(fav) > 0 and not npc.gifted_today
			_add_row(txt, "Give Gift" if has_fav else "", func():
				if InventoryManager.remove_item(fav, 1):
					npc.gifted_today = true
					npc.add_friendship(60)
					AudioManager.play_success()
					_refresh()
			, HirayaUITheme.COL_GOLD)

func _build_map() -> void:
	_title_lbl.text = LocalizationManager.tr_key("map") + " — Barangay Hiraya (%.0f%% Restored)" % GameManager.get_restoration_percent()
	for b in get_tree().get_nodes_in_group("buildings"):
		if b is RestorableBuilding:
			var lv := GameManager.get_building_level(b.building_id)
			_add_row("%s — Level %d/3" % [LocalizationManager.pick(b.display_name, b.display_name_fil), lv], "Visit", func():
				var p := get_tree().get_first_node_in_group("player") as Node3D
				if p:
					p.global_position = b.global_position + Vector3(0, 0.2, 4.5)
				close_overlay()
			)

func _build_wardrobe() -> void:
	_title_lbl.text = LocalizationManager.tr_key("wardrobe")
	var tops := {"Forest Green": "#4F8A5B", "Coral Sunset": "#E76F51", "Ocean Blue": "#3D5A80", "Sampaguita Cream": "#EAE2B7"}
	for label in tops:
		var hex: String = tops[label]
		_add_row("Top Color: " + label, "Wear", func():
			GameManager.player_appearance["top_tint"] = hex
			GameManager.player_appearance_changed.emit()
		)
	var accs := {"None": "none", "Traditional Salakot": "salakot", "Sampaguita Pin": "flower_pin"}
	for label in accs:
		var aid: String = accs[label]
		_add_row("Accessory: " + label, "Equip", func():
			GameManager.player_appearance["accessory"] = aid
			GameManager.player_appearance_changed.emit()
		)

func _build_cooking() -> void:
	_title_lbl.text = LocalizationManager.tr_key("cooking")
	var player := get_tree().get_first_node_in_group("player")
	for r in SystemsManager.COOKING_RECIPES:
		var id: String = r["id"]
		var req_str := _format_reqs(r["reqs"])
		var can := InventoryManager.has_items(r["reqs"])
		_add_row("%s\nRequires: %s" % [InventoryManager.get_item_display_name(id), req_str], "Cook", func():
			SystemsManager.cook_recipe(id, player)
			_refresh()
		, HirayaUITheme.COL_LEAF, not can)

func _build_crafting() -> void:
	_title_lbl.text = LocalizationManager.tr_key("crafting")
	var player := get_tree().get_first_node_in_group("player")
	for r in SystemsManager.CRAFTING_RECIPES:
		var id: String = r["id"]
		var req_str := _format_reqs(r["reqs"])
		var can := InventoryManager.has_items(r["reqs"])
		_add_row("%s\nRequires: %s" % [InventoryManager.get_item_display_name(id), req_str], "Craft", func():
			SystemsManager.craft_recipe(id, player)
			_refresh()
		, HirayaUITheme.COL_LEAF, not can)

func _build_shop() -> void:
	var b := _context_obj as RestorableBuilding
	var sid := b.building_id if b else "grocery"
	_title_lbl.text = (b.display_name if b else "Village Shop") + " (₱%d)" % GameManager.currency
	var stock: Array = SystemsManager.SHOP_STOCK.get(sid, SystemsManager.SHOP_STOCK["grocery"])
	for item_id in stock:
		var info := InventoryManager.get_item_info(item_id)
		var price := int(info.get("buy", 30))
		_add_row("%s — %s" % [InventoryManager.get_item_display_name(item_id), info.get("desc", "")], "Buy (₱%d)" % price, func():
			SystemsManager.buy_item(item_id, 1)
			_refresh()
		, HirayaUITheme.COL_GOLD, GameManager.currency < price)
	if b:
		_add_row("--- Building Restoration ---", "Restore", func(): open_overlay("renovate", b), HirayaUITheme.COL_WOOD_BORDER)

func _build_renovate() -> void:
	var b := _context_obj as RestorableBuilding
	if b == null:
		_title_lbl.text = LocalizationManager.tr_key("renovate")
		for node in get_tree().get_nodes_in_group("buildings"):
			if node is RestorableBuilding:
				var lv := GameManager.get_building_level(node.building_id)
				_add_row("%s (Lv.%d/3)" % [node.display_name, lv], "Inspect" if lv < 3 else "Max", func(): open_overlay("renovate", node), HirayaUITheme.COL_LEAF, lv >= 3)
		return
	var cur_lv := GameManager.get_building_level(b.building_id)
	_title_lbl.text = "Restore: %s (Lv.%d/3)" % [b.display_name, cur_lv]
	if cur_lv >= 3:
		_add_row("This building is fully restored and thriving!", "", Callable())
		return
	var gold := b.upgrade_cost_gold * cur_lv
	var wood := b.upgrade_cost_wood * cur_lv
	var stone := b.upgrade_cost_stone * cur_lv
	var can := GameManager.currency >= gold and InventoryManager.has_items({"wood": wood, "stone": stone})
	_add_row("Upgrade to Level %d\nRequires: ₱%d, %d Wood, %d Stone" % [cur_lv + 1, gold, wood, stone], "Restore Now", func():
		SystemsManager.renovate_building(b)
		_refresh()
	, HirayaUITheme.COL_GOLD, not can)

func _build_decorate() -> void:
	_title_lbl.text = "Home Decoration & Rest"
	_add_row("Rest in Grandma's Cottage until 6:30 AM (grows watered crops).", LocalizationManager.tr_key("sleep"), func():
		TimeManager.sleep_to_next_morning()
		SaveManager.save_game(GameManager.current_save_slot)
		close_overlay()
	, HirayaUITheme.COL_LEAF)
	_add_row("Open Wardrobe & Customize Outfit", LocalizationManager.tr_key("wardrobe"), func(): open_overlay("wardrobe"))
	_add_row("Open Homestead Kitchen", LocalizationManager.tr_key("cooking"), func(): open_overlay("cooking"))
	for item_id in ["wooden_chair", "bamboo_lantern", "flower_vase"]:
		var cnt := InventoryManager.get_count(item_id)
		_add_row("Place %s (Owned: %d)" % [InventoryManager.get_item_display_name(item_id), cnt], "Place", func():
			if InventoryManager.remove_item(item_id, 1):
				GameManager.notify("Placed!", "%s added to your homestead porch." % InventoryManager.get_item_display_name(item_id))
				_refresh()
		, HirayaUITheme.COL_GOLD, cnt <= 0)

func _build_settings() -> void:
	_title_lbl.text = LocalizationManager.tr_key("settings")
	_add_row("Dialogue & UI Language: " + ("English" if LocalizationManager.current_language == "en" else "Filipino"), "Switch Language", func():
		LocalizationManager.set_language("fil" if LocalizationManager.current_language == "en" else "en")
		_refresh()
	)
	_add_row("Audio: " + ("Muted" if AudioManager.is_muted else "On"), "Toggle Mute", func():
		AudioManager.is_muted = not AudioManager.is_muted
		_refresh()
	)
	_add_row("Mobile Quality: Balanced (Mobile Renderer + MSAA 2x)", "Apply Low-Power", func():
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		GameManager.notify("Quality", "Low-Power Mobile mode enabled.")
	)

func _build_saveload() -> void:
	_title_lbl.text = LocalizationManager.tr_key("save_game") + " / " + LocalizationManager.tr_key("load_game")
	for slot in [1, 2, 3]:
		var sum := SaveManager.get_slot_summary(slot)
		var txt := "Slot %d: Empty" % slot if sum.is_empty() else "Slot %d: %s — Day %d (%s) Ch.%d" % [slot, sum["player_name"], sum["day"], sum["season"], sum["chapter"]]
		_add_row(txt, "Save", func():
			SaveManager.save_game(slot)
			GameManager.notify("Saved", "Saved to Slot %d" % slot)
			_refresh()
		, HirayaUITheme.COL_LEAF)
		if not sum.is_empty():
			_add_row("  ↳ Load Slot %d" % slot, "Load", func():
				SaveManager.load_game(slot)
				close_overlay()
			, HirayaUITheme.COL_GOLD)

func _build_pause() -> void:
	_title_lbl.text = "Paused — HIRAYA"
	_add_row("Continue your life in San Isidro.", LocalizationManager.tr_key("resume"), close_overlay)
	_add_row("Save or Load your progress offline.", "Save / Load", func(): open_overlay("saveload"))
	_add_row("Language, Audio & Mobile Performance.", LocalizationManager.tr_key("settings"), func(): open_overlay("settings"))
	_add_row("Return to Title Screen", LocalizationManager.tr_key("main_menu"), func():
		close_overlay()
		GameManager.set_state(GameManager.GameState.MAIN_MENU)
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	, HirayaUITheme.COL_CORAL)

func _format_reqs(reqs: Dictionary) -> String:
	var parts: Array[String] = []
	for k in reqs:
		parts.append("%s (%d/%d)" % [InventoryManager.get_item_display_name(k), InventoryManager.get_count(k), int(reqs[k])])
	return ", ".join(parts)

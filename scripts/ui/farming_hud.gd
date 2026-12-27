class_name FarmingHUD
extends CanvasLayer

## Compact mobile-friendly Farming & Gathering HUD for selecting tools,
## seeds, viewing garden tier/day, and displaying harvest notifications.

const SEED_CYCLE := ["seed_carrot", "seed_tomato", "seed_radish", "seed_sunflower", "seed_tulip"]

@onready var status_label: Label = $TopBar/VBox/StatusRow/StatusLabel
@onready var seed_btn: Button = $TopBar/VBox/ToolRow/SeedButton
@onready var toast_label: Label = $ToastPanel/ToastLabel
@onready var toast_panel: PanelContainer = $ToastPanel

var _seed_idx: int = 0
var _toast_timer: float = 0.0


func _ready() -> void:
	if toast_panel != null:
		toast_panel.visible = false
	var fm := get_node_or_null("/root/FarmManager")
	if fm != null:
		fm.day_advanced.connect(func(_d): _refresh())
		fm.tool_changed.connect(func(_t): _refresh())
		fm.seed_changed.connect(func(_s): _refresh())
		fm.garden_tier_changed.connect(func(t): _show_toast("Garden Expanded to Tier %d!" % t))
		fm.harvest_notification.connect(_show_toast)
	var inv := get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.item_acquired.connect(func(_id, qty, dname): _show_toast("+%d %s" % [qty, dname]))
		inv.inventory_changed.connect(func(_id, _c): _refresh())
	_refresh()


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and toast_panel != null:
			toast_panel.visible = false


func select_tool(tool_id: String) -> void:
	var fm := get_node_or_null("/root/FarmManager")
	if fm != null:
		fm.set_active_tool(tool_id)


func cycle_seed() -> void:
	_seed_idx = (_seed_idx + 1) % SEED_CYCLE.size()
	var fm := get_node_or_null("/root/FarmManager")
	if fm != null:
		fm.set_active_seed(SEED_CYCLE[_seed_idx])
		fm.set_active_tool("seed")


func advance_day_pressed() -> void:
	var fm := get_node_or_null("/root/FarmManager")
	if fm != null:
		fm.advance_day()


func _show_toast(msg: String) -> void:
	if toast_panel == null or toast_label == null:
		return
	toast_label.text = msg
	toast_panel.visible = true
	_toast_timer = 2.8


func _refresh() -> void:
	var fm := get_node_or_null("/root/FarmManager")
	var inv := get_node_or_null("/root/InventoryManager")
	if fm == null:
		return
	if status_label != null:
		status_label.text = "Day %d | Garden Tier %d | Harvests: %d" % [
			fm.current_day, fm.garden_tier, fm.total_harvests
		]
	if seed_btn != null and inv != null:
		var sname: String = str(inv.get_item_name(fm.active_seed)).replace(" Seeds", "").replace(" Bulbs", "")
		seed_btn.text = "Seed: %s (%d)" % [sname, inv.get_count(fm.active_seed)]

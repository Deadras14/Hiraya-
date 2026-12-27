class_name RestorableBuilding
extends StaticBody3D
## Represents a village building or player property with lv1 -> lv2 -> lv3 Hortus-Lyrae GLB models,
## upgrade requirements, and interactive doorway/business functionality.

signal interacted(building: RestorableBuilding)

@export var building_id: String = "bakery"
@export var display_name: String = "Panaderia Hiraya"
@export var display_name_fil: String = "Panaderia ng Hiraya"
@export var model_lv1_path: String = ""
@export var model_lv2_path: String = ""
@export var model_lv3_path: String = ""
@export var model_scale: float = 3.4
@export var interaction_mode: String = "business" # "house", "barn", "business", "craft", "renovate"
@export var upgrade_cost_gold: int = 250
@export var upgrade_cost_wood: int = 6
@export var upgrade_cost_stone: int = 4

var _mesh_holder: Node3D = null
var _label_3d: Label3D = null

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	add_to_group("buildings")

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(5.6, 4.5, 5.6)
	col.shape = box
	col.position = Vector3(0, 2.25, 0)
	add_child(col)

	_mesh_holder = Node3D.new()
	_mesh_holder.name = "ModelHolder"
	add_child(_mesh_holder)

	_label_3d = Label3D.new()
	_label_3d.position = Vector3(0, 5.4, 0)
	_label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label_3d.font_size = 38
	_label_3d.outline_size = 8
	_label_3d.modulate = Color(1.0, 0.96, 0.85)
	add_child(_label_3d)

	GameManager.building_upgraded.connect(_on_building_upgraded)
	LocalizationManager.language_changed.connect(func(_l): _refresh_label())
	_refresh_model()
	_refresh_label()

func _on_building_upgraded(bid: String, _new_lv: int) -> void:
	if bid == building_id:
		_refresh_model()
		_refresh_label()

func _refresh_model() -> void:
	for c in _mesh_holder.get_children():
		c.queue_free()
	var lv := GameManager.get_building_level(building_id)
	var path := model_lv1_path
	if lv == 2 and not model_lv2_path.is_empty():
		path = model_lv2_path
	elif lv >= 3 and not model_lv3_path.is_empty():
		path = model_lv3_path
	if path.is_empty():
		return
	var packed := load(path) as PackedScene
	if packed:
		var inst := packed.instantiate()
		inst.scale = Vector3.ONE * model_scale
		_mesh_holder.add_child(inst)

func _refresh_label() -> void:
	var lv := GameManager.get_building_level(building_id)
	var bname := LocalizationManager.pick(display_name, display_name_fil)
	_label_3d.text = "%s (Lv.%d)" % [bname, lv]

func get_prompt_text() -> String:
	var bname := LocalizationManager.pick(display_name, display_name_fil)
	return LocalizationManager.tr_key("interact") + ": " + bname

func interact(_player: Node) -> void:
	AudioManager.play_ui_click()
	interacted.emit(self)

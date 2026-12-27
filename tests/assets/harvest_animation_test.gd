extends Node3D

@onready var status_label: Label = $HUD/StatusLabel


func _ready() -> void:
	var harvest_node: Node = $HarvestModel
	var skel := harvest_node.find_child("Skeleton3D", true, false) as Skeleton3D
	var ap := harvest_node.find_child("AnimationPlayer", true, false) as AnimationPlayer

	var bone_count := skel.get_bone_count() if skel != null else 0
	var anim_list: PackedStringArray = ap.get_animation_list() if ap != null else PackedStringArray()
	var dur := 0.0
	if ap != null and ap.has_animation("Action_-_harvest"):
		var anim := ap.get_animation("Action_-_harvest")
		anim.loop_mode = Animation.LOOP_LINEAR
		dur = anim.length
		ap.play("Action_-_harvest")

	status_label.text = "Action_-_harvest.glb | Bones: %d | Anims: %s | Length: %.2fs | License: UNKNOWN" % [
		bone_count,
		str(anim_list),
		dur,
	]

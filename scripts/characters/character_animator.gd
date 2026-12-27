class_name CharacterAnimator
extends Node
## Procedural 69-bone skeletal animator for Broadside 3D anime characters.
## Converts T-pose rest into natural relaxed posture and animates Idle, Walk, Run, Jump, Farm, Cook, Gather, Talk.

enum AnimState { IDLE, WALK, RUN, JUMP, FARM, COOK, GATHER, TALK }

var state: AnimState = AnimState.IDLE
var _skel: Skeleton3D = null
var _bones: Dictionary = {}
var _rest_rots: Dictionary = {}
var _time: float = 0.0
var _action_timer: float = 0.0
var _blend_speed: float = 10.0

const TARGET_BONES := [
	"Hips", "Spine", "Spine1", "Neck", "Head",
	"LeftArm", "LeftForeArm", "RightArm", "RightForeArm",
	"LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg"
]

func setup(character_root: Node3D) -> void:
	_skel = _find_skeleton(character_root)
	_bones.clear()
	_rest_rots.clear()
	if _skel == null:
		return
	for bname in TARGET_BONES:
		var idx := _skel.find_bone(bname)
		if idx != -1:
			_bones[bname] = idx
			_rest_rots[bname] = _skel.get_bone_pose_rotation(idx)

func set_state(new_state: AnimState, duration: float = 0.0) -> void:
	if state != new_state:
		state = new_state
		_action_timer = duration

func _process(delta: float) -> void:
	if _skel == null or _bones.is_empty():
		return
	_time += delta
	if _action_timer > 0.0:
		_action_timer -= delta
		if _action_timer <= 0.0 and state in [AnimState.FARM, AnimState.COOK, AnimState.GATHER]:
			state = AnimState.IDLE

	var targets := _compute_target_offsets()
	for bname in _bones:
		var idx: int = _bones[bname]
		var rest: Quaternion = _rest_rots[bname]
		var offset_euler: Vector3 = targets.get(bname, Vector3.ZERO)
		var target_rot := rest * Quaternion.from_euler(offset_euler)
		var cur_rot := _skel.get_bone_pose_rotation(idx)
		_skel.set_bone_pose_rotation(idx, cur_rot.slerp(target_rot, clampf(delta * _blend_speed, 0.0, 1.0)))

func _compute_target_offsets() -> Dictionary:
	# Default relaxed A-pose arms down from T-pose (Broadside rigs have arms along +/- X)
	var d := {
		"Hips": Vector3.ZERO,
		"Spine": Vector3(0.03, 0.0, 0.0),
		"Spine1": Vector3(0.02, 0.0, 0.0),
		"Neck": Vector3.ZERO,
		"Head": Vector3.ZERO,
		"LeftArm": Vector3(0.0, 0.0, 1.15),
		"LeftForeArm": Vector3(0.0, 0.18, 0.08),
		"RightArm": Vector3(0.0, 0.0, -1.15),
		"RightForeArm": Vector3(0.0, -0.18, -0.08),
		"LeftUpLeg": Vector3.ZERO,
		"LeftLeg": Vector3.ZERO,
		"RightUpLeg": Vector3.ZERO,
		"RightLeg": Vector3.ZERO
	}

	match state:
		AnimState.IDLE:
			var breath := sin(_time * 2.2)
			d["Spine"] = Vector3(0.03 + breath * 0.02, 0.0, 0.0)
			d["Head"] = Vector3(breath * 0.02, sin(_time * 0.7) * 0.04, 0.0)
			d["LeftArm"] = Vector3(0.04 * breath, 0.0, 1.16 + 0.02 * breath)
			d["RightArm"] = Vector3(0.04 * breath, 0.0, -1.16 - 0.02 * breath)

		AnimState.WALK:
			var c := sin(_time * 7.5)
			var c2 := cos(_time * 7.5)
			d["Spine"] = Vector3(0.06, c * 0.05, 0.0)
			d["LeftUpLeg"] = Vector3(c * 0.45, 0.0, 0.0)
			d["RightUpLeg"] = Vector3(-c * 0.45, 0.0, 0.0)
			d["LeftLeg"] = Vector3(maxf(0.0, -c2 * 0.55), 0.0, 0.0)
			d["RightLeg"] = Vector3(maxf(0.0, c2 * 0.55), 0.0, 0.0)
			d["LeftArm"] = Vector3(-c * 0.40, 0.0, 1.12)
			d["RightArm"] = Vector3(c * 0.40, 0.0, -1.12)
			d["LeftForeArm"] = Vector3(-0.25, 0.15, 0.08)
			d["RightForeArm"] = Vector3(-0.25, -0.15, -0.08)

		AnimState.RUN:
			var c := sin(_time * 11.5)
			var c2 := cos(_time * 11.5)
			d["Spine"] = Vector3(0.18, c * 0.08, 0.0)
			d["LeftUpLeg"] = Vector3(c * 0.72, 0.0, 0.0)
			d["RightUpLeg"] = Vector3(-c * 0.72, 0.0, 0.0)
			d["LeftLeg"] = Vector3(maxf(0.0, -c2 * 0.85), 0.0, 0.0)
			d["RightLeg"] = Vector3(maxf(0.0, c2 * 0.85), 0.0, 0.0)
			d["LeftArm"] = Vector3(-c * 0.65, 0.0, 1.05)
			d["RightArm"] = Vector3(c * 0.65, 0.0, -1.05)
			d["LeftForeArm"] = Vector3(-0.65, 0.25, 0.1)
			d["RightForeArm"] = Vector3(-0.65, -0.25, -0.1)

		AnimState.JUMP:
			d["Spine"] = Vector3(-0.08, 0.0, 0.0)
			d["LeftUpLeg"] = Vector3(-0.35, 0.0, 0.0)
			d["RightUpLeg"] = Vector3(-0.15, 0.0, 0.0)
			d["LeftLeg"] = Vector3(0.55, 0.0, 0.0)
			d["RightLeg"] = Vector3(0.35, 0.0, 0.0)
			d["LeftArm"] = Vector3(-0.5, 0.0, 0.75)
			d["RightArm"] = Vector3(-0.5, 0.0, -0.75)

		AnimState.FARM, AnimState.GATHER:
			var s := sin(_time * 9.0)
			d["Spine"] = Vector3(0.35 + s * 0.12, 0.0, 0.0)
			d["RightArm"] = Vector3(-0.9 + s * 0.45, 0.0, -0.75)
			d["RightForeArm"] = Vector3(-0.4, -0.2, 0.0)
			d["LeftArm"] = Vector3(-0.5 + s * 0.2, 0.0, 0.9)

		AnimState.COOK:
			var s := sin(_time * 8.0)
			d["Spine"] = Vector3(0.12, 0.0, 0.0)
			d["RightArm"] = Vector3(-0.65, s * 0.25, -0.85)
			d["RightForeArm"] = Vector3(-0.7, -0.3, 0.0)
			d["LeftArm"] = Vector3(-0.55, 0.0, 0.95)

		AnimState.TALK:
			var s := sin(_time * 4.5)
			d["Head"] = Vector3(s * 0.05, sin(_time * 2.1) * 0.08, 0.0)
			d["RightArm"] = Vector3(-0.35 + s * 0.15, 0.0, -1.05)
			d["RightForeArm"] = Vector3(-0.55 + s * 0.1, -0.2, 0.0)
			d["LeftArm"] = Vector3(-0.2 - s * 0.1, 0.0, 1.08)

	return d

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for c in node.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null

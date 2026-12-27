class_name PlayerInteraction
extends Area3D

## Detects nearby Interactables, verifies line-of-sight (no interaction through walls),
## and exposes the nearest valid interaction target.

signal target_changed(new_target: Interactable)

@export var actor_path: NodePath
@export var ray_origin_height: float = 1.1

var _candidates: Array[Interactable] = []
var _current_target: Interactable = null
var _actor: Node3D


func _ready() -> void:
	if not actor_path.is_empty():
		_actor = get_node_or_null(actor_path) as Node3D
	if _actor == null and get_parent() is Node3D:
		_actor = get_parent() as Node3D
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _physics_process(_delta: float) -> void:
	_refresh_nearest_target()


func get_current_target() -> Interactable:
	return _current_target


func try_interact() -> bool:
	if _current_target == null:
		return false
	if not _current_target.can_interact(_actor):
		return false
	_current_target.interact(_actor)
	return true


func _on_area_entered(area: Area3D) -> void:
	if area is Interactable and not _candidates.has(area):
		_candidates.append(area as Interactable)


func _on_area_exited(area: Area3D) -> void:
	if area is Interactable:
		_candidates.erase(area as Interactable)


func _refresh_nearest_target() -> void:
	var best: Interactable = null
	var best_dist := INF
	var origin := global_position + Vector3(0.0, ray_origin_height, 0.0)

	for i in range(_candidates.size() - 1, -1, -1):
		var cand := _candidates[i]
		if not is_instance_valid(cand):
			_candidates.remove_at(i)
			continue
		if not cand.can_interact(_actor):
			continue
		var d := global_position.distance_squared_to(cand.global_position)
		if d < best_dist and _has_line_of_sight(origin, cand):
			best_dist = d
			best = cand

	if best != _current_target:
		_current_target = best
		target_changed.emit(_current_target)


func _has_line_of_sight(origin: Vector3, target: Interactable) -> bool:
	var world := get_world_3d()
	if world == null:
		return true
	var target_pos := target.global_position + Vector3(0.0, 0.8, 0.0)
	var query := PhysicsRayQueryParameters3D.create(origin, target_pos)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	if _actor is CollisionObject3D:
		query.exclude = [(_actor as CollisionObject3D).get_rid()]
	var hit := world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider: Object = hit.get("collider")
	return collider == target or (target.get_parent() != null and collider == target.get_parent())

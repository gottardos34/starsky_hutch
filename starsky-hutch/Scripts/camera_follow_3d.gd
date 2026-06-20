extends Node3D
class_name CameraFollow3D

@export_group("Cible")
@export var target_path: NodePath
@export var camera_path: NodePath

@export_group("Suivi")
@export var camera_offset: Vector3 = Vector3(0.0, 18.0, 18.0)
@export var look_at_offset: Vector3 = Vector3(0.0, 1.0, 0.0)
@export var follow_speed: float = 8.0
@export var anticipation_strength: float = 0.22
@export var max_anticipation: float = 5.0

@export_group("Obstacle Fade")
@export var fade_group: StringName = &"camera_fade_obstacle"
@export_range(0.05, 1.0, 0.01) var hidden_alpha: float = 0.3
@export var fade_speed: float = 10.0
@export var ray_origin_height: float = 0.4
@export var ray_target_height: float = 0.8
@export var use_multi_rays: bool = true
@export var car_ray_width: float = 1.2
@export var car_ray_length: float = 1.8

@export_group("Boost")
@export var normal_fov: float = 55.0
@export var boost_fov: float = 61.0
@export var fov_speed: float = 6.0

@export_group("Secousse")
@export var shake_decay: float = 10.0
@export var max_shake_offset: float = 0.35

var _target: Node3D
var _camera: Camera3D
var _last_target_position: Vector3
var _target_alpha_by_obstacle: Dictionary = {}
var _current_alpha_by_obstacle: Dictionary = {}
var _mesh_materials: Dictionary = {}
var _shake_strength: float = 0.0
var _rng := RandomNumberGenerator.new()
var _boosting: bool = false


func _ready() -> void:
	_rng.randomize()
	_target = get_node_or_null(target_path) as Node3D
	_camera = get_node_or_null(camera_path) as Camera3D

	if _camera == null:
		_camera = _find_first_camera(self)

	if _target != null:
		_last_target_position = _target.global_position
		global_position = _get_wanted_position(0.0)

	if _camera != null:
		_camera.fov = normal_fov


func _process(delta: float) -> void:
	if _target == null or _camera == null:
		return

	_follow_target(delta)
	_update_obstacle_fade(delta)
	_update_camera_effects(delta)
	_last_target_position = _target.global_position


func add_shake(strength: float) -> void:
	_shake_strength = minf(_shake_strength + strength, max_shake_offset)


func set_boosting(is_boosting: bool) -> void:
	_boosting = is_boosting


func _follow_target(delta: float) -> void:
	var wanted_position := _get_wanted_position(delta)
	var smooth := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(wanted_position, smooth)
	look_at(_target.global_position + look_at_offset, Vector3.UP)


func _get_wanted_position(delta: float) -> Vector3:
	var target_position := _target.global_position
	var target_velocity := Vector3.ZERO
	if delta > 0.0:
		target_velocity = (target_position - _last_target_position) / delta

	var anticipation := target_velocity * anticipation_strength
	if anticipation.length() > max_anticipation:
		anticipation = anticipation.normalized() * max_anticipation

	return target_position + camera_offset + anticipation


func _update_obstacle_fade(delta: float) -> void:
	var blocking_obstacles := _get_blocking_obstacles()

	for obstacle in _target_alpha_by_obstacle.keys():
		_target_alpha_by_obstacle[obstacle] = 1.0

	for obstacle in blocking_obstacles:
		_prepare_obstacle_materials(obstacle)
		_target_alpha_by_obstacle[obstacle] = hidden_alpha
		if not _current_alpha_by_obstacle.has(obstacle):
			_current_alpha_by_obstacle[obstacle] = 1.0

	for obstacle in _target_alpha_by_obstacle.keys():
		if not is_instance_valid(obstacle):
			_target_alpha_by_obstacle.erase(obstacle)
			_current_alpha_by_obstacle.erase(obstacle)
			continue

		var current_alpha: float = _current_alpha_by_obstacle.get(obstacle, 1.0)
		var target_alpha: float = _target_alpha_by_obstacle.get(obstacle, 1.0)
		var smooth := 1.0 - exp(-fade_speed * delta)
		current_alpha = lerpf(current_alpha, target_alpha, smooth)
		_current_alpha_by_obstacle[obstacle] = current_alpha
		_apply_alpha_to_obstacle(obstacle, current_alpha)

		if target_alpha >= 0.99 and current_alpha >= 0.99:
			_apply_alpha_to_obstacle(obstacle, 1.0)
			_target_alpha_by_obstacle.erase(obstacle)
			_current_alpha_by_obstacle.erase(obstacle)


func _get_blocking_obstacles() -> Array[Node]:
	var obstacles: Array[Node] = []
	var ray_targets := _get_ray_targets()

	for ray_target in ray_targets:
		var origin := _camera.global_position + Vector3.UP * ray_origin_height
		var target := ray_target + Vector3.UP * ray_target_height
		_collect_obstacles_on_ray(origin, target, obstacles)

	return obstacles


func _get_ray_targets() -> Array[Vector3]:
	var center := _target.global_position
	if not use_multi_rays:
		return [center]

	var right := _target.global_transform.basis.x.normalized()
	var forward := -_target.global_transform.basis.z.normalized()

	return [
		center,
		center + right * car_ray_width,
		center - right * car_ray_width,
		center + forward * car_ray_length,
		center - forward * car_ray_length,
	]


func _collect_obstacles_on_ray(origin: Vector3, target: Vector3, obstacles: Array[Node]) -> void:
	var space_state := get_world_3d().direct_space_state
	var exclude: Array[RID] = []
	var distance := origin.distance_to(target)

	for _step in range(8):
		var query := PhysicsRayQueryParameters3D.create(origin, target)
		query.exclude = exclude
		query.hit_from_inside = true
		var result := space_state.intersect_ray(query)
		if result.is_empty():
			return

		var collider := result.get("collider") as Node
		if collider == null:
			return

		var obstacle := _find_fade_obstacle(collider)
		if obstacle != null and not obstacles.has(obstacle):
			obstacles.append(obstacle)

		if result.has("rid"):
			exclude.append(result["rid"])

		var hit_position := result.get("position") as Vector3
		if hit_position.distance_to(target) < 0.1 or hit_position.distance_to(origin) > distance:
			return
		origin = hit_position + origin.direction_to(target) * 0.05


func _find_fade_obstacle(node: Node) -> Node:
	var current := node
	while current != null:
		if current.is_in_group(fade_group):
			return current
		current = current.get_parent()
	return null


func _prepare_obstacle_materials(obstacle: Node) -> void:
	if _mesh_materials.has(obstacle):
		return

	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(obstacle, meshes)
	var material_sets: Array = []

	for mesh_instance in meshes:
		if mesh_instance.mesh == null:
			continue

		var materials: Array[BaseMaterial3D] = []
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var material := mesh_instance.get_active_material(surface_index)
			if material == null:
				material = StandardMaterial3D.new()
			else:
				material = material.duplicate()

			if material is BaseMaterial3D:
				var base_material := material as BaseMaterial3D
				base_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				base_material.no_depth_test = false
				mesh_instance.set_surface_override_material(surface_index, base_material)
				materials.append(base_material)

		material_sets.append({
			"mesh": mesh_instance,
			"materials": materials,
		})

	_mesh_materials[obstacle] = material_sets


func _apply_alpha_to_obstacle(obstacle: Node, alpha: float) -> void:
	if not _mesh_materials.has(obstacle):
		return

	for material_set in _mesh_materials[obstacle]:
		var materials: Array = material_set["materials"]
		for material in materials:
			if material is BaseMaterial3D:
				var base_material := material as BaseMaterial3D
				var color := base_material.albedo_color
				color.a = alpha
				base_material.albedo_color = color


func _collect_meshes(node: Node, meshes: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		meshes.append(node as MeshInstance3D)

	for child in node.get_children():
		_collect_meshes(child, meshes)


func _update_camera_effects(delta: float) -> void:
	var wanted_fov := boost_fov if _boosting else normal_fov
	_camera.fov = lerpf(_camera.fov, wanted_fov, 1.0 - exp(-fov_speed * delta))

	_camera.position = Vector3.ZERO
	if _shake_strength > 0.001:
		_camera.position = Vector3(
			_rng.randf_range(-_shake_strength, _shake_strength),
			_rng.randf_range(-_shake_strength, _shake_strength),
			0.0
		)
		_shake_strength = move_toward(_shake_strength, 0.0, shake_decay * delta)


func _find_first_camera(node: Node) -> Camera3D:
	if node is Camera3D:
		return node as Camera3D

	for child in node.get_children():
		var camera := _find_first_camera(child)
		if camera != null:
			return camera

	return null

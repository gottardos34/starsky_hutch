extends CharacterBody3D
class_name PlayerCarController

signal drift_changed(is_drifting: bool)
signal boost_started
signal shot_fired(hit_body: Node)
signal collision_hit(hit_body: Node, impact_strength: float)
signal style_event(label: String, points: int)

@export_group("Vitesse")
@export var max_speed: float = 15.0
@export var reverse_speed: float = 3.0
@export var acceleration: float = 6.5
@export var brake_force: float = 30.0
@export var natural_slowdown: float = 8.0

@export_group("Direction")
@export var steering_low_speed: float = 2.5
@export var steering_high_speed: float = 1.75
@export var steering_drift: float = 2.5
@export var steering_speed_for_high: float = 14.0

@export_group("Drift")
@export var min_drift_speed: float = 5.5
@export var normal_grip: float = 10.0
@export var drift_grip: float = 2.0
@export var drift_speed_loss: float = 3.0
@export var drift_impulse_duration: float = 0.55
@export var handbrake_force: float = 8.0
@export var drift_exit_speed_multiplier: float = 0.65
@export var drift_recovery_duration: float = 0.35
@export var drift_recovery_grip: float = 5.0
@export var drift_recovery_acceleration_multiplier: float = 0.55
@export var drift_style_delay: float = 1.0
@export var drift_style_points_per_second: float = 12.0

@export_group("Boost")
@export var boost_speed_bonus: float = 10.0
@export var boost_acceleration: float = 34.0
@export var boost_duration: float = 0.75
@export var boost_cooldown: float = 2.0

@export_group("Tir")
@export var max_ammo: int = 6
@export var shoot_range: float = 22.0
@export var shoot_cooldown: float = 0.35
@export var shot_arrest_value: float = 8.0
@export var shot_slowdown_value: float = 5.0

@export_group("Collision")
@export var frontal_collision_speed_loss: float = 0.35
@export var side_collision_speed_loss: float = 0.68
@export var side_collision_front_dot: float = 0.45
@export var side_wall_align_strength: float = 0.85
@export var side_wall_align_offset_degrees: float = 1.0
@export var side_wall_min_align_speed: float = 2.0
@export var heavy_collision_threshold: float = 12.0
@export var gravity_force: float = 30.0

@export_group("Noeuds")
@export var visual_node_path: NodePath

var speed: float = 0.0
var ammo: int

var _boost_time_left: float = 0.0
var _boost_cooldown_left: float = 0.0
var _shoot_cooldown_left: float = 0.0
var _drift_impulse_left: float = 0.0
var _drift_recovery_left: float = 0.0
var _handbrake_was_pressed: bool = false
var _was_drifting: bool = false
var _drift_time: float = 0.0
var _spawn_transform: Transform3D
var _visual_node: Node3D


func _ready() -> void:
	ammo = max_ammo
	_spawn_transform = global_transform
	if visual_node_path != NodePath():
		_visual_node = get_node_or_null(visual_node_path) as Node3D


func _physics_process(delta: float) -> void:
	var accel_input := _get_accelerate_input()
	var brake_input := _get_brake_input()
	var steer_input := _get_steer_input()
	var handbrake_pressed := _get_handbrake_pressed()
	var handbrake_just_pressed := handbrake_pressed and not _handbrake_was_pressed

	if handbrake_just_pressed and absf(speed) >= min_drift_speed:
		_drift_impulse_left = drift_impulse_duration

	var is_drifting := _drift_impulse_left > 0.0 and absf(speed) >= min_drift_speed

	if _is_just_pressed("car_reset") or Input.is_key_pressed(KEY_R):
		reset_to_spawn()

	if _is_just_pressed("car_boost") or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_X):
		_try_start_boost()

	if _is_just_pressed("car_shoot") or Input.is_key_pressed(KEY_F) or Input.is_joy_button_pressed(0, JOY_BUTTON_B):
		_try_shoot()

	_update_timers(delta)
	_update_speed(delta, accel_input, brake_input, handbrake_pressed, is_drifting)
	_update_rotation(delta, steer_input, is_drifting)
	_update_velocity(delta, is_drifting)
	_update_drift_style(delta, is_drifting)

	move_and_slide()
	_handle_collisions()
	_handbrake_was_pressed = handbrake_pressed


func reset_to_spawn() -> void:
	global_transform = _spawn_transform
	velocity = Vector3.ZERO
	speed = 0.0


func add_ammo(amount: int) -> void:
	ammo = clampi(ammo + amount, 0, max_ammo)


func refill_ammo() -> void:
	ammo = max_ammo


func _update_timers(delta: float) -> void:
	_boost_time_left = maxf(_boost_time_left - delta, 0.0)
	_boost_cooldown_left = maxf(_boost_cooldown_left - delta, 0.0)
	_shoot_cooldown_left = maxf(_shoot_cooldown_left - delta, 0.0)
	_drift_impulse_left = maxf(_drift_impulse_left - delta, 0.0)
	_drift_recovery_left = maxf(_drift_recovery_left - delta, 0.0)


func _update_speed(delta: float, accel_input: float, brake_input: float, handbrake_pressed: bool, is_drifting: bool) -> void:
	var current_max_speed := max_speed
	var current_acceleration := acceleration

	if _boost_time_left > 0.0:
		current_max_speed += boost_speed_bonus
		current_acceleration = boost_acceleration
	elif _drift_recovery_left > 0.0:
		current_acceleration *= drift_recovery_acceleration_multiplier

	if accel_input > 0.0:
		speed = move_toward(speed, current_max_speed * accel_input, current_acceleration * delta)
	elif brake_input > 0.0:
		if speed > 2.0:
			speed = move_toward(speed, 0.0, brake_force * brake_input * delta)
		else:
			speed = move_toward(speed, -reverse_speed * brake_input, acceleration * 0.55 * delta)
	else:
		speed = move_toward(speed, 0.0, natural_slowdown * delta)

	if is_drifting:
		speed = move_toward(speed, 0.0, drift_speed_loss * delta)

	if handbrake_pressed:
		speed = move_toward(speed, 0.0, handbrake_force * delta)


func _update_rotation(delta: float, steer_input: float, is_drifting: bool) -> void:
	if absf(steer_input) < 0.01 or absf(speed) < 0.1:
		return

	var speed_ratio := clampf(absf(speed) / steering_speed_for_high, 0.0, 1.0)
	var steering_power := lerpf(steering_low_speed, steering_high_speed, speed_ratio)
	if is_drifting:
		steering_power = steering_drift

	var reverse_factor := -1.0 if speed < 0.0 else 1.0
	rotate_y(-steer_input * steering_power * reverse_factor * delta)


func _update_velocity(delta: float, is_drifting: bool) -> void:
	var forward := -global_transform.basis.z
	var wanted_horizontal_velocity := forward * speed
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
	var grip := normal_grip
	if is_drifting:
		grip = drift_grip
	elif _drift_recovery_left > 0.0:
		grip = drift_recovery_grip
	var new_horizontal_velocity := horizontal_velocity.lerp(wanted_horizontal_velocity, clampf(grip * delta, 0.0, 1.0))

	velocity.x = new_horizontal_velocity.x
	velocity.z = new_horizontal_velocity.z

	if not is_on_floor():
		velocity.y -= gravity_force * delta
	else:
		velocity.y = 0.0


func _update_drift_style(delta: float, is_drifting: bool) -> void:
	if is_drifting:
		_drift_time += delta
	else:
		if _was_drifting and _drift_time >= drift_style_delay:
			var points := roundi(_drift_time * drift_style_points_per_second)
			emit_signal("style_event", "Drift propre", points)
		if _was_drifting:
			speed *= drift_exit_speed_multiplier
			_drift_recovery_left = drift_recovery_duration
		_drift_time = 0.0

	if is_drifting != _was_drifting:
		emit_signal("drift_changed", is_drifting)
	_was_drifting = is_drifting


func _try_start_boost() -> void:
	if _boost_cooldown_left > 0.0 or _boost_time_left > 0.0:
		return

	_boost_time_left = boost_duration
	_boost_cooldown_left = boost_cooldown
	emit_signal("boost_started")


func _try_shoot() -> void:
	if ammo <= 0 or _shoot_cooldown_left > 0.0:
		return

	ammo -= 1
	_shoot_cooldown_left = shoot_cooldown

	var space_state := get_world_3d().direct_space_state
	var origin := global_position + Vector3.UP * 0.75
	var target := origin + (-global_transform.basis.z * shoot_range)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [self]
	var result := space_state.intersect_ray(query)
	var hit_body: Node = null

	if result.has("collider"):
		hit_body = result["collider"] as Node
		if hit_body != null:
			if hit_body.has_method("receive_police_shot"):
				hit_body.call("receive_police_shot", shot_arrest_value, shot_slowdown_value)
			emit_signal("style_event", "Tir precis", 10)

	emit_signal("shot_fired", hit_body)


func _handle_collisions() -> void:
	for index in range(get_slide_collision_count()):
		var collision := get_slide_collision(index)
		var hit_body := collision.get_collider() as Node
		var impact_strength := absf(speed)
		var forward := -global_transform.basis.z.normalized()
		var front_dot := absf(forward.dot(collision.get_normal()))
		var is_side_collision := front_dot < side_collision_front_dot

		if impact_strength >= heavy_collision_threshold:
			emit_signal("style_event", "Interception musclee", 15)

		if hit_body != null and hit_body.has_method("receive_police_impact"):
			hit_body.call("receive_police_impact", impact_strength)

		if is_side_collision:
			_align_with_wall(collision.get_normal())
			speed *= side_collision_speed_loss
		else:
			speed *= frontal_collision_speed_loss

		emit_signal("collision_hit", hit_body, impact_strength)


func _align_with_wall(wall_normal: Vector3) -> void:
	if absf(speed) < side_wall_min_align_speed:
		return

	var flat_normal := Vector3(wall_normal.x, 0.0, wall_normal.z)
	if flat_normal.length_squared() < 0.001:
		return

	flat_normal = flat_normal.normalized()
	var wall_direction := Vector3(-flat_normal.z, 0.0, flat_normal.x).normalized()
	var current_forward := -global_transform.basis.z.normalized()

	if wall_direction.dot(current_forward) < 0.0:
		wall_direction = -wall_direction

	var offset_sign := 1.0 if flat_normal.cross(wall_direction).y >= 0.0 else -1.0
	var wanted_forward := wall_direction.rotated(Vector3.UP, deg_to_rad(side_wall_align_offset_degrees) * offset_sign).normalized()
	var wanted_yaw := atan2(-wanted_forward.x, -wanted_forward.z)
	rotation.y = lerp_angle(rotation.y, wanted_yaw, side_wall_align_strength)


func _get_accelerate_input() -> float:
	var keyboard := 1.0 if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) else 0.0
	var action := _get_action_strength("car_accelerate")
	var joy := _normalize_trigger(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT))
	return maxf(keyboard, maxf(action, joy))


func _get_brake_input() -> float:
	var keyboard := 1.0 if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) else 0.0
	var action := _get_action_strength("car_brake")
	var joy := _normalize_trigger(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT))
	return maxf(keyboard, maxf(action, joy))


func _get_steer_input() -> float:
	var keyboard := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keyboard -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keyboard += 1.0

	var action := _get_action_strength("car_steer_right") - _get_action_strength("car_steer_left")
	var joy := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	if absf(joy) < 0.18:
		joy = 0.0

	return clampf(keyboard + action + joy, -1.0, 1.0)


func _get_handbrake_pressed() -> bool:
	return _is_pressed("car_drift") or Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0, JOY_BUTTON_A)


func _get_action_strength(action_name: StringName) -> float:
	if not InputMap.has_action(action_name):
		return 0.0
	return Input.get_action_strength(action_name)


func _is_pressed(action_name: StringName) -> bool:
	return InputMap.has_action(action_name) and Input.is_action_pressed(action_name)


func _is_just_pressed(action_name: StringName) -> bool:
	return InputMap.has_action(action_name) and Input.is_action_just_pressed(action_name)


func _normalize_trigger(value: float) -> float:
	if value < 0.0:
		return clampf((value + 1.0) * 0.5, 0.0, 1.0)
	return clampf(value, 0.0, 1.0)

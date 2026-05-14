class_name KinematicSegment
extends Node

signal motion_updated(motion_info: MotionInfo)

@export var body_path: NodePath
@export var state_system_path: NodePath

@export_group("Base Motion")
@export var inertia_coefficient: float = 1.0

var body: CharacterBody2D
var state_system: StateSystem

# 物理外部输入，不是玩家输入或 AI。
var external_acceleration: Vector2 = Vector2.ZERO
var external_impulse: Vector2 = Vector2.ZERO

var motion_info: MotionInfo = MotionInfo.new()
var frame_id: int = 0


func _ready() -> void:
	_resolve_references()


func _physics_process(delta: float) -> void:
	_resolve_references()

	if body == null:
		return

	# 这一帧由 KS 启动完整流程。
	# State 每帧只在这里更新一次。
	if state_system != null:
		state_system.update_states(delta)
		state_system.begin_controller_frame()

	var frame := ControllerFrame.new()

	var position_before := body.global_position
	var velocity_before := body.velocity

	_apply_controllers(frame, delta)

	body.velocity += frame.acceleration * delta
	body.velocity += frame.impulse

	var intended_velocity := body.velocity

	# 一次性外部冲量本帧用完后清空。
	external_impulse = Vector2.ZERO

	var collided := body.move_and_slide()

	var info := _build_motion_info(
		delta,
		position_before,
		velocity_before,
		intended_velocity,
		frame,
		collided
	)

	motion_info = info
	motion_updated.emit(motion_info)


func _resolve_references() -> void:
	if body == null:
		if body_path != NodePath(""):
			body = get_node_or_null(body_path) as CharacterBody2D
		else:
			body = get_parent() as CharacterBody2D

	if state_system == null:
		if state_system_path != NodePath(""):
			state_system = get_node_or_null(state_system_path) as StateSystem
		elif body != null:
			state_system = body.get_node_or_null("StateSystem") as StateSystem


func _apply_controllers(frame: ControllerFrame, delta: float) -> void:
	if state_system == null:
		return

	var entries := state_system.get_all_controller_entries()

	for entry in entries:
		var controller: Controller = entry["controller"]
		var state_instance: StateInstance = entry["state_instance"]

		if controller == null:
			continue

		controller.apply(
			frame,
			body,
			self,
			state_system,
			state_instance,
			delta
		)


func _build_motion_info(
	delta: float,
	position_before: Vector2,
	velocity_before: Vector2,
	intended_velocity: Vector2,
	frame: ControllerFrame,
	collided: bool
) -> MotionInfo:
	frame_id += 1

	var info := MotionInfo.new()

	info.frame_id = frame_id
	info.delta = delta

	info.position_before = position_before
	info.position_after = body.global_position

	info.velocity_before = velocity_before
	info.intended_velocity = intended_velocity
	info.solved_velocity = body.velocity
	info.realized_velocity = body.get_real_velocity()
	info.velocity_delta = info.solved_velocity - velocity_before

	info.position_delta = body.get_position_delta()
	info.last_motion = body.get_last_motion()

	info.is_on_floor = body.is_on_floor()
	info.is_on_wall = body.is_on_wall()
	info.is_on_ceiling = body.is_on_ceiling()

	if body.is_on_floor():
		info.floor_normal = body.get_floor_normal()
	else:
		info.floor_normal = Vector2.ZERO

	info.controller_acceleration = frame.acceleration
	info.controller_impulse = frame.impulse
	info.events = frame.events.duplicate()

	if collided:
		_collect_collision_info(info)

	return info


func _collect_collision_info(info: MotionInfo) -> void:
	info.collisions.clear()

	for i in range(body.get_slide_collision_count()):
		var collision := body.get_slide_collision(i)

		if collision == null:
			continue

		var collision_info := MotionCollisionInfo.new()

		collision_info.collider = collision.get_collider()
		collision_info.collider_rid = collision.get_collider_rid()
		collision_info.position = collision.get_position()
		collision_info.normal = collision.get_normal()
		collision_info.collider_velocity = collision.get_collider_velocity()

		collision_info.relative_velocity = \
			info.realized_velocity - collision_info.collider_velocity

		collision_info.closing_speed = max(
			-collision_info.relative_velocity.dot(collision_info.normal),
			0.0
		)

		info.collisions.append(collision_info)


func set_external_acceleration(value: Vector2) -> void:
	external_acceleration = value


func add_external_acceleration(value: Vector2) -> void:
	external_acceleration += value


func clear_external_acceleration() -> void:
	external_acceleration = Vector2.ZERO


func add_external_impulse(value: Vector2) -> void:
	external_impulse += value


func clear_external_impulse() -> void:
	external_impulse = Vector2.ZERO


func get_ground_tangent() -> Vector2:
	if body == null:
		return Vector2.RIGHT

	if not body.is_on_floor():
		return Vector2.RIGHT

	var floor_normal := body.get_floor_normal()

	if floor_normal.length_squared() <= 0.000001:
		return Vector2.RIGHT

	var tangent := Vector2(-floor_normal.y, floor_normal.x).normalized()

	if tangent.dot(Vector2.RIGHT) < 0.0:
		tangent = -tangent

	return tangent


func get_soft_control_factor(
	same_dir_speed: float,
	soft_speed: float,
	knee: float,
	factor_at_limit: float
) -> float:
	if soft_speed <= 0.0:
		return 0.0

	var safe_knee := clampf(knee, 0.0, 0.99)
	var safe_factor_at_limit := clampf(factor_at_limit, 0.0, 1.0)

	var ratio := maxf(same_dir_speed, 0.0) / soft_speed

	if ratio > 1.0:
		return 0.0

	if ratio <= safe_knee:
		return 1.0

	var t := (ratio - safe_knee) / maxf(1.0 - safe_knee, 0.0001)
	t = clamp(t, 0.0, 1.0)

	var smooth_t := t * t * t * (t * (t * 6.0 - 15.0) + 10.0)

	return lerp(1.0, safe_factor_at_limit, smooth_t)

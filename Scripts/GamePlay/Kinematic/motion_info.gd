class_name MotionInfo
extends RefCounted

var frame_id: int = 0
var delta: float = 0.0

var position_before: Vector2 = Vector2.ZERO
var position_after: Vector2 = Vector2.ZERO

var velocity_before: Vector2 = Vector2.ZERO
var intended_velocity: Vector2 = Vector2.ZERO
var solved_velocity: Vector2 = Vector2.ZERO
var realized_velocity: Vector2 = Vector2.ZERO
var velocity_delta: Vector2 = Vector2.ZERO

var position_delta: Vector2 = Vector2.ZERO
var last_motion: Vector2 = Vector2.ZERO

var is_on_floor: bool = false
var is_on_wall: bool = false
var is_on_ceiling: bool = false
var floor_normal: Vector2 = Vector2.ZERO

var collisions: Array[MotionCollisionInfo] = []

var controller_acceleration: Vector2 = Vector2.ZERO
var controller_impulse: Vector2 = Vector2.ZERO
var events: Array[GameplayEvent] = []


func clear() -> void:
	frame_id = 0
	delta = 0.0

	position_before = Vector2.ZERO
	position_after = Vector2.ZERO

	velocity_before = Vector2.ZERO
	intended_velocity = Vector2.ZERO
	solved_velocity = Vector2.ZERO
	realized_velocity = Vector2.ZERO
	velocity_delta = Vector2.ZERO

	position_delta = Vector2.ZERO
	last_motion = Vector2.ZERO

	is_on_floor = false
	is_on_wall = false
	is_on_ceiling = false
	floor_normal = Vector2.ZERO

	collisions.clear()

	controller_acceleration = Vector2.ZERO
	controller_impulse = Vector2.ZERO
	events.clear()


func has_controller_event(id: StringName) -> bool:
	for event in events:
		if event != null and event.id == id:
			return true

	return false


func get_controller_events(id: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event != null and event.id == id:
			event.append(event)

	return result

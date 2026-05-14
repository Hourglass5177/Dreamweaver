class_name ControllerFrame
extends RefCounted

var acceleration: Vector2 = Vector2.ZERO
var impulse: Vector2 = Vector2.ZERO
var events: Array[GameplayEvent] = []


func clear() -> void:
	acceleration = Vector2.ZERO
	impulse = Vector2.ZERO
	events.clear()


func add_acceleration(value: Vector2) -> void:
	acceleration += value


func add_impulse(value: Vector2) -> void:
	impulse += value


func add_event(event: GameplayEvent) -> void:
	if event== null:
		return

	events.append(event)


func add_simple_event(
	id: StringName,
) -> void:
	add_event(
		GameplayEvent.new(id,Dictionary())
	)


func has_event(event_id: StringName) -> bool:
	for event in events:
		if event != null and event.event_id == event_id:
			return true

	return false


func get_events(event_id: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event != null and event.report_id == event_id:
			result.append(event)

	return result

class_name CalculationInfo
extends RefCounted

var frame_id: int = 0
var delta: float = 0.0

var motion_info: MotionInfo
var value_snapshot: ValueSnapshot = ValueSnapshot.new()

var events: Array[GameplayEvent] = []


func add_event(event: GameplayEvent) -> void:
	if event == null:
		return

	events.append(event)

func add_events(new_events: Array[GameplayEvent]) -> void:
	for event in new_events:
		add_event(event)

func add_event_by_id(event_id: StringName, payload: Dictionary = {}) -> void:
	events.append(GameplayEvent.new(event_id, payload))


func has_event(event_id: StringName) -> bool:
	for event in events:
		if event != null and event.id == event_id:
			return true

	return false


func get_events(event_id: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event != null and event.id == event_id:
			result.append(event)

	return result


func get_events_by_stage(stage: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event == null:
			continue

		if event.payload.get("stage", &"") == stage:
			result.append(event)

	return result


func get_events_by_tag(tag: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event == null:
			continue

		var tags: Array = event.payload.get("tags", [])

		if tags.has(tag):
			result.append(event)

	return result

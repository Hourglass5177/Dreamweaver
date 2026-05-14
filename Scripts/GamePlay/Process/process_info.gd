class_name ProcessInfo
extends RefCounted

var frame_id: int = 0
var delta: float = 0.0

var events: Array[GameplayEvent] = []


func add_event(event: GameplayEvent) -> void:
	if event == null:
		return

	events.append(event)

func add_events(new_events: Array[GameplayEvent]) -> void:
	for event in new_events:
		add_event(event)

func has_event(event_id: StringName) -> bool:
	for event in events:
		if event != null and event.event_id == event_id:
			return true

	return false


func get_events(event_id: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event != null and event.event_id == event_id:
			result.append(event)

	return result


func get_events_by_stage(stage: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event != null and event.stage == stage:
			result.append(event)

	return result


func get_events_by_tag(tag: StringName) -> Array[GameplayEvent]:
	var result: Array[GameplayEvent] = []

	for event in events:
		if event != null and event.has_tag(tag):
			result.append(event)

	return result

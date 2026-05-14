class_name PerformSegment
extends Node

signal perform_updated(info: ProcessInfo)

@export var body_path: NodePath
@export var state_system_path: NodePath
@export var process_segment_path: NodePath

var body: Node
var state_system: StateSystem
var process_segment: ProcessSegment


func _ready() -> void:
	_resolve_references()
	_connect_signals()


func _resolve_references() -> void:
	if body == null:
		if body_path != NodePath(""):
			body = get_node_or_null(body_path)
		else:
			body = get_parent()

	if state_system == null:
		if state_system_path != NodePath(""):
			state_system = get_node_or_null(state_system_path) as StateSystem
		elif body != null:
			state_system = body.get_node_or_null("StateSystem") as StateSystem

	if process_segment == null:
		if process_segment_path != NodePath(""):
			process_segment = get_node_or_null(process_segment_path) as ProcessSegment
		elif body != null:
			process_segment = body.get_node_or_null("ProcessSegment") as ProcessSegment


func _connect_signals() -> void:
	if process_segment == null:
		return

	var callable := Callable(self, "_on_process_updated")

	if not process_segment.process_updated.is_connected(callable):
		process_segment.process_updated.connect(callable)


func _on_process_updated(info: ProcessInfo) -> void:
	if info == null:
		return

	if info.events.is_empty():
		return

	_apply_performers(info)
	perform_updated.emit(info)


func _apply_performers(info: ProcessInfo) -> void:
	if state_system == null:
		return

	var entries := state_system.get_all_performer_entries()

	for entry in entries:
		var performer: Performer = entry["performer"]
		var state_instance: StateInstance = entry["state_instance"]

		if performer == null:
			continue

		performer.perform(
			info,
			body,
			state_system,
			state_instance
		)

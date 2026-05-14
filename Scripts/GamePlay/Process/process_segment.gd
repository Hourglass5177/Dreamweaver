class_name ProcessSegment
extends Node

signal process_updated(info: ProcessInfo)

@export var body_path: NodePath
@export var state_system_path: NodePath
@export var calculation_segment_path: NodePath

var body: CharacterBody2D
var state_system: StateSystem
var calculation_segment: CalculationSegment

var process_info: ProcessInfo = ProcessInfo.new()


func _ready() -> void:
	_resolve_references()
	_connect_signals()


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

	if calculation_segment == null:
		if calculation_segment_path != NodePath(""):
			calculation_segment = get_node_or_null(calculation_segment_path) as CalculationSegment
		elif body != null:
			calculation_segment = body.get_node_or_null("CalculationSegment") as CalculationSegment


func _connect_signals() -> void:
	if calculation_segment == null:
		return

	var callable := Callable(self, "_on_calculation_updated")

	if not calculation_segment.calculation_updated.is_connected(callable):
		calculation_segment.calculation_updated.connect(callable)


func _on_calculation_updated(calculation_info: CalculationInfo) -> void:
	process_from_calculation(calculation_info)


func process_from_calculation(calculation_info: CalculationInfo) -> ProcessInfo:
	_resolve_references()

	var info := ProcessInfo.new()

	if calculation_info != null:
		info.frame_id = calculation_info.frame_id
		info.delta = calculation_info.delta

		# 继承完整 CS 事件流：
		# KS events + CS events。
		info.add_events(calculation_info.events)

	if body == null:
		process_info = info
		process_updated.emit(process_info)
		return process_info

	if state_system == null:
		process_info = info
		process_updated.emit(process_info)
		return process_info

	_apply_processors(info, calculation_info)

	process_info = info
	process_updated.emit(process_info)

	return process_info


func _apply_processors(
	info: ProcessInfo,
	calculation_info: CalculationInfo
) -> void:
	if calculation_info == null:
		return

	var entries := state_system.get_all_processor_entries()

	for entry in entries:
		var processor: Processor = entry["processor"]
		var state_instance: StateInstance = entry["state_instance"]

		if processor == null:
			continue

		processor.process(
			info,
			calculation_info,
			body,
			self,
			state_system,
			state_instance
		)

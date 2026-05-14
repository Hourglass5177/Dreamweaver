class_name CalculationSegment
extends Node

signal calculation_updated(info: CalculationInfo)
signal values_refreshed()

@export var body_path: NodePath
@export var state_system_path: NodePath
@export var kinematic_segment_path: NodePath

# State 增删后，下一次计算前自动刷新 Calculator / Value 结构。
@export var auto_refresh_on_state_change: bool = true

var body: CharacterBody2D
var state_system: StateSystem
var kinematic_segment: KinematicSegment

# CS 按需构造 Value。
var values: Dictionary = {}

var active_calculator_entries: Array = []

var calculation_info: CalculationInfo = CalculationInfo.new()

var _refresh_requested: bool = false


func _ready() -> void:
	_resolve_references()
	_connect_signals()
	refresh_calculators()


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

	if kinematic_segment == null:
		if kinematic_segment_path != NodePath(""):
			kinematic_segment = get_node_or_null(kinematic_segment_path) as KinematicSegment
		elif body != null:
			kinematic_segment = body.get_node_or_null("KinematicSegment") as KinematicSegment


func _connect_signals() -> void:
	if kinematic_segment != null:
		var motion_callable := Callable(self, "_on_motion_updated")
		if not kinematic_segment.motion_updated.is_connected(motion_callable):
			kinematic_segment.motion_updated.connect(motion_callable)

	if state_system != null and auto_refresh_on_state_change:
		var add_callable := Callable(self, "_on_state_structure_changed")
		var remove_callable := Callable(self, "_on_state_structure_changed")

		if not state_system.state_added.is_connected(add_callable):
			state_system.state_added.connect(add_callable)

		if not state_system.state_removed.is_connected(remove_callable):
			state_system.state_removed.connect(remove_callable)


func _on_state_structure_changed(_state_id: StringName) -> void:
	request_refresh()


func request_refresh() -> void:
	_refresh_requested = true


func refresh_calculators() -> void:
	_call_calculators_removed()

	active_calculator_entries.clear()

	# 刷新 CS 时清除所有 Value。
	values.clear()

	if state_system != null:
		active_calculator_entries = state_system.get_all_calculator_entries()

	_call_calculators_added()

	recalculate_all_values()
	values_refreshed.emit()

	_refresh_requested = false


func _call_calculators_added() -> void:
	for entry in active_calculator_entries:
		var calculator: Calculator = entry["calculator"]
		var state_instance: StateInstance = entry["state_instance"]

		if calculator == null:
			continue

		calculator.on_added(
			self,
			body,
			state_system,
			state_instance
		)


func _call_calculators_removed() -> void:
	for entry in active_calculator_entries:
		var calculator: Calculator = entry["calculator"]
		var state_instance: StateInstance = entry["state_instance"]

		if calculator == null:
			continue

		calculator.on_removed(
			self,
			body,
			state_system,
			state_instance
		)


func _on_motion_updated(motion_info: MotionInfo) -> void:
	calculate_from_motion(motion_info)


func calculate_from_motion(motion_info: MotionInfo) -> CalculationInfo:
	_resolve_references()

	if _refresh_requested:
		refresh_calculators()

	var info := CalculationInfo.new()

	info.motion_info = motion_info

	if motion_info != null:
		info.frame_id = motion_info.frame_id
		info.delta = motion_info.delta

		# 透传 KS 阶段事件。
		info.events = motion_info.events.duplicate()

	for entry in active_calculator_entries:
		var calculator: Calculator = entry["calculator"]
		var state_instance: StateInstance = entry["state_instance"]

		if calculator == null:
			continue

		calculator.calculate(
			info,
			body,
			self,
			state_system,
			state_instance,
			info.delta
		)

	recalculate_all_values()
	info.value_snapshot = create_value_snapshot()

	calculation_info = info
	calculation_updated.emit(calculation_info)

	return calculation_info



func get_or_create_value(
	value_id: StringName,
	default_base_value: float = 0.0
) -> Value:
	if values.has(value_id):
		return values[value_id]

	var value := Value.new(value_id, default_base_value)
	values[value_id] = value

	return value


func has_value(value_id: StringName) -> bool:
	return values.has(value_id)


func get_value(value_id: StringName) -> Value:
	if not values.has(value_id):
		return null

	return values[value_id]


func add_changer(
	value_id: StringName,
	changer: ValueChanger,
	default_base_value: float = 0.0
) -> void:
	var value := get_or_create_value(value_id, default_base_value)
	value.add_changer(changer)


func remove_changer(value_id: StringName, changer_id: StringName) -> bool:
	if not values.has(value_id):
		return false

	return values[value_id].remove_changer(changer_id)


func add_modifier(
	value_id: StringName,
	modifier: ValueModifier,
	default_base_value: float = 0.0
) -> void:
	var value := get_or_create_value(value_id, default_base_value)
	value.add_modifier(modifier)


func remove_modifier(value_id: StringName, modifier_id: StringName) -> bool:
	if not values.has(value_id):
		return false

	return values[value_id].remove_modifier(modifier_id)


func recalculate_all_values() -> void:
	for value in values.values():
		if value != null:
			value.recalculate()


func create_value_snapshot() -> ValueSnapshot:
	var snapshot := ValueSnapshot.new()

	for value_id in values.keys():
		var value: Value = values[value_id]

		if value == null:
			continue

		snapshot.set_value_data(value_id, value.to_snapshot_data())

	return snapshot

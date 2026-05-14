class_name Calculator
extends Resource

@export var calculator_id: StringName = &""
@export var order: int = 0


func on_added(
	segment: CalculationSegment,
	body: CharacterBody2D,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	pass


func on_removed(
	segment: CalculationSegment,
	body: CharacterBody2D,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	pass


func calculate(
	info: CalculationInfo,
	body: CharacterBody2D,
	segment: CalculationSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	_calculate(info, body, segment, state_system, state_instance, delta)


func _calculate(
	info: CalculationInfo,
	body: CharacterBody2D,
	segment: CalculationSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	pass

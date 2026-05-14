class_name Processor
extends Resource

@export var processor_id: StringName = &""
@export var order: int = 0


func process(
	process_info: ProcessInfo,
	calculation_info: CalculationInfo,
	body: CharacterBody2D,
	segment: ProcessSegment,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	_process(
		process_info,
		calculation_info,
		body,
		segment,
		state_system,
		state_instance
	)


func _process(
	process_info: ProcessInfo,
	calculation_info: CalculationInfo,
	body: CharacterBody2D,
	segment: ProcessSegment,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	pass

class_name InitialCalculator
extends Calculator

@export var target_value_id: StringName = &"max_hp"

@export var default_base_value: float = 100.0

@export var changer_id: StringName = &"initial_changer"
@export var changer_order: int = 0
@export_enum("ADD", "MULTIPLY", "SET")
var changer_operation: int = ValueChanger.Operation.ADD
@export var changer_amount: float = 0.0


func _init() -> void:
	calculator_id = &"initial"
	order = -1000


func on_added(
	segment: CalculationSegment,
	body: CharacterBody2D,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	var final_changer_id := _make_changer_id(state_instance)

	var changer := ValueChanger.new()
	changer.changer_id = final_changer_id
	changer.order = changer_order
	changer.operation = changer_operation
	changer.amount = changer_amount

	segment.add_changer(
		target_value_id,
		changer,
		default_base_value
	)


func on_removed(
	segment: CalculationSegment,
	body: CharacterBody2D,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	segment.remove_changer(
		target_value_id,
		_make_changer_id(state_instance)
	)


func _make_changer_id(state_instance: StateInstance) -> StringName:
	var state_id := &"unknown_state"

	if state_instance != null and state_instance.state != null:
		state_id = state_instance.state.state_id

	return StringName(
		String(state_id)
		+ ":"
		+ String(calculator_id)
		+ ":"
		+ String(changer_id)
		+ ":"
		+ String(target_value_id)
	)

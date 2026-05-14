class_name ValueModifier
extends Resource

enum Operation {
	ADD,
	PERCENT_ADD,
}

@export var modifier_id: StringName = &""
@export var operation: Operation = Operation.ADD
@export var amount: float = 0.0


func get_delta(changed_value: float) -> float:
	match operation:
		Operation.ADD:
			return amount
		Operation.PERCENT_ADD:
			return changed_value * amount

	return 0.0


static func add(p_id: StringName, p_amount: float) -> ValueModifier:
	var modifier := ValueModifier.new()
	modifier.modifier_id = p_id
	modifier.operation = Operation.ADD
	modifier.amount = p_amount
	return modifier


static func percent_add(p_id: StringName, p_percent: float) -> ValueModifier:
	var modifier := ValueModifier.new()
	modifier.modifier_id = p_id
	modifier.operation = Operation.PERCENT_ADD
	modifier.amount = p_percent
	return modifier

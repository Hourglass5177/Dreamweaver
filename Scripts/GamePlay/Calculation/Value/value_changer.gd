class_name ValueChanger
extends Resource

enum Operation {
	ADD,
	MULTIPLY,
	SET,
}

@export var changer_id: StringName = &""
@export var order: int = 0
@export var operation: ValueChanger.Operation = ValueChanger.Operation.ADD
@export var amount: float = 0.0

# 由 Value.add_changer 自动写入，用于同 order 下保持挂载顺序。
var sequence_index: int = 0


func apply(input_value: float) -> float:
	match operation:
		Operation.ADD:
			return input_value + amount
		Operation.MULTIPLY:
			return input_value * amount
		Operation.SET:
			return amount

	return input_value


static func add(p_id: StringName, p_amount: float, p_order: int = 0) -> ValueChanger:
	var changer := ValueChanger.new()
	changer.changer_id = p_id
	changer.operation = Operation.ADD
	changer.amount = p_amount
	changer.order = p_order
	return changer


static func multiply(p_id: StringName, p_amount: float, p_order: int = 0) -> ValueChanger:
	var changer := ValueChanger.new()
	changer.changer_id = p_id
	changer.operation = Operation.MULTIPLY
	changer.amount = p_amount
	changer.order = p_order
	return changer


static func set_value(p_id: StringName, p_amount: float, p_order: int = 0) -> ValueChanger:
	var changer := ValueChanger.new()
	changer.changer_id = p_id
	changer.operation = Operation.SET
	changer.amount = p_amount
	changer.order = p_order
	return changer

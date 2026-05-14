class_name ValueSnapshot
extends RefCounted

var values: Dictionary = {}


func set_value_data(value_id: StringName, data: Dictionary) -> void:
	values[value_id] = data.duplicate(true)


func has_value(value_id: StringName) -> bool:
	return values.has(value_id)


func get_base_value(value_id: StringName, default_value: float = 0.0) -> float:
	if not values.has(value_id):
		return default_value

	return float(values[value_id].get("base_value", default_value))


func get_changed_value(value_id: StringName, default_value: float = 0.0) -> float:
	if not values.has(value_id):
		return default_value

	return float(values[value_id].get("changed_value", default_value))


func get_final_value(value_id: StringName, default_value: float = 0.0) -> float:
	if not values.has(value_id):
		return default_value

	return float(values[value_id].get("final_value", default_value))


func get_raw_data(value_id: StringName) -> Dictionary:
	if not values.has(value_id):
		return {}

	return values[value_id].duplicate(true)

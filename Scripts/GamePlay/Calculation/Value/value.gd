class_name Value
extends RefCounted

var value_id: StringName = &""

var base_value: float = 0.0
var changed_value: float = 0.0
var final_value: float = 0.0

var changers: Array[ValueChanger] = []
var modifiers: Array[ValueModifier] = []

var _next_sequence_index: int = 0


func _init(p_value_id: StringName = &"", p_base_value: float = 0.0) -> void:
	value_id = p_value_id
	base_value = p_base_value
	recalculate()


func set_base_value(value: float) -> void:
	base_value = value
	recalculate()


func add_changer(changer: ValueChanger) -> void:
	if changer == null:
		return

	if changer.changer_id != &"":
		remove_changer(changer.changer_id)

	changer.sequence_index = _next_sequence_index
	_next_sequence_index += 1

	changers.append(changer)
	_sort_changers()
	recalculate()


func remove_changer(changer_id: StringName) -> bool:
	for i in range(changers.size() - 1, -1, -1):
		var changer := changers[i]

		if changer != null and changer.changer_id == changer_id:
			changers.remove_at(i)
			recalculate()
			return true

	return false


func add_modifier(modifier: ValueModifier) -> void:
	if modifier == null:
		return

	if modifier.modifier_id != &"":
		remove_modifier(modifier.modifier_id)

	modifiers.append(modifier)
	recalculate()


func remove_modifier(modifier_id: StringName) -> bool:
	for i in range(modifiers.size() - 1, -1, -1):
		var modifier := modifiers[i]

		if modifier != null and modifier.modifier_id == modifier_id:
			modifiers.remove_at(i)
			recalculate()
			return true

	return false


func recalculate() -> void:
	var value := base_value

	for changer in changers:
		if changer == null:
			continue

		value = changer.apply(value)

	changed_value = value

	var modifier_delta := 0.0

	for modifier in modifiers:
		if modifier == null:
			continue

		modifier_delta += modifier.get_delta(changed_value)

	final_value = changed_value + modifier_delta


func _sort_changers() -> void:
	changers.sort_custom(
		func(a: ValueChanger, b: ValueChanger) -> bool:
			if a.order == b.order:
				return a.sequence_index < b.sequence_index

			return a.order < b.order
	)


func to_snapshot_data() -> Dictionary:
	return {
		"value_id": value_id,
		"base_value": base_value,
		"changed_value": changed_value,
		"final_value": final_value,
	}

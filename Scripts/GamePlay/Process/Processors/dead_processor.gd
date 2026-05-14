class_name DeadProcessor
extends Processor

const EVENT_ENTITY_DEAD := &"entity_dead"
const EVENT_DEAD_STATE_ADDED := &"dead_state_added"

@export var death_threshold: float = 0.0

# 在 Inspector 中拖入一个普通 EntityState Resource。
# 该 State 可以是空状态：
# state_id = "dead"
# tags = ["dead"]
# duration = -1
@export var dead_state: EntityState

# true：如果已经有 DeadState，则不重复发事件。
@export var ignore_if_already_dead: bool = true


func _init() -> void:
	processor_id = &"dead_processor"
	order = 1000


func _process(
	process_info: ProcessInfo,
	calculation_info: CalculationInfo,
	body: CharacterBody2D,
	segment: ProcessSegment,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	if calculation_info == null:
		return

	if calculation_info.value_snapshot == null:
		return

	if not calculation_info.value_snapshot.has_value(&"hp"):
		return

	var hp := calculation_info.value_snapshot.get_final_value(&"hp", 0.0)

	if hp > death_threshold:
		return

	if dead_state == null:
		push_warning("DeadProcessor requires dead_state reference.")
		return

	if dead_state.state_id == &"":
		push_warning("DeadProcessor.dead_state has empty state_id.")
		return

	if ignore_if_already_dead and state_system.has_state(dead_state.state_id):
		return

	var added_instance := state_system.add_state(dead_state)

	if added_instance == null:
		return

	var source_state_id := _get_state_id(state_instance)

	var payload := {
		"hp": hp,
		"death_threshold": death_threshold,
		"dead_state_id": dead_state.state_id,
	}

	process_info.add_event(
		GameplayEvent.new(
			EVENT_ENTITY_DEAD,
			payload
		)
	)

	process_info.add_event(
		GameplayEvent.new(
			EVENT_DEAD_STATE_ADDED,
			payload
		)
	)


func _get_state_id(state_instance: StateInstance) -> StringName:
	if state_instance == null:
		return &""

	if state_instance.state == null:
		return &""

	return state_instance.state.state_id

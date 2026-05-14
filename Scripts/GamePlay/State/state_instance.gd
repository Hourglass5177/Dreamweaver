class_name StateInstance
extends RefCounted

var state: EntityState

var time_left: float = -1.0
var elapsed_time: float = 0.0

# State 运行时数据。
#
# Controller / Calculator / Processor / Performer
# 如果需要跨帧数据，可以通过这里读写。
var runtime_data: Dictionary = {}


func _init(p_state: EntityState = null) -> void:
	if p_state != null:
		setup(p_state)


func setup(p_state: EntityState) -> void:
	state = p_state
	elapsed_time = 0.0

	if state.duration >= 0.0:
		time_left = state.duration
	else:
		time_left = -1.0

	runtime_data = state.create_runtime_data()


func update_time(delta: float) -> void:
	elapsed_time += delta

	if time_left >= 0.0:
		time_left = max(time_left - delta, 0.0)


func refresh_duration() -> void:
	if state == null:
		return

	if state.duration >= 0.0:
		time_left = state.duration


func is_expired() -> bool:
	if state == null:
		return true

	if state.duration < 0.0:
		return false

	return time_left <= 0.0


func get_state_id() -> StringName:
	if state == null:
		return &""

	return state.state_id


func has_tag(tag: StringName) -> bool:
	if state == null:
		return false

	return state.has_tag(tag)

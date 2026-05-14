class_name StateSystem
extends Node

signal state_added(state_id: StringName)
signal state_removed(state_id: StringName)

@export_group("Initial States")
@export var initial_states: Array[EntityState] = []

# Dictionary[StringName, StateInstance]
var active_states: Dictionary = {}

# 每帧临时数据。
#
# 例如：
# PlayerInputController 写入 move_axis，
# GroundControlController 读取 move_axis。
#
# KinematicSegment 每帧会调用 begin_controller_frame() 清空它。
var frame_data: Dictionary = {}

# 跨帧共享数据。
#
# 慎用。
# 优先使用 StateInstance.runtime_data。
var blackboard: Dictionary = {}


func _ready() -> void:
	for state in initial_states:
		add_state(state)


# ============================================================
# Frame Data
# ============================================================

func begin_controller_frame() -> void:
	frame_data.clear()


func set_frame_value(key: StringName, value) -> void:
	frame_data[key] = value


func get_frame_value(key: StringName, default_value = null):
	if frame_data.has(key):
		return frame_data[key]

	return default_value


func has_frame_value(key: StringName) -> bool:
	return frame_data.has(key)


func erase_frame_value(key: StringName) -> bool:
	if not frame_data.has(key):
		return false

	frame_data.erase(key)
	return true


# ============================================================
# Blackboard
# ============================================================

func set_blackboard_value(key: StringName, value) -> void:
	blackboard[key] = value


func get_blackboard_value(key: StringName, default_value = null):
	if blackboard.has(key):
		return blackboard[key]

	return default_value


func has_blackboard_value(key: StringName) -> bool:
	return blackboard.has(key)


func erase_blackboard_value(key: StringName) -> bool:
	if not blackboard.has(key):
		return false

	blackboard.erase(key)
	return true


# ============================================================
# State Update
# ============================================================

func update_states(delta: float) -> void:
	var entity := get_parent()
	var expired_state_ids: Array[StringName] = []

	# 复制 keys，避免 on_update 中增删状态导致迭代问题。
	var state_ids := active_states.keys()

	for state_id in state_ids:
		if not active_states.has(state_id):
			continue

		var instance: StateInstance = active_states[state_id]

		if instance == null or instance.state == null:
			expired_state_ids.append(state_id)
			continue

		instance.update_time(delta)
		instance.state.on_update(entity, self, instance, delta)

		if instance.is_expired():
			expired_state_ids.append(state_id)

	for state_id in expired_state_ids:
		remove_state(state_id)


# ============================================================
# State Add / Remove
# ============================================================

func add_state(state: EntityState) -> StateInstance:
	if state == null:
		return null

	if state.state_id == &"":
		push_warning("Trying to add EntityState with empty state_id.")
		return null

	# 同 ID 状态已存在：刷新持续时间。
	if active_states.has(state.state_id):
		var existing: StateInstance = active_states[state.state_id]
		if existing != null:
			existing.refresh_duration()
		return existing

	# 互斥组处理。
	if state.exclusive_group != &"":
		var states_to_remove: Array[StringName] = []

		for active_state_id in active_states.keys():
			var instance: StateInstance = active_states[active_state_id]

			if instance == null or instance.state == null:
				continue

			if instance.state.exclusive_group != state.exclusive_group:
				continue

			# 已有更高优先级状态时，拒绝添加新状态。
			if instance.state.priority > state.priority:
				return null

			states_to_remove.append(active_state_id)

		for active_state_id in states_to_remove:
			remove_state(active_state_id)

	var instance := StateInstance.new(state)
	active_states[state.state_id] = instance

	state.on_enter(get_parent(), self, instance)
	state_added.emit(state.state_id)

	return instance


func remove_state(state_id: StringName) -> bool:
	if not active_states.has(state_id):
		return false

	var instance: StateInstance = active_states[state_id]
	active_states.erase(state_id)

	if instance != null and instance.state != null:
		instance.state.on_exit(get_parent(), self, instance)

	state_removed.emit(state_id)

	return true


func clear_states() -> void:
	var state_ids := active_states.keys()

	for state_id in state_ids:
		remove_state(state_id)


func reset_to_initial_states() -> void:
	clear_states()

	for state in initial_states:
		add_state(state)


# ============================================================
# Query
# ============================================================

func has_state(state_id: StringName) -> bool:
	return active_states.has(state_id)


func get_state_instance(state_id: StringName) -> StateInstance:
	if not active_states.has(state_id):
		return null

	return active_states[state_id]


func has_tag(tag: StringName) -> bool:
	for instance in active_states.values():
		if instance == null:
			continue

		if instance.has_tag(tag):
			return true

	return false


func get_states_with_tag(tag: StringName) -> Array[StateInstance]:
	var result: Array[StateInstance] = []

	for instance in active_states.values():
		if instance == null:
			continue

		if instance.has_tag(tag):
			result.append(instance)

	return result


func get_active_states_sorted() -> Array[StateInstance]:
	var result: Array[StateInstance] = []

	for instance in active_states.values():
		if instance != null and instance.state != null:
			result.append(instance)

	result.sort_custom(
		func(a: StateInstance, b: StateInstance) -> bool:
			if a.state.priority == b.state.priority:
				return String(a.state.state_id) < String(b.state.state_id)

			return a.state.priority < b.state.priority
	)

	return result


# ============================================================
# Module Collection
# ============================================================

func get_all_controller_entries() -> Array:
	var result: Array = []

	for instance in get_active_states_sorted():
		if instance.state == null:
			continue

		for controller in instance.state.controller_modules:
			if controller == null:
				continue

			result.append({
				"controller": controller,
				"state_instance": instance,
			})

	result.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			var ca: Controller = a["controller"]
			var cb: Controller = b["controller"]

			if ca.order == cb.order:
				var sa: StateInstance = a["state_instance"]
				var sb: StateInstance = b["state_instance"]

				if sa.state.priority == sb.state.priority:
					return String(sa.state.state_id) < String(sb.state.state_id)

				return sa.state.priority < sb.state.priority

			return ca.order < cb.order
	)

	return result


func get_all_calculator_entries() -> Array:
	var result: Array = []

	for instance in get_active_states_sorted():
		if instance.state == null:
			continue

		for calculator in instance.state.calculator_modules:
			if calculator == null:
				continue

			result.append({
				"calculator": calculator,
				"state_instance": instance,
			})

	result.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			var ca: Calculator = a["calculator"]
			var cb: Calculator = b["calculator"]

			if ca.order == cb.order:
				var sa: StateInstance = a["state_instance"]
				var sb: StateInstance = b["state_instance"]

				if sa.state.priority == sb.state.priority:
					return String(sa.state.state_id) < String(sb.state.state_id)

				return sa.state.priority < sb.state.priority

			return ca.order < cb.order
	)

	return result


func get_all_processor_entries() -> Array:
	var result: Array = []

	for instance in get_active_states_sorted():
		if instance.state == null:
			continue

		for processor in instance.state.processor_modules:
			if processor == null:
				continue

			result.append({
				"processor": processor,
				"state_instance": instance,
			})

	result.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			var pa: Processor = a["processor"]
			var pb: Processor = b["processor"]

			if pa.order == pb.order:
				var sa: StateInstance = a["state_instance"]
				var sb: StateInstance = b["state_instance"]

				if sa.state.priority == sb.state.priority:
					return String(sa.state.state_id) < String(sb.state.state_id)

				return sa.state.priority < sb.state.priority

			return pa.order < pb.order
	)

	return result


func get_all_performer_entries() -> Array:
	var result: Array = []

	for instance in get_active_states_sorted():
		if instance.state == null:
			continue

		for performer in instance.state.performer_modules:
			if performer == null:
				continue

			result.append({
				"performer": performer,
				"state_instance": instance,
			})

	result.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			var pa: Performer = a["performer"]
			var pb: Performer = b["performer"]

			if pa.order == pb.order:
				var sa: StateInstance = a["state_instance"]
				var sb: StateInstance = b["state_instance"]

				if sa.state.priority == sb.state.priority:
					return String(sa.state.state_id) < String(sb.state.state_id)

				return sa.state.priority < sb.state.priority

			return pa.order < pb.order
	)

	return result

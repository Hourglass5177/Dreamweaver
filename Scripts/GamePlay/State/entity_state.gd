class_name EntityState
extends Resource

@export_group("Identity")
@export var state_id: StringName = &""
@export var tags: Array[StringName] = []

@export_group("Lifetime")
# -1 表示永久状态。
@export var duration: float = -1.0

@export_group("Exclusive")
# 同一 exclusive_group 内通常只允许一个状态存在。
# 例如：
# locomotion 组中只允许 normal_locomotion / dead_locomotion / rope_locomotion 之一存在。
@export var exclusive_group: StringName = &""

# 同互斥组中，priority 更高者可以替换更低者。
@export var priority: int = 0

@export_group("Modules")
@export var controller_modules: Array[Controller] = []
@export var calculator_modules: Array[Calculator] = []
@export var processor_modules: Array[Processor] = []
@export var performer_modules: Array[Performer] = []

@export_group("Runtime Data")
# State 自己的运行时数据初始值。
#
# 注意：
# EntityState 是 Resource，可能被多个实体共享。
# 不要在 EntityState 本体中写入运行时数据。
# 每个 StateInstance 会复制一份 runtime_data。
@export var initial_runtime_data: Dictionary = {}


func create_runtime_data() -> Dictionary:
	return initial_runtime_data.duplicate(true)


func on_enter(entity: Node, state_system: StateSystem, instance: StateInstance) -> void:
	pass


func on_exit(entity: Node, state_system: StateSystem, instance: StateInstance) -> void:
	pass


func on_update(entity: Node, state_system: StateSystem, instance: StateInstance, delta: float) -> void:
	pass


func has_tag(tag: StringName) -> bool:
	return tags.has(tag)

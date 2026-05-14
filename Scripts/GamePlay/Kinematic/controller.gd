class_name Controller
extends Resource

@export var controller_id: StringName = &""

# 执行顺序。
# 输入 / AI Controller 可以用负数。
# 普通运动 Controller 用 0 附近。
# 摩擦、阻力、约束后处理可以用正数。
@export var order: int = 0


func apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	_apply(frame, body, segment, state_system, state_instance, delta)


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	pass

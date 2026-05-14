class_name FrictionController
extends Controller

@export var ground_friction_acceleration: float = 2000.0
@export var air_drag: float = 3.0

# false 时只阻尼 x 轴，更接近传统平台跳跃手感。
@export var air_drag_affects_y: bool = false

func _init() -> void:
	controller_id = &"friction"


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	if delta <= 0.0:
		return

	if body.velocity == Vector2.ZERO:
		return

	# 跳跃发生帧跳过摩擦。
	if frame.has_event(&"jumped"):
		return

	if body.is_on_floor():
		_apply_ground_friction(frame, body, segment, delta)
	else:
		_apply_air_drag(frame, body, delta)


func _apply_ground_friction(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	delta: float
) -> void:
	var tangent := segment.get_ground_tangent()
	var tangent_speed := body.velocity.dot(tangent)

	if is_zero_approx(tangent_speed):
		return

	var max_delta_speed := ground_friction_acceleration * delta
	var delta_speed := -signf(tangent_speed) * minf(
		abs(tangent_speed),
		max_delta_speed
	)

	frame.add_impulse(tangent * delta_speed)


func _apply_air_drag(
	frame: ControllerFrame,
	body: CharacterBody2D,
	delta: float
) -> void:
	var drag_velocity := body.velocity

	if not air_drag_affects_y:
		drag_velocity.y = 0.0

	if drag_velocity == Vector2.ZERO:
		return

	var drag_factor := clampf(air_drag * delta, 0.0, 1.0)

	frame.add_impulse(-drag_velocity * drag_factor)

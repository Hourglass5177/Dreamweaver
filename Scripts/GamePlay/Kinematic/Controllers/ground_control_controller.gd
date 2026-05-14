class_name GroundControlController
extends Controller

@export var control_acceleration: float = 5000.0
@export var soft_speed: float = 420.0
@export_range(0.0, 0.99, 0.01) var control_knee: float = 0.75
@export_range(0.0, 1.0, 0.01) var factor_at_limit: float = 0.0

@export var use_floor_tangent: bool = true

func _init() -> void:
	controller_id = &"ground_control"


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	if not body.is_on_floor():
		return

	var axis := Input.get_axis("move_left","move_right")
	if is_zero_approx(axis):
		return

	var input_sign := signf(axis)
	var input_power := absf(axis)

	var input_dir: Vector2

	if use_floor_tangent:
		input_dir = segment.get_ground_tangent() * input_sign
	else:
		input_dir = Vector2.RIGHT * input_sign

	if input_dir == Vector2.ZERO:
		return

	input_dir = input_dir.normalized()

	var same_dir_speed := maxf(body.velocity.dot(input_dir), 0.0)

	var factor := segment.get_soft_control_factor(
		same_dir_speed,
		soft_speed,
		control_knee,
		factor_at_limit
	)

	frame.add_acceleration(
		input_dir
		* control_acceleration
		* segment.inertia_coefficient
		* input_power
		* factor
	)

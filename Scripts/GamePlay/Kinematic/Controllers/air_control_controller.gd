class_name AirControlController
extends Controller

@export var control_acceleration: float = 1200.0
@export var soft_speed: float = 360.0
@export_range(0.0, 0.99, 0.01) var control_knee: float = 0.65
@export_range(0.0, 1.0, 0.01) var factor_at_limit: float = 0.0

@export var allow_vertical_input: bool = true

func _init() -> void:
	controller_id = &"air_control"


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	if body.is_on_floor():
		return

	var input_vector := Vector2(Input.get_axis("move_left","move_right"),Input.get_axis("move_up","move_down"))

	if not allow_vertical_input:
		input_vector.y = 0.0

	var input_power := minf(input_vector.length(), 1.0)

	if input_power <= 0.0:
		return

	var input_dir := input_vector.normalized()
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

class_name JumpController
extends Controller

@export var jump_impulse: float = -700.0

func _init() -> void:
	controller_id = &"jump"
	order = 10


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	if not Input.is_action_just_pressed("move_jump"):
		return

	if not body.is_on_floor():
		return

	var impulse := Vector2(0.0, jump_impulse) * segment.inertia_coefficient

	frame.add_impulse(impulse)

	frame.add_simple_event(
		&"jumped"
	)

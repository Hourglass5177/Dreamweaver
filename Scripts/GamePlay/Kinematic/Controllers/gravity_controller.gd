class_name GravityController
extends Controller

@export var gravity_scale: float = 1.0
@export var applies_on_floor: bool = false

func _init() -> void:
	controller_id = &"gravity"


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	if body.is_on_floor() and not applies_on_floor:
		return

	frame.add_acceleration(body.get_gravity() * gravity_scale)

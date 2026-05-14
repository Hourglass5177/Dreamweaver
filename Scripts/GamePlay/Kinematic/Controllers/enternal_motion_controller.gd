class_name ExternalMotionController
extends Controller

func _init() -> void:
	controller_id = &"external_motion"


func _apply(
	frame: ControllerFrame,
	body: CharacterBody2D,
	segment: KinematicSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	frame.add_acceleration(segment.external_acceleration)
	frame.add_impulse(segment.external_impulse)

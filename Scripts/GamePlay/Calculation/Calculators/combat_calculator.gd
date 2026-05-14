class_name CombatCalculator
extends Calculator

const EVENT_COMBAT_HIT := &"combat_hit"
const EVENT_DAMAGE_TO_SELF := &"damage_to_self"
const EVENT_OUTGOING_HIT := &"outgoing_hit"

@export var hp_default_base_value: float = 100.0

@export var damage_scale: float = 1.0
@export var minimum_damage_speed_delta: float = 1.0

@export var apply_damage_to_self_when_slower: bool = true
@export var damage_changer_order: int = 10000


func _init() -> void:
	calculator_id = &"combat"
	order = 100


func _calculate(
	info: CalculationInfo,
	body: CharacterBody2D,
	segment: CalculationSegment,
	state_system: StateSystem,
	state_instance: StateInstance,
	delta: float
) -> void:
	if info.motion_info == null:
		return

	if info.motion_info.collisions.is_empty():
		return

	var self_speed := info.motion_info.realized_velocity.length()

	for i in range(info.motion_info.collisions.size()):
		var collision_info := info.motion_info.collisions[i]

		if collision_info == null:
			continue

		var collider_speed := collision_info.collider_velocity.length()
		var speed_delta := absf(self_speed - collider_speed)

		if speed_delta < minimum_damage_speed_delta:
			continue

		var damage := speed_delta * damage_scale

		var self_is_faster := self_speed > collider_speed
		var target_entity: Node = null

		if collision_info.collider is Node:
			target_entity = collision_info.collider as Node

		var base_payload := {
			"stage": &"calculation",
			"source_id": calculator_id,
			"source_state_id": _get_state_id(state_instance),
			"source_entity": body,
			"target_entity": target_entity,
			"position": collision_info.position,
			"tags": [&"combat", &"hit"],
			"self_speed": self_speed,
			"collider_speed": collider_speed,
			"speed_delta": speed_delta,
			"damage": damage,
			"collision_index": i,
			"collision_position": collision_info.position,
			"collision_normal": collision_info.normal,
			"closing_speed": collision_info.closing_speed,
			"self_is_faster": self_is_faster,
		}

		info.add_event(GameplayEvent.new(EVENT_COMBAT_HIT, base_payload))

		if self_is_faster:
			var outgoing_payload := base_payload.duplicate(true)
			outgoing_payload["tags"] = [&"combat", &"outgoing_hit"]

			info.add_event(
				GameplayEvent.new(
					EVENT_OUTGOING_HIT,
					outgoing_payload
				)
			)
		else:
			if apply_damage_to_self_when_slower:
				_apply_damage_to_self(
					segment,
					info,
					body,
					state_instance,
					damage,
					i,
					collision_info,
					base_payload
				)


func _apply_damage_to_self(
	segment: CalculationSegment,
	info: CalculationInfo,
	body: CharacterBody2D,
	state_instance: StateInstance,
	damage: float,
	collision_index: int,
	collision_info: MotionCollisionInfo,
	base_payload: Dictionary
) -> void:
	var changer_id := _make_damage_changer_id(info.frame_id, collision_index)

	var changer := ValueChanger.add(
		changer_id,
		-damage,
		damage_changer_order
	)

	segment.add_changer(
		&"hp",
		changer,
		hp_default_base_value
	)

	var value := segment.get_value(&"hp")
	var hp_after := 0.0

	if value != null:
		hp_after = value.final_value

	var payload := base_payload.duplicate(true)
	payload["tags"] = [&"combat", &"damage", &"self_damage"]
	payload["target_entity"] = body
	payload["damage_changer_id"] = changer_id
	payload["hp_after"] = hp_after

	info.add_event(
		GameplayEvent.new(
			EVENT_DAMAGE_TO_SELF,
			payload
		)
	)


func _make_damage_changer_id(frame_id: int, collision_index: int) -> StringName:
	return StringName(
		"damage:"
		+ str(frame_id)
		+ ":"
		+ str(collision_index)
	)


func _get_state_id(state_instance: StateInstance) -> StringName:
	if state_instance == null:
		return &""

	if state_instance.state == null:
		return &""

	return state_instance.state.state_id

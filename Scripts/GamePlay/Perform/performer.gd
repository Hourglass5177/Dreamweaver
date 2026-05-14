class_name Performer
extends Resource

enum TagMatchMode {
	ANY,
	ALL,
}

@export var performer_id: StringName = &""
@export var order: int = 0

@export_group("Event Filter")
@export var accepted_event_ids: Array[StringName] = []
@export var accepted_event_stages: Array[StringName] = []
@export var accepted_tags: Array[StringName] = []
@export var tag_match_mode: TagMatchMode = TagMatchMode.ANY

@export_group("Duplicate Control")
@export var max_events_per_frame: int = 0

@export_group("Audio")
@export var play_audio: bool = false
@export var audio_player_path: NodePath

@export_group("Animation")
@export var play_animation: bool = false
@export var animation_player_path: NodePath
@export var animation_name: StringName = &""
@export var restart_animation: bool = true

@export_group("Method Call")
@export var method_target_path: NodePath
@export var method_name: StringName = &""


func perform(
	info: ProcessInfo,
	body: Node,
	state_system: StateSystem,
	state_instance: StateInstance
) -> void:
	if info == null:
		return

	var performed_count := 0

	for event in info.events:
		if event == null:
			continue

		if not _accepts_event(event):
			continue

		_perform_event(event, info, body)

		performed_count += 1

		if max_events_per_frame > 0 and performed_count >= max_events_per_frame:
			return


func _accepts_event(event: GameplayEvent) -> bool:
	if not accepted_event_ids.is_empty():
		if not accepted_event_ids.has(event.event_id):
			return false

	if not accepted_event_stages.is_empty():
		if not accepted_event_stages.has(event.stage):
			return false

	if not accepted_tags.is_empty():
		if not _accepts_tags(event):
			return false

	return true


func _accepts_tags(event: GameplayEvent) -> bool:
	match tag_match_mode:
		TagMatchMode.ANY:
			for tag in accepted_tags:
				if event.has_tag(tag):
					return true
			return false

		TagMatchMode.ALL:
			for tag in accepted_tags:
				if not event.has_tag(tag):
					return false
			return true

	return true


func _perform_event(event: GameplayEvent, info: ProcessInfo, body: Node) -> void:
	if play_audio:
		_play_audio(body)

	if play_animation:
		_play_animation(body)

	_call_method(event, info, body)


func _play_audio(body: Node) -> void:
	if body == null:
		return

	if audio_player_path == NodePath(""):
		return

	var audio_player := body.get_node_or_null(audio_player_path)

	if audio_player == null:
		return

	if not audio_player.has_method("play"):
		return

	audio_player.call("play")


func _play_animation(body: Node) -> void:
	if body == null:
		return

	if animation_player_path == NodePath(""):
		return

	if animation_name == &"":
		return

	var animation_player := body.get_node_or_null(animation_player_path) as AnimationPlayer

	if animation_player == null:
		return

	if restart_animation:
		animation_player.stop()

	animation_player.play(String(animation_name))


func _call_method(event: GameplayEvent, info: ProcessInfo, body: Node) -> void:
	if body == null:
		return

	if method_target_path == NodePath(""):
		return

	if method_name == &"":
		return

	var target := body.get_node_or_null(method_target_path)

	if target == null:
		return

	if not target.has_method(method_name):
		return

	target.call(method_name, event, info)

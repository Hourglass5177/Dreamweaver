class_name GameplayEvent
extends RefCounted

var id: StringName
var payload: Dictionary

func _init(_id: StringName, _payload: Dictionary):
	id = _id;
	payload = _payload

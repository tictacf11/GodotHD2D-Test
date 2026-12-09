@tool
class_name GameRules
extends Resource

@export_range(1, 100, 1, "or_greater") var max_level := 20:
	set(value):
		max_level = value
		notify_property_list_changed()

@export var starter: Species
@export var starter_level := 1
@export var xp_gain_by_opponent_level := 5
@export var initial_safe_steps := 5

func _validate_property(property: Dictionary) -> void:
	if property.name == "starter_level":
		property.hint = PROPERTY_HINT_RANGE
		property.hint_string = "1,%d,1" % max_level

@tool
class_name TrainerDefinition
extends Resource

const RULES: GameRules = preload("res://data/game_rules.tres")

@export var id := ""
@export var display_name := ""
@export var team_species: Array[Species] = []
@export var team_species_levels: Array[int] = []
@export var challange_dialogue: PackedStringArray
@export var win_dialogue: PackedStringArray
@export var lost_dialogue: PackedStringArray

func _validate_property(property: Dictionary) -> void:
	if property.name == "team_species_levels":
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:1,%d,1" % [TYPE_INT, PROPERTY_HINT_RANGE, RULES.max_level]

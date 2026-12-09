@tool
class_name EncounterTable
extends Resource

const  RULES: GameRules = preload("res://data/game_rules.tres")

@export var species: Array[Species] = []
@export var weights: Array[int] = []

@export var min_level := 1:
	set(value):
		min_level = value
		notify_property_list_changed()

@export var max_level := 3:
	set(value):
		max_level = value
		notify_property_list_changed()

@export_range(0,1) var chance_per_step := 0.15

func roll() -> Creature:
	var total := 0
	for weight in weights: total += weight
	var r := randi_range(1,total)
	for i in species.size():
		r -= weights[i]
		if r <= 0: return Creature.new(species[i], randi_range(min_level, max_level)) 
	push_error("EncounterTable: weights and species don't match")
	return null

func _validate_property(property: Dictionary) -> void:
	if property.name == "min_level":
		property.hint = PROPERTY_HINT_RANGE
		property.hint_string = "1,%d,1" % max_level
	if property.name == "max_level":
		property.hint = PROPERTY_HINT_RANGE
		property.hint_string = "%d,%d,1" % [min_level, RULES.max_level]

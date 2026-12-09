class_name Species
extends Resource

@export var id := ""
@export var display_name := ""
@export var sprite: Texture2D
@export var base_hp := 20
@export var hp_bonus_by_level := 2
@export var xp_by_level_multiplier := 10

static func by_id(species_id: String) -> Species:
	return load("res://data/species/%s.tres" % species_id)

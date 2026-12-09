extends Node

@export var encounterTable: EncounterTable
@export_range(1, 100, 1, "or_greater") var randomEncounters := 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameState.new_game()
	
	for i in randomEncounters:
		var c := encounterTable.roll()
		print("Wild %s: Lv %d, HP %d/%d" % [c.species.display_name, c.level, c.hp, c.max_hp])
	
	var starter := GameState.party[0]
	starter.gain_xp(100)
	print("Starter after 100 XP: ", starter.to_dict(), " max_hp=", starter.max_hp)

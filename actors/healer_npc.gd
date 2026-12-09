class_name HealerNpc
extends Npc

@export var after_heal_dialogue :PackedStringArray = ["Here you go!"]

func interact() -> void:
	await super()
	GameState.heal_party()
	GameState.respawn_position = GameState.player_position
	GameState.save_game()
	await DialogueBox.display_dialogue(after_heal_dialogue)

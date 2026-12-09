extends Node

const STUB_SCENE := "res://ui/battle_stub.tscn"
const WORLD_SCENE := "res://world/city_block.tscn"
const TRAINER_PATH := "res://data/trainers/%s.tres"

var _fade := ColorRect.new()

func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.color = Color(1,1,1,0)
	layer.add_child(_fade)

func start_wild(opponent: Creature) -> void:
	_start({"type": "wild", "opponents": [opponent.to_dict()]})

func start_trainer(trainer: TrainerDefinition) ->void:
	var team := []
	for i in trainer.team_species.size():
		team.append(Creature.new(trainer.team_species[i], trainer.team_species_levels[i]).to_dict())
	_start({"type": "trainer", "trainer_id": trainer.id, "opponents": team})

func  _start(request: Dictionary) -> void:
	request["battle_id"] = "%d-%d" % [int(Time.get_unix_time_from_system()), randi()]
	request["party"] = GameState.party_to_dict()
	GameState.pending_battle = request
	GameState.mode = GameState.Mode.BATTLE
	GameState.save_game()
	_transition_to_scene(STUB_SCENE)

func resume() -> void:
	GameState.mode = GameState.Mode.BATTLE
	_transition_to_scene(STUB_SCENE)

func _finish(result: Dictionary) -> void:
	if result["battle_id"] != GameState.pending_battle.get("battle_id"):
		push_error("Matching result error: battle %s is not the current battle" % result["battle_id"])
		return
	var ended_battle := GameState.pending_battle
	GameState.apply_battle_result(ended_battle, result)
	GameState.pending_battle = {}
	GameState.save_game()
	await _transition_to_scene(WORLD_SCENE)
	if ended_battle["type"] == "trainer" and result["outcome"] != "flee":
		var trainer: TrainerDefinition = load(TRAINER_PATH % ended_battle["trainer_id"])
		await DialogueBox.display_dialogue(trainer.lost_dialogue if result["outcome"] == "win" else trainer.win_dialogue)

func _transition_to_scene(scene_path:String) -> void:
	var tween := create_tween()	
	tween.tween_property(_fade, "color", Color(1, 1, 1, 1), 0.08)
	tween.tween_property(_fade, "color", Color(1, 1, 1, 0), 0.08)
	tween.tween_property(_fade, "color", Color(1, 1, 1, 1), 0.08)
	tween.tween_property(_fade, "color", Color(1, 1, 1, 0), 0.08)
	tween.tween_property(_fade, "color", Color(0, 0, 0, 1), 0.3)
	await tween.finished
	
	get_tree().change_scene_to_file(scene_path)
	create_tween().tween_property(_fade, "color:a", 0.0, 0.3).set_delay(0.15)

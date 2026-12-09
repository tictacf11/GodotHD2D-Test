extends Node

enum Mode {EXPLORE, DIALOGUE, BATTLE, MENU}

const RULES: GameRules = preload("res://data/game_rules.tres")
const SAVE_PATH := "user://save.json"

var mode := Mode.EXPLORE
var started := false
var party: Array[Creature] = []
var pending_battle := {}
var player_position := Vector3.ZERO
var respawn_position := Vector3.ZERO
var safe_steps = 0
var fled_trainer := ""
var _flags := {}

func _ready() -> void:
	load_game()

func new_game(spawn := Vector3.ZERO) -> void:
	party.clear()
	party.append(Creature.new(RULES.starter, RULES.starter_level))
	_flags = {}
	pending_battle = {}
	player_position = spawn
	respawn_position = spawn
	started = true

func heal_party() -> void:
	for creature in party: creature.full_heal()

func party_to_dict() -> Array:
	var dict := []
	for creature in party:
		dict.append(creature.to_dict())
	return dict

func apply_battle_result(request: Dictionary, result: Dictionary) -> void:
	var hp_after: Array = result["party_hp"]
	for i in party.size(): party[i].hp = int(hp_after[i])
	fled_trainer = ""
	match result["outcome"]:
		"win":
			var xp = 0
			for opponent in request["opponents"]: 
				xp += int(opponent["level"]) * RULES.xp_gain_by_opponent_level
			for creature in party: 
				if creature.hp > 0: creature.gain_xp(xp)
			if request["type"] == "trainer": _flags[request["trainer_id"]] = true
		"caught":
			party.append(Creature.from_dict(request["opponents"][0]))
		"loss":
			heal_party()
			player_position = respawn_position
		
		"flee":
			if request["type"] == "trainer":
				fled_trainer = request["trainer_id"]
	mode = Mode.EXPLORE
	safe_steps = RULES.initial_safe_steps

func was_trainer_beaten(trainer_id: String) -> bool:
	return _flags.get(trainer_id, false)

func save_game() ->void:
	var data := {
		"party": party_to_dict(),
		"flags": _flags,
		"pending_battle": pending_battle,
		"player_position": Utils.vec3_to_array(player_position),
		"respawn_position": Utils.vec3_to_array(respawn_position),
		"fled_trainer": fled_trainer
	}
	var file := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	DirAccess.rename_absolute(SAVE_PATH + ".tmp", SAVE_PATH)

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	party.clear()
	for creature in data["party"]: party.append(Creature.from_dict(creature))
	_flags = data["flags"]
	pending_battle = data["pending_battle"]
	player_position = Utils.array_to_vec3(data["player_position"])
	respawn_position = Utils.array_to_vec3(data["respawn_position"])
	fled_trainer = data["fled_trainer"]
	started = true
	return true

func _notification(what: int) -> void:
	if started and (what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST):
		save_game()

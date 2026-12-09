extends Control

@onready var opponent_texture: TextureRect = %Opponent
@onready var info_label: Label = %Info
@onready var win_button: Button = %Win
@onready var lose_button: Button = %Lose
@onready var flee_button: Button = %Flee
@onready var catch_button: Button = %Caught
@onready var random_button: Button = %Random

var _request: Dictionary

func _ready() -> void:
	_request = GameState.pending_battle
	var first: Dictionary = _request["opponents"][0]
	var species := Species.by_id(first["species"])
	opponent_texture.texture = species.sprite
	info_label.text = "%s battle: %s, Lv %d" % [_request["type"], species.display_name, int(first["level"])]
	catch_button.disabled = _request["type"] == "trainer"
	win_button.pressed.connect(_finish.bind("win"))
	lose_button.pressed.connect(_finish.bind("loss"))
	flee_button.pressed.connect(_finish.bind("flee"))
	catch_button.pressed.connect(_finish.bind("caught"))
	random_button.pressed.connect(_random)

func _random() -> void:
	var outcomes := ["win", "win", "win", "loss", "flee"]
	if _request["type"] == "wild": outcomes.append("caught")
	_finish(outcomes.pick_random())

func _finish(outcome: String) -> void:
	var party_hp := []
	for creature in _request["party"]:
		var hp := int(creature["hp"])
		hp = 0 if outcome == "loose" else maxi(1, hp - randi_range(0, int(hp * .5)))
		party_hp.append(hp)
	BattleService._finish({"battle_id": _request["battle_id"], "outcome": outcome, "party_hp": party_hp})

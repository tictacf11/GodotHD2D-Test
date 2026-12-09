extends Area3D

@export var table: EncounterTable

var _player: Player
var _last_position := Vector3.ZERO
var _walked := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entred)
	body_exited.connect(_on_body_exited)

func _on_body_entred(body: Node3D) -> void:
	if body is Player:
		_player = body
		_last_position = body.global_position
		_walked = 0.0

func _on_body_exited(body: Node3D) -> void:
	if body == _player: _player = null

func _physics_process(_delta: float) -> void:
	if _player == null or GameState.mode != GameState.Mode.EXPLORE: return
	_walked += _player.global_position.distance_to(_last_position)
	_last_position = _player.global_position
	if _walked < 1.0: return
	_walked = 0.0
	if GameState.safe_steps > 0: GameState.safe_steps -= 1
	elif randf() < table.chance_per_step: 
		BattleService.start_wild(table.roll())

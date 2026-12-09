extends Node3D

@onready var player: Player = $Player
@onready var camera: FollowCamera = $Camera
@onready var spawn: Node3D = $Spawn


func _ready() -> void:
	if not GameState.started: 
		GameState.new_game(spawn.global_position)
	player.global_position = GameState.player_position
	camera.reposition()
	if not GameState.pending_battle.is_empty():
		BattleService.resume()

class_name Trainer
extends Npc

@export var  data: TrainerDefinition
@export var facing := Vector2.DOWN:
	set(value):
		facing = value
		_facing_3d = Vector3(value.x, 0, value.y)
@export var sight_range := 5.0

@onready var sprite: AnimatedSprite3D = $Model
@onready var sight: RayCast3D = $Sight
@onready var alert: Label3D = $Alert

var _facing_3d := Vector3(facing.x, 0, facing.y)
var _busy := false
var _fled := false
var _seen_since_spawn = false

func _ready() -> void:
	super()
	sight.target_position = _facing_3d * sight_range
	sprite.animation = Utils.vec2_to_direction_name(facing)
	sprite.frame = 1
	_fled = GameState.fled_trainer == data.id

func _physics_process(_delta: float) -> void:
	if _busy or _beaten() or GameState.mode != GameState.Mode.EXPLORE: return
	var is_player_in_sight := sight.is_colliding() and sight.get_collider() is Player
	if _fled:
		_seen_since_spawn = _seen_since_spawn or is_player_in_sight
		_fled = is_player_in_sight or not _seen_since_spawn
		if not _fled: GameState.fled_trainer = "" 
	elif is_player_in_sight:
		_challange()

func interact() -> void:
	if _beaten(): await DialogueBox.display_dialogue(data.lost_dialogue)
	elif not _busy: _challange()

func  _beaten() -> bool: return GameState.was_trainer_beaten(data.id)

func _challange() -> void:
	_busy = true
	
	GameState.mode = GameState.Mode.DIALOGUE
	alert.show()
	await get_tree().create_timer(.6).timeout
	alert.hide()
	
	var steps := (GameState.player_position - global_position).dot(_facing_3d) - 1.0
	if steps >.0:
		sprite.play()
		var tween := create_tween()
		tween.tween_property(self, "global_position", global_position + _facing_3d * steps, steps / 4.0)
		await  tween.finished
		sprite.stop()
		sprite.frame = 1
		
	await DialogueBox.display_dialogue(data.challange_dialogue)
	BattleService.start_trainer(data)

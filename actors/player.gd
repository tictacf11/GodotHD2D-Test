class_name Player
extends CharacterBody3D


@export var speed := 4.0
@export var idle_frame := 1

@onready var sprite: AnimatedSprite3D = $Model
@onready var interact_zone: Area3D = $InteractZone

var facing := Vector2.DOWN

func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	if GameState.mode == GameState.Mode.EXPLORE:
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down", .15)
	
	velocity.x = input.x * speed
	velocity.z = input.y * speed
	velocity.y = 0.0 if is_on_floor() else velocity.y - 20.0 * delta 
	move_and_slide()
	GameState.player_position = global_position
	_animate(input)

func _animate(input: Vector2) -> void:
	if input == Vector2.ZERO:
		sprite.stop()
		sprite.frame = idle_frame
		return
	if abs(input.x) > abs(input.y): facing = Vector2(signf(input.x), 0)
	else: facing = Vector2(0, signf(input.y))
	sprite.play(Utils.vec2_to_direction_name(facing))
	interact_zone.position = Vector3(facing.x * .8, .6, facing.y * .8)

func _unhandled_input(event: InputEvent) -> void:
	if GameState.mode != GameState.Mode.EXPLORE or not event.is_action_pressed("interact"):
		return
	for body in interact_zone.get_overlapping_bodies():
		var npc := body as Npc
		if npc:
			get_viewport().set_input_as_handled()
			npc.interact()
			return

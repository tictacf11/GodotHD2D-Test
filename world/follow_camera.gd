class_name FollowCamera
extends Camera3D

@export var target: Node3D
@export var offset := Vector3(0, 10, 10)
@export var smoothing := 5.0

func reposition() -> void:
	global_position = target.global_position + offset
	look_at(target.global_position)

func _ready() -> void:
	reposition()

func _process(delta: float) -> void:
	global_position = global_position.lerp(target.global_position + offset, 1 - exp(-smoothing * delta))

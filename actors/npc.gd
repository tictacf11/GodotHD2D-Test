class_name Npc
extends CharacterBody3D

@export var dialogue : PackedStringArray = ["Hi!"]
@export var frames: SpriteFrames

func _ready() -> void:
	if(frames):
		$Model.sprite_frames = frames

func interact() -> void:
	await DialogueBox.display_dialogue(dialogue)

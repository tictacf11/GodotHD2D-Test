extends CanvasLayer

signal done

@onready var panel: Control = $Panel
@onready var  text: Label = %Text

@export var _line_animation_speed := 0.04

var _dialogue := PackedStringArray()
var _index := 0
var _line_animation: Tween

func _ready() -> void:
	panel.hide()


func display_dialogue(dialogue: PackedStringArray) -> void:
	_dialogue = dialogue
	_index = 0
	GameState.mode = GameState.Mode.DIALOGUE
	panel.show()
	_show_line()
	await done

func _show_line() -> void:
	text.text = _dialogue[_index]
	text.visible_ratio = 0.0
	_line_animation = create_tween()
	_line_animation.tween_property(text, "visible_ratio", 1.0, _line_animation_speed * text.text.length())

func  _unhandled_input(event: InputEvent) -> void:
	if(panel.visible and event.is_action_pressed("interact")):
		get_viewport().set_input_as_handled()
		_advance()

func _advance() -> void:
	if _line_animation.is_running():
		_line_animation.kill()
		text.visible_ratio = 1.0
	elif _index + 1 < _dialogue.size():
		_index += 1;
		_show_line()
	else:
		panel.hide()
		GameState.mode = GameState.Mode.EXPLORE
		done.emit()

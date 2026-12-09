extends Control

@export var raduis := 90.0

var  _touch = -1
var _center := Vector2.ZERO
var _vector := Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch == -1 and get_global_rect().has_point(event.position):
			_touch = event.index
			_center = event.position
			_set_vector(Vector2.ZERO)
		elif not event.pressed and event.index == _touch:
			_touch = -1
			_set_vector(Vector2.ZERO)
	elif  event is InputEventScreenDrag and event.index == _touch:
		_set_vector(((event.position - _center) / raduis).limit_length(1.0))

func _set_vector(v: Vector2) -> void:
	_vector = v
	_set_action("move_left", -v.x)
	_set_action("move_right", v.x)
	_set_action("move_up", -v.y)
	_set_action("move_down", v.y)
	queue_redraw()

func _set_action(action: StringName, strength: float) -> void:
	if strength > 0.0: Input.action_press(action, strength)
	else: Input.action_release(action)

func _draw() -> void:
	if _touch == -1: return
	var c= _center - global_position
	draw_circle(c, raduis, Color(1, 1, 1, .15))
	draw_circle(c + _vector * raduis, raduis * .4, Color(1, 1, 1, .5))

# For when scene change while the joystick is in use
func _exit_tree() -> void:
	_set_vector(Vector2.ZERO)

extends PanelContainer

const ROW_SCENE := preload("res://ui/party_row.tscn")

@onready var list: VBoxContainer = %List

func _ready() -> void:
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if not  event.is_action_pressed("menu"): return
	if visible:
		hide()
		GameState.mode = GameState.Mode.EXPLORE
	elif GameState.mode == GameState.Mode.EXPLORE:
		_fill()
		show()
		GameState.mode = GameState.Mode.MENU
	get_viewport().set_input_as_handled()

func _fill() -> void:
	for row in list.get_children(): row.queue_free()
	for creature in GameState.party:
		var row: PartyRow = ROW_SCENE.instantiate()
		list.add_child(row)
		row.show_creature(creature)

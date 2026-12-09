class_name PartyRow
extends HBoxContainer

@onready var icon:TextureRect = $Icon
@onready var info: Label = $Info
@onready var hp_bar: ProgressBar = $HpBar

func show_creature(creature: Creature) -> void:
	icon.texture = creature.species.sprite
	var xp_text := "XP MAX" if creature.is_max_level() else "%d/%d" % [creature.xp, creature.xp_to_next_level]
	info.text = "%s Lv %d  HP %d/%d  XP %s" % [
		creature.species.display_name, creature.level, 
		creature.hp, creature.max_hp,
		xp_text
	]
	hp_bar.max_value = creature.max_hp
	hp_bar.value = creature.hp

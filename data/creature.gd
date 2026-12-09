class_name Creature
extends RefCounted

const  RULES: GameRules = preload("res://data/game_rules.tres")

var species: Species
var level: int:
	set(value):
		assert(value > 0 and value <= RULES.max_level, 
		"%s Level needs to be between 1 and %d. %d is out of range" % [species.id, RULES.max_level, value])
		level = value
		_xp_to_next_level = calc_xp_to_next_level()
		_max_hp = calc_max_hp()

var xp := 0
var hp : int

var _xp_to_next_level : int
var xp_to_next_level : int:
	get: return _xp_to_next_level
	set(_value): push_error("xp_to_next_level is read-only")

var _max_hp: int
var max_hp: int:
	get: return _max_hp
	set(_value): push_error("max_hp is read-only")


func _init(sp: Species, lvl: int):
	species = sp
	level = lvl
	hp = max_hp

func is_max_level() -> bool:
	return level >= RULES.max_level

func calc_max_hp() -> int:
	return species.base_hp + species.hp_bonus_by_level * (level - 1)

func calc_xp_to_next_level() -> int:
	var target_lvl := (level - 1) if is_max_level() else level
	return species.xp_by_level_multiplier * target_lvl

func gain_xp(amount: int) -> void:
	if is_max_level(): return
	xp += amount
	while xp >= xp_to_next_level:
		level_up()
		if is_max_level(): break

func level_up() -> void:
	var xp_to_current := xp_to_next_level
	level += 1
	if is_max_level(): xp = xp_to_next_level
	else: xp -= xp_to_current
	hp = max_hp

func full_heal() -> void:
	hp = max_hp

func to_dict() -> Dictionary:
	return {"species": species.id, "level": level, "xp": xp, "hp": hp}

static func from_dict(d: Dictionary) -> Creature:
	var c := Creature.new(Species.by_id(d["species"]), int(d["level"]))
	c.xp = int(d["xp"])
	c.hp = int(d["hp"])
	return c

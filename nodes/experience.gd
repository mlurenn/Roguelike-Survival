class_name Experience
extends Node

signal leveled_up
signal experience_gained(current, required)

@export var base_xp_required = 100
@export var required_xp_factor = 1.2

var experience = 0
var experience_level = 1
var experience_required
var xp_multiplier = 1
var pending_upgrades = 0

func _ready() -> void:
	experience_required = get_required_xp(experience_level)

# Adds XP and levels up as many times needed.
func gain_xp(amount) -> void:
	experience += amount * xp_multiplier
	
	while experience >= experience_required:
		experience -= experience_required
		level_up()
	
	experience_gained.emit(experience, experience_required)
	
	if pending_upgrades > 0:
		leveled_up.emit()

# Updates player level and required XP for the next level
func  level_up() -> void:
	experience_level += 1
	experience_required = get_required_xp(experience_level)
	pending_upgrades += 1

# Returns requirdes xp for the current level
func get_required_xp(level: int) -> int:
	return int(base_xp_required * pow(required_xp_factor, level - 1))

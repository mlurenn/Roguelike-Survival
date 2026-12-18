class_name Health
extends Node

signal health_changed(current, maximum)
signal died

@export var max_health = 100.0

var current_health: float
var is_alive = true

func _ready() -> void:
	current_health = max_health

func take_damage(amount: float) -> void:
	if not is_alive:
		return
	
	current_health -= amount
	current_health = maxf(0, current_health) # Sets current_health to 0 if it reaches negative numbers
	health_changed.emit(current_health, max_health)
	
	if current_health <= 0:
		is_alive = false
		died.emit()

# Increases max health and adds the difference between current and max health to current health
func increase_max_health(new_max: float) -> void:
	var difference = new_max - max_health
	max_health = new_max
	current_health += difference
	health_changed.emit(current_health, max_health)

# Restore health
func restore_health(amount: float) -> void:
	if not is_alive:
		return
	
	current_health = minf(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)

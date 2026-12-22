extends Area2D

signal attacked

@export var damage = 10.0
@export var attack_range = 40.0
@export var hit_delay = 0.58

func _ready() -> void:
	$AttackRange.shape.radius = attack_range


func _on_attack_timer_timeout() -> void:
	if not $"../Health".is_alive:
		return
	if get_overlapping_bodies().is_empty():
		return

	attacked.emit()  # Start player's "hurt" animation 
	await get_tree().create_timer(hit_delay).timeout

	if not $"../Health".is_alive:
		return

	for body in get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(damage)

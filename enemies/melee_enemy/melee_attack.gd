extends Area2D


@export var damage = 10.0
@export var attack_range = 40.0

func _ready() -> void:
	$AttackRange.shape.radius = attack_range


func _on_attack_timer_timeout() -> void:
	for body in get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(damage)

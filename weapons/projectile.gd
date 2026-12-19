extends Area2D

const MAX_RANGE = 1000

@export var speed = 600.0
@export var damage = 5

var direction = Vector2.RIGHT
var range_traveled = 0.0
var piercing: int = 1

func _physics_process(delta: float) -> void:
	# Move in the set direction
	var movement = direction * speed * delta
	position += movement
	delete_if_too_far(movement)

# Delete if it goes too far
func delete_if_too_far(movement):
	range_traveled += movement.length()
	if range_traveled > MAX_RANGE:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	
	# 'body' can only be an enemy, because the projectile only masks Layer 2 (Enemy)
	
	# Calls func take_damage() for the hit enemy and deals 'damage' amount of damage
	if body.has_method("take_damage"):
		body.take_damage(damage)
		piercing -= 1
	else:
		body.queue_free()
	
	if piercing <= 0:
		queue_free()

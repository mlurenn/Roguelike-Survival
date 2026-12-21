extends Node2D

signal fired

@export var projectile_scene: PackedScene
@export var projectile_speed = 600.0
@export var projectile_damage = 5
@export var spread_angle = 10.0 # Degrees betwenn each projectile

@onready var range_finder: Area2D = $RangeFinder

var projectiles: int = 1
var piercing: int = 1

func _on_timer_timeout() -> void:
	var enemies_in_range = get_enemies_in_range()
	var target = find_closest_enemy(enemies_in_range)
	if target:
		shoot(target)

# Find all enemies in range of the player
func get_enemies_in_range() -> Array[Node2D]:
	return range_finder.get_overlapping_bodies()

# Find the closest enemy in a list of enemies
func find_closest_enemy(enemies: Array[Node2D]) -> Node2D:
	var target_enemy = null
	var shortest_distance = INF # Start with 'infinite' distance
	
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		
		if distance < shortest_distance:
			shortest_distance = distance
			target_enemy = enemy
	return target_enemy

func shoot(target: Enemy) -> void:
	var aim_point = target.get_node("HitPoint").global_position
	var base_direction = global_position.direction_to(aim_point)
	for i in projectiles:
		# Centers the fan on the target: 3 shots give -1, 0, +1
		# Rotates the direction by -spread_angle, 0, +spread_angle
		var step = i - (projectiles - 1) / 2.0
		var direction = base_direction.rotated(deg_to_rad(step * spread_angle))
		
		var new_projectile = projectile_scene.instantiate()
		
		# Set the projectiles position to the weapons position (global_position)
		new_projectile.global_position = global_position
		
		new_projectile.direction = direction
		
		# Set the projectiles speed, damage and piercing
		new_projectile.speed = projectile_speed
		new_projectile.damage = projectile_damage
		new_projectile.piercing = piercing
		
		# Rotate projectile visually to face target
		new_projectile.rotation = direction.angle()
		
		# Add projectile to the MAIN world, not the weapon
		get_tree().current_scene.add_child(new_projectile)
		
		fired.emit()

func increase_range(factor: float) -> void:
	var shape = $RangeFinder/CollisionShape2D.shape
	shape.radius = roundf(shape.radius * factor)

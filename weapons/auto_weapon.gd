extends Node2D


@export var projectile_scene: PackedScene
@export var projectile_speed = 600.0
@export var projectile_damage = 5

@onready var range_finder: Area2D = $RangeFinder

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
	var new_projectile = projectile_scene.instantiate()
	
	# Set starting position to the weapons's position (global_position)
	new_projectile.global_position = global_position
	
	# Calculate direction to target
	var aim_point = target.get_node("HitPoint").global_position
	var new_direction = global_position.direction_to(aim_point)
	new_projectile.direction = new_direction
	
	# Set the projectiles speed and damage
	new_projectile.speed = projectile_speed
	new_projectile.damage = projectile_damage
	
	# Rotate projectile visually to face target
	new_projectile.look_at(aim_point)
	
	# Add projectile to the MAIN world, not the weapon
	get_tree().current_scene.add_child(new_projectile)

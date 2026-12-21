class_name Enemy
extends CharacterBody2D

const REMOVE_DISTANCE = 2000

@export var speed = 300.0
@export var stop_distance = 20.0
@export var player_reference: CharacterBody2D
@export var loot_scene: PackedScene


func _ready() -> void:
	$Health.died.connect(die)

func _physics_process(_delta: float) -> void:
	if player_reference:
		delete_if_too_far()
		move()
		update_animation()
		update_sprite()
		
		move_and_slide()

# Handles movement
func move() -> void:
	# Calculate direction to player
	var target_position = player_reference.global_position
	var direction = global_position.direction_to(target_position)
	
	# Move towards player
	velocity = direction * speed
	
	if global_position.distance_to(target_position) < stop_distance:
		velocity = Vector2.ZERO

# Handles animation player
func update_animation() -> void:
	if velocity != Vector2.ZERO:
		$AnimationPlayer.play("run")
	else:
		$AnimationPlayer.stop()

# Handles sprite flipping
func update_sprite() -> void:
	if global_position.x > player_reference.global_position.x:
		$Sprite2D.flip_h = true
	else:
		$Sprite2D.flip_h = false

# Deletes enemy if too far from player
func delete_if_too_far() -> void:
	if global_position.distance_to(player_reference.global_position) > REMOVE_DISTANCE:
		queue_free()

# Take damage by calling Health's take_damage() method
func take_damage(amount: float) -> void:
	$Health.take_damage(amount)
	

# Spawn an experience point and remove enemy
func die() -> void:
	var new_xp = loot_scene.instantiate()
	new_xp.global_position = global_position
	get_tree().current_scene.call_deferred("add_child", new_xp) # Adds the xp point after the frame has ended (prevents crashes)
	
	queue_free()

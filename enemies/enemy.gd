class_name Enemy
extends CharacterBody2D

const REMOVE_DISTANCE = 2000
const ARRIVAL_DISTANCE = 20.0
const OFFSET_RANGE = 100

@export var speed = 300.0
@export var stop_distance = 40.0
@export var player_reference: CharacterBody2D
@export var loot_scene: PackedScene

var offset: Vector2

func _ready() -> void:
	generate_offset()
	$Health.died.connect(die)

func _physics_process(_delta: float) -> void:
	if player_reference:
		delete_if_too_far()
		move()
		update_animation()
		update_sprite()
		
		move_and_slide()

func generate_offset():
	var x_offset = randf_range(-OFFSET_RANGE, OFFSET_RANGE)
	var y_offset = randf_range(-OFFSET_RANGE, OFFSET_RANGE)
	offset = Vector2(x_offset, y_offset)

# Handles movement
func move():
	# Calculate direction to player with the added offset
	var target_position  = player_reference.global_position + offset
	var player_direction = global_position.direction_to(target_position)
	
	# Move towards player with the offset
	velocity = player_direction * speed
	
	if global_position.distance_to(target_position) < ARRIVAL_DISTANCE:
		generate_offset()
		velocity = Vector2.ZERO
	
	# Too close to the player: stop, keep the same target position
	if global_position.distance_to(player_reference.global_position) < stop_distance:
		velocity = Vector2.ZERO

# Handles animation player
func update_animation():
	if velocity != Vector2.ZERO:
		$AnimationPlayer.play("run")
	else:
		$AnimationPlayer.stop()

# Handles sprite flipping
func update_sprite():
	if global_position.x > player_reference.global_position.x:
		$Sprite2D.flip_h = true
	else:
		$Sprite2D.flip_h = false

# Deletes enemy if too far from player
func delete_if_too_far():
	if global_position.distance_to(player_reference.global_position) > REMOVE_DISTANCE:
		queue_free()

# Take damage by calling Health's take_damage() method
func take_damage(amount):
	$Health.take_damage(amount)

# Spawn an experience point and remove enemy
func die():
	var new_xp = loot_scene.instantiate()
	new_xp.global_position = global_position
	get_tree().current_scene.call_deferred("add_child", new_xp) # Adds the xp point after the frame has ended (prevents crashes)
	
	queue_free()

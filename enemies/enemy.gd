class_name Enemy
extends CharacterBody2D

const REMOVE_DISTANCE = 2000

@export var speed = 300.0
@export var stop_distance = 20.0
@export var player_reference: CharacterBody2D
@export var loot_scene: PackedScene

@onready var _animated_sprite = $AnimatedSprite2D

var is_busy = false

func _ready() -> void:
	$Health.died.connect(die)	
	_animated_sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(_delta: float) -> void:
	if player_reference:
		if not $Health.is_alive:
			velocity = Vector2.ZERO
			return
		delete_if_too_far()
		move()
		update_animation()
		flip_sprite()
		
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
	if is_busy:
		return
	
	if velocity != Vector2.ZERO:
		_animated_sprite.play("run")
	else:
		_animated_sprite.play("idle")

# Handles sprite flipping
func flip_sprite() -> void:
	if global_position.x > player_reference.global_position.x:
		_animated_sprite.flip_h = true
	else:
		_animated_sprite.flip_h = false

# Deletes enemy if too far from player
func delete_if_too_far() -> void:
	if global_position.distance_to(player_reference.global_position) > REMOVE_DISTANCE:
		queue_free()

# Take damage by calling Health's take_damage() method
func take_damage(amount: float) -> void:
	$Health.take_damage(amount)
	if not $Health.is_alive:
		return
	if is_busy and _animated_sprite.animation == "attack":
		return
	is_busy = true
	_animated_sprite.play("hurt")

# Spawn an experience point and remove enemy
func die() -> void:
	var new_xp = loot_scene.instantiate()
	new_xp.global_position = global_position
	get_tree().current_scene.call_deferred("add_child", new_xp) # Adds the xp point after the frame has ended (prevents crashes)
	
	is_busy = true
	_animated_sprite.play("die")
	await  _animated_sprite.animation_finished
	queue_free()

func play_attack() -> void:
	if not $Health.is_alive:
		return
	is_busy = true
	_animated_sprite.play("attack")

func _on_animation_finished() -> void:
	if _animated_sprite.animation in ["hurt", "attack"]:
		is_busy = false

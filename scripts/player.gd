extends CharacterBody2D


@export var speed = 300.0


func _physics_process(_delta: float) -> void:
	# Get input direction
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	# Apply velocity
	velocity = direction * speed
	
	# Handle animation player
	if velocity.x != 0 or velocity.y != 0:
		$AnimationPlayer.play("run")
	else:
		$AnimationPlayer.play("idle")
	
	# Handle sprite flipping
	if velocity.x > 0:
		$Sprite2D.flip_h = false
	elif velocity.x < 0:
		$Sprite2D.flip_h = true
	
	# Handles the character
	move_and_slide()

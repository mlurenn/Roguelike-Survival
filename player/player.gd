extends CharacterBody2D


# Signals let the UI know things change
signal experience_gained(current, required)
signal leveled_up

@export var speed = 300.0
@export var health = 100.0

var experience = 0
var experience_level = 1
var experience_required = 100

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

func gain_xp(amount):
	experience += amount
	
	while experience >= experience_required:
		experience -= experience_required
		level_up()
	
	experience_gained.emit(experience, experience_required)

func  level_up():
	experience_level += 1
	experience_required += 50 # Makes next level harder (UPDATE THIS)
	
	# Emit signal so UI can update
	leveled_up.emit()
	
	# Pause game
	print("Leveled up! New level: " + str(experience_level))

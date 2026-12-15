extends CharacterBody2D


# Signals let the UI know things change
signal experience_gained(current, required)
signal leveled_up

@export var speed = 300.0
@export var health = 100.0
@export var base_xp_required = 100
@export var required_xp_factor = 1.2

var experience = 0
var experience_level = 1
var experience_required
var times_leveled = 0

func _ready() -> void:
	experience_required = get_required_xp(experience_level)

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
		times_leveled += 1
		level_up()
	
	experience_gained.emit(experience, experience_required)

func  level_up():
	experience_level += 1
	experience_required = get_required_xp(experience_level)
	
	# Pause game
	get_tree().paused = true
	
	# Show UI
	# TODO: Flera level ups på en gång ger bara ett val. Räkna väntande val och pausa tills alla är gjorda.
	leveled_up.emit()

func get_required_xp(level: int) -> int:
	return int(base_xp_required * pow(required_xp_factor, level - 1))

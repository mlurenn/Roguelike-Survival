extends CharacterBody2D


# Signals let the UI know things change
signal experience_gained(current, required)
signal leveled_up
signal died

@export var speed = 300.0
@export var base_xp_required = 100
@export var required_xp_factor = 1.2

var experience = 0
var experience_level = 1
var experience_required

func _ready() -> void:
	experience_required = get_required_xp(experience_level)
	$Health.died.connect(die)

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

func gain_xp(amount) -> void:
	experience += amount
	
	while experience >= experience_required:
		experience -= experience_required
		level_up()
	
	experience_gained.emit(experience, experience_required)

func  level_up() -> void:
	experience_level += 1
	experience_required = get_required_xp(experience_level)
	
	pause_game()
	leveled_up.emit() # Show level up UI

func get_required_xp(level: int) -> int:
	return int(base_xp_required * pow(required_xp_factor, level - 1))

# Take damage by calling Health's take_damage() method
func take_damage(amount) -> void:
	print(str(amount) + " damage taken")
	$Health.take_damage(amount)

# Pause the game and show game over screen
func die()-> void:
	pause_game()
	died.emit()

# Pause game
func pause_game() -> void:
	get_tree().paused = true

# Apply stat upgrade to player
func apply_upgrade(upgrade: Upgrade) -> void:
	
	var amount = 1 + upgrade.amount / 100 # Turns amount into percentage upgrade
										  # upgrade.amount = 15  ==>  amount = 1.15
	match upgrade.stat:
		Upgrade.Stat.MOV_SPEED:
			speed *= amount
		Upgrade.Stat.MAX_HEALTH:
			$Health.increase_max_health(roundf($Health.max_health * amount))
		Upgrade.Stat.WPN_DAMAGE:
			$AutoWeapon.projectile_damage = roundf($AutoWeapon.projectile_damage * amount)

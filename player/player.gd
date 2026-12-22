extends CharacterBody2D

signal died

@export var speed = 300.0

@onready var _animated_sprite = $AnimatedSprite2D

var flash_tween: Tween
var is_busy = false

func _ready() -> void:
	$Health.died.connect(die)
	$AutoWeapon.fired.connect(_on_weapon_fired)
	$Experience.leveled_up.connect(pause_game)
	
	_animated_sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(_delta: float) -> void:
	# Get input direction
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	# Apply velocity
	velocity = direction * speed
	
	# Handle animation player
	if not is_busy:
		if velocity.x != 0 or velocity.y != 0:
			_animated_sprite.play("run")
		else:
			_animated_sprite.play("idle")
	
	# Handle sprite flipping
	if velocity.x > 0:
		_animated_sprite.flip_h = false
	elif velocity.x < 0:
		_animated_sprite.flip_h = true
	
	# Handles the character
	move_and_slide()

func gain_xp(amount) -> void:
	$Experience.gain_xp(amount)

# Take damage by calling Health's take_damage() method
func take_damage(amount) -> void:
	$Health.take_damage(amount)
	$Camera2D.shake()
	is_busy = true
	_animated_sprite.play("hurt")

# Pause the game and show game over screen
func die()-> void:
	pause_game()
	died.emit()

# Pause game
func pause_game() -> void:
	get_tree().paused = true

# Applies stat upgrade to player
func apply_upgrade(upgrade: Upgrade) -> void:	
	var amount = 1 + upgrade.amount / 100 # Turns amount into percentage upgrade
										  # upgrade.amount = 15  ==>  amount = 1.15
	match upgrade.stat:
		Upgrade.Stat.MOV_SPEED:
			speed *= amount
		Upgrade.Stat.MAX_HEALTH:
			$Health.increase_max_health(roundf($Health.max_health * amount))
		Upgrade.Stat.WEAPON_DAMAGE:
			$AutoWeapon.projectile_damage = roundf($AutoWeapon.projectile_damage * amount)
		Upgrade.Stat.PICKUP_RANGE:
			$PickupArea/CollisionShape2D.shape.radius = roundf($PickupArea/CollisionShape2D.shape.radius * amount)
		Upgrade.Stat.RESTORE_HEALTH:
			$Health.restore_health($Health.max_health * upgrade.amount / 100)
		Upgrade.Stat.PROJECTILE_SPEED:
			$AutoWeapon.projectile_speed *= amount
		Upgrade.Stat.XP_GAIN:
			$Experience.xp_multiplier *= amount
		Upgrade.Stat.PROJECTILE_AMOUNT:
			$AutoWeapon.projectiles += int(upgrade.amount)
		Upgrade.Stat.ATTACK_SPEED:
			$AutoWeapon/Timer.wait_time -= upgrade.amount
		Upgrade.Stat.ATTACK_RANGE:
			$AutoWeapon.increase_range(amount)
		Upgrade.Stat.PROJECTILE_PIERCING:
			$AutoWeapon.piercing += int(upgrade.amount)

func _on_pickup_area_area_entered(area: Area2D) -> void:
	if area.has_method("attract"):
		area.attract(self)

func _on_animation_finished() -> void:
	if _animated_sprite.animation in ["hurt", "shoot"]:
		is_busy = false

func _on_weapon_fired() -> void:
	if is_busy and _animated_sprite.animation == "hurt":
		return
	is_busy = true
	_animated_sprite.play("shoot")

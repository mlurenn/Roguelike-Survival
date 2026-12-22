extends Area2D


@export var xp_amount = 10
@export var fly_speed = 400.0

var target: Node2D = null

func _ready() -> void:
	$AnimatedSprite2D.play("default")

func attract(to: Node2D) -> void:
	target = to

func _physics_process(delta: float) -> void:
	if target:
		global_position = global_position.move_toward(target.global_position, fly_speed * delta)

# Give the player XP if they enter the XPs collision box
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("gain_xp"):
		print("XP gained: " + str(xp_amount))
		body.gain_xp(xp_amount)
		queue_free()

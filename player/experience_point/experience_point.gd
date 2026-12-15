extends Area2D


@export var xp_amount = 10

# Give the player XP if they enter this
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("gain_xp"):
		print("XP gained: " + str(xp_amount))
		body.gain_xp(xp_amount)
		queue_free()

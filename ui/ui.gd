extends CanvasLayer


@export var player: CharacterBody2D

@onready var xp_bar = $XpBar


func _ready() -> void:
	# Initialize XP bar
	xp_bar.value = 0
	xp_bar.max_value = 100
	
	if player:
		player.experience_gained.connect(_on_experience_gained)
		player.leveled_up.connect(_on_level_up)

# Changes values for the XP bar
func _on_experience_gained(current, max_xp):
	xp_bar.value = current
	xp_bar.max_value = max_xp
	$XpBar/Label.text = "XP: %d/%d" % [current, max_xp]

# Show level up window
func _on_level_up():
	$LevelUpPanel.visible = true

# Hide level up window and unpause game
func _resume_game():
	$LevelUpPanel.visible = false
	get_tree().paused = false


func _on_powerup_btn_1_pressed() -> void:
	_resume_game()


func _on_powerup_btn_2_pressed() -> void:
	_resume_game()


func _on_powerup_btn_3_pressed() -> void:
	_resume_game()

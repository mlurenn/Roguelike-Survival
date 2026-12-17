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
		player.died.connect(_on_death)

# Changes values for the XP bar
func _on_experience_gained(current, max_xp) -> void:
	xp_bar.value = current
	xp_bar.max_value = max_xp
	$XpBar/Label.text = "XP: %d/%d" % [current, max_xp]

# Show level up window
func _on_level_up() -> void:
	$LevelUpPanel.visible = true

# Hide level up window
func _resume_game() -> void:
	$LevelUpPanel.visible = false
	if $GameOverPanel.visible:
		return
	get_tree().paused = false

func _on_powerup_btn_1_pressed() -> void:
	_resume_game()

func _on_powerup_btn_2_pressed() -> void:
	_resume_game()

func _on_powerup_btn_3_pressed() -> void:
	_resume_game()

# Shows 'GAME OVER panel'
func _on_death() -> void:
	$GameOverPanel.visible = true

# Reloads the main scene (Restarts game)
func _on_restart_btn_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

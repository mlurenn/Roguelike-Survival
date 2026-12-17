extends CanvasLayer

@export var player: CharacterBody2D

@onready var xp_bar = $XpBar
@onready var health_bar = $HealthBar


func _ready() -> void:
	
	if player:
		xp_bar.value = 0
		xp_bar.max_value = player.base_xp_required
		_on_experience_gained(xp_bar.value, xp_bar.max_value)
		
		player.experience_gained.connect(_on_experience_gained)
		player.leveled_up.connect(_on_level_up)
		
		player.died.connect(_on_death)
		
		var health: Health = player.get_node("Health")
		health_bar.max_value = health.max_health
		health_bar.value = health.max_health
		health.health_changed.connect(_on_health_changed)

# Changes values for the XP bar
func _on_experience_gained(current, max_xp) -> void:
	xp_bar.value = current
	xp_bar.max_value = max_xp
	$XpBar/Label.text = "XP: %d/%d" % [current, max_xp]

# Show level up window
func _on_level_up() -> void:
	$LevelUpPanel.visible = true

# Hide level up window and unpause game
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

func _on_health_changed(current, maximum) -> void:
	health_bar.max_value = maximum
	health_bar.value = current

extends CanvasLayer

@export var player: CharacterBody2D
@export var available_upgrades: Array[Upgrade]

@onready var xp_bar = $XpBar
@onready var health_bar = $HealthBar
@onready var health_label = $HealthBar/Label
@onready var powerups_container = $LevelUpPanel/LevelUpContainer/PowerupsContainer

var upgrade_buttons: Array[Button]
var offered_upgrades: Array[Upgrade]
var experience: Experience

func _ready() -> void:
	if player:
		experience = player.get_node("Experience")
		xp_bar.value = 0
		xp_bar.max_value = experience.base_xp_required
		_on_experience_gained(xp_bar.value, xp_bar.max_value)
		
		experience.experience_gained.connect(_on_experience_gained)
		experience.leveled_up.connect(_on_level_up)
		
		player.died.connect(_on_death)
		
		var health: Health = player.get_node("Health")
		health_bar.max_value = health.max_health
		health_bar.value = health.max_health
		update_health_bar(health.max_health, health.max_health)
		health.health_changed.connect(_on_health_changed)
	
	for child in powerups_container.get_children():
		upgrade_buttons.append(child)
	
	# Binds each upgrade button to _on_upgrade_chosen
	for i in upgrade_buttons.size():
		upgrade_buttons[i].pressed.connect(_on_upgrade_chosen.bind(i))

# Changes values for the XP bar
func _on_experience_gained(current, max_xp) -> void:
	xp_bar.value = current
	xp_bar.max_value = max_xp
	$XpBar/Label.text = "XP: %d/%d" % [current, max_xp]

# Show level up window
func _on_level_up() -> void:
	offered_upgrades.clear()
	$LevelUpPanel.visible = true
	for i in upgrade_buttons.size():
		offer_random_upgrade()
		if i < offered_upgrades.size():
			upgrade_buttons[i].text = offered_upgrades[i].display_name + "\n" + offered_upgrades[i].description
			upgrade_buttons[i].visible = true
		else:
			upgrade_buttons[i].visible = false

# Hide level up window and unpause game
func _resume_game() -> void:
	$LevelUpPanel.visible = false
	if $GameOverPanel.visible:
		return
	get_tree().paused = false

# Shows 'GAME OVER panel'
func _on_death() -> void:
	$GameOverPanel.visible = true

# Reloads the main scene (Restarts game)
func _on_restart_btn_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

# Updates values for the health bar
func _on_health_changed(current, maximum) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	update_health_bar(current, maximum)

func update_health_bar(current, maximum) -> void:
	health_label.text = "HP: %d / %d" % [current, maximum]

# Picks and offers a random upgrade from the available 
# upgrades, does not pick an already offered upgrade
func offer_random_upgrade() -> void:
	var choices = available_upgrades.filter(func(u): return u not in offered_upgrades)
	if choices.is_empty():
		return
	var upgrade = choices.pick_random()
	offered_upgrades.append(upgrade)

# Applies an offered upgrade to the player 
func _on_upgrade_chosen(index: int) -> void:
	player.apply_upgrade(offered_upgrades[index])
	experience.pending_upgrades -= 1
	
	if experience.pending_upgrades > 0:
		_on_level_up()
	else:
		_resume_game()

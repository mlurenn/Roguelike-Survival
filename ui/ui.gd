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

func _on_level_up():
	$LevelUpPanel.visible = true
	

extends Node2D

@onready var player = $Player
@onready var experience = $Player/Experience
@onready var ui = $HUD

func _ready() -> void:
	player.died.connect(pause_game)
	experience.leveled_up.connect(pause_game)
	ui.restart_request.connect(restart_game)
	ui.upgrades_done.connect(resume_game)

func pause_game() -> void:
	get_tree().paused = true

func resume_game() -> void:
	get_tree().paused = false

func restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

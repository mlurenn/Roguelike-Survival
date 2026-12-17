extends Camera2D

@export var intensity = 4.0   # Camera movement in pixels
@export var duration = 0.25   # Seconds

var time_left = 0.0

# Shakes the camera. Calling it again while shaking restarts the timer
func shake() -> void:
	var already_shaking = time_left > 0
	time_left = duration
	
	if already_shaking:
		return
	
	while time_left > 0:
		offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		time_left -= get_process_delta_time()
		await get_tree().process_frame
	
	offset = Vector2.ZERO

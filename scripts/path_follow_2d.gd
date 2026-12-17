extends PathFollow2D

@export var move_speed: float = 300

func _physics_process(delta: float) -> void:
	# Move the PathFollow2D forward along the curve
	progress += move_speed * delta
	
	# If it reaches the end of the path, delete the enemy
	if progress_ratio >= 1.0:
		queue_free()

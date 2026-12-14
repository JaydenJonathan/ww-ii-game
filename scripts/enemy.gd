extends CharacterBody2D

var speed = 150.0 # How fast the enemy walks

func _physics_process(delta: float) -> void:
	# Get the PathFollow2D parent that the spawner created
	var parent = get_parent()
	
	# Tell the parent to move forward along the path
	if parent is PathFollow2D:
		parent.progress += speed * delta
		
		# If it reaches the end of the line, delete it
		if parent.progress_ratio >= 1.0:
			parent.queue_free()

# Your collision logic:
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group('boelete'):
		# When the enemy dies, we must delete the parent so the empty car disappears
		get_parent().queue_free() 
		body.queue_free()

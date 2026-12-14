extends CharacterBody2D

var speed = 600.0 # Make it faster!

func _physics_process(delta: float) -> void:
	# Calculate direction based on the bullet's current rotation
	var direction = Vector2.RIGHT.rotated(rotation)
	velocity = direction * speed
	move_and_slide()

	# Check for collision
	if get_slide_collision_count() > 0:
		var hit = get_slide_collision(0).get_collider()
		# If it hits an enemy
		if hit.is_in_group("enemies"):
			print("Hit enemy!")
			hit.queue_free() # Or take damage
		queue_free() # Destroy the bullet

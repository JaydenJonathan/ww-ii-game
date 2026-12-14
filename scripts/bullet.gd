extends CharacterBody2D

var speed = 600.0 # Make it faster!

func _physics_process(delta: float) -> void:
	# Calculate direction based on the bullet's current rotation
	var direction = Vector2.RIGHT.rotated(rotation)
	velocity = direction * speed
	move_and_slide()

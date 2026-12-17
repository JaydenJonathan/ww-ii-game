extends CharacterBody2D

var speed = 3000.0 # Make it faster!
var damage = 70

func _physics_process(delta: float) -> void:
	# Calculate direction based on the bullet's current rotation
	print("I AM ALIVE AND MOVING!")
	var direction = Vector2.RIGHT.rotated(rotation)
	velocity = direction * speed
	move_and_slide()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if(body.is_in_group('Enemy')):
		queue_free()
	$Timer.start(1)


func _on_timer_timeout() -> void:
	queue_free()

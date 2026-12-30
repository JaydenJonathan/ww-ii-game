extends CharacterBody2D

var speed: float = 10000.0 # Make it faster!
var damage:float = 50


func _physics_process(delta: float) -> void:
	# Calculate direction based on the bullet's current rotation
	
	var direction = Vector2.RIGHT.rotated(rotation)
	velocity = direction * speed
	move_and_slide()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group('Enemy'):
		body.take_damage(3) 
	$Timer.start(1)


func _on_timer_timeout() -> void:
	queue_free()

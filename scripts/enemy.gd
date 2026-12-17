extends CharacterBody2D

var speed = 150.0 # How fast the enemy walks
var health = 3

func _ready() -> void:
	#$Area2D.body_entered.connect(_on_area_2d_body_entered)
	pass

func _physics_process(delta: float) -> void:
	# Get the PathFollow2D parent that the spawner created
	var parent = get_parent()
	
	# ERROR: [output overflow, print less text!]

	
	# Tell the parent to move forward along the path
	if parent is PathFollow2D:
		parent.progress += speed * delta
		
		# If it reaches the end of the line, delete it
		if parent.progress_ratio >= 1.0:
			globl.base_health -= 10
			globl.base_health_changed.emit(globl.base_health)
			print("enemy has reach the end")
			parent.queue_free()
			return
			#parent.queue_free()


	

func take_damage(v):
	health -= v
	if health <= 0:
		globl.money += 20
		get_parent().queue_free() 
# Your collision logic:
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group('boelete'):
		# When the enemy dies, we must delete the parent so the empty car disappears
		take_damage(body.damage)
		body.queue_free()

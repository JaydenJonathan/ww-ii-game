extends Node2D

var sonion = preload('res://scenes/enemy.tscn')
@onready var path: Path2D = $Path2D
var tower_scene = preload("res://scenes/tower1.tscn")

 # Drag your tower1.tscn into this in the Inspector!

var is_placing_tower: bool = false
var ghost_tower: Node2D = null

# This runs when you click the "Buy Tower" button
func _on_button_pressed() -> void:
	# If we are already placing a tower, cancel it
	if globl.money > 100:
		if is_placing_tower: 
			return
		is_placing_tower = true
		globl.money -= 100
		# 1. Spawn a transparent "ghost" tower
		ghost_tower = tower_scene.instantiate()
		add_child(ghost_tower)
		
		# 2. Make it 50% transparent and disable its shooting logic
		ghost_tower.modulate.a = 0.5
		ghost_tower.set_process(false) # Stops the ghost from rotating/shooting
		ghost_tower.set_physics_process(false)
		
		# (Optional) If your tower has an Area2D, disable it so the ghost doesn't detect enemies
		var area = ghost_tower.get_node_or_null("Area2D")
		if area: area.set_deferred("monitoring", false)

# This makes the ghost tower follow your mouse
func _process(delta: float) -> void:
	if is_placing_tower and ghost_tower != null:
		# Snap to mouse
		ghost_tower.global_position = get_global_mouse_position()

# This detects when you click the mouse to place the tower
func _unhandled_input(event: InputEvent) -> void:
	if is_placing_tower and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			# 1. Place the real tower
			var real_tower = tower_scene.instantiate()
			real_tower.global_position = ghost_tower.global_position
			add_child(real_tower)
			
			# 2. Delete the ghost
			ghost_tower.queue_free()
			ghost_tower = null
			is_placing_tower = false
			
func _on_timer_timeout() -> void:
	# 1. Create a new PathFollow2D in code
	var follower = PathFollow2D.new()
	
	# 2. Add the follower to the Path2D
	path.add_child(follower)
	
	# 3. Spawn your CharacterBody2D enemy
	var s = sonion.instantiate()
	s.add_to_group('Enemy')
	# 4. Put the enemy INSIDE the follower
	follower.add_child(s)
	
	# 5. Center the enemy on the path line
	s.position = Vector2.ZERO 

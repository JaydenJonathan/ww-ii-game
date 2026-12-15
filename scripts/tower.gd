extends Node2D
var ls = []
var tracking: bool = false
const bolet = preload('res://scenes/heavy_bullet.tscn')
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ls.size() > 0:
		# 1. Get the first enemy in the list
		var current_target = ls[0]
		
		# 2. Do something with it!
		# For example, rotate the tower to look at it:
		$Turret.look_at(current_target.global_position)
		
		# Or print its health (if you add a health variable to the enemy script):
		# print(current_target.health)
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group('Enemy'):
		ls.append(body)
		print("SOMETHING ENTERED: ", body.name, " POS: ", body.global_position)
		tracking = true
		print(ls)


func _on_area_2d_body_exited(body: Node2D) -> void:
	print("SOMETHING LEFT: ", body.name, " POS: ", body.global_position)
	ls.erase(body)


func _on_timer_timeout() -> void:
	# Only shoot if there is an enemy!
	if ls.size() > 0:
		var boelet = bolet.instantiate()
		
		# 1. Add it to the world FIRST
		# (Adding it to get_parent() is better so the bullet doesn't drag the tower with it)
		get_parent().add_child(boelet)
		boelet.add_to_group('boelete')
		# 2. NOW set its global position and rotation
		boelet.global_position = $Turret.global_position
		boelet.global_rotation = $Turret.global_rotation

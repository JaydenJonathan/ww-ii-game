extends Node2D

var ls = []
var tracking: bool = false

func _process(delta: float) -> void:
	# Remove freed enemies every frame
	ls = ls.filter(func(e): return is_instance_valid(e))

	if ls.size() > 0:
		var current_target = ls[0]
		if has_node("Turret"):
			$Turret.look_at(current_target.global_position)

func attac() -> void:
	for i in ls:
		if is_instance_valid(i):
			i.take_damage(3)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group('Enemy'):
		ls.append(body)
		tracking = true
		print("Spray tower sees: ", body.name, " | count=", ls.size())

func _on_area_2d_body_exited(body: Node2D) -> void:
	ls.erase(body)

func _on_timer_timeout() -> void:
	print("spray tick, ls=", ls.size())  # debug
	$Turret.modulate.a = 30
	await get_tree().create_timer(0.05).timeout
	if ls.size() > 0:
		attac()
	$Turret.modulate.a = 100

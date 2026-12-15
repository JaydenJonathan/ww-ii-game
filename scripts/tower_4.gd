extends Node2D

var ls = []
var tracking: bool = false
const bolet = preload('res://scenes/heavy_bullet.tscn')   # <-- CHANGE THIS to your tank bullet's name!

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if ls.size() > 0:
		var current_target = ls[0]
		$Turret.look_at(current_target.global_position)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group('Enemy'):
		ls.append(body)
		tracking = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	ls.erase(body)

func _on_timer_timeout() -> void:
	if ls.size() > 0:
		var boelet = bolet.instantiate()
		get_parent().add_child(boelet)
		boelet.add_to_group('boelete')
		boelet.global_position = $Turret.global_position
		boelet.global_rotation = $Turret.global_rotation

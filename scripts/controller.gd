extends Node2D
var sonion = preload('res://scenes/enemy.tscn')

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	var s = sonion.instantiate()
	s.global_position = $marker.position
	get_parent().add_child(s)
	

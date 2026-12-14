extends Node2D
var ls = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	ls.append(body.global_position)
	print("SOMETHING ENTERED: ", body.name, " at position: ", body.global_position)
	print(ls)


func _on_area_2d_area_entered(area: Area2D) -> void:
	ls.append(area.global_position)
	print("SOMETHING ENTERED: ", area.name, " at position: ", area.global_position)
	print(ls)

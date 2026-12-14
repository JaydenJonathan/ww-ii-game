extends Node2D
var ls = []
var tracking: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	while tracking:
		ls.append(3)


func _on_area_2d_body_entered(body: Node2D) -> void:
	ls.append(body.global_position)
	print("SOMETHING ENTERED: ", body.name, " POS: ", body.global_position)
	tracking = true
	print(ls)


func _on_area_2d_body_exited(body: Node2D) -> void:
	print("SOMETHING LEFT: ", body.name, " POS: ", body.global_position)
	ls.erase(body.position)

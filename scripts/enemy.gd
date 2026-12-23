extends CharacterBody2D

var speed = 150.0 # How fast the enemy walks
var health = 10
signal clicked

func _ready() -> void:
	#$Area2D.body_entered.connect(_on_area_2d_body_entered)
	$HOVER.mouse_entered.connect(_on_hover)
	$HOVER.mouse_exited.connect(_off_hover)
	$HOVER.input_event.connect(_clicked)
	
func _clicked(view, event, idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		globl.DATA_things_type = "ENEMY"
		globl.DATA_name = "basic enemy"
		globl.DATA_health = str(health)
		globl.DATA_note = "its a standart normal enemy"
		clicked.emit()
	
	
	
func _on_hover():
	$"Node2D/enemy type".visible = true
	$"Node2D/enemy type/enemy health".text = "HP : " + str(health)
	
func _off_hover(): 
	$"Node2D/enemy type".visible = false
	
func _physics_process(delta: float) -> void:
	# Get the PathFollow2D parent that the spawner created
	var parent = get_parent()
	
	

	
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
			
func _process(delta):
	$Node2D.global_rotation = 0.0


	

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

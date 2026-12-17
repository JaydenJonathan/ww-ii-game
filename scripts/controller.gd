extends Node2D

var sonion = preload('res://scenes/enemy.tscn')

# Towers
var tower1_scene = preload("res://scenes/tower1.tscn")
var tower2_scene = preload("res://scenes/tower2.tscn")
var tower3_scene = preload("res://scenes/tower3.tscn")
var tower4_scene = preload("res://scenes/tower4.tscn") # change path if needed


@onready var path: Path2D = $Path2D

# Placement rules
const MIN_PATH_DISTANCE := 100.0
const MIN_TOWER_DISTANCE := 50.0

# Costs
const COST_TOWER1 := 100
const COST_TOWER2 := 150
const COST_TOWER3 := 200
const COST_TOWER4 := 500 # set whatever you want
const COST_TOWER3 := 500 # set whatever you want

var is_placing_tower: bool = false
var ghost_tower: Node2D = null
var placing_scene: PackedScene = null
var placing_cost: int = 0


# --- BUY BUTTONS ---
func _on_button_pressed() -> void:
	start_placing(tower1_scene, COST_TOWER1)




func start_placing(scene: PackedScene, cost: int) -> void:
	# If already holding a ghost, cancel it first
	if is_placing_tower:
		cancel_placing()

	if globl.money < cost:
		print("Not enough money! Need ", cost)
		return

	is_placing_tower = true
	placing_scene = scene
	placing_cost = cost

	ghost_tower = scene.instantiate()
	add_child(ghost_tower)
	ghost_tower.modulate = Color(1, 1, 1, 0.5)

	# Stop the ghost from shooting/moving
	ghost_tower.set_process(false)
	ghost_tower.set_physics_process(false)

	# Disable all Area2Ds so ghost doesn't detect enemies
	for area in ghost_tower.find_children("*", "Area2D", true, false):
		area.set_deferred("monitoring", false)

	# Stop any Timers in the ghost so it doesn't shoot
	for timer in ghost_tower.find_children("*", "Timer", true, false):
		timer.stop()
		timer.autostart = false
		timer.paused = true


func cancel_placing() -> void:
	if ghost_tower != null:
		ghost_tower.queue_free()
	ghost_tower = null
	is_placing_tower = false
	placing_scene = null
	placing_cost = 0


# --- GHOST FOLLOWS MOUSE ---
func _process(delta: float) -> void:
	if is_placing_tower and ghost_tower != null:
		var pos := get_global_mouse_position()
		ghost_tower.global_position = pos

		if is_valid_placement(pos):
			ghost_tower.modulate = Color(1, 1, 1, 0.5) # white = valid
		else:
			ghost_tower.modulate = Color(1, 0, 0, 0.5) # red = invalid


# --- PLACEMENT VALIDATION ---
func is_valid_placement(global_pos: Vector2) -> bool:
	# 1. Not too close to the enemy path
	if path != null and path.curve != null and path.curve.point_count > 0:
		var local_pos := path.to_local(global_pos)
		var closest_local := path.curve.get_closest_point(local_pos)
		var closest_global := path.to_global(closest_local)

		if global_pos.distance_to(closest_global) < MIN_PATH_DISTANCE:
			return false

	# 2. Not overlapping existing towers
	for child in get_children():
		if child.is_in_group("towers") and child != ghost_tower:
			if global_pos.distance_to(child.global_position) < MIN_TOWER_DISTANCE:
				return false

	return true


# --- CLICK TO PLACE / CANCEL ---
func _unhandled_input(event: InputEvent) -> void:
	if not is_placing_tower or ghost_tower == null:
		return

	if event is InputEventMouseButton and event.pressed:
		var pos := get_global_mouse_position()

		# Right click = cancel
		if event.button_index == MOUSE_BUTTON_RIGHT or Input.is_key_pressed(KEY_C):
			cancel_placing()
			return

		# Left click = place if valid
		if event.button_index == MOUSE_BUTTON_LEFT and is_valid_placement(pos):
			globl.money -= placing_cost

			var real_tower = placing_scene.instantiate()
			real_tower.global_position = pos
			real_tower.add_to_group("towers")
			add_child(real_tower)

			cancel_placing()


# --- ENEMY SPAWNER ---
func _on_timer_timeout() -> void:
	var follower = PathFollow2D.new()
	follower.loop = false  # <--- ADD THIS LINE! This stops the teleporting!
	path.add_child(follower)
	
	
	var s = sonion.instantiate()
	s.add_to_group('Enemy')
	follower.add_child(s)
	s.position = Vector2.ZERO
	






func _on_button_2_pressed() -> void:
	start_placing(tower2_scene, COST_TOWER2)
	
	



func _on_button_3_pressed() -> void:
	start_placing(tower3_scene, COST_TOWER3)
	



func _on_button_4_pressed() -> void:
	start_placing(tower4_scene, COST_TOWER4)

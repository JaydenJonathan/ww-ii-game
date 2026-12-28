extends Node2D

var sonion = preload('res://scenes/enemy.tscn')
@onready var wave_label = $CanvasLayer/WaveLabel
# Towers
var tower1_scene = preload("res://scenes/tower1.tscn")
var tower2_scene = preload("res://scenes/tower2.tscn")
var tower3_scene = preload("res://scenes/tower3.tscn")
var tower4_scene = preload("res://scenes/tower4.tscn")
var towerRADAR_scene = preload("res://scenes/towerRADAR.tscn")
var towerROCKET_scene = preload("res://scenes/towerROCKET.tscn")

# Wave Data
var wave_data = [
	5, 10, 15, 20, 25,   # Waves 1-5
	30, 30, 35, 40, 40,  # Waves 6-10
	45, 50, 50, 55, 60,  # Waves 11-15
	65, 70, 75, 80, 100  # Waves 16-20 (Boss wave!)
]

# Wave Manager Variables
var current_wave_index = 0
var enemies_left_to_spawn = 0
var spawn_timer = 0.0
var spawn_delay = 1.0       
var wave_cooldown = 5.0     
var is_waiting_for_next_wave = false

var paths: Dictionary = {
	"p1": preload("res://misc/path1.tres"),
	"p2": preload("res://misc/path2.tres"),
	"p3": preload("res://misc/path3.tres")
}

@onready var path: Path2D = $Path2D

# Placement rules
const MIN_PATH_DISTANCE := 100.0
const MIN_TOWER_DISTANCE := 50.0

# Costs
const COST_TOWER1 := 100
const COST_TOWER2 := 150
const COST_TOWER3 := 200
const COST_TOWER4 := 500 
const COST_TOWERradar := 400
const COST_TOWERrocket := 450

var ghost_original_range_scale: Vector2 = Vector2.ONE
var ghost_original_area_scale: Vector2 = Vector2.ONE

var is_placing_tower: bool = false
var ghost_tower: Node2D = null
var placing_scene: PackedScene = null
var placing_cost: int = 0


func _ready() -> void:
	if globl.LEVEL == 1:
		$Path2D.curve = paths['p1']
	elif globl.LEVEL == 2:
		$Path2D.curve = paths['p2']
	elif globl.LEVEL == 3:
		$Path2D.curve = paths['p3']
		
	# START THE FIRST WAVE!
	start_next_wave()

# --- BUY BUTTONS ---
func _on_button_pressed() -> void:
	start_placing(tower1_scene, COST_TOWER1)

func start_placing(scene: PackedScene, cost: int) -> void:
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
	
	var temp_range = ghost_tower.get_node_or_null("range")
	var temp_area = ghost_tower.get_node_or_null("Area2D")
	if temp_range: ghost_original_range_scale = temp_range.scale
	if temp_area: ghost_original_area_scale = temp_area.scale

	ghost_tower.set_process(false)
	ghost_tower.set_physics_process(false)

	for area in ghost_tower.find_children("*", "Area2D", true, false):
		area.set_deferred("monitoring", false)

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


# --- MERGED _PROCESS FUNCTION ---
func _process(delta: float) -> void:
	# ==========================================
	# PART 1: GHOST TOWER LOGIC
	# ==========================================
	if is_placing_tower and ghost_tower != null:
		var pos := get_global_mouse_position()
		ghost_tower.global_position = pos

		var is_buffed = false
		var radars = get_tree().get_nodes_in_group("supportRADAR")

		for radar in radars:
			var aura = radar.get_node_or_null("AreaRADAR")
			if aura:
				var shape = aura.get_node_or_null("CollisionRADAR")
				if shape and shape.shape is CircleShape2D:
					if pos.distance_to(radar.global_position) <= shape.shape.radius:
						is_buffed = true
						break

		var range_node = ghost_tower.get_node_or_null("range")
		if range_node:
			if is_buffed:
				range_node.scale = ghost_original_range_scale * 1.5
			else:
				range_node.scale = ghost_original_range_scale

		if is_valid_placement(pos):
			ghost_tower.modulate = Color(1, 1, 1, 0.5)
		else:
			ghost_tower.modulate = Color(1, 0, 0, 0.5)

	# ==========================================
	# PART 2: WAVE MANAGER LOGIC
	# ==========================================
	if not is_waiting_for_next_wave:
		spawn_timer -= delta
		
		if spawn_timer <= 0 and enemies_left_to_spawn > 0:
			spawn_enemy()
			enemies_left_to_spawn -= 1
			spawn_timer = spawn_delay
			
		elif enemies_left_to_spawn <= 0:
			is_waiting_for_next_wave = true
			wave_cooldown = 5.0
	else:
		wave_cooldown -= delta
		
		if wave_cooldown <= 0:
			current_wave_index += 1
			start_next_wave()


# --- PLACEMENT VALIDATION ---
func is_valid_placement(global_pos: Vector2) -> bool:
	if path != null and path.curve != null and path.curve.point_count > 0:
		var local_pos := path.to_local(global_pos)
		var closest_local := path.curve.get_closest_point(local_pos)
		var closest_global := path.to_global(closest_local)

		if global_pos.distance_to(closest_global) < MIN_PATH_DISTANCE:
			return false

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

		if event.button_index == MOUSE_BUTTON_RIGHT or Input.is_key_pressed(KEY_C):
			cancel_placing()
			return

		if event.button_index == MOUSE_BUTTON_LEFT and is_valid_placement(pos):
			globl.money -= placing_cost

			var real_tower = placing_scene.instantiate()
			real_tower.global_position = pos
			real_tower.add_to_group("towers")
			add_child(real_tower)
			var range_node = real_tower.get_node_or_null("range")
			if range_node:
				range_node.visible = false
			cancel_placing()


# --- WAVE FUNCTIONS ---
func start_next_wave():
	if current_wave_index >= wave_data.size():
		print("YOU WIN! All waves completed!")
		return

	enemies_left_to_spawn = wave_data[current_wave_index]
	spawn_delay = max(0.2, 1.0 - (current_wave_index * 0.05)) 
	print("--- STARTING WAVE ", current_wave_index + 1, " | Enemies: ", enemies_left_to_spawn, " ---")
	is_waiting_for_next_wave = false
	
	if wave_label:
		wave_label.text = "Wave: " + str(current_wave_index + 1) + " / " + str(wave_data.size())

func spawn_enemy():
	var follower = PathFollow2D.new()
	follower.loop = false
	path.add_child(follower)
	
	var s = sonion.instantiate()
	
	if s.has_signal("clicked"):
		s.clicked.connect(display_DATA)
		
	s.add_to_group('Enemy')
	follower.add_child(s)
	s.position = Vector2.ZERO
	
func display_DATA():
	$CanvasLayer/DATA/TYPE.text = globl.DATA_things_type
	$CanvasLayer/DATA/NAME.text = "NAME :" + globl.DATA_name
	$CanvasLayer/DATA/HEALTH.text = "HEALTH :" + globl.DATA_health
	$CanvasLayer/DATA/NOTE.text = "NOTE :" + globl.DATA_note
	$CanvasLayer/DATA.visible = true
	
func _on_data_close_pressed() -> void:
	$CanvasLayer/DATA.visible = false

# --- OTHER BUTTONS ---
func _on_button_2_pressed() -> void:
	start_placing(tower2_scene, COST_TOWER2)

func _on_button_3_pressed() -> void:
	start_placing(tower3_scene, COST_TOWER3)

func _on_button_4_pressed() -> void:
	start_placing(tower4_scene, COST_TOWER4)

func _on_button_5_pressed() -> void:
	start_placing(towerRADAR_scene, COST_TOWERradar)

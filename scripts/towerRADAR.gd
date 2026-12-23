extends Node2D

var buff_scale = 1.5
var radar_speed = 2.0
@onready var radar_head = $"radar head"

func _process(delta):
	if radar_head != null:
		# Add a little bit of rotation every frame
		radar_head.rotation += radar_speed * delta 

func _ready():
	# CHANGE: We use area_entered instead of body_entered!
	$AreaRADAR.area_entered.connect(_on_aura_area_entered)
	$AreaRADAR.area_exited.connect(_on_aura_area_exited)

func _on_aura_area_entered(area):
	# The 'area' is the Area2D inside the tower. We need its parent (the actual tower).
	var tower = area.get_parent()
	
	# Check if it's a tower, and make sure it's not the support tower itself!
	if tower.is_in_group("towers") and tower != self:
		
		
		# 1. Scale the tower's shooting range
		var tower_area = tower.get_node("Area2D")
		if tower_area:
			tower_area.scale = Vector2(buff_scale, buff_scale)
			
		# 2. Scale the visual range circle
		var range_sprite = tower.get_node("range")
		if range_sprite:
			range_sprite.scale = Vector2(buff_scale, buff_scale)
			



func _on_aura_area_exited(area):
	var tower = area.get_parent()
	
	if tower.is_in_group("towers") and tower != self:
		# Reset to normal size
		var tower_area = tower.get_node("Area2D")
		if tower_area:
			tower_area.scale = Vector2(1, 1) 
			
		var range_sprite = tower.get_node("range")
		if range_sprite:
			range_sprite.scale = Vector2(1, 1) 

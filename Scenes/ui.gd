extends CanvasLayer

@onready var hp_bar = get_node("HUD/InfoBar/H/Control/HP")

func set_tower_preview(tower_type, mouse_position):
	
	
	var drag_tower = load("res://Towers/stickfigurescenes/" + tower_type + ".tscn").instantiate()
	drag_tower.set_name("DragTower")
	drag_tower.modulate = Color("ffffff94")
	
	var range_texture = Sprite2D.new()
	range_texture.position = Vector2.ZERO
	var scaling = GameData.tower_data[tower_type]["range"] / 600.00
	range_texture.scale = Vector2(scaling, scaling)
	var texture = load("res://Assets/UI_Images/range_overlay.png")
	range_texture.texture = texture
	
	
	var control = Control.new()
	control.add_child(drag_tower, true)
	control.add_child(range_texture, true)
	control.set_position(mouse_position)
	control.set_name("TowerPreview")
	add_child(control, true)
	move_child(get_node("TowerPreview"), 0)


func update_tower_preview(new_position, color, range_color):
	get_node("TowerPreview").set_position(new_position)
	if get_node("TowerPreview/DragTower").modulate != Color(color):
		get_node("TowerPreview/DragTower").modulate = Color(color)
		get_node("TowerPreview/Sprite2D").modulate = Color(range_color)
		
		
func update_health_bar(base_health):
	hp_bar.value = base_health
	
func update_money_label(amount):
		$HUD/InfoBar/H/Money.text = str(amount)
		
func update_wave_label(amount):
	$HUD/Wave.text = str(amount)

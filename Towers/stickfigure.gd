extends Node2D

var type
var enemy_array = []
var built = false
var enemy
var detected = true

func _ready():
	
	if built:
		self.get_node("Range/CollisionShape2D").get_shape().radius = 0.5 * GameData.tower_data[type]["range"]

func _physics_process(delta):
	if enemy_array.size() != 0 and built:
		select_enemy()
		if enemy != null:
			turn()
			if detected:
				fire()
	else:
		enemy = null
	
func turn():
	var base = get_node("Base")
	var sprite = base.get_child(0)
	
	sprite.look_at(enemy.global_position)

	if enemy.global_position.x < global_position.x:
		sprite.flip_v = true
		sprite.flip_h = true
	else:
		sprite.flip_v = false
		sprite.flip_h = true

	
	
func select_enemy():
	for i in range(enemy_array.size() - 1, -1, -1):
		if not is_instance_valid(enemy_array[i]):
			enemy_array.remove_at(i)

	if enemy_array.size() == 0:
		enemy = null
		return
	
	var enemy_progress_array = []
	
	for i in enemy_array:
		enemy_progress_array.append(i.progress)
		
	var max_offset = enemy_progress_array.max()
	var enemy_index = enemy_progress_array.find(max_offset)
	enemy = enemy_array[enemy_index]
	
func fire():
	detected = false
	
	$FireSound.stream = load(GameData.tower_data[type]["sound"])
	$FireSound.play()
	
	if is_instance_valid(enemy):
		enemy.on_hit(GameData.tower_data[type]["damage"])

	var tree = get_tree()

	if tree == null:
		return

	await tree.create_timer(GameData.tower_data[type]["ROF"]).timeout

	if not is_inside_tree():
		return

	detected = true
	
func _on_range_body_entered(body: Node2D) -> void:
	enemy_array.append(body.get_parent())
	
func _on_range_body_exited(body: Node2D) -> void:
	enemy_array.erase(body.get_parent())
	
	

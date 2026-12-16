extends Node2D

signal game_finished(result)

var map_node 
var build_mode = false
var build_valid = false 
var build_tile
var build_location
var build_type 

var money = 30

var current_wave = 0
var enemies_in_wave
var spawning = false

var base_health = 100

func _ready():
	map_node = get_node("Map1") 	
	
	for i in get_tree().get_nodes_in_group("build_buttons"):
		i.pressed.connect(initiate_build_mode.bind(i.name))
		
	start_next_wave()
	
func _process(delta):
	if build_mode:
		update_tower_preview()
	
func _unhandled_input(event):
	if event.is_action_released("ui_cancel") and build_mode == true:
		cancel_build_mode()
	if event.is_action_released("ui_accept") and build_mode == true:
		verify_and_build()
		cancel_build_mode()
	
func initiate_build_mode(tower_type):
	if build_mode:
		cancel_build_mode()		
	build_type = tower_type + "T1"
	build_mode = true 
	get_node("UI").set_tower_preview(build_type, get_global_mouse_position())

func update_tower_preview():
	var mouse_position = get_global_mouse_position()
	var current_tile = map_node.get_node("TowerExclusion").local_to_map(mouse_position)
	var tile_position = map_node.get_node("TowerExclusion").map_to_local(current_tile)
	
	if map_node.get_node("TowerExclusion").get_cell_source_id(0, current_tile) == -1:
		get_node("UI").update_tower_preview(tile_position, "ffffff48", "9797976e")
		build_valid = true 
		build_location = tile_position
		build_tile = current_tile
		
	else:
		get_node("UI").update_tower_preview(tile_position, "ffffff00", "ffffff00")
		build_valid = false
	
func add_money(reward):
	money += reward
	$UI.update_money_label(money)
		
##
##Wave Functions
##


func start_next_wave():
	if spawning:
		return

	spawning = true
	
	current_wave += 1
	$UI.update_wave_label(current_wave)
	
	var wave_data = retrieve_wave_data()

	await get_tree().create_timer(0.2).timeout
	await spawn_enemies(wave_data)

	spawning = false
	
	if enemies_in_wave <= 0:
		if current_wave >= 3:
			show_win_screen()
		else:
			finish_wave()

func retrieve_wave_data():
	var wave_data = []
	
	if current_wave == 1:
		wave_data = [["Enemy_1", 9],["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 9], ["Enemy_1", 0.5], ["Enemy_1",  0.5], ["Enemy_1",  0.5], ["Enemy_1",  0.5], ["Enemy_1", 5], ["Enemy_1", 1], ["Enemy_1", 1],["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 1], ["Enemy_1", 10], ["Enemy_1", 1], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ]
	
	elif current_wave == 2:
		wave_data = [["Enemy_2", 1], ["Enemy_2", 1], ["Enemy_2", 1 ], ["Enemy_2", 1 ], ["Enemy_2", 3 ], ["Enemy_1", 0.5 ], ["Enemy_1", 1 ], ["Enemy_1", 0.5 ], ["Enemy_1", 0.5 ], ["Enemy_2", 0.5 ], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3],  ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 10], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5], ["Enemy_2", 0.5]]
		
	elif current_wave == 3:
		$UI.update_wave_label("3 (final wave)")
		wave_data = [["Enemy_1", 1], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_1", 0.3], ["Enemy_2", 1], ["Enemy_3", 1 ],  ["Enemy_3", 1 ],  ["Enemy_3", 1 ]]
	
	
	

	
	enemies_in_wave = wave_data.size()
	return wave_data

func spawn_enemies(wave_data):
	for i in wave_data:
		var enemy_path = "res://Enemies/" + i[0] + "/" + i[0].to_lower() + ".tscn"
		var new_enemy = load(enemy_path).instantiate()
		new_enemy.base_damage.connect(on_base_damage)
		new_enemy.enemy_killed.connect(add_money)
		new_enemy.enemy_removed.connect(on_enemy_removed)
		
		map_node.get_node("Path").add_child(new_enemy, true)
		await (get_tree().create_timer(i[1])).timeout

func on_enemy_removed():
	enemies_in_wave -= 1
	
	if enemies_in_wave <= 0 and not spawning:
		if current_wave >= 3:
			show_win_screen()
		else:
			finish_wave()
		
func finish_wave():
	start_next_wave()

func show_win_screen():
	$WinSound.play()
	await $WinSound.finished
	get_tree().change_scene_to_file("res://Scenes/scene_handler.tscn")
	
	
##
##Building functions
##
func cancel_build_mode():
	build_mode = false 
	build_valid = false 
	get_node("UI/TowerPreview").free()
	
func verify_and_build():
	if build_valid:
		var price = GameData.tower_data[build_type]["price"]

		if money < price:
			return

		var new_tower = load("res://Towers/stickfigurescenes/" + build_type + ".tscn").instantiate()
		new_tower.position = build_location
		new_tower.built = true
		new_tower.type = build_type
		map_node.get_node("stickfigures").add_child(new_tower, true)
		map_node.get_node("TowerExclusion").set_cell(0, build_tile, 1, Vector2i(1, 0))
		 
		money -= price
		$UI.update_money_label(money)
		
func on_base_damage(damage):
	base_health -= damage
	base_health = max(base_health, 0)
	
	$UI.update_health_bar(base_health)

	if base_health <= 0:
		game_finished.emit("game_finished")
	
	

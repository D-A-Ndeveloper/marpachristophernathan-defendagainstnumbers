extends Node


func _ready():
	load_main_menu()
	
func load_main_menu():
	get_node("MainMenu/NewGame").connect("pressed", on_new_game_pressed)
	get_node("MainMenu/Quit").connect("pressed", on_quit_pressed)
	get_node("MainMenu/Guide").connect("pressed", on_guide_pressed)



func on_new_game_pressed():
	get_node("MainMenu").queue_free()
	var game_scene = load("res://Scenes/game_scene.tscn").instantiate()
	game_scene.connect("game_finished", unload_game)
	call_deferred('add_child', game_scene)
	$BackgroundMusic.stop()
	
func on_guide_pressed():
	get_node("MainMenu").queue_free()
	var guide = load("res://Scenes/guide.tscn").instantiate()
	call_deferred('add_child', guide)
	
func on_quit_pressed():
	get_tree().quit()



func unload_game(result):
	$GameScene.queue_free()
	var main_menu = load("res://Scenes/main_menu.tscn").instantiate()
	add_child(main_menu)
	load_main_menu()
	$BackgroundMusic.play()

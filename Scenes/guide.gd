extends Node

func _ready():
	back_button()
	
func back_button():
	get_node("Back").connect("pressed", back_option)

func back_option():
	get_tree().change_scene_to_file("res://Scenes/scene_handler.tscn")

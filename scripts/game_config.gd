extends Node

var selected_mode : String
var selected_difficulty: String

func game_info(game_modestr: String, diff_ai: String):
	# saves the game mode and difficutly in this global script
	selected_mode = game_modestr
	selected_difficulty = diff_ai
	# changes scene
	get_tree().change_scene_to_file("res://scenes/loading_screen.tscn")

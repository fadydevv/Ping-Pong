extends Node

var selected_mode : String
var selected_difficulty: String

func _ready() -> void:
	# reads all the cards in a loop until button is pressed
	var cards_contain := get_tree().get_first_node_in_group("gamecards") as HBoxContainer
	if cards_contain:
		for card in cards_contain.get_children():
			if card.has_signal("play_info"):
				card.play_info.connect(game_info)

func game_info(game_modestr: String, diff_ai: String):
	# saves the game mode and difficutly in this global script
	selected_mode = game_modestr
	selected_difficulty = diff_ai
	# changes scene
	get_tree().change_scene_to_file("res://scenes/main.tscn")

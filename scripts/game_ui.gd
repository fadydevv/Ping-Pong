extends Control

@onready var score_l := $LeftScore
@onready var score_r := $RightScore
@onready var msg_l := $LeftMsg
@onready var msg_r := $RightMsg
@onready var timer_end := $"../EndDelay"
@onready var fire_ani: Node2D = $Fire
@onready var player_bar: ProgressBar = $PlayerBar
@onready var enemy_bar: ProgressBar = $EnemyBar
@onready var ambient: AudioStreamPlayer2D = $Cursed/ambient

var gamemode = GameConfig.selected_mode

func set_score(score: Vector2i):
	if gamemode != "Cursed":
		score_l.text = str(score.x)
		score_r.text = str(score.y)

func reset_score():
	if gamemode != "Cursed":
		score_l.text = "0"
		score_r.text = "0"
	
func display_msg(score: Vector2i):
	ambient.stop()
	if score.x > score.y:
		msg_l.text = "You win!"
		msg_r.text = "You lose!"
	else:
		msg_l.text = "You lose!"
		msg_r.text = "You win!"
	msg_l.visible = true
	msg_r.visible = true
	timer_end.start()
	await timer_end.timeout
	msg_l.visible = false
	msg_r.visible = false
	if gamemode == "Cursed":
		GameConfig.jump = true
		get_tree().change_scene_to_file("res://scenes/game_modes.tscn")
		
func frost():
	for child in get_children():
		if child is Label:
			child.add_theme_color_override("font_color", Color("#b4d2ee"))

func fire():
	fire_ani.visible = true
	player_bar.visible = true
	enemy_bar.visible = true
	for child in get_children():
		if child.name == "LeftScore" or child.name == "RightScore":
			child.visible = false
		if child is Label:
			child.add_theme_color_override("font_color", Color("ff7466ff"))
			
func cursed():
	ambient.play()
	for child in get_children():
		if child is Label:
			child.add_theme_color_override("font_color", Color("ff0000ff"))
			child.text = "HELP"
			

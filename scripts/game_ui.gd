extends Control

@onready var score_l := $LeftScore
@onready var score_r := $RightScore
@onready var msg_l := $LeftMsg
@onready var msg_r := $RightMsg
@onready var timer_end := $"../EndDelay"

func set_score(score: Vector2i):
	score_l.text = str(score.x)
	score_r.text = str(score.y)

func reset_score():
	score_l.text = "0"
	score_r.text = "0"
	
func display_msg(score: Vector2i):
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
		
func frost():
	for child in get_children():
		if child is Label:
			child.add_theme_color_override("font_color", Color.html("#b4d2ee"))
	
	

extends Node2D

@export_group("Game Settings")
@export var final_score = 11
@export_enum("Classic", "Frosty", "Fire", "Friend", "Cursed", "Demo") var gamemode : String



@onready var ball = $TheBall/Ball
@onready var detc1 = $Enviroment/Detector1_L
@onready var detc2 = $Enviroment/Detector2_R
@onready var timer_start = $UI/StartDelay
@onready var timer_end = $UI/EndDelay
@onready var score_disp = $UI/Game_UI
@onready var ball_path = $TheBall/BallPath
@onready var pd1 = $Paddles/Player1
@onready var pd2 = $Paddles/Player2
@onready var balloutsound = $TheBall/BallOutSound
@onready var bg: MeshInstance2D = $Enviroment/bg
const game_area = Vector2(1280, 720)
var score := Vector2i.ZERO
var line_colour = Color.WHITE
var is_game_reset = false

func _ready() -> void:
	# connect signals to their functions
	detc1.ball_out.connect(detect_ballout)
	detc2.ball_out.connect(detect_ballout)
	ball.bounced.connect(ball_bounced)
	pd1.died.connect(player_died)
	pd2.died.connect(player_died)
	# sees if it is in the menu
	if get_viewport() is SubViewport:
		apply_gamemode("Demo", "")
	else:
		#applies game mode if it is not in the menu
		apply_gamemode(GameConfig.selected_mode, GameConfig.selected_difficulty)
	# regenerates seed for every run
	randomize()
	reset_game()

func apply_gamemode(mode: String, difficulty: String):
	#saves the gameconfig gamemode into the script to be used later
	gamemode = mode
	#applies the classic settings
	if mode != "Demo":
		pd1.is_ai = true
		pd2.is_ai = true
		pd2.ai_type = difficulty
		balloutsound.volume_db = 0
		ball.volume = -5
		score_disp.visible = true
		set_process_unhandled_input(true)
	match mode:
		"Classic":
			pass
		"Frosty":
			pd1.frost()
			pd2.frost()
			ball.frost()
			score_disp.frost()
			bg.modulate = Color("#103f61")
			line_colour = Color("#b4d2ee")
		"Fire":
			pd1.fire()
			pd2.fire()
			ball.fire()
			score_disp.fire()
			bg.modulate = Color("70101dff")
			line_colour = Color("ff7466ff")
			# so that the game doesnt end because of the ball getting out
			final_score = 999999
		"Friend":
			pd1.is_ai = false
			pd2.is_ai = false
		"Cursed":
			pass
		"Demo":
			pd1.is_ai = true
			pd2.is_ai = true
			# since easy and hard are technically 2 diff. ai's
			pd1.ai_type = "Easy"
			pd2.ai_type = "Hard"
			score_disp.visible = false
			balloutsound.volume_db = -80
			ball.volume = -80
			set_process_unhandled_input(false)

func _draw() -> void:
	#dont draw the center line if in demo
	if gamemode == "Demo":
		return
	var line_start = Vector2(game_area.x/2.0, 0)
	var line_end = Vector2(game_area.x/2.0, game_area.y)
	draw_dashed_line(line_start, line_end, line_colour, 8.0, 12.0, true, false)

func _process(_delta: float) -> void:
	#dont take input if demo
	if gamemode == "Demo":
		return
	if Input.is_action_just_pressed("Quit"):
		get_tree().change_scene_to_file("res://scenes/game_modes.tscn")
	if Input.is_action_just_pressed("Reset"):
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("Show_Line"):
		ball_path.visible = !ball_path.visible

func reset_game():
	# to tell the reset_round to reset the health
	is_game_reset = true
	# gets health bar whenever the game is reseted
	pd1.healthbar = score_disp.get_node("PlayerBar")
	pd2.healthbar = score_disp.get_node("EnemyBar")
	score = Vector2i.ZERO
	score_disp.reset_score()
	# resets the player's position when they are
	if GameConfig.selected_mode == "Fire":
		pd1.reset_pos()
		pd2.reset_pos()
	# reset health #1
	pd1.reset_health()
	pd2.reset_health()
	reset_round()

func reset_round():
	var reset_pos = game_area / 2
	ball.reset(reset_pos)
	timer_start.start()
	await timer_start.timeout
	if is_game_reset:
		#reset health #2
		pd1.reset_health()
		pd2.reset_health()
		is_game_reset = false
	ball.can_move = true
	sim_ballmove()

func detect_ballout(detector_type):
	if detector_type == 1: #right scored
		score.y += 1
	elif detector_type == 2: #left scored
		score.x += 1
	balloutsound.play()
	score_disp.set_score(score)
	ball_path.clear_points()
	score_check()
	
func score_check():
	if score.x >= final_score or score.y >= final_score:
		score_disp.display_msg(score)
		timer_end.start()
		await timer_end.timeout
		reset_game()
		return
	reset_round()


func player_died(player_type:int):
	# to prevent more damage to health
	pd1.is_dead = true
	pd2.is_dead = true
	ball.can_move = false
	if player_type == 1: #ai wins
		score.y = final_score
	elif player_type == 2: #player wins
		score.x = final_score
	score_check()


# creates a new line for the path
func update_path(points):
	ball_path.clear_points()
	ball_path.global_position = ball.global_position
	for point in points:
		var local_point = ball_path.to_local(point)
		ball_path.add_point(local_point)

#connects to simulation if the ball bounced
func ball_bounced():
	sim_ballmove()

#simulates ball movement 3 sec ahead
func sim_ballmove(seconds: float = 3.0):
	var ball_pos = ball.global_position
	var movedir_ball = ball.movedir
	var ball_size = ball.get_size()
	
	#identify the limits of the simulation
	var top_lim = ball_size.y / 2
	var bot_lim = game_area.y - (ball_size.y/2)
	var right_lim = pd2.global_position.x 
	var left_lim = pd1.global_position.x 
	
	# add the position to the points array
	var points = [ball_pos]
	#get time step per frame
	var dt = get_physics_process_delta_time()
	
	for i in range(0,60 * seconds): #60 is the fps
		# simulate the ball movement after every frame
		ball_pos += movedir_ball * ball.speed * dt
		# this if statement cancels the sim. when out of bounds
		# but takes into account if the ball is moving back towards the game area
		# if out of bounds
		if ball_pos.x <= left_lim or ball_pos.x >= right_lim:
			# if it is moving back in bounds again
			if ball_pos.x <= left_lim and movedir_ball.x > 0:
				pass
			elif ball_pos.x >= right_lim and movedir_ball.x < 0:
				pass
			# if it is actually heading out of bounds
			else:
				break
		# if it is going to hit the vertical bounds, it "bounces" the ball
		if ball_pos.y <= top_lim or ball_pos.y >= bot_lim:
			movedir_ball.y *= -1
			points.append(ball_pos)
	points.append(ball_pos)
	
	if pd1.is_ai and pd1.ai_type != "Easy":
		var ai_error : float = pd1.get_aierror()
		pd1.ai_target_pos = ball_pos.y + randf_range(-ai_error, ai_error)
	if pd2.is_ai and pd2.ai_type != "Easy":
		var ai_error : float = pd2.get_aierror()
		pd2.ai_target_pos = ball_pos.y + randf_range(-ai_error, ai_error)
	
	update_path(points)

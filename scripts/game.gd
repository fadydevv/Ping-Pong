extends Node2D

@export_group("Game Settings")
@export var final_score = 11
@export_enum("Classic", "Frosty", "Fire", "Friend", "Cursed", "Demo") var gamemode : String
#these variables are for debugging (letting different ai's play each other)
@export var player_1_ai : bool = false
@export var player_2_ai : bool = true

@export_group("MultiBall")
@export var max_balls := 5
@export var sec_per_ball := 10.0 # time before adding another ball
@export var launch_warn := 0.8
@export var spawn_gap := 0.4 # time between each new spawn
@export var speed_ramp := 20.0
@export var max_ball_speed := 3000.0

var multiball := false
var multiball_running := false
var elapsedt := 0.0
var ball_scene = preload("res://scenes/ball.tscn")

@onready var ball = $TheBall/Ball
@onready var detc1 = $Enviroment/Detector1_L
@onready var detc2 = $Enviroment/Detector2_R
@onready var timer_start: Timer = $UI/StartDelay
@onready var timer_end = $UI/EndDelay
@onready var game_ui = $UI/Game_UI
@onready var ball_path = $TheBall/BallPath
@onready var pd1 = $Paddles/Player1
@onready var pd2 = $Paddles/Player2
@onready var balloutsound = $TheBall/BallOutSound
@onready var icecrushed: AudioStreamPlayer2D = $TheBall/Icecrushed
@onready var bg: MeshInstance2D = $Enviroment/bg
@onready var cursedbg: TextureRect = $Enviroment/cursedbg

const game_area = Vector2(1280, 720)
var score := Vector2i.ZERO
var line_colour = Color.WHITE
var is_game_reset = false

func _ready() -> void:
	# connect signals to their functions
	detc1.ball_out.connect(detect_ballout)
	detc2.ball_out.connect(detect_ballout)
	ball.bounced.connect(sim_ballmove)
	pd1.died.connect(player_died)
	pd2.died.connect(player_died)
	# sees if it is in the menu
	if get_viewport() is SubViewport:
		GameConfig.selected_mode = "Demo"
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
		pd1.is_ai = player_1_ai
		pd2.is_ai = player_2_ai
		pd2.ai_type = difficulty
		balloutsound.volume_db = 0
		ball.volume = -5
		game_ui.visible = true
		set_process_unhandled_input(true)
	match mode:
		"Classic":
			pass
		"Frosty":
			pd1.frost()
			pd2.frost()
			ball.frost()
			game_ui.frost()
			bg.modulate = Color("#103f61")
			line_colour = Color("#b4d2ee")
		"Fire":
			multiball = true
			pd1.fire()
			pd2.fire()
			game_ui.fire()
			bg.modulate = Color("70101dff")
			line_colour = Color("ff7466ff")
			# so that the game doesnt end because of the ball getting out
			final_score = 999999
		"Friend":
			pd1.is_ai = false
			pd2.is_ai = false
		"Cursed":
			pd1.cursed()
			pd2.cursed()
			ball.cursed()
			game_ui.cursed()
			cursedbg.visible = true
			bg.visible = false
			line_colour = Color("ff0000ff")
		"Demo":
			pd1.is_ai = true
			pd2.is_ai = true
			# since easy and hard are technically 2 diff. ai's
			pd1.ai_type = "Easy"
			pd2.ai_type = "Hard"
			game_ui.visible = false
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
	pd1.healthbar = game_ui.get_node("PlayerBar")
	pd2.healthbar = game_ui.get_node("EnemyBar")
	score = Vector2i.ZERO
	game_ui.reset_score()
	# resets the player's position when they are
	if multiball:
		pd1.reset_pos()
		pd2.reset_pos()
		start_multiball()
	# reset health #1
	pd1.reset_health()
	pd2.reset_health()
	reset_round()

func reset_round():
	if is_game_reset and multiball:
		#reset health #2
		pd1.reset_health()
		pd2.reset_health()
		is_game_reset = false
		return
	var reset_pos = game_area / 2
	ball.reset(reset_pos)
	timer_start.start()
	await timer_start.timeout
	ball.can_move = true
	sim_ballmove(ball)

func detect_ballout(detector_type):
	if detector_type == 1: #right scored
		score.y += 1
	elif detector_type == 2: #left scored
		score.x += 1
		
	if gamemode != "Fire":
		if gamemode == "Frosty":
			icecrushed.play()
		else:
			balloutsound.play()
	game_ui.set_score(score)
	ball_path.clear_points()
	if multiball == false:
		score_check()
	elif get_balls().is_empty() and multiball_running:
		spawn_ball()
	
func score_check():
	final_score = 1 if gamemode == "Cursed" else final_score
	if score.x >= final_score or score.y >= final_score:
		if multiball:
			stop_multiball()
		game_ui.display_msg(score)
		timer_end.start()
		await timer_end.timeout
		if gamemode != "Cursed":
			reset_game()
		return
	reset_round()


func player_died(player_type:int):
	# to prevent more damage to health
	pd1.is_dead = true
	pd2.is_dead = true
	if player_type == 1: #ai wins
		score.y = final_score
	elif player_type == 2: #player wins
		score.x = final_score
	score_check()


# creates a new line for the path
func update_path(b, points):
	ball_path.clear_points()
	ball_path.global_position = b.global_position
	for point in points:
		var local_point = ball_path.to_local(point)
		ball_path.add_point(local_point)

#simulates ball movement 3 sec ahead
func sim_ballmove(b, seconds: float = 3.0):
	var ball_pos = b.global_position
	var movedir_ball = b.movedir
	var ball_size = b.get_size()
	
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
		ball_pos += movedir_ball * b.speed * dt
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
		if multiball:
			# stores the prediction for the ball's final position in the ball
			#i stored it in the ball to make each ball unique in its prediction
			b.ai_guess[1] = ball_pos.y + randf_range(-ai_error, ai_error)
		else:
			pd1.ai_target_pos = ball_pos.y + randf_range(-ai_error, ai_error)
	if pd2.is_ai and pd2.ai_type != "Easy":
		var ai_error : float = pd2.get_aierror()
		if multiball:
			b.ai_guess[2] = ball_pos.y + randf_range(-ai_error, ai_error)
		else:
			pd2.ai_target_pos = ball_pos.y + randf_range(-ai_error, ai_error)
	
	update_path(b, points)
	
func get_balls():
	return $TheBall.get_children().filter(
		func(n): return n is Ball and not n.is_queued_for_deletion())
		
func start_multiball():
	stop_multiball()
	timer_start.start()
	await timer_start.timeout
	pd1.reset_health()
	pd2.reset_health()
	is_game_reset = false
	elapsedt = 0.0
	multiball_running = true
	
func stop_multiball():
	multiball_running = false
	for b in get_balls():
		b.queue_free()
	ball_path.clear_points()

func current_speed():
	return minf(ball.start_speed + elapsedt * speed_ramp, max_ball_speed)
	
func _physics_process(delta: float) -> void:
	if not multiball_running:
		return
	var balls_alive := 0
	#counts the number of balls in the game area every frame
	for b in get_balls():
		var p: Vector2 = b.position
		# if the balls are far away from the game area
		if p.x < -60 or p.x > game_area.x + 60 or p.y < -100 or p.y > game_area.y + 100:
			b.queue_free()
		else:
			balls_alive += 1
	elapsedt += delta
	# sees the balls that are needed in this current frame
	# the +1 makes sure the number of balls start at 1
	var balls_wanted := mini(max_balls, 1 + int(elapsedt / sec_per_ball))
	# this repeats every frame until the balls in the area = balls needed
	if balls_alive < balls_wanted and spawn_gap <= 0:
		spawn_ball()
	spawn_gap -= delta

# this function is in the game.gd and not ball.gd
# since it depends on SO MANY variables in game.gd
func spawn_ball():
	# creates the ball
	var b : Ball = ball_scene.instantiate()
	var from_top := randi() % 2
	var y := 45.0 if from_top else game_area.y - 45.0
	var x := randf_range(game_area.x/2 - 400.0, game_area.x/2 + 400.0)
	b.position = Vector2(x,y)
	
	# pick random direction (just like in ball.gd)
	var dir_x: float = [-1, 1].pick_random()
	var dir_y: float = randf_range(0.3, 1.0) * (1.0 if from_top else -1.0)
	var dir : Vector2 = Vector2(dir_x, dir_y).normalized()
	# puts the spawned ball in the group
	if not b.is_in_group("ballgrp"):
		b.add_to_group("ballgrp")
	# adds the ball to the main parent node
	$TheBall.add_child(b)
	# removes collisions between balls 
	# (predicting their collisions for the ai will be hell so its better to remove it entirely)
	for other in get_balls():
		if other != b:
			# remove collisions between the ball and other balls
			b.add_collision_exception_with(other)
			# remove collisions between other balls and the ball
			other.add_collision_exception_with(b)
	# applies fire texture
	b.fire()
	b.bounced.connect(sim_ballmove)
	# launches the ball
	b.launch(dir, launch_warn)
	sim_ballmove(b)

extends CharacterBody2D
class_name Ball

@export var speedinc_bounce = 50
@export var pitch_range = Vector2(0.8, 1.4)
@export var volume = -5
@onready var coll_shape = $CollisionShape2D
@onready var frostyball: TextureRect = $Themes/frostyball
@onready var fireball: TextureRect = $Themes/fireball
@onready var cursedball: TextureRect = $Themes/cursedball
@onready var main_ball: MeshInstance2D = $main_ball
@onready var fire_ani: AnimatedSprite2D = $Themes/fire
@onready var beep1: AudioStreamPlayer2D = $Sounds/Beep1
@onready var beep2: AudioStreamPlayer2D = $Sounds/Beep2
@onready var fire_sound: AudioStreamPlayer2D = $Sounds/FireSound
@onready var ice_break_2: AudioStreamPlayer2D = $Sounds/IceBreak2
@onready var ice_break_3: AudioStreamPlayer2D = $Sounds/IceBreak3
@onready var ice_break_5: AudioStreamPlayer2D = $Sounds/IceBreak5
@onready var ice_break_6: AudioStreamPlayer2D = $Sounds/IceBreak6
@onready var scream: AudioStreamPlayer2D = $Sounds/Scream

signal bounced
const start_speed := 500.0
const ball_scene = preload("res://scenes/ball.tscn")
const game_area = Vector2(1280, 720)
var speed := start_speed
var movedir = Vector2(-1,0.5).normalized() # vectr between -1 and 1
var can_move := false
var launch_wait := 0.0
# where each paddle thinks the ball will arrive at
var ai_guess := {1: 360.0, 2: 360.0}

func _physics_process(delta: float) -> void:
	if !can_move: return
	# this does 2 things: checks if it is in fire mode and starts the countdown
	if launch_wait > 0.0:
		launch_wait -= delta
		# once the countdown ended
		if launch_wait <= 0.0:
			modulate.a = 1.0
			play_randbeep()
		return
	#report when collision occurs
	var collided := move_and_collide(movedir*speed*delta)
	if collided:
		#normal line (perpendicular) to surface
		var normal := collided.get_normal()
		#dot product and see if they are opposite direction to run bounce()
		if movedir.dot(normal) < 0.0:
			movedir = movedir.bounce(normal)
		play_randbeep()
		
		
func frost():
	frostyball.visible = true
	main_ball.visible = false
	
func fire():
	fire_ani.visible = true
	fireball.visible = true
	main_ball.visible = false
	
func cursed():
	cursedball.visible = true
	main_ball.visible = false
	
func bounce_paddle(paddle_y, paddle_height):
	# outputs a value between -1 and 1 where -1 is the top of the paddle
	var newdir_y = (global_position.y - paddle_y) / (paddle_height/2)
	movedir.y = newdir_y
	movedir.x *= -1 #flip x direction
	speed += speedinc_bounce
	if GameConfig.selected_mode != "Fire":
		play_randbeep()
	bounced.emit(self)
	
func reset(reset_pos):
	global_position = reset_pos
	speed = start_speed
	movedir.x = [-1, 1].pick_random()
	#pick a rand float and multiply it by -ve or +ve
	movedir.y = randf() * [-1, 1].pick_random()
	can_move = false
	
func launch(direction: Vector2, wait: float):
	movedir = direction
	launch_wait = wait
	can_move = true
	# make it transparent
	modulate.a = 0.5

func get_size():
	return coll_shape.shape.get_rect().size

func play_randbeep():
	var beep : AudioStreamPlayer2D
	if GameConfig.selected_mode == "Fire":
		beep = fire_sound
		beep.volume_db = -25
	elif GameConfig.selected_mode == "Frosty":
		beep = [ice_break_2, ice_break_3, ice_break_5, ice_break_6].pick_random()
	else:
		beep = [beep1, beep2].pick_random()
		beep.volume_db = volume
	if GameConfig.selected_mode != "Cursed":
		beep.pitch_scale = snappedf(randf_range(pitch_range.x, pitch_range.y), 0.2)
	else:
		beep.pitch_scale = snappedf(randf_range(0.4, 0.6), 0.1)
	beep.play()

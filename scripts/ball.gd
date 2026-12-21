extends CharacterBody2D
class_name Ball

@export var speedinc_bounce = 50
@export var pitch_range = Vector2(0.8, 1.4)
@export var volume = -5
@onready var coll_shape = $CollisionShape2D
@onready var beep1 = $Beep1
@onready var beep2 = $Beep2
@onready var frostyball: TextureRect = $frostyball
@onready var main_ball: MeshInstance2D = $main_ball


signal bounced
const start_speed := 500.0
var speed := start_speed
var movedir = Vector2(-1,0.5).normalized() # vectr between -1 and 1
var can_move := false

func _physics_process(delta: float) -> void:
	if !can_move: return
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
	pass

func bounce_paddle(paddle_y, paddle_height):
	# outputs a value between -1 and 1 where -1 is the top of the paddle
	var newdir_y = (global_position.y - paddle_y) / (paddle_height/2)
	movedir.y = newdir_y
	movedir.x *= -1 #flip x direction
	speed += speedinc_bounce
	play_randbeep()
	bounced.emit()
	
func reset(reset_pos):
	global_position = reset_pos
	speed = start_speed
	movedir.x = [-1, 1].pick_random()
	#pick a rand float and multiply it by -ve or +ve
	movedir.y = randf() * [-1, 1].pick_random()
	can_move = false
	
func get_size():
	return coll_shape.shape.get_rect().size

func play_randbeep():
	var beep = [beep1, beep2].pick_random()
	beep.pitch_scale = snappedf(randf_range(pitch_range.x, pitch_range.y), 0.2)
	beep.volume_db = volume
	beep.play()
	

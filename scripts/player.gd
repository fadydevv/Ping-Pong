extends CharacterBody2D

@export_group("Player Settings")
@export_enum("Easy", "Medium", "Hard", "Impossible") var ai_type := "Impossible"
@export var player_type : int
# controlled by game.gd
var is_ai = false

@export_group("Kinematics & Motion")
@export var max_velocity : float = 700.0
@export var acceleration : float = 4200.0
@export var decceleration : float = 3200.0
@export var deadzone_ai : float = 25.0
@export var smoothingdist_ai: float = 110.0

@export_group("Fire Mode")
@export var max_health := 10
@export var danger_time := 0.4
@export var hotter_time := 1.0
@export_subgroup("AI")
@export var safe_top := 150.0
@export var safe_bottom := 570.0
@export var easy_sight : float = 150.0
@export var look_ahead := 1.2 # from medium and up

@onready var coll_shape : CollisionShape2D = $Shape_collision
@onready var frostypic: TextureRect = $Themes/frostypic
@onready var firepic: TextureRect = $Themes/firepic
@onready var cursedpic: TextureRect = $Themes/cursedpic
@onready var main_shape: MeshInstance2D = $Shape
@onready var hitbox: Area2D = $Area2D
@onready var hurt_sound: AudioStreamPlayer2D = $HurtSound

signal died(player_type)
var healthbar: Node
var fire_mode := false
var burn_wait := 0.0 # stores the time interval between every burn (either in danger or hotter)
var is_dead = false

var start_x : float
var ai_target_pos : float = 360.0
var health = 10


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	start_x = position.x

# made this as function not in _ready to prevent being run be4 difficulty is selected
func get_aierror():
	# fire mode has its own error since their movement should be bigger
	if fire_mode:
			if ai_type == "Medium":
				return 220.0
			elif ai_type == "Hard":
				return 120.0
			return 0.0
	if ai_type == "Medium":
		return 160.0
	elif ai_type == "Hard":
		return 130.0
	# if impossible, it will return zero (easy doesnt use error)
	return 0.0

func frost():
	frostypic.visible = true
	main_shape.visible = false
	decceleration = 500
	acceleration = 6000
	
func fire():
	firepic.visible = true
	main_shape.visible = false
	fire_mode = true
	burn_wait = 0.0

func cursed():
	cursedpic.visible = true
	main_shape.visible = false
	
func reset_health():
	is_dead = false
	health = max_health
	burn_wait = 0.0
	healthbar.init_health(health)
	
func take_damage(amount: int):
	# prevent player from taking damage when dead
	if not fire_mode or is_dead:
		return
	health = max(health - amount, 0)
	healthbar.health = health
	hurt_sound.play()
	if health <= 0:
		is_dead = true
		died.emit(player_type)
		
func reset_pos():
	global_position.y = 360

func check_fire(delta:float):
	# subracts the time of each frame
	burn_wait -= delta
	if burn_wait > 0.0:
		return
	# when the area2d of the player overlaps with the fire
	var zones := hitbox.get_overlapping_areas()
	# if the player is fully in the fire, the player will take 2 damage
	if zones.any(func(a): return a.is_in_group("firedanger")):
		take_damage(1)
		burn_wait = danger_time
	if zones.any(func(a): return a.is_in_group("firehotter")):
		take_damage(1)
		burn_wait = hotter_time

func _physics_process(delta: float) -> void:
	var inputdir := 0.0
	if !is_ai:
		if GameConfig.selected_mode != "Friend":
			inputdir = Input.get_axis("Up", "Down")
		else:
			if player_type == 1:
				inputdir = Input.get_axis("Up_L", "Down_L")
			elif player_type == 2:
				inputdir = Input.get_axis("Up_R", "Down_R")
	else:
		if fire_mode:
			inputdir = dodge_movementdir()
		else:
			inputdir = ai_movementdir()
	velocity.x = 0.0
	velocity.y += inputdir * acceleration * delta
	velocity.y = clampf(velocity.y, -max_velocity, max_velocity)
	if inputdir == 0.0:
		velocity.y = move_toward(velocity.y, 0.0, decceleration * delta)
	move_and_slide()
	position.x = start_x
	var half_height = coll_shape.shape.size.y * 0.5
	var top_limit : float = 5 + half_height
	var bottom_limit : float = 715 - half_height
	# prevents the ai from colliding with the fire on the walls
	if is_ai and fire_mode:
		top_limit = safe_top
		bottom_limit = safe_bottom
	# locks the paddle in the borders of the scene
	var clamp_y = clampf(position.y, top_limit, bottom_limit)
	if clamp_y != position.y:
		position.y = clamp_y
		velocity.y = 0.0
	check_fire(delta)
		
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Ball:
		body.bounce_paddle(global_position.y, coll_shape.shape.size.y)
		take_damage(1)

func ai_movementdir():
	var ball = get_tree().get_first_node_in_group("ballgrp")
	if ai_type == "Easy":
		# set target postition to the current position of the ball
		ai_target_pos = ball.global_position.y
	
	# -ve = down, +ve = up
	var disp_target = ai_target_pos - global_position.y
	var abs_dist = abs(disp_target)
	#in deadzone
	if abs_dist <= deadzone_ai:
		return 0.0
	#get magnitude of the push
	#it outputs a percentage of hte distance left
	var stregth := clampf((abs_dist - deadzone_ai)/smoothingdist_ai, 0.2, 1.0)
	#get direction of push and return it
	return sign(disp_target) * stregth

# this function is extremely similar to the ai_movementdir()
# this time it get away from the target
var dodge_pos : float = 360.0
var dodge_effort : float = 1.0

func dodge_movementdir():
	# outputs the heights where the balls will pass through (predicted heights)
	var danger : Array = get_danger_heights()
	# no ball so doesnt move
	if ai_type == "Easy" and danger.is_empty():
		return 0.0
	# if there is danger and the paddle is not safe
	if not danger.is_empty() and not is_safe(dodge_pos, danger):
		pick_dodge_pos(danger)
	
	# after dodge position and effort are decided, we make the paddle move
	# same code as prev. function but replaced with dodge position
	var disp_target = dodge_pos - global_position.y
	var abs_dist = abs(disp_target)
	if abs_dist <= deadzone_ai:
		return 0.0
	var strength := clampf((abs_dist - deadzone_ai) / smoothingdist_ai, 0.2, 1.0)
	return sign(disp_target) * strength * dodge_effort
	
func get_danger_heights():
	var coming := []
	# looks at all the balls in the group
	for ball in get_tree().get_nodes_in_group("ballgrp"):
		# except the ones that will be deleted
		if ball.is_queued_for_deletion():
			continue
		# x distance between paddle and the ball
		var distance : float = global_position.x - ball.global_position.x
		# how much is left until it reaches the paddle (time = distance/speed)
		var seconds : float = distance / (ball.movedir.x * ball.speed)
		# the ball passed the paddle
		if seconds < -0.01:
			continue
		# take the ball's delay into account
		seconds += ball.launch_wait
		# if the distance is in the range of the easy ai's sight
		if ai_type == "Easy":
			if abs(distance) <= easy_sight:
				coming.append([seconds, ball.global_position.y])
		# if the time before the collision is near
		elif seconds <= look_ahead:
			# adds the time left and the ai guess for the ball in the array
			coming.append([seconds, ball.ai_guess[player_type]])
	# sorts the predictions by the ball that will collide soonest
	coming.sort_custom(func(a,b): return a[0] < b[0])
	# returns the sequence of heights the paddle has to move through
	return coming.map(func(item): return item[1])

func is_safe(spot: float, danger: Array) -> bool:
	# it sees if the suggested spot is far away from the height where the ball will pass through
	# then it loop through all of the height values in the "danger" array
	# if spot chosn is far from any of the height of the balls it will output true
	return danger.all(func(height): return abs(spot - height) >= 150.0)

func pick_dodge_pos(danger:Array):
	# tries 30 attempts to randomly pick a spot and see if it is safe
	for attempt in 30:
		var spot := randf_range(150.0, 570.0)
		if is_safe(spot, danger):
			dodge_pos = spot
			dodge_effort = randf_range(0.6, 1.0)
			return
	# if all of the attempts failed, it picks a random spot away from the most urgent ball height
	while abs(dodge_pos - danger[0]) < 150.0:
		dodge_pos = randf_range(150.0, 570.0)
		dodge_effort = randf_range(0.6, 1.0)

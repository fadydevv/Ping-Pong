extends CharacterBody2D

@export_group("Player Settings")
@export var is_ai = false
@export_enum("Easy", "Medium", "Hard", "Impossible") var ai_type := "Easy"
@export var player_type : int

@export_group("Kinematics & Motion")
@export var max_velocity : float = 700.0
@export var acceleration : float = 4200.0
@export var decceleration : float = 3200.0
@export var deadzone_ai : float = 25.0
@export var smoothingdist_ai: float = 110.0

@onready var coll_shape : CollisionShape2D = $Shape_collision
@onready var frostypic: TextureRect = $frostypic
@onready var main_shape: MeshInstance2D = $Shape



static var active_player := 1
var ai_error : float = 0.0
var start_x : float
var ai_target_pos : float = 360.0
var up_in := "Up"
var down_in := "Down"


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	start_x = position.x
	if player_type == 2:
		up_in += "_2"
		down_in += "_2"
	if ai_type == "Medium":
		ai_error = 160.0
	elif ai_type == "Hard":
		ai_error = 130.0
	elif ai_type == "Impossible":
		ai_error = 0.0
		
func frost():
	frostypic.visible = true
	main_shape.visible = false
	decceleration = 500
	acceleration = 6000

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Player2"):
		active_player = 2
	elif Input.is_action_just_pressed("Player1"):
		active_player = 1
		
	var inputdir := 0.0
	
	if !is_ai:
		if active_player == player_type:
			inputdir = Input.get_axis(up_in, down_in)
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
	# made this rather than position = clampf
	# since it makes movement smoother by turning vel. to 0 directly
	var clamp_y = clampf(position.y, 5 + half_height, 715 - half_height)
	if clamp_y != position.y:
		position.y = clamp_y
		velocity.y = 0.0
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Ball:
		body.bounce_paddle(global_position.y, coll_shape.shape.size.y)

func ai_movementdir():
	# -ve = down, +ve = up
	var disp_target = ai_target_pos - global_position.y
	var abs_dist = abs(disp_target)
	
	if ai_type == "Easy":
		var ball = get_tree().get_first_node_in_group("ballgrp")
		# set target postition to the current position of the ball
		ai_target_pos = ball.global_position.y
	
	#in deadzone
	if abs_dist <= deadzone_ai:
		return 0
	#get magnitude of the push
	#it outputs a percentage of hte distance left
	var stregth := clampf((abs_dist - deadzone_ai)/smoothingdist_ai, 0.2, 1.0)
	#get direction of push and return it
	return sign(disp_target) * stregth

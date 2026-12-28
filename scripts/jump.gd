extends Node2D

@onready var jumpani: AnimatedSprite2D = $Animation/jumpani
@onready var jumpsound: AudioStreamPlayer2D = $jumpsound
@onready var jumptime: Timer = $jumptime
	
func jumpscare():
	jumpsound.play()
	jumpani.visible = true
	jumpani.play()
	await jumpsound.finished
	jumpani.visible = false
	# to not trigger the jump again
	GameConfig.jump = false

func _on_jumptime_timeout() -> void:
	jumpscare()

func jumptime_clock():
	jumptime.start()

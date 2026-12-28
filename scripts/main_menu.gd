extends Control

@onready var click: AudioStreamPlayer2D = $SoundsUI/Click
@onready var pop: AudioStreamPlayer2D = $SoundsUI/Pop
@onready var start: Button = $VBoxContainer/start
@onready var options: Button = $VBoxContainer/options
@onready var exit: Button = $VBoxContainer/exit

func _ready() -> void:
	start.mouse_entered.connect(popping)
	options.mouse_entered.connect(popping)
	exit.mouse_entered.connect(popping)

func _on_start_pressed() -> void:
	click.play()
	await click.finished
	get_tree().change_scene_to_file("res://scenes/game_modes.tscn")


func _on_options_pressed() -> void:
	click.play()
	await click.finished
	pass # Replace with function body.


func _on_exit_pressed() -> void:
	click.play()
	await click.finished
	get_tree().quit()
	
func popping():
	pop.play()

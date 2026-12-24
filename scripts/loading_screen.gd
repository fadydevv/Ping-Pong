extends Control

@onready var label: Label = $loading

var t := 0.0
var endt := randi_range(2, 6)

func _process(delta: float) -> void:
	t += delta * 2.5
	label.text = "Loading" + ".".repeat(int(t) % 4)
	
	# randomises the loading time
	if int(t) == endt:
		get_tree().change_scene_to_file("res://scenes/main.tscn")

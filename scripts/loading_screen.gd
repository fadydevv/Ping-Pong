extends Control

@onready var label: Label = $loading

var t := 0.0
var endt := randi_range(2, 6)

func _process(delta: float) -> void:
	t += delta * 2.5
	if GameConfig.selected_mode != "Cursed":
		label.text = "Loading" + ".".repeat(int(t) % 4)
	else:
		label.text = "You shouldn't be here..."
		label.add_theme_font_size_override("font_size", 100)
		label.add_theme_color_override("font_color", Color.RED)
	
	# randomises the loading time
	if int(t) == endt:
		get_tree().change_scene_to_file("res://scenes/main.tscn")

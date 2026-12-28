extends AudioStreamPlayer2D


func _process(_delta: float) -> void:
	if GameConfig.selected_mode != "Demo":
		if playing:
			stop()
	if GameConfig.selected_mode == "Demo":
		if not playing:
			play()

func _on_finished() -> void:
	play()

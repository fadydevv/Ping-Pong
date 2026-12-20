extends Area2D

@export var detector_type: int

signal ball_out(detector_type)

func _on_body_entered(body: Node2D) -> void:
	if body is Ball:
		ball_out.emit(detector_type)

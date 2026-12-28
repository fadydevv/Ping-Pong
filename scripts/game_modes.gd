extends Control

@onready var scroll: ScrollContainer = $ScrollContainer
@onready var cards: HBoxContainer = $ScrollContainer/HBoxContainer
@onready var left: Button = $Buttons/Left
@onready var right: Button = $Buttons/Right
@onready var click: AudioStreamPlayer2D = $SoundsUI/Click
@onready var pop: AudioStreamPlayer2D = $SoundsUI/Pop

var target := 0


func _ready() -> void:
	left.pressed.connect(slide.bind(-1))
	right.pressed.connect(slide.bind(1))
	left.mouse_entered.connect(popping)
	right.mouse_entered.connect(popping)
	slide(0)

func slide(dir: int):
	click.play()
	var step := int(cards.get_child(0).size.x) + cards.get_theme_constant("separation")
	var max_scroll := int(cards.size.x - scroll.size.x)
	target = clampi(target + dir * step, 0, max_scroll)
	left.visible = target > 0
	right.visible = target < max_scroll
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(scroll, "scroll_horizontal", target, 0.3)
	
func popping():
	pop.play()

extends Panel

@export_enum("Classic", "Frosty", "Fire", "Friend") var mode : String
@onready var slider: HSlider = $Contents/Slider
@onready var difficulty_indicator: Label = $Contents/DifficultyIndicator
@onready var game_modes: Control = $"../../.."
@onready var click: AudioStreamPlayer2D = $"../../../SoundsUI/Click"
@onready var pop: AudioStreamPlayer2D = $"../../../SoundsUI/Pop"


signal play_info(mode: String, diff_ai: String)

const difficulties := ["Easy", "Medium", "Hard"]

const diff_colours := [
	Color("#00ac00"),
	Color("#c8b400"),
	Color("#c41400")
]
var selected_diff := "Easy"

func _ready() -> void:
	if GameConfig.selected_mode != "Friend":
		#if slider moves
		slider.value_changed.connect(slider_change)
		play_info.connect(GameConfig.game_info)
	if GameConfig.jump == true:
		Jump.jumptime_clock()
	
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Quit"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
func slider_change(value:float):
	click.play()
	# gets the filtered position of the slider
	var index : int = clamp(int(round(value)), 0, 2)
	selected_diff = difficulties[index]
	# changes text and colour depending on diff.
	difficulty_indicator.text = difficulties[index]
	difficulty_indicator.add_theme_color_override("font_color", diff_colours[index])
#once button is pressed, signal the info. to game config
func _on_play_pressed() -> void:
	click.play()
	await click.finished
	if GameConfig.jump == false:
		play_info.emit(mode, selected_diff)

func _on_play_mouse_entered() -> void:
	pop.play()

# unrelated to this script
# this is for the secret gamemode
func _on_button_pressed() -> void:
	play_info.emit("Cursed", "Impossible")

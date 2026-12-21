extends ProgressBar

@onready var damage_bar: ProgressBar = $DamageBar
@onready var timer: Timer = $Timer

# when health is set as a new val., it runs set_health
var health = 0: set = set_health

func set_health(new_health):
	# saves prev health
	var prev_health = health
	# clamp health between max value and new health
	health = min(max_value, new_health)
	#set the bar's value to health
	value = health
	# if it took damage
	if health < prev_health:
		timer.start()
	# if no change
	else:
		damage_bar.value = health

func init_health(_health):
	health = _health
	max_value = health
	value = health
	damage_bar.max_value = health
	damage_bar.value = health
	

func _on_timer_timeout():
	#give some time for the damage to settle
	damage_bar.value = health

@tool
class_name StarterGear extends Gear

@export var target_rpm: float = 30.0
@export var motor_acceleration: float = 2.0

var motor_velocity: float = 0.0
var motor_change: float = 0.0

func _init() -> void:
	color = Color(0.3, 0.3, 0.3)

func _get_variant() -> String:
	return "o"

func step_motor(delta: float) -> void:
	var previous: float = motor_velocity
	motor_velocity = move_toward(previous, target_rpm * TAU / 60.0, motor_acceleration * delta)
	motor_change = (motor_velocity - previous) / delta

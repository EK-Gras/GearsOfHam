@tool
class_name RotatingPart extends DraggablePart

var angular_velocity: float = 0.0 # radians / sec
var angular_acceleration: float = 0.0 # radians / sec^2
var speed_ratio: float = 0.0 # self.speed / source.speed, 0 = not driven
var jammed: bool = false

var is_spinning: bool:
	get:
		return not is_zero_approx(angular_velocity)

var rpm: float:
	get:
		return angular_velocity * 60.0 / TAU # Radians per sec to degrees per minute

# =========================================================
# SETTING UP FUNCTIONS FOR OVERWRITE IN INHERITENCE CLASSES
# =========================================================

# Radius where motion is transferred
func get_pitch_radius() -> float:
	return 0.0

func get_radial_acceleration() -> float:
	return angular_velocity * angular_velocity * get_pitch_radius()

func set_motion(velocity: float, acceleration: float) -> void:
	angular_velocity = velocity
	angular_acceleration = acceleration

func advance(delta: float) -> void:
	rotation += angular_velocity * delta

class_name WinGoal extends Resource

enum Goal { SPIN, AT_LEAST_RPM, EXACT_RPM }
enum Direction { ANY, CLOCKWISE, COUNTERCLOCKWISE }

@export_category("WIN CONDITIONS")
@export_node_path("Node2D") var target_gear: NodePath
@export var goal: Goal = Goal.SPIN
@export var direction: Direction = Direction.ANY

# Ignored for spin
@export_category("RPM CONDITION VARIABLES")
@export var goal_rpm: float = 15.0
@export var rpm_tolerance: float = 0.1 # Epsilon-nhood
@export var hold_time: float = 1.0

func is_met(gear: Gear) -> bool:
	
	if not gear.is_spinning:
		return false
	if direction == Direction.CLOCKWISE and gear.rpm < 0.0:
		return false
	if direction == Direction.COUNTERCLOCKWISE and gear.rpm > 0.0:
		return false
	
	var speed: float = absf(gear.rpm)
	match goal:
		Goal.AT_LEAST_RPM: return speed >= goal_rpm - rpm_tolerance
		Goal.EXACT_RPM: return absf(speed - goal_rpm) <= rpm_tolerance
	return true

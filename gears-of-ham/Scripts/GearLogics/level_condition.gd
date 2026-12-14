class_name LevelCondition extends Node

signal level_won

enum Goal { SPIN, AT_LEAST_RPM, EXACT_RPM }
enum Direction { ANY, CLOCKWISE, COUNTERCLOCKWISE }

@export_category("WIN CONDITIONS")
@export var target_gear: Gear
@export var goal: Goal = Goal.SPIN
@export var direction: Direction = Direction.ANY

# Ignored for spin
@export_category("RPM CONDITION VARIABLES")
@export var goal_rpm: float = 15.0
@export var rpm_tolerance: float = 0.1 # Epsilon-nhood
@export var hold_time: float = 1.0

@export_category("ON WIN TRANSITION")
@export var win_path: String = ""

var is_won: bool = false
var _held: float = 0.0

func _process(delta: float) -> void:
	
	if is_won or target_gear == null:
		return
		
	_held = _held + delta if is_met() else 0.0
	
	if _held >= hold_time:
		is_won = true
		print("LEVEL WON")
		level_won.emit()
		
		#if not win_path.is_empty():
		#	var timer: SceneTreeTimer = get_tree().create_timer(0.5)
		#	var transition: Callable = func(): get_tree().change_scene_to_file(win_path)
		#	timer.timeout.connect(transition)
		
func is_met() -> bool:
	
	if not target_gear.is_spinning:
		return false
	if direction == Direction.CLOCKWISE and target_gear.rpm < 0.0:
		return false
	if direction == Direction.COUNTERCLOCKWISE and target_gear.rpm > 0.0:
		return false
	
	var speed: float = absf(target_gear.rpm)
	match goal:
		Goal.AT_LEAST_RPM: return speed >= goal_rpm - rpm_tolerance
		Goal.EXACT_RPM: return absf(speed - goal_rpm) <= rpm_tolerance
	return true

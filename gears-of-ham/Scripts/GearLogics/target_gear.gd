@tool
class_name TargetGear extends Gear

var goal: WinGoal = null:
	set(value):
		goal = value
		queue_redraw()

func _get_variant() -> String:
	return "b"

func _get_arrow_dir() -> int:
	if goal == null:
		return 0
	match goal.direction:
		WinGoal.Direction.CLOCKWISE: return 1
		WinGoal.Direction.COUNTERCLOCKWISE: return -1
	return 0

func _draw_extras(font: Font, inner: float) -> void:
	
	if goal == null:
		return
	
	var text: String
	if goal.goal == WinGoal.Goal.SPIN:
		text = "TARGET\nSPIN"
	else:
		text = "TARGET\n%d RPM" % [roundi(goal.goal_rpm)]
	
	var font_size: int = clampi(roundi(inner * 0.5), 15, 25)
	var base_radius: float = get_pitch_radius() + TOOTH_HEIGHT * 4.0
	
	_draw_arc_text(font, text, base_radius, font_size)

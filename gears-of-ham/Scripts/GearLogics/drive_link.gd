class_name DriveLink extends RefCounted

var a: RotatingPart
var b: RotatingPart

func _init(p_a: RotatingPart, p_b: RotatingPart) -> void:
	a = p_a
	b = p_b

func touches(part: RotatingPart) -> bool:
	return part == a or part == b

func other(part: RotatingPart) -> RotatingPart:
	return b if part == a else a

func ratio_from(_from: RotatingPart) -> float:
	return 1.0

# Might mess with, idk for now
func align(_from: RotatingPart) -> void:
	return

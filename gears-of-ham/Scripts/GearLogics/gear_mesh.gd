class_name GearMesh extends DriveLink

const TOLERANCE: float = 10.0

static func can_mesh(first: Gear, second: Gear) -> bool:
	var ideal: float = first.get_pitch_radius() + second.get_pitch_radius()
	return absf(first.position.distance_to(second.position) - ideal) <= TOLERANCE

func ratio_from(from: RotatingPart) -> float:
	return -float((from as Gear).teeth) / float((other(from) as Gear).teeth)
	
#func align(_from: RotatingPart) -> void:

@tool
class_name Conveyor extends DraggablePart

const END_A: int = 0
const END_B: int = 1
const NONE: int = -1
const HANDLE_RADIUS: float = 32.0
const LINE_GRAB: float = 10.0
const BAND_GAP: float = 16.0
const BAND_RADIUS: float = 32.0
const ARC_STEPS: int = 32
const CURSOR_THICKNESS: float = 4.0
const CONVEYOR_THICKNESS: float = 16.0
const INNER_TO_OUTER: float = 0.5

const BELT_COLOR := Color(0.65, 0.65, 0.65, 1.0)
const BELT_INNER := Color(0.35, 0.35, 0.35, 1.0)
const JAM_COLOR := Color(0.5, 0.1, 0.1)

@export var gear_a: Gear:
	set(value):
		gear_a = value
		queue_redraw()

@export var gear_b: Gear:
	set(value):
		gear_b = value
		queue_redraw()

var home: InventoryGearButton = null
var drag_end: int = NONE # end being dragged currently
var dragged_end: int = NONE # End that was just dropped
var drag_point := Vector2.ZERO # INITIAL DRAG POSITION
var previous_gear: Gear = null

func _init() -> void:
	z_index = 1

# ============
# END HANDLING
# ============

func get_gear(end: int) -> Gear:
	return gear_a if end == END_A else gear_b

func set_gear(end: int, gear: Gear) -> void:
	if end == END_A:
		gear_a = gear
	else:
		gear_b = gear

func is_empty() -> bool:
	return gear_a == null and gear_b == null and drag_end == NONE

func is_linked() -> bool:
	return gear_a != null and gear_b != null and gear_a != gear_b

func get_end_global(end: int) -> Vector2:
	
	if end == drag_end:
		return drag_point
	
	var gear: Gear = get_gear(end)
	if gear != null:
		return gear.global_position
	
	var anchor: Gear = get_gear(1 - end)
	if anchor == null:
		return drag_point if drag_end != NONE else global_position
	
	return anchor.global_position + Vector2.RIGHT * (anchor.get_pitch_radius() + Gear.TOOTH_HEIGHT + HANDLE_RADIUS + 6.0)

func pick_end(global_point: Vector2) -> int:
	
	if get_end_global(END_B).distance_to(global_point) <= HANDLE_RADIUS:
		return END_B
	if get_end_global(END_A).distance_to(global_point) <= HANDLE_RADIUS:
		return END_A
	return NONE

func is_near_line(global_point: Vector2) -> bool:
	var closest: Vector2 = Geometry2D.get_closest_point_to_segment(global_point, get_end_global(END_A), get_end_global(END_B))
	return closest.distance_to(global_point) <= LINE_GRAB

func begin_end_drag(end: int, global_point: Vector2) -> void:
	
	previous_gear = get_gear(end)
	set_gear(end, null)
	drag_end = end
	drag_point = global_point
	is_selected = true

func _process(_delta: float) -> void:
	
	queue_redraw()
	
	if drag_end == NONE:
		return
	
	drag_point = get_global_mouse_position()
	
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		dragged_end = drag_end
		drag_end = NONE
		is_selected = false
		placed.emit(self)

# =======
# DRAWING
# =======

func get_band_points() -> PackedVector2Array:
	
	var points := PackedVector2Array()
	if not is_linked():
		return points
	
	var c1: Vector2 = to_local(gear_a.global_position)
	var c2: Vector2 = to_local(gear_b.global_position)
	
	if c1.distance_to(c2) <  0.01:
		return points
	
	var base: float = (c2 - c1).angle()
	
	for i in range(ARC_STEPS + 1):
		var angle: float = base + PI * 0.5 + PI * float(i) / ARC_STEPS
		points.append(c1 + Vector2.from_angle(angle) * BAND_RADIUS)
	
	for i in range(ARC_STEPS + 1):
		var angle: float = base - PI * 0.5 + PI * float(i) / ARC_STEPS
		points.append(c2 + Vector2.from_angle(angle) * BAND_RADIUS)
	
	points.append(points[0])
	return points

func _draw() -> void:
	
	var is_jammed: bool = (gear_a != null and gear_a.jammed) or (gear_b != null and gear_b.jammed)
	var outer: Color = JAM_COLOR if is_jammed else BELT_COLOR
	
	var band: PackedVector2Array = get_band_points()
	if not band.is_empty():
		draw_polyline(band, outer, CONVEYOR_THICKNESS, true)
		draw_polyline(band, BELT_INNER, INNER_TO_OUTER * CONVEYOR_THICKNESS, true)
		return
	
	var a: Vector2 = to_local(get_end_global(END_A))
	var b: Vector2 = to_local(get_end_global(END_B))
	
	if a.distance_to(b) > 1.0:
		draw_dashed_line(a, b, BELT_INNER, 3.0, 10.0)
	
	for end in [END_A, END_B]:
		var point: Vector2 = a if end == END_A else b
		if get_gear(end) != null:
			draw_circle(point, HANDLE_RADIUS * 0.7, outer)
			draw_circle(point, HANDLE_RADIUS * 0.35, BELT_INNER)
		else:
			draw_arc(point, HANDLE_RADIUS, 0.0, TAU, 24, BELT_INNER, CURSOR_THICKNESS)

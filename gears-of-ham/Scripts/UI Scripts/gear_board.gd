class_name GearBoard extends Control

const LEVEL_CLEAR_ANIM = preload("res://Scenes/AnimatedSprites/level_clear_anim.tscn")

const SNAP_DISTANCE: float = 24.0

@export var inventory: Container

var links: Array[DriveLink] = []

func _ready() -> void:
	for child in inventory.get_children():
		if child is InventoryGearButton:
			child.spawn_requested.connect(spawn_from)
	
	for child in get_children():
		if child is DraggablePart:
			child.placed.connect(_on_part_placed)
	
	rebuild()

# ===========
# GEAR LOGICS
# ===========

func get_gears() -> Array[Gear]:
	var gears: Array[Gear] = []
	for child in get_children():
		if child is Gear and not child.is_queued_for_deletion():
			gears.append(child)
	return gears

func count_player_gears() -> int:
	var count: int = 0
	for gear in get_gears():
		if not (gear is StarterGear or gear is TargetGear):
			count += 1
	return count

func get_conveyors() -> Array[Conveyor]:
	var belts: Array[Conveyor] = []
	for child in get_children():
		if child is Conveyor and not child.is_queued_for_deletion():
			belts.append(child)
	return belts

func _gear_at(global_point: Vector2) -> Gear:
	var gears: Array[Gear] = get_gears()
	gears.reverse()
	for gear in gears:
		if gear.global_position.distance_to(global_point) <= gear.get_pitch_radius() + Gear.TOOTH_HEIGHT:
			return gear
	return null

# =====================
# SPAWNING AND REMOVING
# =====================

func spawn_from(button: InventoryGearButton) -> void:
	
	if button.count <= 0:
		return
	button.count -= 1
	
	if button.kind == InventoryGearButton.Kind.CONVEYOR:
		_spawn_conveyor(button)
	else:
		_spawn_gear(button)

func _spawn_gear(button: InventoryGearButton) -> void:
	
	var gear := Gear.new()
	gear.teeth = button.teeth
	gear.home = button
	gear.movable = true
	gear.is_new = true
	add_child(gear)
	gear.placed.connect(_on_gear_placed)
	gear.global_position = get_global_mouse_position()
	gear.begin_drag(gear.global_position)

func _spawn_conveyor(button: InventoryGearButton) -> void:
	
	var belt := Conveyor.new()
	belt.home = button
	belt.movable = true
	add_child(belt)
	belt.placed.connect(_on_part_placed)
	belt.begin_end_drag(Conveyor.END_A, get_global_mouse_position())

func remove_gear(gear: Gear) -> void:
	
	if gear.home != null:
		gear.home.count += 1
	
	for belt in get_conveyors():
		if belt.gear_a == gear:
			belt.gear_a = null
		if belt.gear_b == gear:
			belt.gear_b = null
		if belt.is_empty():
			remove_conveyor(belt)
	
	remove_child(gear)
	gear.queue_free()
	rebuild()

func remove_conveyor(belt: Conveyor) -> void:
	
	if belt.home != null:
		belt.home.count += 1
	remove_child(belt)
	belt.queue_free()
	rebuild()

# =====
# INPUT
# =====

func _input(event: InputEvent) -> void:
	
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	
	var point: Vector2 = get_global_mouse_position()
	if not get_global_rect().has_point(point):
		return
	
	var handled: bool = false
	if click.button_index == MOUSE_BUTTON_LEFT:
		handled = _grab_at(point)
	elif click.button_index == MOUSE_BUTTON_RIGHT:
		handled = _delete_at(point)
	
	if handled:
		get_viewport().set_input_as_handled()

func _grab_at(point: Vector2) -> bool:
	
	var belts: Array[Conveyor] = get_conveyors()
	belts.reverse()
	
	for belt in belts:
		if not belt.movable:
			continue
		var end: int = belt.pick_end(point)
		if end != Conveyor.NONE:
			belt.begin_end_drag(end, point)
			rebuild()
			return true
	
	var gears: Array[Gear] = get_gears()
	gears.reverse()
	
	for gear in gears:
		if gear.movable and gear.contains_global_point(point):
			gear.begin_drag(point)
			rebuild()
			return true
	
	return false

func _delete_at(point: Vector2) -> bool:
	
	var belts: Array[Conveyor] = get_conveyors()
	belts.reverse()
	
	for belt in belts:
		if belt.movable and belt.pick_end(point) != Conveyor.NONE:
			remove_conveyor(belt)
			return true
	
	var gears: Array[Gear] = get_gears()
	gears.reverse()
	
	for gear in gears:
		if gear.movable and gear.home != null and gear.contains_global_point(point):
			remove_gear(gear)
			return true
	
	for belt in belts:
		if belt.movable and belt.is_near_line(point):
			remove_conveyor(belt)
			return true
	
	return false

# =======
# PLACING
# =======

func _on_part_placed(part: DraggablePart) -> void:
	if part is Gear:
		_on_gear_placed(part)
	elif part is Conveyor:
		_on_conveyor_placed(part)

func _on_gear_placed(gear: Gear) -> void:
	
	if not get_global_rect().has_point(gear.global_position):
		if gear.home != null:
			remove_gear(gear)
			return
		gear.position = gear.drag_origin
	
	gear.snap_to_neighbors(SNAP_DISTANCE)
	
	if _overlaps(gear):
		if gear.is_new:
			remove_gear(gear)
			return
		gear.position = gear.drag_origin
	
	gear.is_new = false
	rebuild()

func _on_conveyor_placed(belt: Conveyor) -> void:
	
	var end: int = belt.dragged_end
	var gear: Gear = null
	
	if get_global_rect().has_point(belt.drag_point):
		gear = _gear_at(belt.drag_point)
	elif belt.home != null:
		remove_conveyor(belt)
		return
	
	if gear == null or gear == belt.get_gear(1 - end):
		gear = belt.previous_gear
	
	belt.set_gear(end, gear)
	
	if belt.is_empty():
		remove_conveyor(belt)
		return
		
	rebuild()

func _overlaps(gear: Gear) -> bool:
	
	for other in get_gears():
		if other == gear:
			continue
		var minimum: float = gear.get_pitch_radius() + other.get_pitch_radius() - GearMesh.TOLERANCE
		if gear.position.distance_to(other.position) < minimum:
			return true
			
	return false

# =============
# SOLVING LINKS
# =============

func rebuild() -> void:
	
	var gears: Array[Gear] = get_gears()
	links.clear()
	
	for i in gears.size():
		gears[i].source = null
		gears[i].speed_ratio = 0.0
		gears[i].set_jammed(false)
		for j in range(i + 1, gears.size()):
			if gears[i].is_selected or gears[j].is_selected:
				continue
			if GearMesh.can_mesh(gears[i], gears[j]):
				links.append(GearMesh.new(gears[i], gears[j]))
	
	for belt in get_conveyors():
		if belt.is_linked() and not belt.gear_a.is_selected and not belt.gear_b.is_selected:
			links.append(ConveyorLink.new(belt.gear_a, belt.gear_b))
	
	for gear in gears:
		if gear is StarterGear and gear.source == null:
			_solve(gear)
	
# Walks out from start gear and multiplies ratios along way
func _solve(starter: StarterGear) -> void:
	
	starter.source = starter
	starter.speed_ratio = 1.0
	var group: Array[Gear] = [starter]
	var is_jammed: bool = false
	var index: int = 0
	
	while index < group.size():
		
		var gear: Gear = group[index]
		index += 1
		
		for link in links:
			if not link.touches(gear):
				continue
			var next := link.other(gear) as Gear
			var ratio: float = gear.speed_ratio * link.ratio_from(gear)
			if next.source == null:
				next.source = starter
				next.speed_ratio = ratio
				group.append(next)
				link.align(gear)
			elif not is_equal_approx(next.speed_ratio, ratio):
				is_jammed = true
				
	for gear in group:
		if gear is StarterGear and not is_equal_approx(gear.target_rpm, starter.target_rpm * gear.speed_ratio):
			is_jammed = true
	
	if is_jammed:
		for gear in group:
			gear.speed_ratio = 0.0
			gear.set_jammed(true)

# ========
# OUTLINES
# ========

func _update_outlines() -> void:
	
	var gears: Array[Gear] = get_gears()
	var lit: Gear = null
	
	var held: Gear = null
	for gear in gears:
		if gear.is_selected:
			held = gear
			break
	
	if held != null:
		lit = held.find_snap_target(SNAP_DISTANCE)
	else:
		var point: Vector2 = get_global_mouse_position()
		if get_global_rect().has_point(point):
			gears.reverse()
			for gear in gears:
				if gear.movable and gear.contains_global_point(point):
					lit = gear
					break
	
	for gear in gears:
		gear.is_outline = gear == lit

func _process(delta: float) -> void:
	
	_update_outlines()
	
	if delta <= 0.0:
		return
	
	var gears: Array[Gear] = get_gears()
	
	for gear in gears:
		if gear is StarterGear:
			gear.step_motor(delta)
	
	for gear in gears:
		if gear.source == null:
			gear.set_motion(0.0, 0.0)
		else:
			gear.set_motion(gear.source.motor_velocity * gear.speed_ratio, gear.source.motor_change * gear.speed_ratio)
		gear.advance(delta)

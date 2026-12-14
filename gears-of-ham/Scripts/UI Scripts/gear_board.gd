class_name GearBoard extends Control

const SNAP_DISTANCE: float = 24.0

@export var inventory: Container

var links: Array[DriveLink] = []

func _ready() -> void:
	for child in inventory.get_children():
		if child is InventoryGearButton:
			child.spawn_requested.connect(spawn_gear)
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

func spawn_gear(button: InventoryGearButton) -> void:
	
	if button.count <= 0:
		return
	button.count -= 1
	
	var gear := Gear.new()
	gear.teeth = button.teeth
	gear.home = button
	gear.movable = true
	gear.is_new = true
	add_child(gear)
	gear.placed.connect(_on_gear_placed)
	gear.global_position = get_global_mouse_position()
	gear.begin_drag(gear.global_position)

func remove_gear(gear: Gear) -> void:
	gear.home.count += 1
	remove_child(gear)
	gear.queue_free()
	rebuild()

func _gui_input(event: InputEvent) -> void:
	
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	
	var global_point: Vector2 = get_global_transform() * click.position
	var gears: Array[Gear] = get_gears()
	gears.reverse()
	
	for gear in gears:
		if not gear.movable or not gear.contains_global_point(global_point):
			continue
		if click.button_index == MOUSE_BUTTON_LEFT:
			gear.begin_drag(global_point)
			rebuild()
		elif click.button_index == MOUSE_BUTTON_RIGHT:
			remove_gear(gear)
		accept_event()
		return

func _on_gear_placed(part: DraggablePart) -> void:
	
	var gear := part as Gear
	print("teeth: %d, pos: (%d, %d), board: (%d, %d)" % [gear.teeth, gear.position.x, gear.position.y, size.x, size.y])
	
	if not Rect2(Vector2.ZERO, size).has_point(gear.position):
		remove_gear(gear)
		return
	
	gear.snap_to_neighbors(SNAP_DISTANCE)
	print("overlaps=" + str(_overlaps(gear)))
	
	if _overlaps(gear):
		if gear.is_new:
			remove_gear(gear)
			return
		gear.position = gear.drag_origin
	
	gear.is_new = false
	rebuild()

func _overlaps(gear: Gear) -> bool:
	
	for other in get_gears():
		if other == gear:
			continue
		var minimum: float = gear.get_pitch_radius() + other.get_pitch_radius() - GearMesh.TOLERANCE
		if gear.position.distance_to(other.position) < minimum:
			return true
			
	return false
	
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
	
func _process(delta: float) -> void:
	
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

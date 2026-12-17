@tool
class_name Gear extends RotatingPart

const TOOTH_ARC: float = 15.0 # SHARED TOOTH SIZE
const TOOTH_HEIGHT: float = 8.0
const JAM_COLOR := Color(0.2, 0.05, 0.05)

@export_enum("8:8", "10:10", "12:12", "16:16") var teeth: int = 8:
	set(value):
		teeth = value
		queue_redraw()

@export var color := Color(0.3, 0.3, 0.3):
	set(value):
		color = value
		queue_redraw()

@export var show_rpm: bool = true
@export var show_teethnum: bool = true
@export_tool_button("Snap to neighbors") var snap_action: Callable = _snap_in_editor

var source: StarterGear = null
var home: InventoryGearButton = null

# =================
# METHOD OVERWRITES
# =================

func get_pitch_radius() -> float:
	return TOOTH_ARC * teeth / 2.0

func contains_global_point(global_point: Vector2) -> bool:
	return to_local(global_point).length() <= get_pitch_radius() + TOOTH_HEIGHT

func set_jammed(value: bool) -> void:
	jammed = value
	queue_redraw()

func snap_to_neighbors(max_distance: float) -> void:
	
	var best_error: float = max_distance
	var best_position: Vector2 = position
	
	for other in get_parent().get_children():
		if other == self or not other is Gear:
			continue
		
		var ideal: float = get_pitch_radius() + other.get_pitch_radius()
		var offset: Vector2 = position - other.position
		var error: float = absf(offset.length() - ideal)
		
		if error < best_error:
			best_error = error
			best_position = other.position + offset.normalized() * ideal
	
	position = best_position

func _snap_in_editor() -> void:
	snap_to_neighbors(64.0)

func advance(delta: float) -> void:
	super(delta)
	if show_rpm:
		queue_redraw()

# =======
# DRAWING
# =======

func _draw() -> void:
	
	var step: float = TAU / teeth
	var outer: float = get_pitch_radius() + TOOTH_HEIGHT
	var inner: float = get_pitch_radius() - TOOTH_HEIGHT
	var points := PackedVector2Array()
	var font_size = 32
	var text_pos_offset_top = Vector2(-80, 30)
	var text_pos_offset_bot =Vector2(-80, -20)
	var text_box_width = 160.0
	var size = 4
	
	for i in teeth:
		
		var a: float = i * step
		
		points.append(Vector2.from_angle(a - step * 0.3) * inner)
		points.append(Vector2.from_angle(a - step * 0.15) * outer)
		points.append(Vector2.from_angle(a + step * 0.15) * outer)
		points.append(Vector2.from_angle(a + step * 0.3) * inner)
		points.append(Vector2.from_angle(a + step * 0.5) * inner)
	
	draw_colored_polygon(points, JAM_COLOR if jammed else color)
	draw_circle(Vector2.ZERO, 5.0, Color.BLACK)
	draw_line(Vector2.ZERO, Vector2(inner * 0.8, 0.0), Color.BLACK, 2.0)
	
	if show_rpm and not Engine.is_editor_hint():
		draw_set_transform(Vector2.ZERO, -rotation) # Undo gear rotation so text is consistent
		var font: Font = ThemeDB.fallback_font
		draw_string_outline(font, text_pos_offset_top, "%.1f" % rpm, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, size, Color.BLACK)
		draw_string(font, text_pos_offset_top, "%.1f" % rpm, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, Color.WHITE)
		
	if show_rpm and not Engine.is_editor_hint():
		draw_set_transform(Vector2.ZERO, -rotation) # Undo gear rotation so text is consistent
		var font: Font = ThemeDB.fallback_font
		draw_string_outline(font, text_pos_offset_bot, "%d teeth" % teeth, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, size, Color.BLACK)
		draw_string(font, text_pos_offset_bot, "%d teeth" % teeth, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, Color.WHITE)

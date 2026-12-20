@tool
class_name Gear extends RotatingPart

const OUTLINE_GLOW_PATH: String = "res://Resources/Shaders/OutlineGlow.gdshader"

const TOOTH_ARC: float = 17.5 # SHARED TOOTH SIZE
const TOOTH_HEIGHT: float = 5.0
const JAM_COLOR := Color(0.2, 0.05, 0.05)
const OUTLINE_SIZE: int = 4
const SPRITE_FILL: float = 1.0
const CENTER_FILL: float = 0.6

const TEXTURES_BY_GEAR: Dictionary = {
	8: { 
		"o": "res://Resources/GearAssets/8o.png",
		"g": "res://Resources/GearAssets/8g.png",
		"b": "res://Resources/GearAssets/8b.png"
	}, 12: { 
		"o": "res://Resources/GearAssets/12o.png",
		"g": "res://Resources/GearAssets/12g.png",
		"b": "res://Resources/GearAssets/12b.png"
	}, 16: { 
		"o": "res://Resources/GearAssets/16o.png",
		"g": "res://Resources/GearAssets/16g.png",
		"b": "res://Resources/GearAssets/16b.png"
	}
}

@export_enum("8:8", "12:12", "16:16") var teeth: int = 8:
	set(value):
		teeth = value
		queue_redraw()

@export var color := Color(0.3, 0.3, 0.3):
	set(value):
		color = value
		queue_redraw()

var is_outline: bool = false:
	set(value):
		if value == is_outline:
			return
		is_outline = value
		_apply_outline()

@export var show_rpm: bool = true
@export var show_teethnum: bool = true
@export_tool_button("Snap to neighbors") var snap_action: Callable = _snap_in_editor

var source: StarterGear = null
var home: InventoryGearButton = null

var _sprite: Sprite2D = null
var _center_sprites: Array[AnimatedSprite2D] = []

func _init() -> void:
	z_index = 1

func _ready() -> void:
	_refresh_sprite()

# ===============
# SETUP OVERRIDES
# ===============

func _get_variant() -> String:
	return "g"

# +1 CW, -1 CCW, 0 No Arrow
func _get_arrow_dir() -> int:
	return int(signf(rpm)) if is_spinning else 0

func _draw_extras(_font: Font, _inner: float) -> void:
	pass

func _on_sprite_refreshed() -> void:
	pass

func _get_center_fill() -> float:
	return CENTER_FILL

func _add_center_sprite(scene: PackedScene) -> AnimatedSprite2D:
	var sprite = scene.instantiate() as AnimatedSprite2D
	sprite.show_behind_parent = true
	add_child(sprite, false, Node.INTERNAL_MODE_FRONT)
	_center_sprites.append(sprite)
	return sprite

func _fix_center_sprites() -> void:
	var inner: float = get_pitch_radius() - TOOTH_HEIGHT
	
	for sprite in _center_sprites:
		if sprite.sprite_frames == null:
			continue
		
		var tex: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
		if tex == null:
			continue
		
		sprite.scale = Vector2.ONE * (inner * 2.0 * _get_center_fill() / tex.get_width())
		sprite.rotation = -rotation

# =================
# METHOD OVERWRITES
# =================

func get_pitch_radius() -> float:
	return TOOTH_ARC * teeth / 2.0

func contains_global_point(global_point: Vector2) -> bool:
	return to_local(global_point).length() <= get_pitch_radius() + TOOTH_HEIGHT

func set_jammed(value: bool) -> void:
	jammed = value
	_refresh_tint()
	queue_redraw()

func find_snap_target(max_distance: float) -> Gear:
	
	var best_error: float = max_distance
	var best: Gear = null
	
	for other in get_parent().get_children():
		if other == self or not other is Gear:
			continue
		
		var ideal: float = get_pitch_radius() + other.get_pitch_radius()
		var error: float = absf((position - other.position).length() - ideal)
		
		if error < best_error:
			best_error = error
			best = other
	
	return best

func snap_to_neighbors(max_distance: float) -> void:
	
	var other: Gear = find_snap_target(max_distance)
	if other == null:
		return
	
	var ideal: float = get_pitch_radius() + other.get_pitch_radius()
	var offset: Vector2 = position - other.position
	position = other.position + offset.normalized() * ideal

func _snap_in_editor() -> void:
	snap_to_neighbors(64.0)

func advance(delta: float) -> void:
	super(delta)
	for sprite in _center_sprites:
		sprite.rotation = -rotation
	queue_redraw()

# ======
# SPRITE
# ======

func _refresh_sprite() -> void:
	
	if not is_node_ready():
		return
	
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.show_behind_parent = true
		
		if ResourceLoader.exists(OUTLINE_GLOW_PATH):
			var mat := ShaderMaterial.new()
			mat.shader = load(OUTLINE_GLOW_PATH)
			_sprite.material = mat
		
		add_child(_sprite, false, Node.INTERNAL_MODE_FRONT) # Not saved, hence not in get_children
		
	var path: String = TEXTURES_BY_GEAR.get(teeth, {}).get(_get_variant(), "")
	if path != null and ResourceLoader.exists(path):
		_sprite.texture = load(path)
		var diameter: float = (get_pitch_radius() + TOOTH_HEIGHT) * 2.0 * SPRITE_FILL
		var tex_width: float = _sprite.texture.get_width()
		_sprite.scale = Vector2.ONE * (diameter / tex_width)
	
	_refresh_tint()
	_apply_outline()
	_on_sprite_refreshed()
	_fix_center_sprites()

func _refresh_tint() -> void:
	if _sprite != null:
		_sprite.modulate = JAM_COLOR if jammed else Color.WHITE

func _apply_outline() -> void:
	if _sprite != null and _sprite.material is ShaderMaterial:
		(_sprite.material as ShaderMaterial).set_shader_parameter("is_outline", is_outline)


# =======
# DRAWING
# =======

func _draw() -> void:
	
	if Engine.is_editor_hint():
		return
	
	var inner: float = get_pitch_radius() - TOOTH_HEIGHT
	var font: Font = ThemeDB.fallback_font
	
	#_draw_spin_arrow(inner)
	_draw_rpm_label(font, inner)
	_draw_extras(font, inner)

func _draw_spin_arrow(inner: float) -> void:
	
	var dir: int = _get_arrow_dir()
	if dir == 0:
		return
	
	var radius: float = inner * 0.2
	var sweep: float = TAU * 0.75 
	var start: float = -PI * 0.5
	var end: float = start + dir * sweep
	
	draw_set_transform(Vector2.ZERO, -rotation)
	
	# Create the tip at the tangent of the end of the arc
	var tip: Vector2 = Vector2.from_angle(end) * radius
	var tangent: Vector2 = Vector2(-sin(end), cos(end)) * dir
	var normal: Vector2 = Vector2(-tangent.y, tangent.x)
	var head: float = maxf(radius * 0.7, 5.0)
	
	var head_points := PackedVector2Array([
		tip + tangent * head,
		tip + normal * head * 0.6,
		tip - normal * head * 0.6
	])
	
	var a0: float = minf(start, end)
	var a1: float = maxf(start, end)
	draw_arc(Vector2.ZERO, radius, a0, a1, 32, Color.BLACK, 5.0, true)
	draw_arc(Vector2.ZERO, radius, a0, a1, 32, Color.WHITE, 2.5, true)
	draw_colored_polygon(head_points, Color.WHITE)
	
	draw_set_transform(Vector2.ZERO)

func _draw_rpm_label(font: Font, inner: float) -> void:
	
	if not show_rpm:
		return

	var font_size: int = clampi(roundi(inner * 0.5), 20, 30)
	var text: String = "%d RPM" % [roundi(abs(rpm))]
	_draw_arc_text(font, text, inner * 0.75, font_size) 

func _draw_arc_text(font: Font, text: String, base_radius: float, font_size: int, is_flip: bool = true, base_color: Color = Color.WHITE, center_angle: float = PI * 0.5, outline_color: Color = Color.BLACK, outline_size: int = OUTLINE_SIZE, line_spacing: float = 0.0, follow_rotation: bool = false) -> void:
	
	var lines: PackedStringArray = text.split("\n")
	if is_flip:
		lines.reverse() # Packed doesnt really output
	
	var line_height: float = font.get_height(font_size) + line_spacing
	var frame_angle: float = center_angle if follow_rotation else center_angle - rotation
	
	for pass_index in 2:
		var outlined: bool = pass_index == 0
		if outlined and outline_size <= 0:
			continue
		
		for i in lines.size():
			
			var line: String = lines[i]
			if is_flip:
				line = line.reverse() # Stringwise reversal
			
			var radius: float = maxf(base_radius + (lines.size() - 1 - i) * line_height, 1.0)
			var total_width: float = font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			var cursor: float = -total_width * 0.5
			
			for c in line:
				var width: float = font.get_char_size(c.unicode_at(0), font_size).x
				var angle: float = frame_angle + (cursor + width * 0.5) / radius
				
				draw_set_transform(Vector2.from_angle(angle) * radius, angle - center_angle)
				
				var pos := Vector2(-width * 0.5, 0.0)
				if outlined:
					draw_char_outline(font, pos, c, font_size, outline_size, outline_color)
				else:
					draw_char(font, pos, c, font_size, base_color)
				
				cursor += width
	
	draw_set_transform(Vector2.ZERO)

# Saving cause old :)
#func _draw() -> void:
#	
#	var step: float = TAU / teeth
#	var outer: float = get_pitch_radius() + TOOTH_HEIGHT
#	var inner: float = get_pitch_radius() - TOOTH_HEIGHT
#	var points := PackedVector2Array()
#	var font_size = 32
#	var text_pos_offset_top = Vector2(-80, 30)
#	var text_pos_offset_bot =Vector2(-80, -20)
#	var text_box_width = 160.0
#	var size = 4
#	
#	for i in teeth:
#		
#		var a: float = i * step
#		
#		points.append(Vector2.from_angle(a - step * 0.3) * inner)
#		points.append(Vector2.from_angle(a - step * 0.15) * outer)
#		points.append(Vector2.from_angle(a + step * 0.15) * outer)
#		points.append(Vector2.from_angle(a + step * 0.3) * inner)
#		points.append(Vector2.from_angle(a + step * 0.5) * inner)
#	
#	draw_colored_polygon(points, JAM_COLOR if jammed else color)
#	draw_circle(Vector2.ZERO, 5.0, Color.BLACK)
#	draw_line(Vector2.ZERO, Vector2(inner * 0.8, 0.0), Color.BLACK, 2.0)
#	
#	if show_rpm and not Engine.is_editor_hint():
#		draw_set_transform(Vector2.ZERO, -rotation) # Undo gear rotation so text is consistent
#		var font: Font = ThemeDB.fallback_font
#		draw_string_outline(font, text_pos_offset_top, "%.1f" % rpm, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, size, Color.BLACK)
#		draw_string(font, text_pos_offset_top, "%.1f" % rpm, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, Color.WHITE)
#		
#	if show_rpm and not Engine.is_editor_hint():
#		draw_set_transform(Vector2.ZERO, -rotation) # Undo gear rotation so text is consistent
#		var font: Font = ThemeDB.fallback_font
#		draw_string_outline(font, text_pos_offset_bot, "%d teeth" % teeth, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, size, Color.BLACK)
#		draw_string(font, text_pos_offset_bot, "%d teeth" % teeth, HORIZONTAL_ALIGNMENT_CENTER, text_box_width, font_size, Color.WHITE)

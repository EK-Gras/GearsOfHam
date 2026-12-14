@tool
class_name DraggablePart extends Node2D

signal placed(part: DraggablePart)

@export var movable: bool = false

var is_selected: bool = false
var is_new: bool = false
var drag_offset := Vector2.ZERO
var drag_origin := Vector2.ZERO

# =========================================================
# SETTING UP FUNCTIONS FOR OVERWRITE IN INHERITENCE CLASSES
# =========================================================

func begin_drag(global_point: Vector2) -> void:
	drag_origin = position
	drag_offset = global_position - global_point
	is_selected = true
	modulate.a = 0.7

func _process(_delta: float) -> void:
	
	if not is_selected:
		return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		global_position = get_global_mouse_position() + drag_offset
	else:
		is_selected = false
		modulate.a = 1.0
		placed.emit(self)

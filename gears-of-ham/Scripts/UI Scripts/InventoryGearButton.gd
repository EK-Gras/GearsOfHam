@tool
class_name InventoryGearButton extends Control

@onready var gear_teeth_display: RichTextLabel = $"OutwardContainer/MarginContainer/VBoxContainer/Gear Teeth Display"
@onready var gear_count: RichTextLabel = $"OutwardContainer/MarginContainer/VBoxContainer/Gear Count"
@onready var button: Button = $OutwardContainer/Button

signal spawn_requested(button: InventoryGearButton)

enum Kind { GEAR, CONVEYOR }

@export var kind: Kind:
	set(value):
		kind = value
		_refresh()

@export_enum("8:8", "10:10", "12:12", "16:16")  var teeth: int = 8:
	set(value):
		teeth = value
		_refresh()

@export_range(0, 99) var count: int = 1:
	set(value):
		count = value
		_refresh()

func _ready() -> void:
	_refresh()

func _refresh() -> void:
	
	if not is_node_ready():
		return
	
	gear_teeth_display.text = str(teeth) if kind == Kind.GEAR else "BELT"
	gear_count.text = "x%d" % count
	button.disabled = count <= 0

func _on_button_button_down() -> void:
	print("TRYING TO DO STUFFS")
	spawn_requested.emit(self)

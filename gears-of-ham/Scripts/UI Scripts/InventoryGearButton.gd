@tool
class_name InventoryGearButton extends Control

@onready var inventory_button: InventoryGearButton = $"."
@onready var gear_teeth_display: RichTextLabel = $"MarginContainer/VBoxContainer/Gear Teeth Display"
@onready var gear_count: RichTextLabel = $"MarginContainer/VBoxContainer/Gear Count"

signal spawn_requested(button: InventoryGearButton)

enum Kind { GEAR, CONVEYOR }

const TEXTURES_BY_GEAR_BUTTON: Dictionary = {
	8: {
		"unselected": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_8Gear_Unselected.png", 
		"hovered": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_8Gear_Hovered.png",
		"pressed": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_8Gear_Hovered.png"
	}, 12: {
		"unselected": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_12Gear_Unselected.png",
		"hovered": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_12Gear_Hovered.png",
		"pressed" : "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_12Gear_Hovered.png"
	}, 16: {
		"unselected": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_16Gear_Unselected.png",
		"hovered": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_16Gear_Hovered.png",
		"pressed": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_16Gear_Hovered.png"
	}
}

const CONVEYOR_TEXTURES: Dictionary = { 
	"unselected": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_Belt_Unselected.png",
	"hovered": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_Belt_Unselected copy.png",
	"pressed": "res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_InventoryButton_Belt_Unselected copy.png"
}

@export var kind: Kind:
	set(value):
		kind = value
		_refresh()

@export_enum("8:8", "12:12", "16:16")  var teeth: int = 8:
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
	
	apply_gear_textures()
	apply_conveyor_texture()
	
	gear_teeth_display.text = str(teeth) if kind == Kind.GEAR else "BELT"
	gear_count.text = "x%d" % count
	inventory_button.disabled = count <= 0

func apply_gear_textures() -> void:
	
	if teeth <= 0 or kind != Kind.GEAR:
		return
	
	var textures: Dictionary = TEXTURES_BY_GEAR_BUTTON.get(teeth, {})
	
	if textures.is_empty():
		return
	
	inventory_button.texture_normal = verify_texture(textures.get("unselected", ""))
	inventory_button.texture_pressed = verify_texture(textures.get("pressed", ""))
	inventory_button.texture_hover = verify_texture(textures.get("hovered", ""))

func apply_conveyor_texture() -> void:
	
	if kind != Kind.CONVEYOR:
		return
	
	inventory_button.texture_normal = verify_texture(CONVEYOR_TEXTURES.get("unselected", ""))
	inventory_button.texture_pressed = verify_texture(CONVEYOR_TEXTURES.get("pressed", ""))
	inventory_button.texture_hover = verify_texture(CONVEYOR_TEXTURES.get("hovered", ""))

func verify_texture(path: String) -> Texture2D:
	if path != null and ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

func _on_button_down() -> void:
	print("TRYING TO DO STUFFS")
	spawn_requested.emit(self)

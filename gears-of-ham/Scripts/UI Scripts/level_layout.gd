# script for the ui in the gameplay portion of a level
extends Control

# variable that determines the level given, shown on the top left
# TODO grab from global variable(s) directly so dont have to repeat setting
@export var level_number: int:
	set(value):
		level_number = value
		
@export var prev_best_gears: int:
	set(value):
		prev_best_gears = value
		
@export var level_title: String:
	set(value):
		level_title = value
		
@onready var level_number_text: RichTextLabel = $EverythingElse/InventoryBackground/GearMenuBG/VBoxContainer/Background/LevelNumber
@onready var prev_best_text: RichTextLabel = $EverythingElse/InventoryBackground/GearMenuBG/VBoxContainer/Background2/PrevBest
@onready var level_title_text: RichTextLabel = $EverythingElse/InventoryBackground/GearMenuBG/VBoxContainer/Background/LevelTitle


func _ready() -> void:
	level_number_text.text = "Level " + str(level_number)
	# 5 tabs over and then gear# 
	prev_best_text.text = "PREV. BEST:\t\t\t\t\t" + str(prev_best_gears) + " GEARS"
	level_title_text.text = "\"" + level_title + "\""

#region Animations



#endregion

# script for the ui in the gameplay portion of a level
extends Control

const TITLE_SIZE: int = 72
const SUBTITLE_SIZE: int = 24
const PREV_BEST_SIZE: int = 40
const USING_SIZE: int = 22
const COUNT_SIZE: int = 64
const BEST_SIZE: int = 36

# variable that determines the level given, shown on the top left
# TODO grab from global variable(s) directly so dont have to repeat setting
@export var level_number: int:
	set(value):
		level_number = value
		
@export var prev_best_gears: int:
	set(value):
		prev_best_gears = value
		_refresh_texts()
		
@export var level_title: String:
	set(value):
		level_title = value
		_refresh_texts()

@export var min_gears: int = 1

var star_complete: Texture2D = preload("res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_Star_Collected.png")
var star_incomplete: Texture2D = preload("res://Resources/UIAssets/GearLevelUI/Interface_Gameplay_Star_Uncollected.png")

@export_group("Gear Board Wiring")
@export var condition: LevelCondition
@export var board: GearBoard

@onready var prev_best_text: RichTextLabel = %PrevBest
@onready var level_title_text: RichTextLabel = %LevelTitle
@onready var cleared_container: Control = $EverythingElse/InventoryBackground/GearMenuBG/ClearedContainer
@onready var cleared_text: TextureRect = $EverythingElse/InventoryBackground/GearMenuBG/ClearedContainer/ClearedText
@onready var completion_vs_best_rich_label: RichTextLabel = %CompletionVsBestRichLabel
#@onready var star_award: TextureRect = %StarAward
#@onready var alt_padding: Control = $EverythingElse/InventoryBackground/GearMenuBG/VBoxContainer/AltPadding

var _completed: bool = false

func _ready() -> void:
	for label in [level_title_text, prev_best_text, completion_vs_best_rich_label]:
		label.bbcode_enabled = true
	
	#cleared_text.hide()
	#star_award.texture = star_incomplete
	
	_refresh_texts()
	
	#if condition != null:
	#	condition.level_won.connect(_on_level_won)
	
func _refresh_texts() -> void:
	
	if not is_node_ready():
		return
	
	level_title_text.text = "[color=white][font_size=%d]LEVEL %d[/font_size]\n[font_size=%d]%s[/font_size][/color]" % [TITLE_SIZE, level_number, SUBTITLE_SIZE, level_title]
	
	var best: String = "%d GEARS" % [prev_best_gears] if prev_best_gears > 0 else "--"
	prev_best_text.text = "[color=white][font_size=%d]PREV. BEST: %s[/font_size][/color]" % [PREV_BEST_SIZE, best]
	
func _on_level_won() -> void:
	var used: int = board.count_player_gears() if board != null else 0
	complete(used)
#
func complete(gears_used: int) -> void:
	
	if _completed:
		return
	_completed = true
	
	cleared_text.visible = true
	cleared_container.visible = true
#	#alt_padding.show()
#	
#	var gear_word: String = "Gear" if gears_used == 1 else "Gears"
#	var best: String = str(prev_best_gears) if prev_best_gears > 0 else "--"
#	
#	completion_vs_best_rich_label.text = "[center][color=white][font_size=%d]Using[/font_size]\n[font_size=%d]%d %s[/font_size]\n[font_size=%d]Prev Best %s[/font_size][/color][/center]" % [USING_SIZE, COUNT_SIZE, gears_used, gear_word, BEST_SIZE, best]
#	
#	star_award.texture = star_complete if gears_used <= min_gears else star_incomplete

#region Animations



#endregion

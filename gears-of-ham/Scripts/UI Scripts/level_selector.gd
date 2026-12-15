extends Node2D

# bool for transition
var loaded = true

# strings for reaching levels
var level_path = "res://Scenes/Levels/Level"
var scene_type = ".tscn"
var path

# list of unlocked levels TODO look into grabbing this from a 
# stored data location
var levels_unlocked = [0]
# grid reference
@onready var level_grid: GridContainer = $Manager/PanelContainer/VBoxContainer/LevelGrid

func _ready() -> void:
	$SceneTransition/AnimationPlayer.play("Fade_Out")
	$SceneTransition/Fade_Timer.start()
	
	unlock_levels()
	allocate_button_signals()
	
#region Level functions

func unlock_levels():
	for i in levels_unlocked:
		# if child at level index exists as button
		if (level_grid.get_child(i).is_class("Button")):
			level_grid.get_child(i).disabled = false

# iterate thru level_grid and give all the buttons signals
func allocate_button_signals():
	var w : int = 1
	for button in level_grid.get_children():
		button.pressed.connect(_on_button_pressed.bind(w))
		w += 1

# signal for switching to levels
func _on_button_pressed(id : int) -> void:
	# transition
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")
	# concatenate level id to the root string
	path = level_path + str(id) + scene_type
	

#endregion
	
#region UI Functions
func _on_back_pressed() -> void:
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")
	path = "res://Scenes/UI Scenes/Menus/MainMenu.tscn"

func _on_fade_timer_timeout() -> void:
	#print("timeout")
	if loaded:
		$SceneTransition.hide()
		loaded = not loaded
		return
	else:
		get_tree().change_scene_to_file(path)
#endregion

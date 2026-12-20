extends Control

@onready var pause_container: MarginContainer = $PauseContainer
@onready var options_container: Node2D = $OptionsMenu
@onready var master_volume_value: RichTextLabel = $OptionsMenu/Manager/PanelContainer/VBoxContainer/MasterSlider/MasterVolumeValue
@onready var tolerance_value: RichTextLabel = $OptionsMenu/Manager/PanelContainer/VBoxContainer/Tolerance/ToleranceValue

signal mainMenu
var paused = false

func _ready():
	
	# make sure ui contents are hidden
	for child in get_children():
		child.hide()
	hide()

#region Pause

func _input(event):
	if event.is_action_pressed("Pause"): 
		print("escape pressed")
		print(paused)
		if not paused:
			pause()
		else:
			unpause()
		

func pause():
	paused = not paused
	get_tree().paused = true
	show()
	for child in get_children():
		if child is not Node2D:
			child.show()

func unpause():
	paused = not paused
	get_tree().paused = false
	hide()
	for child in get_children():
		child.hide()

func _on_resume_pressed() -> void:
	unpause()
	
#endregion

func _on_options_pressed() -> void:
	options_container.show()

func _on_main_menu_pressed() -> void:
	paused = false
	get_tree().paused = false
	mainMenu.emit()
	get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/MainMenu.tscn")
	#mainMenu.emit()
	#print("main menu emitted")

func _on_back_pressed() -> void:
	options_container.hide()

#region Options

# volume slider
func _on_master_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	# change value based on bus value
	master_volume_value.text = str(int(value*100))

func _on_tolerance_value_changed(value: float) -> void:
	# tolerance slider change global variable. TODO look into this
	tolerance_value.text = str(int(value))

#endregion

extends Control

@onready var pause_container: PanelContainer = $PauseContainer
@onready var options_container: PanelContainer = $OptionsContainer
@onready var graphics_options: Control = $OptionsContainer/GraphicsOptions
@onready var audio_options: Control = $OptionsContainer/AudioOptions

signal mainMenu
var paused = false

func _ready():
	# make sure ui contents are hidden
	for child in get_children():
		child.hide()

func _input(event):
	if event.is_action_pressed("Pause"): 
		#print("escape pressed")
		if not paused:
			pause()
		else:
			unpause()

func pause():
	pause_container.show()
	paused = not paused
		
func unpause():
	for child in get_children():
		child.hide()

func _on_resume_pressed() -> void:
	unpause()
	paused = not paused

func _on_options_pressed() -> void:
	options_container.show()

func _on_main_menu_pressed() -> void:
	mainMenu.emit()
	print("main menu emitted")

func _on_audio_pressed() -> void:
	audio_options.show()

func _on_graphics_pressed() -> void:
	graphics_options.show()

func _on_back_pressed() -> void:
	options_container.hide()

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
	hide()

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
	show()
	pause_container.show()

func unpause():
	paused = not paused
	hide()
	for child in get_children():
		child.hide()

func _on_resume_pressed() -> void:
	unpause()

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

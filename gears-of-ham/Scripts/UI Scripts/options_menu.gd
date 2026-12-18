extends Node2D
@onready var _bus = AudioServer.get_bus_index("Master")
@onready var master_volume_value: RichTextLabel = $Manager/PanelContainer/VBoxContainer/MasterSlider/MasterVolumeValue
@onready var tolerance_value: RichTextLabel = $Manager/PanelContainer/VBoxContainer/Tolerance/ToleranceValue

func _ready() -> void:
	$SceneTransition/AnimationPlayer.play("Fade_Out")
	$SceneTransition/Fade_Timer.start()
	# set slider value to current stored volume on bus
	master_slider.value = db_to_linear(AudioServer.get_bus_volume_db(_bus))
	master_volume_value.text = str(int(master_slider.value*100))
	tolerance_value.text = str(int(tolerance.value))

var loaded = true
@onready var master_slider: HSlider = $Manager/PanelContainer/VBoxContainer/MasterSlider
@onready var tolerance: HSlider = $Manager/PanelContainer/VBoxContainer/Tolerance
# master bus
	
func _on_back_pressed() -> void:
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")

func _on_fade_timer_timeout() -> void:
	print("timeout")
	if loaded:
		$SceneTransition.hide()
		loaded = not loaded
		return
	else:
		get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/MainMenu.tscn")
		
func _on_master_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	# change value based on bus value
	master_volume_value.text = str(int(value*100))

func _on_tolerance_value_changed(value: float) -> void:
	# tolerance slider change global variable. TODO look into this
	tolerance_value.text = str(int(value))
	pass

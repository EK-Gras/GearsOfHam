extends Node2D

var button_type = null
var loaded = true

func _ready() -> void:
	$SceneTransition.show()
	$SceneTransition/AnimationPlayer.play("Fade_Out")
	$SceneTransition/Fade_Timer.start()
	
func _on_play_pressed() -> void:
	button_type = "start"
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")


func _on_options_pressed() -> void:
	button_type = "options"
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")


func _on_credits_pressed() -> void:
	button_type = "credits"
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")


func _on_fade_timer_timeout() -> void:
	if loaded:
		$SceneTransition.hide()
		loaded = not loaded
		return
	
	match(button_type):
		"start":
			get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/LevelSelect.tscn")
		"options":
			get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/OptionsMenu.tscn")
		"credits":
			get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/Credits.tscn")
		

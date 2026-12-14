extends Node2D

var loaded = true

func _ready() -> void:
	$SceneTransition/AnimationPlayer.play("Fade_Out")
	$SceneTransition/Fade_Timer.start()
	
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
		

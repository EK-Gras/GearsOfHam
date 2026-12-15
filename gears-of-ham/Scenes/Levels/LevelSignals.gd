extends Node2D

var loaded = true
var toLoad = "mainMenu"
var levelCompleted = false

func _ready() -> void:
	$SceneTransition/AnimationPlayer.play("Fade_Out")
	$SceneTransition/Fade_Timer.start()

func _input(event) -> void:
	# debug check on level completion, comment out later
	if event.is_action_pressed("CompleteLevelDebug"):
		_level_completed_emitted()

#region Level Completion

#TODO
func CompleteLevel():
	$SceneTransition.show()
	$SceneTransition/AnimationPlayer.play("LevelCompleteIn")
	levelCompleted = true

#endregion

#region Transition
func transitionStart():
	$SceneTransition.show()
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("Fade_In")

func completionTransitionStart():
	$SceneTransition/Fade_Timer.start()
	$SceneTransition/AnimationPlayer.play("LevelCompleteOut")

func _on_fade_timer_timeout() -> void:
	#print("timeout")
	
	# check on if loading into level
	if loaded:
		$SceneTransition.hide()
		loaded = not loaded
		return
	else:
		# fade into scene change
		match toLoad:
			"mainMenu": get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/MainMenu.tscn")
			"levelSelect": get_tree().change_scene_to_file("res://Scenes/UI Scenes/Menus/LevelSelect.tscn")
			"this": get_tree().reload_current_scene()
		

func _main_menu_emitted() -> void:
	transitionStart()
	
func _level_completed_emitted() -> void:
	CompleteLevel()

func _completion_scene_changed_emitted(scene) -> void:
	toLoad = scene
	completionTransitionStart()

#endregion

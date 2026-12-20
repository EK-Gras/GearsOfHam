extends Node2D

const SCENES: Dictionary = {
	"start": "res://Scenes/UI Scenes/Menus/LevelSelect.tscn",
	"options": "res://Scenes/UI Scenes/Menus/OptionsMenu.tscn",
	"credits": "res://Scenes/UI Scenes/Menus/Credits.tscn"
}

@onready var transition: Control = $SceneTransition
@onready var fade: AnimationPlayer = $SceneTransition/AnimationPlayer

var _busy: bool = true

func _ready() -> void:
	get_tree().paused = false
	transition.show()
	fade.play("Fade_Out")
	await fade.animation_finished
	transition.hide()
	_busy = false

func _transition(key: String) -> void:
	if _busy:
		return
	
	_busy = true
	transition.show()
	fade.play("Fade_In")
	await fade.animation_finished
	get_tree().change_scene_to_file(SCENES[key])

func _on_play_pressed() -> void:
	_transition("start")

func _on_options_pressed() -> void:
	_transition("options")

func _on_credits_pressed() -> void:
	_transition("credits")

func _on_exit_pressed() -> void:
	if _busy:
		return
	
	_busy = true
	transition.show()
	fade.play("Fade_In")
	await fade.animation_finished
	get_tree().quit()

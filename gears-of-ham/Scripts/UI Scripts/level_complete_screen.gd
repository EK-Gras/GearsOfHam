extends VBoxContainer

signal completionSceneChanged
@onready var replay: TextureButton = $Replay
@onready var level_select: TextureButton = $"LevelSelect"
@onready var main_menu: TextureButton = $MainMenu

const level_select_scene_path: String = "res://Scenes/UI Scenes/Menus/LevelSelect.tscn"
const main_menu_scene_path: String = "res://Scenes/UI Scenes/Menus/MainMenu.tscn"

func _ready() -> void:
	replay.pressed.connect(_on_replay_pressed)
	level_select.pressed.connect(_on_button_pressed.bind(level_select_scene_path))
	main_menu.pressed.connect(_on_button_pressed.bind(main_menu_scene_path))

func _on_replay_pressed() -> void:
	get_tree().reload_current_scene()

func _on_button_pressed(path: String) -> void:
	if path.is_empty():
		push_error("level_complete_screen._on_button_pressed: Bound path is empty")
		return
	
	get_tree().change_scene_to_file(path)

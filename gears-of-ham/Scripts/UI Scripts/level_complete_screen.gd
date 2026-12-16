extends PanelContainer

signal completionSceneChanged
@onready var replay: Button = $"MarginContainer/Button Row/Replay"
@onready var level_select: Button = $"MarginContainer/Button Row/LevelSelect"
@onready var main_menu: Button = $"MarginContainer/Button Row/MainMenu"

func _ready() -> void:
	replay.pressed.connect(_on_button_pressed.bind("this"))
	level_select.pressed.connect(_on_button_pressed.bind("levelSelect"))
	main_menu.pressed.connect(_on_button_pressed.bind("mainMenu"))

func _on_button_pressed(scene) -> void:
	completionSceneChanged.emit(scene)
	print(scene)
	print("completion pressed")

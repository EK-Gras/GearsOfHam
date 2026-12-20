@tool
class_name StarterGear extends Gear

const HAMPTER: PackedScene = preload("res://Scenes/AnimatedSprites/hampter.tscn")

@export var target_rpm: float = 30.0
@export var motor_acceleration: float = 2.0

var motor_velocity: float = 0.0
var motor_change: float = 0.0

var _hampter: AnimatedSprite2D

func _init() -> void:
	color = Color(0.3, 0.3, 0.3)

func _get_variant() -> String:
	return "o"

func step_motor(delta: float) -> void:
	var previous: float = motor_velocity
	motor_velocity = move_toward(previous, target_rpm * TAU / 60.0, motor_acceleration * delta)
	motor_change = (motor_velocity - previous) / delta

func _on_sprite_refreshed() -> void:
	if _hampter != null:
		return
	_hampter = _add_center_sprite(HAMPTER)
	_hampter.animation_finished.connect(_on_hampter_finished)
	if not Engine.is_editor_hint():
		_hampter.play(&"idle")
	_update_hampter()

func set_jammed(value: bool) -> void:
	super(value)
	_update_hampter()
	
func _update_hampter() -> void:
	
	if _hampter == null or Engine.is_editor_hint():
		return
	
	if jammed:
		if _hampter.animation != &"idle":
			_hampter.play(&"idle")
	elif _hampter.animation == &"idle":
		_hampter.play(&"idle_to_run")

func _on_hampter_finished() -> void:
	
	if _hampter.animation == &"idle_to_run" and not jammed:
		_hampter.play(&"run")

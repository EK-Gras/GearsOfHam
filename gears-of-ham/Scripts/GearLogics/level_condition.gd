class_name LevelCondition extends Node

const LEVEL_CLEAR_ANIM = preload("res://Scenes/AnimatedSprites/level_clear_anim.tscn")

signal level_won

@export_category("WIN CONDITIONS")
@export var goals: Array[WinGoal] = []

@export_category("ON WIN TRANSITION")
@export var win_path: String = ""

var is_won: bool = false
var _targets: Array[Gear] = []
var _held: Array[float] = []
var _clear_anim: AnimatedSprite2D = null

func _ready() -> void:
	
	for goal in goals:
		var node: Node = null
		if goal != null and not goal.target_gear.is_empty():
			node = get_node_or_null(goal.target_gear)
			if node == null and owner != null:
				node = owner.get_node_or_null(goal.target_gear)
		if node == null:
			push_warning("Level Condition: a goal has no valid target gear")
		if node is TargetGear:
			node.goal = goal
		_targets.append(node as Gear)
		_held.append(0.0)

func _process(delta: float) -> void:
	
	if is_won or goals.is_empty():
		return
		
	var all_held: bool = true
	
	for i in goals.size():
		var goal: WinGoal = goals[i]
		var gear: Gear = _targets[i]
		var met: bool = goal != null and gear != null and goal.is_met(gear)
		
		_held[i] = _held[i] + delta if met else 0.0
		if goal == null or _held[i] < goal.hold_time:
			all_held = false
	
	if all_held:
		is_won = true
		get_tree().call_group(&"target_gears", &"celebrate")
		print("LEVEL WON")
		level_won.emit()

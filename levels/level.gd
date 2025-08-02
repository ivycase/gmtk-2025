### this class is kind of dumb but is an awkward way to leapfrog signals to the levelmanager w/o a global

class_name Level
extends Node2D

@export var level_name: StringName # should act as a clue

@export var win_object: Node
@export var win_signal: StringName

@export var lose_objects: Array[Node]
@export var lose_signal: StringName

func _ready() -> void:
	if win_object and win_signal:
		win_object.connect(win_signal, win)
		
	if lose_signal:
		for obj in lose_objects:
			obj.connect(lose_signal, restart)

func win() -> void:
	get_tree().current_scene.next_level() # uhh just assuming it's a level manager ig
	queue_free()
	
func restart() -> void:
	get_tree().current_scene.restart_level() # uhh just assuming it's a level manager ig
	queue_free()
	

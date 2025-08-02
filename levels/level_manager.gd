extends Node2D

@export var level_order: Array[PackedScene]

var current_level_index: int = -1

func _ready() -> void:
	next_level()

func next_level() -> void:
	current_level_index += 1
	
	if current_level_index >= len(level_order):
		print("game complete!")
		current_level_index = 0
		
	var new_level: Node2D = level_order[current_level_index].instantiate()
	new_level.global_position = global_position
	add_child.call_deferred(new_level)

func restart_level() -> void:
	current_level_index -= 1
	next_level()

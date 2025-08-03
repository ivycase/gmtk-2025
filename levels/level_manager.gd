class_name LevelManager
extends Node2D

signal start_level(new_level: Level)
signal transition(duration: float)

@export var year_group: int
@export var years: Array[int] = [2020, 2021, 2022, 2023, 2024, 2025]
@export var themes: Dictionary[int, String]
@export var level_order: Array[PackedScene]

var current_level: Level
var current_level_index: int = -1

var time_started: bool
var time_elapsed: float

func _ready() -> void:
	next_level()
	
func _physics_process(delta: float) -> void:
	if time_started: 
		time_elapsed += delta
		
func get_time() -> float:
	return time_elapsed

func next_level() -> void:
	if current_level:
		time_started = false
		transition.emit(1.0)
		await get_tree().create_timer(0.5).timeout
		current_level.queue_free()
		time_started = true
		
	current_level_index += 1
	
	if current_level_index >= len(level_order):
		print("game complete!")
		current_level_index = 0
		
	var new_level: Node2D = level_order[current_level_index].instantiate()
	new_level.global_position = global_position
	add_child.call_deferred(new_level)
	current_level = new_level.get_child(0)
	start_level.emit(current_level)

func restart_level() -> void:
	current_level_index -= 1
	next_level()

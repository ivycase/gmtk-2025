class_name LevelManager
extends Node2D

signal start_level(new_level: Level)
signal transition(duration: float)
signal year_transition(duration: float)

@export var year_group: int = 2025
@export var themes: Dictionary[int, String]
@export var level_order: Array[PackedScene]

@export_group("Audio")
@export var death_sound: AudioStreamPlayer
@export var next_level_sound: AudioStreamPlayer
@export var new_year_sound: AudioStreamPlayer

var current_level: Level
var current_level_index: int = -1

var time_started: bool
var time_elapsed: float

func _ready() -> void:
	next_level(true)
	
func _physics_process(delta: float) -> void:
	if time_started: 
		time_elapsed += delta
		
	var vol: float = AudioServer.get_bus_volume_db(0)
	if Input.is_action_just_pressed("volume_up"):
		AudioServer.set_bus_volume_db(0, clampf(vol + 1.0, -20.0, 10.0))
		
	if Input.is_action_just_pressed("volume_down"):
		AudioServer.set_bus_volume_db(0, clampf(vol - 1.0, -20.0, 10.0))
		
	if Input.is_action_just_pressed("mute_music"):
		AudioServer.set_bus_mute(2, !AudioServer.is_bus_mute(2))
		
	if Input.is_action_just_pressed("mute_master"):
		AudioServer.set_bus_mute(0, !AudioServer.is_bus_mute(0))
		
func get_time() -> float:
	return time_elapsed

func next_level(skip_transition: bool = false) -> void:
	if current_level_index >= len(level_order) - 1:
		current_level_index = -1

	next_level_sound.play()
	
	if !skip_transition:
		time_started = false
		transition.emit(1.0)
		await get_tree().create_timer(0.2).timeout
		time_started = true
	if current_level:
		current_level.queue_free()
		
	current_level_index += 1
		
	var new_level: Node2D = level_order[current_level_index].instantiate()
	new_level.global_position = global_position
	add_child.call_deferred(new_level)
	current_level = new_level.get_child(0)
	
	if current_level.year != year_group and !skip_transition:
		new_year_sound.play()
		year_group = current_level.year
		time_started = false
		year_transition.emit(2.8)
		await get_tree().create_timer(1.0).timeout
		time_started = true
	
	start_level.emit(current_level)
	
	if current_level_index == len(level_order) - 1:
		time_started = false

func restart_level() -> void:
	current_level_index -= 1
	death_sound.play()
	next_level()

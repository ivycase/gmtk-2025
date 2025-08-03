### this class is kind of dumb but is an awkward way to leapfrog signals to the levelmanager w/o a global

class_name Level
extends Node2D

@export var level_name: StringName # should act as a clue
@export var year: int = 2025

@export var car: Car

@export var win_object: Node
@export var win_signal: StringName

@export var lose_objects: Array[Node]
@export var lose_signal: StringName

@export_group("Colors")
@export var street: CanvasItem
@export var street_color: Color

@export var ground: CanvasItem
@export var ground_color: Color

@export var poly_group: CanvasItem
@export var poly_color: Color

@export var circle_group: CanvasItem
@export var circle_color: Color

@export var pickup_group: CanvasItem
@export var pickup_color: Color

@export var exit: CanvasItem
@export var exit_color: Color

func _ready() -> void:
	if win_object and win_signal:
		win_object.connect(win_signal, win)
		
	if lose_signal:
		for obj in lose_objects:
			obj.connect(lose_signal, restart)
			
	street.modulate = street_color
	
	ground.material.set_shader_parameter("background_color", ground_color)
	
	poly_group.material.set_shader_parameter("mix_color", poly_color)
	poly_group.material.set_shader_parameter("mix_amount", 0.75)
	
	circle_group.material.set_shader_parameter("mix_color", circle_color)
	circle_group.material.set_shader_parameter("mix_amount", 0.75)
	
	pickup_group.modulate = pickup_color
	
	exit.material.set_shader_parameter("mix_color", exit_color)
	exit.material.set_shader_parameter("mix_amount", 0.75)

func win() -> void:
	if car:
		car.queue_free()
	get_tree().current_scene.next_level() # uhh just assuming it's a level manager ig
	
func restart() -> void:
	if car:
		car.queue_free()
	get_tree().current_scene.restart_level() # uhh just assuming it's a level manager ig
	

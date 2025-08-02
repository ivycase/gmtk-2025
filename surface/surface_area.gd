class_name SurfaceArea
extends Area2D

@export var surface: Surface
@export var fallback_surface: Surface

func _on_body_entered(body: Node2D) -> void:
	if !(body is Car):
		return
		
	body.current_surface = surface
	print(body.current_surface)
	print("enter!")

func _on_body_exited(body: Node2D) -> void:
	if !(body is Car):
		return
		
	if body.current_surface != surface:
		return
		
	body.current_surface = fallback_surface
	print(body.current_surface)

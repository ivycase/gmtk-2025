class_name Surface
extends Area2D

@export var fallback_surface: Surface
@export var traction_fast: float = 1.0
@export var traction_slow: float = 2.5
@export var friction: float = -45

func _on_body_entered(body: Node2D) -> void:
	if !(body is Car):
		return
		
	body.current_surface = self
	print(body.current_surface)

func _on_body_exited(body: Node2D) -> void:
	if !(body is Car):
		return
		
	if body.current_surface != self:
		return
		
	body.current_surface = fallback_surface
	print(body.current_surface)

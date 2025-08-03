class_name Zone
extends Area2D

signal resolved

@export var visuals: CanvasItem
@export var behavior: ZoneBehavior

@export var is_activated: bool = false

@export var activator: Node
@export var activate_signal: StringName = ""

@export var deactivator: Node
@export var deactivate_signal: StringName = ""

@export var draw_circles: bool = false

func _ready() -> void:
	if activator and activate_signal:
		activator.connect(activate_signal, activate)
		
	if deactivator and deactivate_signal:
		deactivator.connect(deactivate_signal, deactivate)
		
	if is_activated:
		activate()
	else:
		deactivate()
				
	
func _draw() -> void:
	if draw_circles:
		for child in get_children():
			if !(child is CollisionShape2D):
				continue
			draw_circle(child.position, child.shape.radius, Color.WHITE)
			
	
func activate() -> void:
	is_activated = true
	set_deferred("monitoring", is_activated)
	if visuals:
		visuals.show()
	
func deactivate() -> void:
	is_activated = false
	set_deferred("monitoring", is_activated)
	if get_node("ColorRect"):
		visuals.hide()

func _on_body_entered(body: Node2D) -> void:
	if behavior != null:
		behavior.resolve(body)
	resolved.emit()

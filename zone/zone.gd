class_name Zone
extends Area2D

@export var behavior: ZoneBehavior

@export var is_activated: bool = false

@export var activator: Node
@export var activate_signal: StringName = ""

@export var deactivator: Node
@export var deactivate_signal: StringName = ""

func _ready() -> void:
	if activator:
		activator.connect(activate_signal, activate)
		
	if deactivator:
		deactivator.connect(deactivate_signal, deactivate)
		
	set_deferred("monitoring", is_activated)
	
func activate() -> void:
	is_activated = true
	set_deferred("monitoring", is_activated)
	$ColorRect.show()
	
func deactivate() -> void:
	is_activated = false
	set_deferred("monitoring", is_activated)

func _on_body_entered(body: Node2D) -> void:
	behavior.resolve(body)

class_name Pickup
extends Area2D

@export var is_collectible: bool = true

signal collected

func _on_body_entered(body: Node2D) -> void:
	if !is_collectible:
		return
	
	collected.emit()
	is_collectible = false
	$Visual.hide()

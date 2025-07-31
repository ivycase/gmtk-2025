class_name SignalBehavior
extends ZoneBehavior

@export var debug_msg: String

signal resolved

func resolve(body: Node2D) -> void:
	if !(body is Car):
		return
		
	resolved.emit()
	print(debug_msg)

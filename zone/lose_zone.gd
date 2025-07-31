extends Zone

signal lose_level

func _on_body_entered(body: Node2D) -> void:
	if !(body is Car):
		return
		
	lose_level.emit()
	print("lose :[")

extends Zone

signal win_level

func _on_body_entered(body: Node2D) -> void:
	if !(body is Car):
		return
		
	win_level.emit()
	print("win!")

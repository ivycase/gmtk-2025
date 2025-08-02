class_name TeleportBehavior
extends ZoneBehavior

func resolve(body: Node2D) -> void:
	if !(body is Car):
		return
		
	if abs(body.global_position.x) < 30.0:
		body.velocity *= -0.5
		body.rotation_degrees += 180
	elif abs(body.global_position.x) / 16.0 > abs(body.global_position.y) / 9.0:
		body.global_position *= Vector2(-0.98, 1)
	else:
		body.global_position *= Vector2(1, -0.98)

extends CharacterBody2D


@export var max_velocity: float = 300.0
@export var turn_speed: float = 0.05
@export var brake_strength: float = 1000
@export var accel_strength: = 500

var speed: float = 0.0

func _physics_process(delta: float) -> void:
	# Move forward unless braking.
	if Input.is_action_pressed("brake"):
		speed = move_toward(speed, 0, delta * brake_strength)
	else:
		speed = move_toward(speed, max_velocity, delta * accel_strength)
		
	velocity = transform.x * speed
	print(velocity)
	
	# Steer.
	var direction := Input.get_axis("steer_left", "steer_right")
	if direction:
		rotation += direction * turn_speed
	
	move_and_slide()
	

extends CharacterBody2D


@export var max_velocity: float = 300.0
@export var steer_angle: float = 5.0
@export var brake_strength: float = 1000.0
@export var accel_strength: float = 500.0
@export var wheel_distance: float = 10.0

var steer_direction: float = 0.0
var car_heading: Vector2 = transform.x

func _ready() -> void:
	velocity = 0.01 * transform.x

func _physics_process(delta: float) -> void:
	# Move forward unless braking.
	var acceleration: Vector2
	if Input.is_action_pressed("brake"):
		acceleration = -car_heading * brake_strength
	elif velocity.length() < max_velocity:
		acceleration = car_heading * accel_strength
	
	# Calculate position.
	_calculate_steering(delta)
	
	var d: float = car_heading.dot(velocity.normalized())
	if d > 0.0:
		velocity += acceleration * delta
	if d <= 0.0:
		velocity = Vector2.ZERO
	
	move_and_slide()

func _calculate_steering(delta: float) -> void:
	var turn: float = Input.get_axis("steer_left", "steer_right")
	steer_direction = turn * deg_to_rad(steer_angle)
	
	var wheel_offset: Vector2 = car_heading * wheel_distance / 2.0
	var front_wheel: Vector2 = position + wheel_offset
	var back_wheel: Vector2 = position - wheel_offset
	
	front_wheel += velocity.rotated(steer_direction) * delta
	back_wheel += velocity * delta
	
	car_heading = back_wheel.direction_to(front_wheel)
	
	velocity = car_heading * velocity.length()
	rotation = car_heading.angle()
	

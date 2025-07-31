### Based on https://kidscancode.org/godot_recipes/4.x/2d/car_steering/ 
### and http://engineeringdotnet.blogspot.com/2010/04/simple-2d-car-physics-in-games.html

class_name Car
extends CharacterBody2D

@export_group("Data")
@export var wheel_base: float = 70.0
@export var steering_angle: float = 15.0
@export var engine_power: float = 900.0
@export var slip_speed: float = 900.0
@export var drift_boost_factor: float = 5.0

@export_group("Nodes")
@export var drift_boost_timer: Timer
@export var current_surface: Surface

var acceleration: Vector2 = Vector2.ZERO
var steer_direction: float
var do_drift_boost: bool

func _ready() -> void:
	drift_boost_timer.timeout.connect(set_deferred.bind("do_drift_boost", true))

func _physics_process(delta):
	acceleration = Vector2.ZERO
	
	get_input()
	apply_friction(delta)
	calculate_steering(delta)
	
	velocity += acceleration * delta
	
	move_and_slide()
	
func apply_friction(delta):
	if acceleration == Vector2.ZERO and velocity.length() < 50:
		velocity = Vector2.ZERO
		
	var friction_force = velocity * current_surface.friction * delta
	
	acceleration += friction_force
	
func get_input():
	var turn = Input.get_axis("steer_left", "steer_right")
	steer_direction = turn * deg_to_rad(steering_angle)
	
	if Input.is_action_pressed("accelerate"):
		acceleration = transform.x * engine_power
		
	if Input.is_action_just_pressed("brake"):
		drift_boost_timer.start()
		
	if Input.is_action_just_released("brake"):
		drift_boost_timer.stop()
		if do_drift_boost:
			acceleration += transform.x * engine_power * drift_boost_factor
		do_drift_boost = false
	
func calculate_steering(delta):
	var rear_wheel = position - transform.x * wheel_base / 2.0
	var front_wheel = position + transform.x * wheel_base / 2.0
	
	rear_wheel += velocity * delta
	front_wheel += velocity.rotated(steer_direction) * delta
	
	var new_heading = rear_wheel.direction_to(front_wheel)
	var traction = current_surface.traction_slow
	
	if velocity.length() > slip_speed or Input.is_action_pressed("brake"):
		modulate = Color.GREEN
		traction = current_surface.traction_fast
		
	else:
		modulate = Color.YELLOW
		
	var drift = new_heading.dot(velocity.normalized())
	if drift > 0:
		velocity = lerp(velocity, new_heading * velocity.length(), traction * delta)

	rotation = new_heading.angle()

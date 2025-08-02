### Based on https://kidscancode.org/godot_recipes/4.x/2d/car_steering/ 
### and http://engineeringdotnet.blogspot.com/2010/04/simple-2d-car-physics-in-games.html

class_name Car
extends CharacterBody2D

@export var stats: CarStats
@export var drift_boost_timer: Timer
@export var current_surface: Surface

@export_group("Inputs")
@export var turn_left: StringName = "steer_left"
@export var turn_right: StringName = "steer_right"
@export var accelerate: StringName = "accelerate"
@export var reverse: StringName = "reverse"
@export var brake: StringName = "brake"

var acceleration: Vector2 = Vector2.ZERO
var steer_direction: float
var do_drift_boost: bool
var active_boost_amount: float = 1.0

func _ready() -> void:
	drift_boost_timer.timeout.connect(set_deferred.bind("do_drift_boost", true))

func _physics_process(delta: float) -> void:
	acceleration = Vector2.ZERO
	
	if stats.surface_override:
		current_surface = stats.surface_override
	
	get_input()
	apply_friction(delta)
	calculate_steering(delta)
	
	velocity += acceleration * delta
	
	move_and_slide()
	
func apply_friction(delta: float) -> void:
	if acceleration == Vector2.ZERO and velocity.length() < 50:
		velocity = Vector2.ZERO
		
	var friction_force: Vector2 = velocity * current_surface.friction * delta
	
	acceleration += friction_force
	
func get_input() -> void:
	var turn: float = Input.get_axis(turn_left, turn_right)
	steer_direction = turn * deg_to_rad(stats.steering_angle)
	
	if Input.is_action_pressed(accelerate):
		acceleration = transform.x * (stats.engine_power * active_boost_amount)
		
	if Input.is_action_pressed(reverse):
		acceleration = -transform.x * stats.engine_power / 2.0
		
	if Input.is_action_just_pressed(brake):
		drift_boost_timer.start()
		
	if Input.is_action_just_released(brake):
		drift_boost_timer.stop()
		if do_drift_boost:
			var tween: Tween = get_tree().create_tween()
			tween.tween_property(self, "active_boost_amount", stats.drift_boost_factor, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(self, "active_boost_amount", 1.0, 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		do_drift_boost = false
	
func calculate_steering(delta: float) -> void:
	var rear_wheel: Vector2 = position - transform.x * stats.wheel_base / 2.0
	var front_wheel: Vector2 = position + transform.x * stats.wheel_base / 2.0
	
	rear_wheel += velocity * delta
	front_wheel += velocity.rotated(steer_direction) * delta
	
	var new_heading: Vector2 = rear_wheel.direction_to(front_wheel)
	var traction: float = current_surface.traction_slow
	
	if Input.is_action_pressed(brake) or Input.is_action_pressed(reverse):
		modulate = Color.GREEN
		traction = current_surface.traction_fast
		
	elif velocity.length() >= current_surface.slip_speed:
		modulate = Color.ORANGE
		traction = lerpf(traction, current_surface.traction_fast, 0.5)
		
	else:
		modulate = Color.YELLOW
		
	var drift: float = new_heading.dot(velocity.normalized())
	if drift > 0:
		velocity = lerp(velocity, new_heading * velocity.length(), traction * delta)

	rotation = new_heading.angle()

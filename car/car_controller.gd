### Based on https://kidscancode.org/godot_recipes/4.x/2d/car_steering/ 
### and http://engineeringdotnet.blogspot.com/2010/04/simple-2d-car-physics-in-games.html

class_name Car
extends CharacterBody2D

@export var stats: CarStats
@export var drift_boost_timer: Timer
@export var current_surface: Surface

@export_group("Inputs")
@export var left_key: StringName = "steer_left"
@export var right_key: StringName = "steer_right"
@export var accelerate_key: StringName = "accelerate"
@export var reverse_key: StringName = "reverse"
@export var brake_key: StringName = "brake"

@export_group("Visuals")
@export var front_axle: CanvasItem
@export var rear_axle: CanvasItem
@export var chassis: CanvasItem
@export var front_window: CanvasItem
@export var rear_window: CanvasItem
@export var tire_track_1: Trail
@export var tire_track_2: Trail
@export var track_trail_scene: PackedScene
@export var dust_particles: CPUParticles2D

@export_group("Sounds")
@export var drift_sound: AudioStreamPlayer
@export var thunk_sound: AudioStreamPlayer
@export var boost_sound: AudioStreamPlayer
@export var engine_sound: AudioStreamPlayer

var acceleration: Vector2 = Vector2.ZERO
var steer_direction: float
var do_drift_boost: bool
var active_boost_amount: float = 1.0

func _ready() -> void:
	drift_boost_timer.timeout.connect(set_deferred.bind("do_drift_boost", true))
	resize()

func _physics_process(delta: float) -> void:
	draw_trail()
	
	acceleration = Vector2.ZERO
	
	if stats.surface_override:
		current_surface = stats.surface_override
	
	get_input()
	
	front_axle.rotation = steer_direction
	
	apply_friction(delta)
	calculate_steering(delta)
	
	velocity += acceleration * delta
	engine_sound.pitch_scale = lerp(0.8, 2.0, velocity.length() / (stats.engine_power))
	
	move_and_slide()
	
func draw_trail() -> void:
	if brake_key and Input.is_action_pressed(brake_key):
		dust_particles.emitting = true
		tire_track_1.tracking = true
		tire_track_2.tracking = true
		
	if brake_key and Input.is_action_just_released(brake_key):
		dust_particles.emitting = false
		tire_track_1.tracking = false
		tire_track_2.tracking = false
		
		var old_parent_1: Node2D = tire_track_1.get_parent()
		var old_parent_2: Node2D = tire_track_2.get_parent()
		
		tire_track_1.reparent.call_deferred(get_parent())
		tire_track_2.reparent.call_deferred(get_parent())
		
		tire_track_1 = track_trail_scene.instantiate()
		tire_track_2 = track_trail_scene.instantiate()
		
		old_parent_1.add_child.call_deferred(tire_track_1)
		old_parent_2.add_child.call_deferred(tire_track_2)
	
func resize() -> void:
	rear_axle.global_position = global_position - transform.x * stats.wheel_base / 2.0
	rear_window.global_position = rear_axle.global_position
	
	front_axle.global_position = global_position + transform.x * stats.wheel_base / 2.0
	front_window.global_position = front_axle.global_position
	
	chassis.scale.x = stats.wheel_base / 30.0
	chassis.scale.y = lerpf(1.2, 1.0, 30 / stats.wheel_base) 
	$CollisionShape2D.scale = chassis.scale
	rear_axle.scale.y = chassis.scale.y
	front_axle.scale.y = chassis.scale.y
	
	chassis.color = stats.light_color
	front_axle.color = stats.dark_color
	rear_axle.color = stats.dark_color
	front_window.color = stats.dark_color
	rear_window.color = stats.dark_color
	
func apply_friction(delta: float) -> void:
	if acceleration == Vector2.ZERO and velocity.length() < 50:
		velocity = Vector2.ZERO
		
	var friction_force: Vector2 = velocity * current_surface.friction * delta
	
	acceleration += friction_force
	
func get_input() -> void:
	var turn: float = Input.get_axis(left_key, right_key)
	steer_direction = turn * deg_to_rad(stats.steering_angle)
	
	if accelerate_key and Input.is_action_pressed(accelerate_key):
		acceleration = transform.x * (stats.engine_power * active_boost_amount)
		
	if reverse_key and Input.is_action_pressed(reverse_key):
		acceleration = -transform.x * stats.engine_power * 0.75
		
	if brake_key and Input.is_action_just_pressed(brake_key):
		drift_boost_timer.start()
		scale = Vector2(1.25, 1.15)
		
		drift_sound.stream = current_surface.drift_sound
		drift_sound.playing = true
		
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(drift_sound, "volume_db", 6.0, 0.2).set_ease(Tween.EASE_OUT)
		
		thunk_sound.play()
		
	if brake_key and Input.is_action_just_released(brake_key):
		drift_boost_timer.stop()
		if do_drift_boost:
			boost_sound.play()
			var tween: Tween = get_tree().create_tween().set_parallel()
			tween.tween_property(self, "active_boost_amount", stats.drift_boost_factor, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(self, "active_boost_amount", 1.0, 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_delay(0.5)
			tween.tween_property(self, "modulate", Color("ffcbd7"), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(self, "modulate", Color.WHITE, 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_delay(0.5)
		scale = Vector2(1.25, 1.25)
		do_drift_boost = false
		
		drift_sound.volume_db = -80.0
	
func calculate_steering(delta: float) -> void:
	var rear_wheel: Vector2 = position - transform.x * stats.wheel_base / 2.0
	var front_wheel: Vector2 = position + transform.x * stats.wheel_base / 2.0

	rear_wheel += velocity * delta
	front_wheel += velocity.rotated(steer_direction) * delta
	
	var new_heading: Vector2 = rear_wheel.direction_to(front_wheel)
	var traction: float = current_surface.traction_slow
	
	if (brake_key and Input.is_action_pressed(brake_key)):
		#modulate = Color.GREEN
		traction = current_surface.traction_fast
		
	elif velocity.length() >= current_surface.slip_speed:
		#modulate = Color.ORANGE
		traction = lerpf(traction, current_surface.traction_fast, 0.5)
		dust_particles.emitting = true
		
	else:
		dust_particles.emitting = false
		
	var drift: float = new_heading.dot(velocity.normalized())
	if drift > 0:
		velocity = lerp(velocity, new_heading * velocity.length(), traction * delta)
		
	if traction <= 0:
		acceleration = Vector2.ZERO

	rotation = new_heading.angle()

class_name CarStats
extends Resource

@export var wheel_base: float = 70.0
@export var steering_angle: float = 15.0
@export var engine_power: float = 900.0
@export var drift_boost_factor: float = 1.25
@export var surface_override: Surface

@export_group("Colors")
@export var light_color: Color = Color("#e2b7be")
@export var dark_color: Color = Color("#c19caf")

class_name Trail
extends Line2D

@export var max_points: int = 20
@export var tracking: bool

var point: Vector2

func _ready() -> void:
	set_as_top_level(true)
	
func _physics_process(delta: float) -> void:
	if !tracking:
		return
	
	point = get_parent().global_position
	add_point(point)
	if points.size() > max_points:
		remove_point(0)

extends CollisionPolygon2D

func _ready() -> void:
	var new_polygon := Polygon2D.new()
	
	var poly: PackedVector2Array = polygon.duplicate()
	for i in len(poly):
		poly[i] += position
	
	new_polygon.polygon = poly
	new_polygon.material = get_parent().material
	get_parent().add_child.call_deferred(new_polygon)
	
	var new_outline: Line2D = load("res://effects/outline.tscn").instantiate()
	new_outline.points = poly
	get_parent().add_child.call_deferred(new_outline)

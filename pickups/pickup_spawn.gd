class_name PickupSpawn
extends Marker2D

@export var pickup: PackedScene

func _ready() -> void:
	var new_pickup: Pickup = pickup.instantiate()
	new_pickup.global_position = global_position
	get_parent().add_child.call_deferred(new_pickup)

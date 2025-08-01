extends Node2D
 
signal all_pellets_collected
signal any_pellets_collected

var pellet_total: int
var pellet_count: int

func _ready() -> void:
	await get_tree().process_frame # after spawns
	for child in get_children():
		if child is Pickup:
			pellet_total += 1
			child.collected.connect(collect_pellet)

func collect_pellet() -> void:
	any_pellets_collected.emit()
	
	pellet_count += 1
	if pellet_count == pellet_total:
		all_pellets_collected.emit()
		print("all pellets collected")

extends Pickup

@export var stat_pool: Array[CarStats]

func _on_body_entered(body: Node2D) -> void:
	if !(body is Car):
		return
		
	if !is_collectible:
		return
	
	super(body)
	
	print(stat_pool)
	
	stat_pool.shuffle()
	var next_stat: CarStats = stat_pool.pop_back()
	stat_pool.push_back(body.stats)
	body.stats = next_stat
	body.resize()

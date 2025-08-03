extends Node2D
 
signal all_pellets_collected
signal any_pellets_collected

@export var pickup_sound: AudioStreamPlayer
@export var exit_sound: AudioStreamPlayer

@export_group("Randomizer")
@export var do_randomizer: bool = false
@export var bonus_pellets: int = 0

@export_group("Finale")
@export var do_finale: bool = false
@export var finale_text: RichTextLabel
@export var type_sound: AudioStreamPlayer

var pellet_total: int
var pellet_count: int

var randomizer_pool: Array[Pickup]

func _ready() -> void:
	await get_tree().process_frame # after spawns
	for child in get_children():
		if child is Pickup:
			pellet_total += 1
			child.collected.connect(collect_pellet)
			
			if do_randomizer:
				randomizer_pool.append(child)
				child.set_deferred("monitoring", false)
				child.hide()
	
	if do_randomizer and randomizer_pool:
		pellet_count += bonus_pellets
		reveal_random()

func collect_pellet() -> void:
	any_pellets_collected.emit()
	
	if !do_finale:
		pickup_sound.pitch_scale += 0.1
		pickup_sound.play()
	
	pellet_count += 1
	if pellet_count >= pellet_total:
		all_pellets_collected.emit()
		print("all pellets collected")
		exit_sound.play()
		
	elif do_randomizer and randomizer_pool:
		reveal_random()
		
	if do_finale:
		finale_text.visible_ratio = pellet_count / float(pellet_total)
		type_sound.pitch_scale = randf_range(0.8, 1.2)
		type_sound.play()
		
func reveal_random() -> void:
	randomizer_pool.shuffle()
	var next_pellet: Pickup = randomizer_pool.pop_back()
	next_pellet.set_deferred("monitoring", true)
	next_pellet.show()

extends ColorRect

@export var level_manager: LevelManager

var reset_pos: Vector2

func _ready() -> void:
	reset_pos = global_position
	hide()
	
	level_manager.transition.connect(transition)

func transition(duration: float) -> void:
	global_position = reset_pos
	show()
	
	var tween: Tween = get_tree().create_tween()
	tween.finished.connect(hide)
	
	tween.tween_property(self, "global_position", global_position + Vector2(-10000, 0), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

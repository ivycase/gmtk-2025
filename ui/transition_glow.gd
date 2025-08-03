extends ColorRect

@export var level_manager: LevelManager
@export var logo: TextureRect
@export var logo_by_year: Dictionary[int, Texture2D]

var logo_reset_pos: Vector2

func _ready() -> void:
	hide()
	
	logo_reset_pos = logo.global_position
	level_manager.year_transition.connect(transition)

func transition(duration: float) -> void:
	logo.global_position = logo_reset_pos
	logo.texture = logo_by_year[level_manager.year_group]
	modulate = Color(modulate, 0.0)
	show()
	
	var tween: Tween = get_tree().create_tween().set_parallel()
	tween.finished.connect(hide)
	
	var old_color: Color = Color(modulate, 0.0)
	var new_color: Color = Color(modulate, 1.0)
	tween.tween_property(self, "modulate", new_color, duration * 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate", old_color, duration * 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).set_delay(duration * 0.25)
	
	tween.tween_property(logo, "global_position", logo_reset_pos + Vector2(0, -2000), duration * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

extends Control

@export var title_label: RichTextLabel
@export var lap_label: RichTextLabel
@export var year_label: RichTextLabel
@export var theme_label: RichTextLabel
@export var time_label: RichTextLabel
@export var skip_button: Button

@export var color_by_year: Dictionary[int, Color]

var level_manager: LevelManager

func _ready() -> void:
	level_manager = get_tree().current_scene # uhh just assuming it's a level manager ig
	level_manager.start_level.connect(_update_text)

func _physics_process(delta: float) -> void:
	time_label.text = _format_time(level_manager.get_time())
	
func _update_text(level: Level) -> void:
	title_label.text = "[shake rate=2.0]%s" % level.level_name.to_lower()
	lap_label.text = "lap %s / 1" % (level_manager.current_level_index + 1)
	year_label.text = "%s" % level_manager.year_group
	theme_label.text = "theme: %s" % level_manager.themes[level_manager.year_group].to_lower()
	
	$Polygon2D.color = color_by_year[level_manager.year_group]
	
func _format_time(time: float) -> String:
	var microseconds: int = int(fmod(time, 1.0) * 100)
	var seconds: int = int(time) % 60
	var minutes: int = (int(time) / 60) % 60
	
	return "[center]%02d:%02d:%02d" % [minutes, seconds, microseconds]

func _on_skip_button_pressed() -> void:
	level_manager.next_level()
	skip_button.disabled = true
	await get_tree().create_timer(4.0).timeout
	skip_button.disabled = false

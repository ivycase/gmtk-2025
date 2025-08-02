extends RichTextLabel

@export var level: Level

func _ready() -> void:
	text = "[shake rate=2.0]%s" % level.level_name

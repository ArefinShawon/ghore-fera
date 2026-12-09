extends Node
## First scene: hands over to the title screen.

const TITLE := "res://ui/title_screen.tscn"


func _ready() -> void:
	get_tree().change_scene_to_file.call_deferred(TITLE)

extends Node
## First scene: new players pick a character, returning players go straight in.

const CHARACTER_SELECT := "res://ui/character_select.tscn"
const WORLD := "res://game/spike/spike.tscn"


func _ready() -> void:
	var next := WORLD if Game.save.has_player else CHARACTER_SELECT
	get_tree().change_scene_to_file.call_deferred(next)

extends Node
## Autoload "Game": owns settings and the save, applies the UI theme.

signal settings_changed

const SETTINGS_PATH := "user://settings.json"
const SAVE_PATH := "user://save.json"

var settings: GameSettings
var save: SaveData
## Where save_game() writes. Tests point this elsewhere so they never touch
## the real save.
var save_path := SAVE_PATH


func _ready() -> void:
	settings = GameSettings.load_from(SETTINGS_PATH)
	save = SaveData.load_from(SAVE_PATH)
	get_tree().root.theme = UiTheme.build()
	settings.apply(get_tree().root)


func save_settings() -> void:
	settings.save_to(SETTINGS_PATH)
	settings.apply(get_tree().root)
	settings_changed.emit()


func save_game() -> void:
	save.save_to(save_path)


func vibrate(ms := 25) -> void:
	if settings.haptics:
		Input.vibrate_handheld(ms)

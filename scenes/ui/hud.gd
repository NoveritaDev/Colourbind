extends CanvasLayer

@onready var settings_menu: Control = $Control/SettingsMenu
@onready var end_of_level_menu: Control = $Control/EndOfLevelMenu

var won := false

func _ready() -> void:
	if is_instance_valid(GameObject.GRID):
		GameObject.GRID.s_level_won.connect(_on_level_won)

# Cannot close menu when the level is completed
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("settings") and settings_menu.visible and not won:
		close_settings()
	elif event.is_action_pressed("settings") and not settings_menu.visible and not won:
		open_settings()

	if won and event.is_action_pressed("next_level"):
		LevelManager.next_level()

func _on_level_won() -> void:
	won = true
	end_of_level_menu.show()
	Globals.menu_open = true

func open_settings() -> void:
	if won:
		return
	settings_menu.show()
	Globals.menu_open = true

func close_settings() -> void:
	settings_menu.hide()
	Globals.menu_open = false

func _exit_tree() -> void:
	Globals.menu_open = false

func _on_settings_button_pressed() -> void:
	open_settings()

func _on_restart_pressed() -> void:
	LevelManager.restart()

func _on_home_pressed() -> void:
	LevelManager.go_home()

func _on_next_level_pressed() -> void:
	LevelManager.next_level()

extends Control

@onready var start_button: Button = $Start
@onready var lvl_button: Button = $"Level Select"
@onready var settings_button: Button = $Settings
@onready var settings_menu: Control = $SettingsMenu

@onready var select_sound: AudioStreamPlayer = $SelectSound
@onready var hover_sound: AudioStreamPlayer = $HoverSound

func _ready() -> void:
	var buttons: Array[Button] = [start_button, lvl_button, settings_button]
	for button in buttons:		
		button.pivot_offset_ratio = Vector2(0.5, 0.5)
		button.mouse_entered.connect(_on_button_entered.bind(button))
		button.mouse_exited.connect(_on_button_exited.bind(button))

func _on_button_entered(button: Button) -> void:
	button.scale = Vector2(1.05, 1.05)
	hover_sound.play()
	
func _on_button_exited(button: Button) -> void:
	button.scale = Vector2(1.00, 1.00)

func _on_start_pressed() -> void:
	# CHANGE TO INTRO CUTSCENE
	start_button.disabled = true
	# turn off cvd
	Globals.stop_cvd_cycle = true
	
	# Delay sound effect before loading next scene
	select_sound.play()
	await get_tree().create_timer(0.2).timeout
	select_sound.stop()
	get_tree().change_scene_to_file("res://scenes/cutscenes/Introduction.tscn")

func _on_settings_pressed() -> void:
	#settings_button.disabled = true
	# turn off cvd
	Globals.stop_cvd_cycle = true
	
	# Delay sound effect before loading next scene
	select_sound.play()
	await get_tree().create_timer(0.2).timeout
	select_sound.stop()
	#get_tree().change_scene_to_file("res://scenes/ui/settings_menu.tscn")
	settings_menu.show()
	Globals.menu_open = true

func _on_level_select_pressed() -> void:
	lvl_button.disabled = true
	# turn off cvd
	Globals.stop_cvd_cycle = true
	
	# Delay sound effect before loading next scene
	select_sound.play()
	await get_tree().create_timer(0.2).timeout
	select_sound.stop()
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
	
func _on_restart_pressed() -> void:
	pass

func _on_home_pressed() -> void:
	pass

func _on_next_level_pressed() -> void:
	pass
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("settings") and settings_menu.visible:
		settings_menu.hide()
		Globals.menu_open = false
		settings_button.disabled = false

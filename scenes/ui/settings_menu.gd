extends Control

signal closed
signal restart_pressed
signal home_pressed

@onready var sound_slider: HSlider = $NinePatchRect/MarginContainer/VBoxContainer/Volume/Sound/SoundSlider
@onready var music_slider: HSlider = $NinePatchRect/MarginContainer/VBoxContainer/Volume/Music/MusicSlider
@onready var cvd_option: OptionButton = $NinePatchRect/MarginContainer/VBoxContainer/ButtonsRow/OptionButton

func _ready() -> void:
	setup_slider(sound_slider, "SFX")
	setup_slider(music_slider, "Music")
	cvd_option.selected = Globals.current_cvd_mode - 1


func setup_slider(slider: HSlider, bus_name: String) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus))
	slider.value_changed.connect(func(value: float) -> void:
		AudioServer.set_bus_volume_db(bus, linear_to_db(value))
		AudioServer.set_bus_mute(bus, value == 0))


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_home_button_pressed() -> void:
	home_pressed.emit()


func _on_option_button_item_selected(index: int) -> void:
	var offSet := index + 1
	Globals.current_cvd_mode = offSet
	get_tree().call_group("cvd_layer", "update_shader", offSet)


func _on_close_button_pressed() -> void:
	hide()
	Globals.menu_open = false
	closed.emit()

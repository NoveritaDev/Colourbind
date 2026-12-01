extends Control

signal restart_pressed
signal home_pressed

@onready var sound_slider: HSlider = $NinePatchRect/MarginContainer/VBoxContainer/Volume/Sound/SoundSlider
@onready var music_slider: HSlider = $NinePatchRect/MarginContainer/VBoxContainer/Volume/Music/MusicSlider


func _ready() -> void:
	setup_slider(sound_slider, "SFX")
	setup_slider(music_slider, "Music")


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

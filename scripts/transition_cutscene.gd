extends Node

@onready var dialogue_popup = $"Dialogue"
@onready var speaker = $"SpeakerText"
@onready var audio = $"AudioStreamPlayer"
@onready var scene_path = get_tree().current_scene.scene_file_path
var visible_characters = 0
var is_playing_sound = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(10).timeout
	dialogue_popup.visible = true

func _process(delta):
	if visible_characters != speaker.visible_characters:
		visible_characters = speaker.visible_characters
		if scene_path == "res://scenes/levels/hue/hue_5.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio.play()
				await get_tree().create_timer(0.7097).timeout
				audio.stop()
				await get_tree().create_timer(0.93 - 0.7097).timeout
				audio.play()
				await get_tree().create_timer(2.99 - 0.93).timeout
				audio.stop()
				await get_tree().create_timer(3.4 - 2.99).timeout
				audio.play()
				await get_tree().create_timer(4.5333 - 3.4).timeout
				audio.stop()

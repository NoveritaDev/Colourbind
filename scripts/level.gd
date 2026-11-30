extends Node2D

var visible_characters = 0
var is_playing_sound = false
@onready var scene_path = get_tree().current_scene.scene_file_path
@onready var speaker_text = $"SpeakerText"
@onready var audio_player = $"AudioStreamPlayer"

func _process(delta):
	if visible_characters != speaker_text.visible_characters:
		visible_characters = speaker_text.visible_characters
		if scene_path == "res://scenes/levels/tutorials/tutorial_1.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(1.5667).timeout
				audio_player.stop()
				await get_tree().create_timer(2.1333 - 1.5667).timeout
				audio_player.play()
				await get_tree().create_timer(4.0 - 2.1333).timeout
				audio_player.stop()
		if scene_path == "res://scenes/levels/tutorials/tutorial_2.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(0.58).timeout
				audio_player.stop()
				await get_tree().create_timer(1.0333 - 0.58).timeout
				audio_player.play()
				await get_tree().create_timer(4.0 - 1.0333).timeout
				audio_player.stop()

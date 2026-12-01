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
		if scene_path == "res://scenes/levels/tutorials/tutorial_3.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(1.4).timeout
				audio_player.stop()
				await get_tree().create_timer(1.7 - 1.4).timeout
				audio_player.play()
				await get_tree().create_timer(4.1 - 1.7).timeout
				audio_player.stop()
		if scene_path == "res://scenes/levels/tutorials/tutorial_4.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(3.3).timeout
				audio_player.stop()
		if scene_path == "res://scenes/levels/tutorials/tutorial_5.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(2.5333).timeout
				audio_player.stop()
				await get_tree().create_timer(2.7667 - 2.5333).timeout
				audio_player.play()
				await get_tree().create_timer(4.1 - 2.7667).timeout
				audio_player.stop()
		if scene_path == "res://scenes/levels/tutorials/tutorial_6.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(4.0).timeout
				audio_player.stop()
		if scene_path == "res://scenes/levels/tutorials/tutorial_7.tscn":
			if not is_playing_sound:
				is_playing_sound = true
				audio_player.play()
				await get_tree().create_timer(2.81).timeout
				audio_player.stop()
				await get_tree().create_timer(3.07 - 2.81).timeout
				audio_player.play()
				await get_tree().create_timer(4.833 - 3.07).timeout
				audio_player.stop()

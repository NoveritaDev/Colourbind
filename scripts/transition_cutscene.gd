extends Node

@onready var dialogue_box = $"Dialogue box"
@onready var scene_path = get_tree().current_scene.scene_file_path

func _ready() -> void:
	print(scene_path)
	# Hue 5: wait 15 seconds > start dialogue > dialogue complete > next level 
	if scene_path == "res://scenes/levels/hue/hue_5.tscn":
		await get_tree().create_timer(10.0, false).timeout
		dialogue_box.start()
		await dialogue_box.dialogue_finished
		get_tree().change_scene_to_file("res://scenes/cutscenes/PreHue.tscn")
	
	# Pattern 5: wait 10 seconds > start dialogue > dialogue complete > next level 
	if scene_path == "res://scenes/levels/pattern/pattern_5.tscn":
		await get_tree().create_timer(10.0, false).timeout
		dialogue_box.start()
		await dialogue_box.dialogue_finished
		get_tree().change_scene_to_file("res://scenes/cutscenes/PrePattern.tscn")
		
	if scene_path == "res://scenes/levels/glinting/level_9.tscn":
		await get_tree().create_timer(10.0, false).timeout
		dialogue_box.start()
		await dialogue_box.dialogue_finished
		get_tree().change_scene_to_file("res://scenes/cutscenes/PreGlinting.tscn")
	
	if scene_path == "res://scenes/levels/icons/5_level.tscn":
		await get_tree().create_timer(10.0, false).timeout
		dialogue_box.start()
		await dialogue_box.dialogue_finished
		get_tree().change_scene_to_file("res://scenes/cutscenes/PreIcons.tscn")

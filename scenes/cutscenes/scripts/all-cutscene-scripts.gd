extends Cutscene

# functions
# wait(seconds)
# set_background(texture: Texture2D)
# move(CharName, Vector2, seconds)
# hide_character(CharName)
# show_character(CharName)
# say(CharName, String)
# change_scene("res://path/to/scene.tscn")

func _run() -> void:
	var scene_name = get_tree().current_scene.scene_file_path
	print(scene_name)
	match scene_name:
		"res://scenes/cutscenes/template_cutscene.tscn":
			set_background(preload("res://assets/textures/backgrounds/warehouse_inside.png"))
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "Pause,/ \nNewline")
			await say("Boss", "Hello!")
			await say("Player", "Hello!")
			await wait(1.0)
			change_scene("res://scenes/cutscenes/template_cutscene.tscn")
			
			
		"res://scenes/cutscenes/01-intro.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "Hello")
			change_scene("res://scenes/levels/tutorials/tutorial_1.tscn")
			
			
		_:
			return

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
			
		"res://scenes/cutscenes/Introduction.tscn":
			show_character("Boss")
			await wait(1.5)
			await say("Boss", "Hello there. You must be the new warehouse manager. Welcome to the team.")
			await say("Boss", "I'm your boss and CEO - the Chief Eagle Officer, if you will.")
			await say("Boss", "Your role will have you organize and move the packages to the appropriate pickup locations. Think that is something you can manage?")
			await wait(0.5)
			await say("Boss", "Great! Let's get started with your onboarding")
			change_scene("res://scenes/levels/tutorials/tutorial_1.tscn")
			
		"res://scenes/cutscenes/PostTutorial.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "I think you're ready to handle these shipments by yourself. Just give me a shout if you need anything.")
			await say("You", "...")
			await wait(1)
			await say("Boss", "You need accomodations for protanopia? What the hell is that?")
			await say("You", "...")
			await wait(1)
			await say("Boss", "Oh, you're colourblind? Why didn't you just say that? I think you'll be able to manage.")
			await say("Boss", "Each shipment's packaging matches the colour of the distributor's branding. They should be different enough that you can still see them.")
			await say("Boss", "Alright, enough chatter. Time is money, after all.")
			change_scene("res://scenes/levels/hue/hue_1.tscn")
		
		"res://scenes/cutscenes/PreHue.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "What's this nonsense about you not being able to tell boxes apart?")
			await say("You", "...")
			await wait(1)
			await say("Boss", "Oh yeah, you're colourblind. But there's only purple packaging in this warehouse, I don't see how that would affect you.")
			await say("You", "...")
			await wait(1)
			await say("Boss", "Huh. The more you know. I really thought that you just couldn't tell the difference between reds and greens.")
			await say("Boss", "I had no idea that shades also helped you tell them apart. Ok, I'll speak with the foreman about stocking each warehouse with high contrast colours.")
			await say("Boss", "That's gonna take some time - how can I get you working in the meantime?")
			await say("You", "...")
			await wait(1)
			await say("Boss", "Patterns? That doesn't seem too hard. Let me see what I can do.")
			change_scene("res://scenes/levels/hue/hue_6.tscn")
			
		"res://scenes/cutscenes/PostHue.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "Seems like these patterns help you differentiate more than the colours. I'll go update the rest of our warehouses with them so you can get back to work.")
			await say("Boss", "Should solve all of your problems going forward.")
			change_scene("res://scenes/ResultsScreen.tscn")
		_:
			return

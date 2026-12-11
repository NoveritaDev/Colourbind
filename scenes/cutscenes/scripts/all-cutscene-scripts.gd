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
			await say("Boss", "Seems like these patterns help you more than the colours. I'll go update the rest of our warehouses with them so you can get back to work.")
			await say("Boss", "I expect you should be able to do your job without delays now.")
			change_scene("res://scenes/levels/pattern/pattern_1.tscn")
		
		"res://scenes/cutscenes/PrePattern.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "You told me that patterns would help you distinguish between colours, but I'm not seeing any improvements here.")
			await say("You", "...")
			await wait(1)
			await say("Boss", "They aren't designed well enough? What do you mean? I chose varying patterns with complimentary colours.")
			await say("You", "...")
			await wait(1)
			await say("Boss", "Well yeah, of course I used red and greens... oh right. Well that's an easy fix I can just reprint with better colours.")
			await say("You", "...")
			await wait(1)
			await say("Boss", "The patterns aren't designed well either? So there needs to be contrast in between colours but also patterns? ")
			await say("Boss", "It's not enough to have the same stripes but rotated or in varying widths, or the same dots in different shades?")
			await say("Boss", "Fine. I'll have our foreman do some research into better diversity for these patterns, but we'd be happy to incorporate any that you know work well for you.")
			await say("You", "...")
			await wait(1)
			await say("Boss", "Huh? You want to try temporal binking? I can't see the benefit but I'm not the colourblind one. Give it a shot.")
			change_scene("res://scenes/levels/pattern/pattern_6.tscn")
		
		"res://scenes/cutscenes/PostPattern.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "You didnt't find the spotlight distracting? I guess it doesn't matter what I think, it's not for me. And if it helps you do your job that's great.")
			await say("Boss", "Ok. I'll have the foreman set up some spotlights to help illuminate the pairs.")
			await say("Boss", "I imagine this should resolve all your problems now.")
			change_scene("res://scenes/levels/glinting/glinting_1.tscn")
		
		"res://scenes/cutscenes/PreGlinting.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "We've tried multiple accomodations now, and you're telling me it's still not working.")
			await say("You", "...")
			await say("Boss", "The blinking isn't helping? Then what's the problem?")
			await say("You", "...")
			await say("Boss", "It doesn't work ''as good' here? You wanna run that by me again?")
			await say("You", "...")
			await say("Boss", "Oh yeah, I guess you're right. It must be annoying to have constantly change which boxes we illuminate. Could get tiring trying to find the right one.")
			await say("Boss", "Do you want us to have multiple flashing at once at different frequencies? Or in different colours?")
			await say("You", "...")
			await say("Boss", "Good point. That could make others in the warehouse feel pretty sick too, pretty disorienting. There's way more to consider here than I knew.")
			await say("You", "...")
			await say("Boss", "Yeah, of course we can try symbols. But isn't that the same as the patterns?")
			await say("You", "...")
			await say("Boss", "Ok yeah, that makes sense that it's less overwhelming when put with the flashing. Ok let's do this!")
			change_scene("res://scenes/levels/glinting/level_9_2.tscn")
			
		"res://scenes/cutscenes/PostGlinting.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "How did that feel? Was that any better?")
			await say("You", "...")
			await say("Boss", "Glad to hear! Do you want us to try to pair symbols with their colours, like a flame for reds?")
			await say("You", "...")
			await say("Boss", "Great! Ok we'll try this! You keep me posted, OK?")
			change_scene("res://scenes/levels/icons/1_level.tscn")
		
		"res://scenes/cutscenes/PreIcons.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "I'm just checking in on you and see how the symbols are helping. Are they doing anything for you at all?")
			await say("You", "...")
			await say("Boss", "They're getting confusing? Oh no, did I do it badly again? I thought I'd researched enough...")
			await say("Boss", "No, don't apologize. This is on me. I should really be doing my due-diligence here. I'll fix this for you ASAP.")
			await say("Boss", "High contrast colours & luminance work well, right? Ok. Let's try that again while I formulate a plan.")
			change_scene("res://scenes/levels/icons/6_level.tscn")
			
		"res://scenes/cutscenes/PostIcons.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "None of these band-aid solutions are working long-term. We need something better.")
			await say("You", "...")
			await say("Boss", "Of course we kept all of the materials from the attempts. Can't just throw them out, I'm not made of money.")
			await say("You", "...")
			await say("Boss", "That's a great idea! Ok, follow me. We'll have you tell me in real-time what works for you.")
			change_scene("res://scenes/levels/Adaptive/l2.tscn")
			
		"res://scenes/cutscenes/PostAdaptive.tscn":
			show_character("Boss")
			await wait(1.0)
			await say("Boss", "I think I get it now. Accessibility should be designed with the end user in mind. We'll do better from now on.")
			await say("Boss", "I'll start by being more intentional in the ways I layout my warehouses to help limit how much you need these accomodations.")
			await say("Boss", "I'll keep trying to improve our accessibility, but you let me know if you see anything that needs fixing right away.")
			await say("Boss", "We'll use this current design for now, since it'll be flexible to anyone else needing accomodations for colour vision deficiencies.")
			await say("You", "...")
			await say("Boss", "No, don't thank me. I shouldv'e been better from the start. But I'll be sure to keep improving and making this place more accessible.") 
			await say("Boss", "Now, get back to work and if you have any problems you call me right away, you hear?")
			await say("END", "THANKS FOR PLAYING!")
			change_scene("res://scenes/ui/title_screen.tscn")
		
		_:
			return

extends Node

@onready var scene_path = get_tree().current_scene.scene_file_path

const LEVEL_FOLDERS := {
	"Tutorials": "res://scenes/levels/tutorials/",
	"Hues": "res://scenes/levels/hue/",
	"Patterns": "res://scenes/levels/pattern/",
	"Glints": "res://scenes/levels/glinting/",
	"Icons": "res://scenes/levels/icons/",
	"Adaptive": "res://scenes/levels/Adaptive/",
	"Challenge Levels": "res://scenes/levels/",
}
const LEVEL_SELECT := "res://scenes/ui/level_select.tscn"

var levels: Array[String] = []
var current := 0
var sections: Array[Dictionary] = []

func _ready() -> void:
	for section_name in LEVEL_FOLDERS:
		var folder: String = LEVEL_FOLDERS[section_name]
		var files: Array[String] = []
		for file in ResourceLoader.list_directory(folder):
			if file.ends_with(".tscn"):
				files.append(file)
		var section := {"name": section_name, "indices": []}
		for file in files:
			section["indices"].append(levels.size())
			levels.append(folder + file)
		if not section["indices"].is_empty():
			sections.append(section)

func load_level(index: int) -> void:
	current = index
	get_tree().change_scene_to_file(levels[index])


func restart() -> void:
	current = levels.find(get_tree().current_scene.scene_file_path)
	get_tree().reload_current_scene()


func next_level() -> void:
	current = levels.find(get_tree().current_scene.scene_file_path)
	# Check which section the current level belongs to
	for section in sections:
		var indices: Array = section["indices"]

		#if current == indices[-1]:
			## We've reached the end of this section
			#print(section.get("name"))
			#get_tree().change_scene_to_file("res://scenes/cutscenes/PostTutorial.tscn")
			#return
			
	for i in range(sections.size()):
		var section = sections[i]
		var indices: Array = section["indices"]

		if current == indices[-1]:
			print("Finished section: ", section.get("name"))
			
			#play tutorial ending 
			if (section.get("name") == "Tutorials"):
				get_tree().change_scene_to_file("res://scenes/cutscenes/PostTutorial.tscn")
				return
				
			if (section.get("name") == "Hues"):
				# We've reached the end of the hue levels
				get_tree().change_scene_to_file("res://scenes/cutscenes/PostHue.tscn")
				return
				
			if (section.get("name") == "Patterns"):
				# We've reached the end of the pattern levels
				get_tree().change_scene_to_file("res://scenes/cutscenes/PostPattern.tscn")
				return
				
			if (section.get("name") == "Glints"):
				# We've reached the end of the pattern levels
				get_tree().change_scene_to_file("res://scenes/cutscenes/PostGlinting.tscn")
				return
			
			if (section.get("name") == "Icons"):
				# We've reached the end of the pattern levels
				get_tree().change_scene_to_file("res://scenes/cutscenes/PostIcons.tscn")
				return
				
			if (section.get("name") == "Adaptive"):
				# We've reached the end of the pattern levels
				get_tree().change_scene_to_file("res://scenes/cutscenes/PostAdaptive.tscn")
				return
			
			# Is there another section
			if i + 1 < sections.size():
				var next_section = sections[i + 1]
				current = next_section["indices"][0] #next section
				print("Moving to: ", next_section.get("name"))
				load_level(current)
				
			return
	
	if current + 1 < levels.size():
		load_level(current + 1)


func go_home() -> void:
	get_tree().change_scene_to_file(LEVEL_SELECT)

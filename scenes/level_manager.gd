extends Node

const LEVEL_FOLDERS := {
	"Tutorials": "res://scenes/levels/tutorials/",
	"Hues": "res://scenes/levels/hue/",
	"Icons": "res://scenes/levels/icons/",
	"Patterns": "res://scenes/levels/pattern/",
	"Glints": "res://scenes/levels/glinting/",
	"Nova levels": "res://scenes/levels/nova_levels/",
	"Other levels": "res://scenes/levels/",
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
	get_tree().current_scene.find_child("Player", true, false).restart()


func next_level() -> void:
	current = levels.find(get_tree().current_scene.scene_file_path)
	# Check which section the current level belongs to
	for section in sections:
		var indices: Array = section["indices"]

		if current == indices[-1]:
			# We've reached the end of this section
			get_tree().change_scene_to_file("res://scenes/cutscenes/PostTutorial.tscn")
			return
	
	if current + 1 < levels.size():
		load_level(current + 1)


func go_home() -> void:
	get_tree().change_scene_to_file(LEVEL_SELECT)

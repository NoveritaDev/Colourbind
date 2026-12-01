extends Node

const LEVEL_FOLDERS := {
	"Tutorials": "res://scenes/levels/tutorials/",
	"Hues": "res://scenes/levels/hue/",
	"Nova levels": "res://scenes/levels/nova_levels/",
	"Other levels": "res://scenes/levels/",
}
const LEVEL_SELECT := "res://scenes/ui/level_select.tscn"

var levels: Array[String] = []
var current := 0
var sections: Array[Dictionary] = []
var restarting := false
var dialogue_typing := false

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
	restarting = false
	current = index
	get_tree().paused = false
	get_tree().change_scene_to_file(levels[index])


func restart() -> void:
	if dialogue_typing:
		return
	restarting = true
	get_tree().paused = false
	get_tree().reload_current_scene()


func next_level() -> void:
	current = levels.find(get_tree().current_scene.scene_file_path)
	if current + 1 < levels.size():
		load_level(current + 1)


func go_home() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVEL_SELECT)

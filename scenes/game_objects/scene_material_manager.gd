extends Node

@export var colour_1: Material = null
@export var colour_2: Material = null
@export var colour_3: Material = null
@export var colour_4: Material = null
var glint_index: int = 0
var max_index: int = 0

func find_all_game_objects(root: Node = get_tree().current_scene) -> Array[GameObject]:
	
	var results: Array[GameObject] = []

	if is_instance_of(root, GameObject):
		results.append(root)
		
	for child in root.get_children():
		results.append_array(find_all_game_objects(child))
		
	return results

func get_material(index: int) -> Material:
	if index == 1:
		return colour_1
	elif index == 2:
		return colour_2
	elif index == 3:
		return colour_3
	elif index == 4:
		return colour_4
	else:
		return null

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("cycle_glint_target"):
		
		#for now temp fix for not using glinting outside specific levels
		var target_scenes: Array[String] = [
		"l2",
		"l3",
		"level_5",
		"glinting_1",
		"level_6",
		"level_9",
		"level_9_2",
		"alex_l_1",
		"alex_l_2",
		"alex_l_3",
		"alex_l_4",
		"level_4",
		"level_7",
		"level_8",
		"level_999_hardest",
		"strength",
		"pattern_6"]
		
		if get_tree().current_scene.scene_file_path.get_file().get_basename() in target_scenes:
			var m: Material = get_material(glint_index)
			if m != null:
				m.set_shader_parameter("glint_intensity", 0.0)
			
			glint_index = (glint_index + 1) % (max_index + 1)
			
			m = get_material(glint_index)
			if m != null:
				m.set_shader_parameter("glint_intensity", 0.3)

func _ready() -> void:
	var all_game_objects = find_all_game_objects()
	for item in all_game_objects:
		if item.color == GameObject.OBJ_COLOR.COLOUR_1:
			item.material = colour_1
		elif item.color == GameObject.OBJ_COLOR.COLOUR_2:
			item.material = colour_2
		elif item.color == GameObject.OBJ_COLOR.COLOUR_3:
			item.material = colour_3
		elif item.color == GameObject.OBJ_COLOR.COLOUR_4:
			item.material = colour_4
			
	max_index = 4
	if colour_4 == null:
		max_index = 3
	if colour_3 == null:
		max_index = 2
	if colour_2 == null:
		max_index = 1
	if colour_1 == null:
		max_index = 0

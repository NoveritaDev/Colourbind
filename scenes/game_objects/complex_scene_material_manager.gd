class_name ComplexSceneMaterialManager
extends Node

@export var glint_enabled: bool;
@export var template_material: Material;

@export var items: Array[AccessibilityItem] = []
var materials: Array[ShaderMaterial] = []
var glint_index: int = 0
var usingAccessibleColours: bool = false

func find_all_game_objects(root: Node = get_tree().current_scene) -> Array[GameObject]:
	var results: Array[GameObject] = []

	if is_instance_of(root, GameObject):
		results.append(root)
		
	for child in root.get_children():
		results.append_array(find_all_game_objects(child))
		
	return results

func _ready() -> void:
	build_materials()
	var all_game_objects = find_all_game_objects()
	for item in all_game_objects:
		if item.color == GameObject.OBJ_COLOR.COLOUR_1:
			item.material = materials[0]
		elif item.color == GameObject.OBJ_COLOR.COLOUR_2:
			item.material = materials[1]
		elif item.color == GameObject.OBJ_COLOR.COLOUR_3:
			item.material = materials[2]
	
func _enter_tree() -> void:
	add_to_group("material_manager")
	
func set_enabled_accessible_colour(value: bool):
	print("Set enabled accessible colours: ", value)
	usingAccessibleColours = value
	if value:
		for i in range(len(items)):
			materials[i].set_shader_parameter("tint", items[i].access_colour)
			materials[i].set_shader_parameter("pattern_tint", items[i].pattern_tint)
			materials[i].set_shader_parameter("icon_tint", items[i].icon_tint)
	else:
		for i in range(len(items)):
			materials[i].set_shader_parameter("tint", items[i].base_colour)
			materials[i].set_shader_parameter("pattern_tint", items[i].base_colour * 0.8)
			materials[i].set_shader_parameter("icon_tint", items[i].base_colour * 0.8)
	
func set_enabled_pattern(value: bool):
	print("Set enabled patterns: ", value)
	if value:
		for i in range(len(items)):
			materials[i].set_shader_parameter("pattern", items[i].pattern)
			if usingAccessibleColours:
				materials[i].set_shader_parameter("pattern_tint", items[i].pattern_tint)
			else:
				materials[i].set_shader_parameter("pattern_tint", items[i].base_colour * 0.8)
	else:
		for i in range(len(items)):
			materials[i].set_shader_parameter("pattern", null)
			
func set_enabled_icon(value: bool):
	print("Set enabled icons: ", value)
	if value:
		for i in range(len(items)):
			materials[i].set_shader_parameter("icon", items[i].icon)
			if usingAccessibleColours:
				materials[i].set_shader_parameter("icon_tint", items[i].icon_tint)
			else:
				materials[i].set_shader_parameter("icon_tint", items[i].base_colour * 0.8)
	else:
		for i in range(len(items)):
			materials[i].set_shader_parameter("icon", null)

func set_enabled_glint(value: bool) -> void:
	print("Set enabled glint: ", value)
	glint_enabled = value
	if !value:
		if glint_index > 0:
			materials[glint_index - 1].set_shader_parameter("glint_intensity", 0.0)
		glint_index = 0

func cycle_glint() -> void:
	if glint_enabled:
		if glint_index > 0:
			materials[glint_index - 1].set_shader_parameter("glint_intensity", 0.0)
		
		glint_index = (glint_index + 1) % (len(items) + 1)
		if glint_index > 0:
			materials[glint_index - 1].set_shader_parameter("glint_intensity", 0.2)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("cycle_glint_target"):
		cycle_glint()

func build_materials() -> void:
	materials.clear()
	
	for item in items:
		if item == null:
			materials.append(null)
			continue
		
		var mat := template_material.duplicate() as ShaderMaterial
		
		mat.set_shader_parameter("tint", item.base_colour)
		mat.set_shader_parameter("pattern", null)
		mat.set_shader_parameter("icon", null)
		mat.set_shader_parameter("pattern_tint", Vector3(0,0,0))
		mat.set_shader_parameter("icon_tint", Vector3(0,0,0))
		
		materials.append(mat)

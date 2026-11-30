extends AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	var scene_path = get_tree().current_scene.scene_file_path
	var animation = "Null"
	
	if scene_path == "res://scenes/levels/tutorials/tutorial_1.tscn":
		play("TUT1_typewriter")
	if scene_path == "res://scenes/levels/tutorials/tutorial_2.tscn":
		play("TUT2_typewriter")
	if scene_path == "res://scenes/levels/hue/hue_5.tscn":
		await get_tree().create_timer(9.5).timeout
		play("Hue_5_TypeWriter")

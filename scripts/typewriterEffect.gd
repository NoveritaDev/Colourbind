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
	if scene_path == "res://scenes/levels/tutorials/tutorial_3.tscn":
		play("TUT3_typewriter")
	if scene_path == "res://scenes/levels/tutorials/tutorial_4.tscn":
		play("TUT4_typewriter")
	if scene_path == "res://scenes/levels/tutorials/tutorial_5.tscn":
		play("TUT5_typewriter")
	if scene_path == "res://scenes/levels/tutorials/tutorial_6.tscn":
		play("TUT6_typewriter")
	if scene_path == "res://scenes/levels/tutorials/tutorial_7.tscn":
		play("TUT7_typewriter")
	if scene_path == "res://scenes/levels/hue/hue_5.tscn":
		await get_tree().create_timer(9.5).timeout
		play("Hue_5_TypeWriter")

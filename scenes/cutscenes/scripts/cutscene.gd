class_name Cutscene
extends CanvasLayer

var speaker: Node


func _ready() -> void:
	$"Dialogue box".talking_changed.connect(_on_talking)
	for c in $Characters.get_children(): c.hide()
	_run()


func _run() -> void:
	pass


func say(who: String, text: String) -> void:
	speaker = character(who) if who else null
	if speaker: speaker.show()
	$"Dialogue box".speaker_name = who
	$"Dialogue box".display_text(text)
	await $"Dialogue box".dialogue_finished
	speaker = null

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("continue"):
		print("Continue action pressed!")
		var result: bool = $"Dialogue box".skip_text()

func character(who: String) -> Node2D:
	return $Characters.get_node(who)


func show_character(who: String, pos = null) -> void:
	if pos != null: character(who).position = pos
	character(who).show()


func hide_character(who: String) -> void:
	character(who).hide()


func move(who: String, pos: Vector2, seconds := 0.5) -> void:
	await _tween(who, "position", pos, seconds)


func _tween(who: String, property: String, value, seconds: float) -> void:
	character(who).show()
	await create_tween().tween_property(character(who), property, value, seconds).finished


func set_background(texture: Texture2D) -> void:
	$Background.texture = texture


func change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _on_talking(talking: bool) -> void:
	if speaker: speaker.set_talking(talking)

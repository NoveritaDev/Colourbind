extends Control

@export_multiline var text: String = ""
@export var font_size : int = 24
@export var pause_delay : float = 0.5
@export var play_on_start := true
@export var clear_on_end := false
@export var idle_texture : Texture2D
@export var talking_texture : Texture2D
@export var show_portrait := true
@export var speaker_name := ""
@export var show_nametag := false
@onready var dialogue : RichTextLabel = %Text
@onready var nametag = $TextureRect/Nametag
@onready var nametag_label : Label = $TextureRect/Nametag/MarginContainer/Name
@onready var typewriter = %AudioStreamPlayer
@onready var next_icon = %NextIcon
@onready var idle = %Idle
@onready var talking = %Talking


var typing_speed : float = 40
var typing_time : float


signal continue_dialogue
signal dialogue_finished
signal talking_changed(is_talking: bool)


func _ready() -> void:
	if idle_texture:
		idle.texture = idle_texture
	if talking_texture:
		talking.texture = talking_texture
	dialogue.add_theme_font_size_override("normal_font_size", font_size)
	_update_nametag()
	_set_talking(false)
	if LevelManager.restarting:
		next_icon.hide()
		dialogue.visible_characters = -1
		var page := text.split("|")
		dialogue.text = "" if page.is_empty() else page[-1].replace("/", "")
		return
	if play_on_start:
		start()
	else:
		hide()


func start() -> void:
	show()
	next_icon.hide()
	dialogue.visible_characters = 0
	get_tree().paused = true
	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree():
		return
	display_text(text)


func display_text(text : String):
	show()
	_update_nametag()
	get_tree().paused = true
	for page in text.split("|"):
		next_icon.hide()
		dialogue.text = page.strip_edges()
		dialogue.visible_characters = 0
		typing_time = 0
		typewriter.play()
		LevelManager.dialogue_typing = true
		_set_talking(true)
		while dialogue.visible_characters < dialogue.get_total_character_count():
			if dialogue.text[dialogue.visible_characters] == "/":
				dialogue.text = dialogue.text.erase(dialogue.visible_characters, 1)
				typewriter.stop()
				_set_talking(false)
				await get_tree().create_timer(pause_delay).timeout
				if not is_inside_tree():
					return
				typewriter.play()
				_set_talking(true)
				typing_time = (dialogue.visible_characters + 1) / typing_speed
			typing_time += get_process_delta_time()
			var target := int(typing_speed * typing_time)
			var next_pause := dialogue.text.find("/", dialogue.visible_characters)
			if next_pause != -1 and target > next_pause:
				target = next_pause
			dialogue.visible_characters = target
			await get_tree().process_frame
			if not is_inside_tree():
				return
		LevelManager.dialogue_typing = false
		_set_talking(false)
		typewriter.stop()
		next_icon.show()
		await continue_dialogue
		if not is_inside_tree():
			return
	next_icon.hide()
	if clear_on_end:
		hide()
	get_tree().paused = false
	
	dialogue_finished.emit()


func _update_nametag() -> void:
	nametag_label.text = speaker_name
	nametag.visible = show_nametag and speaker_name != ""


func _set_talking(is_talking: bool) -> void:
	idle.visible = show_portrait and not is_talking
	talking.visible = show_portrait and is_talking
	talking_changed.emit(is_talking)


func _exit_tree() -> void:
	LevelManager.dialogue_typing = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("continue"):
		continue_dialogue.emit()

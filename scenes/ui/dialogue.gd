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
var skip_requested : bool = false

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
	if play_on_start:
		start()
	else:
		hide()


func start() -> void:
	show()
	next_icon.hide()
	dialogue.visible_characters = 0
	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree():
		return
	display_text(text)

func skip_text() -> bool:
	if dialogue.visible_characters < dialogue.get_total_character_count():
		skip_requested = true
		return true
	return false

func display_text(text : String):
	show()
	_update_nametag()
	var pages := text.split("|")

	for i in pages.size():
		var page := pages[i]
		skip_requested = false
		Globals.dialogue_blocking = i < pages.size() - 1 # unblock input on last page

		next_icon.hide()
		dialogue.text = page.strip_edges()
		dialogue.visible_characters = 0
		typing_time = 0
		#typewriter.play()
		_set_talking(true)

		
		while dialogue.visible_characters < dialogue.get_total_character_count():

			if(dialogue.visible_characters % 2 == 0):
				typewriter.play()

			if skip_requested:
				print("SKIPPING! ", skip_requested)
				dialogue.visible_characters = -1
				skip_requested = false
				break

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
			var current := int(typing_speed * typing_time)
			var next_pause := dialogue.text.find("/", dialogue.visible_characters)
			if next_pause != -1 and current > next_pause:
				current = next_pause
			dialogue.visible_characters = current

			await get_tree().process_frame
			if not is_inside_tree():
				return

		# page done
		_set_talking(false)
		typewriter.stop()
		next_icon.visible = i < pages.size() - 1 if play_on_start else true
		await continue_dialogue
		if not is_inside_tree():
			return

	# all pages done
	next_icon.hide()
	if clear_on_end:
		hide()
	Globals.dialogue_blocking = false

	dialogue_finished.emit()


func _update_nametag() -> void:
	nametag_label.text = speaker_name
	nametag.visible = show_nametag and speaker_name != ""


func _set_talking(is_talking: bool) -> void:
	idle.visible = show_portrait and not is_talking
	talking.visible = show_portrait and is_talking
	talking_changed.emit(is_talking)


func _exit_tree() -> void:
	Globals.dialogue_blocking = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("continue") and not Globals.menu_open:
		continue_dialogue.emit()

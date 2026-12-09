extends Control


@onready var copy_button: Button = $VBoxContainer/CopyButton
@onready var log_display: TextEdit = $VBoxContainer/GameplayData

var formatted_log: String = ""

func _ready() -> void:
	copy_button.pressed.connect(_on_copy_pressed)
	_populate_log()
	
func _populate_log() -> void:
	var lines: PackedStringArray = []
	
	for entry in Globals.history:
		lines.append("[%d ms] %s" % [entry["timestamp"], entry["event"]])
	
	formatted_log = "\n".join(lines)
	log_display.text = formatted_log if not formatted_log.is_empty() else "No actions recorded yet."


func _on_copy_pressed() -> void:
	if formatted_log.is_empty():
		return
		
	var compressed_data = Globals.get_logs_as_base64()
	var buffer: PackedByteArray = compressed_data.to_utf8_buffer()
	DisplayServer.clipboard_set(compressed_data)
	copy_button.text = "Copied as compressed Base64"
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(buffer, "playtest_log.txt", "text/plain")
	
	
	# Reset button text after 1.5 seconds
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(copy_button):
		copy_button.text = "Copy to Clipboard"


func _on_level_select_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")

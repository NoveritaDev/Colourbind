extends Node

var stop_cvd_cycle: bool = false
var current_cvd_mode: int = 1
var menu_open := false
var dialogue_blocking := false  # dialogue has more pages to show

var tracked_actions: Array[StringName] = []
var history: Array[Dictionary] = []
const RESULTS_SCENE: PackedScene = preload("res://scenes/ResultsScreen.tscn")
var active_viewer: Control = null

func input_blocked() -> bool:
	return menu_open or dialogue_blocking

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or input_blocked():
		return
		
	if event.is_action_pressed(&"get_results"):
		_toggle_log_viewer()
		get_viewport().set_input_as_handled()
		return
		
	for action in tracked_actions:
		if event.is_action_pressed(action):
			record_event("move:" + String(action))
			break

func _toggle_log_viewer() -> void:
	# If it's already open, close it
	if is_instance_valid(active_viewer):
		active_viewer.queue_free()
		active_viewer = null
		return

	# Wrap in a CanvasLayer so it renders above 2D/3D cameras and UI
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	
	active_viewer = RESULTS_SCENE.instantiate()
	canvas.add_child(active_viewer)
	add_child(canvas)
	
	# Clean up the CanvasLayer automatically if the viewer frees itself
	active_viewer.tree_exited.connect(canvas.queue_free)

const CHARS = "0123456789abcdef"
static func generate_uuid() -> String:
	var result := ""
	for i in range(32):
		if i in [8, 12, 16, 20]:
			result += "-"
		if i == 12:
			result += "4"
		elif i == 16:
			var r := (randi() % 16) & 0x3 | 0x8
			result += CHARS[r]
		else:
			result += CHARS[randi() % 16]
	return result


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_") and action != &"get_results":
			tracked_actions.append(action)
	record_event("assigned_uuid:" + generate_uuid())
			
func record_level_start(level_name: String) -> void:
	record_event("level_start:" + level_name)

func record_level_finish(level_name: String) -> void:
	record_event("level_finish:" + level_name)

func record_event(indicator: String) -> void:
	history.append({
		"timestamp": Time.get_ticks_msec(),
		"event": indicator
	})
	
func get_logs_as_base64() -> String:
	var buf := StreamPeerBuffer.new()
	buf.big_endian = false

	var unique_events: Array[String] = []
	var event_to_id: Dictionary = {}
	for entry in history:
		var ev: String = entry["event"]
		if not event_to_id.has(ev):
			event_to_id[ev] = unique_events.size()
			unique_events.append(ev)

	buf.put_u8(unique_events.size())
	for ev in unique_events:
		var utf8 := ev.to_utf8_buffer()
		buf.put_u8(utf8.size())
		buf.put_data(utf8)

	buf.put_u32(history.size())
	var prev_time: int = 0
	for i in history.size():
		var ts: int = history[i]["timestamp"]
		var delta: int = ts if i == 0 else clampi(ts - prev_time, 0, 4294967295)
		prev_time = ts

		buf.put_u32(delta)
		buf.put_u8(event_to_id[history[i]["event"]])

	var compressed := buf.data_array.compress(FileAccess.COMPRESSION_GZIP)
	return Marshalls.raw_to_base64(compressed)
	

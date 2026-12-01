class_name Player
extends GameObject


const SPRITES := {
	Vector2i.DOWN: preload("res://assets/textures/player/dog.png"),
	Vector2i.UP: preload("res://assets/textures/player/dog back.png"),
	Vector2i.RIGHT: preload("res://assets/textures/player/dog side.png"),
	Vector2i.LEFT: preload("res://assets/textures/player/dog side left.png"),
}
const PUSH_SPRITES := {
	Vector2i.DOWN: preload("res://assets/textures/player/player push down.png"),
	Vector2i.UP: preload("res://assets/textures/player/player push up.png"),
	Vector2i.RIGHT: preload("res://assets/textures/player/dog push side.png"),
	Vector2i.LEFT: preload("res://assets/textures/player/dog push side left.png"),
}

@export var auto_repeat_rate := 8. # Times per second
@export var repeat_time := .25 # Time before starting auto repeat
var auto_repeat_func : Callable
var auto_repeat_check_func : Callable

@onready var sprite: Sprite2D = $Sprite2D


var sprite_history: Array[Texture2D] = []

func _ready() -> void:
	face(Vector2i.DOWN, false)


func face(dir: Vector2i, pushing: bool) -> void:
	sprite.texture = (PUSH_SPRITES if pushing else SPRITES)[dir]


func move(dir: Vector2i) -> void:
	var pos := GRID.world_to_grid(position)
	sprite_history.append(sprite.texture)
	face(dir, GRID.get_box_at(pos + dir) != null)
	GRID.moveManager.add_turn()
	if GRID.push(pos + dir, dir, Pushable.MAX_PUSH_COUNT):
		GRID.moveManager.add_move(self, dir)
		GRID.move(self, pos + dir)

	 
func undo() -> void:
	if not sprite_history.is_empty():
		sprite.texture = sprite_history.pop_back()
	GRID.moveManager.undo()

func auto_repeat(f: Callable, fc: Callable):
	$AutoRepeat.stop()
	auto_repeat_func = f
	f.call()
	auto_repeat_check_func = fc
	$AutoRepeat.start(repeat_time)


func restart() -> void:
	while not GRID.moveManager.turnList.is_empty():
		undo()


func _physics_process(delta: float) -> void:
	if Globals.input_blocked():
		return
	if Input.is_action_just_pressed("move_up"):
		auto_repeat(move.bind(Vector2i.UP), Input.is_action_pressed.bind("move_up"))
	if Input.is_action_just_pressed("move_down"):
		auto_repeat(move.bind(Vector2i.DOWN), Input.is_action_pressed.bind("move_down"))
	if Input.is_action_just_pressed("move_left"):
		auto_repeat(move.bind(Vector2i.LEFT), Input.is_action_pressed.bind("move_left"))
	if Input.is_action_just_pressed("move_right"):
		auto_repeat(move.bind(Vector2i.RIGHT), Input.is_action_pressed.bind("move_right"))
	if Input.is_action_just_pressed("undo"):
		auto_repeat(undo.bind(), Input.is_action_pressed.bind("undo"))
	if Input.is_action_just_pressed("restart"):
		LevelManager.restart()

func _on_auto_repeat_timeout() -> void:
	if auto_repeat_check_func.call():
		auto_repeat_func.call()
		$AutoRepeat.start(1. / auto_repeat_rate)

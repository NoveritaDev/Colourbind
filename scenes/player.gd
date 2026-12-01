class_name Player
extends GameObject

@onready var animatedSprite: AnimatedSprite2D = $AnimatedSprite2D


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

@onready var sprite: Sprite2D = $Sprite2D


var sprite_history: Array[Texture2D] = []

func _ready() -> void:
	animatedSprite.play("down _ idle")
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


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("move_up"):
		#animatedSprite.play("up")
		move(Vector2i.UP)
	if Input.is_action_just_pressed("move_down"):
		#animatedSprite.play("down _ idle")
		move(Vector2i.DOWN)
	if Input.is_action_just_pressed("move_left"):
		#animatedSprite.play("left")
		move(Vector2i.LEFT)
	if Input.is_action_just_pressed("move_right"):
		#animatedSprite.play("right")
		move(Vector2i.RIGHT)
	if Input.is_action_just_pressed("undo"):
		undo()
	if Input.is_action_just_pressed("restart"):
		LevelManager.restart()

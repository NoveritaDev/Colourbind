class_name Player
extends GameObject


func move(dir: Vector2i) -> void:
	var pos := GRID.world_to_grid(position)
	GRID.moveManager.add_turn()
	if GRID.push(pos + dir, dir, Pushable.MAX_PUSH_COUNT):
		GRID.moveManager.add_move(self, dir)
		GRID.move(self, pos + dir)

	 
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("move_up"):
		move(Vector2i.UP)
	if Input.is_action_just_pressed("move_down"):
		move(Vector2i.DOWN)
	if Input.is_action_just_pressed("move_left"):
		move(Vector2i.LEFT)
	if Input.is_action_just_pressed("move_right"):
		move(Vector2i.RIGHT)
	if Input.is_action_just_pressed("undo"):
		GRID.moveManager.undo()
	if Input.is_action_just_pressed("restart"):
		LevelManager.restart()

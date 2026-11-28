class_name Grid
extends Node2D

# Grid Object that levels are based in
# Indexed (x, y)
# (0, 0) Is the top left corner, +x is right, +y is down

@export_range(1, 1024) var grid_width : int = 16
@export_range(1, 1024) var grid_height : int = 16
@export_range(1, 256) var tile_size : int = 64
@warning_ignore("integer_division")
@onready var tile_offset := tile_size / 2

@export var camera_offset := Vector2.ZERO

signal s_box_moved
signal s_level_won

class Cell:
	var objs: Array[GameObject]
	var stop: bool

var grid : Array[Cell]
var buttons : Array[PushButton]
var moveManager : MoveManager


# Centers camera to grid only if it does not have a set value
func center_camera() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	cam.global_position = to_global(Vector2(grid_width, grid_height) * tile_size / 2.0) + camera_offset
	cam.force_update_scroll()


# Converts positions to 1D Array format
func index(pos: Vector2i) -> int:
	if pos.x < 0 || pos.x >= grid_width || pos.y < 0 || pos.y >= grid_height:
		print("Indexing outside of bounds, returning 0")
		return 0
	return pos.x + pos.y * grid_width

# Returns the Cell object located at the given position
func get_at(pos: Vector2i) -> Cell:
	if pos.x < 0 || pos.x >= grid_width || pos.y < 0 || pos.y >= grid_height:
		print("Getting from outside of bounds, returning null")
		return null
	return grid[index(pos)]

# Adds the given object to the cell located at the given position
func place_at(obj: GameObject, pos: Vector2i) -> void:
	if pos.x < 0 || pos.x >= grid_width || pos.y < 0 || pos.y >= grid_height:
		print("Placing outside of bounds, returning")
		print(pos)
		return
	grid[index(pos)].objs.append(obj)

# Removes the given object from the cell located at the given position
func remove_at(obj: GameObject, pos: Vector2i) -> void:
	if pos.x < 0 || pos.x >= grid_width || pos.y < 0 || pos.y >= grid_height:
		print("Removing from outside of bounds, returning")
	grid[index(pos)].objs.erase(obj)

# Translates (local to grid) world coordinates to grid coordinates
func world_to_grid(world_pos: Vector2) -> Vector2i: # Needs fixing when actually calibrated
	return Vector2i(roundi((world_pos.x - tile_offset) / 64 ), 
					roundi((world_pos.y - tile_offset) / 64 ))

# Translates grid coordinates to (local to grid) world coordinates
func grid_to_world(pos: Vector2i) -> Vector2: # Needs fixing when actually calibrate
	return Vector2(pos.x, pos.y) * tile_size + Vector2(tile_offset, tile_offset)

# Transport an object from one grid cell to another
func move(obj: GameObject, new_pos: Vector2i) -> void:
	if new_pos.x < 0 || new_pos.x >= grid_width || new_pos.y < 0 || new_pos.y >= grid_height:
		print("Attempting to move object outside of bounds, returning")
		return
	
	var obj_pos := world_to_grid(obj.position)
	remove_at(obj, obj_pos)
	place_at(obj, new_pos)
	obj.position = grid_to_world(new_pos)

# Transport an object from one grid cell to another
func move_by(obj: GameObject, dir: Vector2i) -> void:
	var obj_pos := world_to_grid(obj.position)
	var new_pos := obj_pos + dir
	if new_pos.x < 0 || new_pos.x >= grid_width || new_pos.y < 0 || new_pos.y >= grid_height:
		print("Attempting to move object outside of bounds, returning")
		return
	
	remove_at(obj, obj_pos)
	place_at(obj, new_pos)
	obj.position = grid_to_world(new_pos)

# Recursive function to handle pushing "trains" of blocks
# max_iters functions as the maximum boxes that can be pushed at once (-1 for infinite)
func push(pos: Vector2i, dir: Vector2i, max_recurs: int) -> bool:
	if dir.length() != 1:
		print("Given push direction does not have a magnitude of 1")
		return false
	
	if get_at(pos) == null || get_at(pos).stop:
		print("Could not push, wall at %s" % pos)
		return false
	
	var pushable_at_pos := false
	for obj in get_at(pos).objs:
		if obj is Pushable:
			pushable_at_pos = true
			break
	
	if pushable_at_pos:
		if max_recurs == 0:
			print("Cannot push more than %d box(es)" % Pushable.MAX_PUSH_COUNT)
			return false
		if !push(pos + dir, dir, max_recurs - 1):
			return false
	
	for obj in get_at(pos).objs:
		if obj is Pushable:
			moveManager.add_move(obj, dir)
			move(obj, pos + dir)
	
	# Only emit the signal to check at the end of the recursion
	if max_recurs == Pushable.MAX_PUSH_COUNT:
		s_box_moved.emit()
	
	return true
	
	# Recursively check if next tile is pushable to
	# Any empty space cascades back pushing all objects forward
	# Any blocked space cascades back halting all object movement
	# Starts at player next position and goes until reaching a stop cell

func load_grid() -> void:
	for y in range(grid_height):
		for x in range(grid_width):
			grid.append(Cell.new())
			if $Walls.get_cell_tile_data(Vector2i(x, y)):
				grid[index(Vector2i(x, y))].stop = true

# Loads all children of the grid object into the grid array
func load_grid_objs() -> void:
	for child in get_children():
		if child is GameObject:
			var pos := world_to_grid(child.position)
			place_at(child, pos)
			child.position = grid_to_world(pos) # Move the object to the nearest grid position
			if child is PushButton && child.color != GameObject.OBJ_COLOR.NONE:
				buttons.append(child)
				child.s_activation.connect(check_win.unbind(1))

func check_win() -> void:
	for button in buttons:
		if !button.activated:
			return
	Globals.record_level_finish(get_tree().current_scene.name)
	print("Level complete!")
	s_level_won.emit()

func _enter_tree() -> void:
	GameObject.GRID = self

func _ready() -> void:
	$Background.size = Vector2i(grid_width * tile_size, grid_height * tile_size)
	$Background.position = position
	Globals.record_level_start(get_tree().current_scene.scene_file_path.get_file().get_basename())
	load_grid()
	load_grid_objs()
	center_camera()

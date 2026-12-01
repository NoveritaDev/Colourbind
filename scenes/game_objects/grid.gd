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
@onready var box_move_sound: AudioStreamPlayer = $boxMoveSound
@export var camera_offset := Vector2.ZERO

signal s_box_moved
signal s_level_won
signal s_deadlock_changed(deadlocked: bool)

class Cell:
	var objs: Array[GameObject]
	var stop: bool

var grid : Array[Cell]
var buttons : Array[PushButton]
var pushables : Array[Pushable]
var moveManager : MoveManager
var safe_positions : Dictionary[GameObject.OBJ_COLOR, Dictionary]
var is_deadlocked : bool = false

func set_deadlocked(value: bool) -> void:
	if is_deadlocked == value:
		return
	is_deadlocked = value
	s_deadlock_changed.emit(is_deadlocked)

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
			if(box_move_sound != null):
				box_move_sound.play()	
			check_deadPos(obj)
	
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
			if child is Pushable:
				pushables.append(child)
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
	
##checks if position is a wall
func is_wall(pos: Vector2i) -> bool:
	var cell := get_at(pos)
	return cell == null || cell.stop

##Returns a dictionary Dictionary[GameObject.OBJ_COLOR, Dictionary[Vector2i, bool]]  key is colour and vaule is a dictionary of all non-deadlock spaces for a box of that colour
func compute_all_safe_squares(all_buttons: Array[PushButton]) -> Dictionary[GameObject.OBJ_COLOR, Dictionary]:
	var button_pos_by_color: Dictionary[GameObject.OBJ_COLOR, Array] = {} #key is colour, value is array of buttons positions of that colour
	var safe_squares_by_color: Dictionary[GameObject.OBJ_COLOR, Dictionary] = {} #key is colour, value is Dictionary[Vector2i, bool], if a position is in the dicionary, is safe
	
	#group button positions by their colour
	for button in all_buttons:
		#error check
		if button.color == GameObject.OBJ_COLOR.NONE:
			continue
			
		#add colour to dicitonary then the button position
		if not button_pos_by_color.has(button.color):
			var empty_positions: Array[Vector2i] = [] #using typed arrays godot yells at you if you dont do it this way
			button_pos_by_color[button.color] = empty_positions #add colour to dictionary
		button_pos_by_color[button.color].append(world_to_grid(button.position)) #add button position to array
	
	# run the BFS for each colour
	for colour in button_pos_by_color.keys():
		safe_squares_by_color[colour] = get_safe_squares_for_color(button_pos_by_color[colour])
		
	return safe_squares_by_color

##BFS, returns all safe positions for given colour. Helper for compute_all_safe_squares
func get_safe_squares_for_color(goals: Array[Vector2i]) -> Dictionary[Vector2i, bool]:
	var queue: Array[Vector2i] = []
	var visited: Dictionary[Vector2i, bool] = {}
	
	#populate queue with all goals
	for goal in goals:
		queue.append(goal)
		visited[goal] = true
	
	#Loop queue until every reachable square is in visited
	while queue.size() > 0:
		var current = queue.pop_front()
		
		#add all neigbours that can be "pulled" from
		for neighbor in get_pull_neighbors(current):
			if not visited.has(neighbor):
				visited[neighbor] = true #add to dicitonary 
				queue.append(neighbor)
	
	return visited

##all neighbours a box at a given position can be pulled from.
##helper function for get_safe_squares_for_color
func get_pull_neighbors(pos: Vector2i) -> Array[Vector2i]:
	var neighbors: Array[Vector2i] = [] #return value 
	var directions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT] #makes it easy to loop thorugh 
	
	for dir in directions:
		var box_dest = pos + dir # where the box will go
		var player_pos = pos + (dir * 2) # where the player will go (same direction but one more)
		
		# box and player need to be on valid titles
		if is_walkable(box_dest) and is_walkable(player_pos):
			neighbors.append(box_dest)
			
	return neighbors
	
func is_walkable(pos: Vector2i) -> bool:
	#are we inside playable area
	if pos.x < 0 || pos.x >= grid_width || pos.y < 0 || pos.y >= grid_height:
		return false
	
	#is it a wall
	if is_wall(pos) :
		return false
		
	return true

##is the box currently at a safe position
func is_box_safe(obj: Pushable) -> bool:
	var colour_safe: Dictionary = safe_positions.get(obj.color, {}) #if fail to get dicitonary uses blank {}
	return colour_safe.has(world_to_grid(obj.position))
	
##is this colour safe at this position
func is_colour_safe(pos: Vector2i, colour: GameObject.OBJ_COLOR) -> bool:
	var colour_safe: Dictionary = safe_positions.get(colour, {}) #if fail to get dicitonary uses blank {}
	return colour_safe.has(pos)
	
func get_box_at(pos: Vector2i) -> Pushable:
	var cell := get_at(pos)
	if cell == null:
		return null

	for obj in cell.objs:
		if obj is Pushable:
			return obj as Pushable

	return null
	
##Returns true if the box is sitting on a correct goal
func is_box_on_goal(obj: Pushable) -> bool:
	#cell at position
	var cell := get_at(world_to_grid(obj.position))
	
	if cell == null:
		return false
		
	for cell_object in cell.objs:
		#if the button is on a correct goal, return true
		if cell_object is PushButton and cell_object.color == obj.color:
			return true
			
	return false


##checks if the box is in a freeze deadlock
func is_box_in_freeze_deadlock(obj: Pushable) -> bool:
	if obj == null:
		return false
		
	#if box is on a button skip
	if is_box_on_goal(obj):
		return false
		
	var visited: Dictionary[Vector2i, bool] = {}
	return _is_box_frozen(obj, visited)


##find out if box is frozen recusively
func _is_box_frozen(obj: Pushable, visited: Dictionary[Vector2i, bool]) -> bool:
	var grid_pos := world_to_grid(obj.position)
	
	#stop recusion if we have allready visited the box
	if visited.has(grid_pos):
		return true
	
	#we have been here
	visited[grid_pos] = true
	
	#check if axis are blocked
	var horizontal_blocked := _is_axis_blocked(grid_pos, Vector2i.LEFT, Vector2i.RIGHT, obj.color, visited)
	var vertical_blocked := _is_axis_blocked(grid_pos, Vector2i.UP, Vector2i.DOWN, obj.color, visited)
	
	#erase us as we have our awsner
	visited.erase(grid_pos)
	
	return horizontal_blocked and vertical_blocked


##check if given axis is blocked
func _is_axis_blocked(pos: Vector2i, dir1: Vector2i, dir2: Vector2i, colour: GameObject.OBJ_COLOR, visited: Dictionary[Vector2i, bool]) -> bool:
	#for each direction
	var cell1 := pos + dir1
	var cell2 := pos + dir2

	#if either are a wall, the axis is blocked
	if is_wall(cell1) or is_wall(cell2):
		return true

	#if either cells in either direction are a simple deadlock, the its effectily blocked
	if (not is_colour_safe(cell1, colour)) and (not is_colour_safe(cell2, colour)):
		return true

	#if there is a box in either direction, check if they are blocked
	for cell in [cell1, cell2]:
		var neighbor_box := get_box_at(cell)
		if neighbor_box != null and _is_box_frozen(neighbor_box, visited):
			return true

	return false

	
func check_deadPos(obj: Pushable) -> bool:
	#Simple deadlock (box cant move due to walls)
	if(!is_box_safe(obj)):
		print("Simple deadlock detected")
		
		set_deadlocked(true)
		return true
	
	#Freeze deadlock (box is immobilized on both axes and not on a matching goal)
	if is_box_in_freeze_deadlock(obj):
		print("Freeze deadlock detected")
		
		set_deadlocked(true)
		return true
	
	#Corral deadlocks (Boxes sealing off nessisary path)
	
	return false
	
func check_all_box_deadPos() -> bool:
	for pushable in pushables:
		if(check_deadPos(pushable)):
			set_deadlocked(true)
			return true
	
	set_deadlocked(false)
	return false

func _enter_tree() -> void:
	GameObject.GRID = self

func _ready() -> void:
	$Background.size = Vector2i(grid_width * tile_size, grid_height * tile_size)
	$Background.position = position
	Globals.record_level_start(get_tree().current_scene.scene_file_path.get_file().get_basename())
	load_grid()
	load_grid_objs()
	safe_positions = compute_all_safe_squares(buttons)
	center_camera()

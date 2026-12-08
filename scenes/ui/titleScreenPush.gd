extends AnimatedSprite2D

@export var speed: float = 100.0
@export var walk_distance: float = 150.0

var direction: int = 1
var start_x: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_x = position.x
	$".".play("Push")
	scale.x = -abs(scale.x)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Move horizontally
	position.x += speed * direction * delta
	
	# Turn around when reaching the right or left limit
	if position.x >= start_x + walk_distance:
		direction = -1
		scale.x = abs(scale.x)
	elif position.x <= start_x - walk_distance:
		direction = 1
		scale.x = -abs(scale.x)

@tool
extends Sprite2D

@export var idle_texture: Texture2D:
	set(value):
		idle_texture = value
		texture = value

@export var talking_texture: Texture2D


func set_talking(is_talking: bool) -> void:
	texture = talking_texture if is_talking and talking_texture else idle_texture

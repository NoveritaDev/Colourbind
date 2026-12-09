extends Node

@export var icon_1: Texture2D
@export var icon_2: Texture2D
@export var icon_3: Texture2D
@export var icon_4: Texture2D

func _ready() -> void:
	var icons = [null, icon_1, icon_2, icon_3, icon_4]
	for icon in get_tree().current_scene.find_children("Icon", "Sprite2D", true, false):
		icon.texture = icons[icon.get_parent().color]

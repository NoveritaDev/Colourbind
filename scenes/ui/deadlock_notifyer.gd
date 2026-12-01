extends Node2D

@onready var deadlock_panel: CanvasItem = $CanvasLayer/PanelContainer

func _ready() -> void:
	deadlock_panel.visible = false

func _process(_delta: float) -> void:
	if GameObject.GRID != null:
		deadlock_panel.visible = GameObject.GRID.is_deadlocked

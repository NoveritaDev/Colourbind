extends Control

@export var color_toggle: CheckButton
@export var pattern_toggle: CheckButton
@export var icon_toggle: CheckButton
@export var glint_toggle: CheckButton

func _ready() -> void:
	var manager := get_tree().get_first_node_in_group("material_manager") as ComplexSceneMaterialManager
	if not manager:
		push_warning("No ComplexSceneMaterialManager found in scene.")
		return

	_bind_toggle(color_toggle, manager.set_enabled_accessible_colour)
	_bind_toggle(pattern_toggle, manager.set_enabled_pattern)
	_bind_toggle(icon_toggle, manager.set_enabled_icon)
	_bind_toggle(glint_toggle, manager.set_enabled_glint)

func _bind_toggle(button: CheckButton, target_method: Callable) -> void:
	if not button:
		return
	button.toggled.connect(target_method)
	target_method.call(button.button_pressed)

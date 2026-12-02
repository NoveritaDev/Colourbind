extends Control

@onready var sections_box: VBoxContainer = %Sections
@onready var prev_button: Button = $MarginContainer/HBoxContainer/Prev
@onready var next_button: Button = $MarginContainer/HBoxContainer/Next

const SECTIONS_PER_PAGE = 4 # should be 4 when each section has < col size

var page := 0

func _ready() -> void:
	prev_button.pressed.connect(func(): show_page(page - 1))
	next_button.pressed.connect(func(): show_page(page + 1))
	show_page(0)


func show_page(new_page: int) -> void:
	page = new_page
	for child in sections_box.get_children():
		sections_box.remove_child(child)
		child.queue_free()

	var first := page * SECTIONS_PER_PAGE
	for section in LevelManager.sections.slice(first, first + SECTIONS_PER_PAGE):
		var folder_box := VBoxContainer.new()
		sections_box.add_child(folder_box)

		var label := Label.new()
		label.text = section["name"]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_theme_font_size_override("font_size", 26)
		folder_box.add_child(label)

		var grid := GridContainer.new()
		grid.columns = 9 
		grid.add_theme_constant_override("h_separation", 32)
		grid.add_theme_constant_override("v_separation", 32)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		folder_box.add_child(grid)

		for n in section["indices"].size():
			var button := Button.new()
			button.text = str(n + 1)
			button.custom_minimum_size = Vector2(64, 64)
			button.pressed.connect(LevelManager.load_level.bind(section["indices"][n]))
			grid.add_child(button)

	update_buttons(prev_button, page > 0)
	update_buttons(next_button, first + SECTIONS_PER_PAGE < LevelManager.sections.size())


func update_buttons(button: Button, shown: bool) -> void:
	button.modulate.a = 1.0 if shown else 0.0
	button.disabled = not shown

extends Control

@onready var sections_box: VBoxContainer = %Sections

func _ready() -> void:
	for section in LevelManager.sections:
		var folder_box := VBoxContainer.new()
		sections_box.add_child(folder_box)

		var label := Label.new()
		label.text = section["name"]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.add_theme_font_size_override("font_size", 26)
		folder_box.add_child(label)

		var grid := GridContainer.new()
		grid.columns = 10
		grid.add_theme_constant_override("h_separation", 32)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		folder_box.add_child(grid)

		for n in section["indices"].size():
			var button := Button.new()
			button.text = str(n + 1)
			button.custom_minimum_size = Vector2(64, 64)
			button.pressed.connect(LevelManager.load_level.bind(section["indices"][n]))
			grid.add_child(button)

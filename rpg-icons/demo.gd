extends MarginContainer

var manifest: Dictionary
var categories := OptionButton.new()
var palette := OptionButton.new()
var grid := GridContainer.new()
var detail := Label.new()
var preview := TextureRect.new()
var selected := {}
var dark_back := ColorRect.new()
var list_buttons: Dictionary = {}


func _ready() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://manifest.json"))
	if not data is Dictionary:
		push_error("Cannot read manifest.json. Extract the entire archive before importing.")
		return
	manifest = data
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	add_child(layout)
	var heading := Label.new()
	heading.text = "VECTOR RPG ICONS  ·  %d designs" % manifest.icons.size()
	heading.add_theme_font_size_override("font_size", 25)
	layout.add_child(heading)
	var toolbar := HBoxContainer.new()
	layout.add_child(toolbar)
	for category: Dictionary in manifest.categories:
		categories.add_item(category.label)
	toolbar.add_child(categories)
	for name: String in manifest.palette:
		palette.add_item(name.capitalize())
		palette.set_item_metadata(palette.item_count - 1, name)
	toolbar.add_child(palette)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(content)
	var scroller := ScrollContainer.new()
	scroller.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(scroller)
	grid.columns = 7
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroller.add_child(grid)
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 255
	content.add_child(side)
	dark_back.custom_minimum_size = Vector2(255, 170)
	dark_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_child(dark_back)
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark_back.add_child(preview)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(detail)
	var note := Label.new()
	note.text = "Tab to an icon and press Enter to inspect its filename. Copy PNGs or SVG masters into your own project."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(note)

	categories.item_selected.connect(_show_category)
	palette.item_selected.connect(_change_palette)
	_show_category(0)


func _path(entry: Dictionary, size: String) -> String:
	return "res://" + entry.png[str(palette.get_selected_metadata())][size]


func _show_category(index: int) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	list_buttons.clear()
	var slug: String = manifest.categories[index].id
	for entry: Dictionary in manifest.icons:
		if entry.category != slug:
			continue
		var button := Button.new()
		button.custom_minimum_size = Vector2(66, 67)
		button.tooltip_text = entry.label
		button.expand_icon = true
		button.pressed.connect(_select.bind(entry))
		if str(palette.get_selected_metadata()) == "dark":
			var style := StyleBoxFlat.new()
			style.bg_color = Color("#f4f2e9")
			button.add_theme_stylebox_override("normal", style)
			var hover := style.duplicate() as StyleBoxFlat
			hover.bg_color = Color("#f5bf76")
			button.add_theme_stylebox_override("hover", hover)
			button.add_theme_stylebox_override("pressed", hover)
		button.icon = load(_path(entry, "64"))
		grid.add_child(button)
		list_buttons[entry.id] = button
		if grid.get_child_count() == 1:
			_select(entry)


func _change_palette(_index: int) -> void:
	var previous := selected
	_show_category(categories.selected)
	if not previous.is_empty():
		_select(previous)


func _select(entry: Dictionary) -> void:
	selected = entry
	var path := _path(entry, "128")
	preview.texture = load(path)
	dark_back.color = Color("#f4f2e9") if str(palette.get_selected_metadata()) == "dark" else Color("#1b2823")
	detail.text = "%s\n\n%s\n\n128 × 128 · centered anchor\n%s" % [entry.label, entry.id, path.trim_prefix("res://")]

extends Control
## The scene uses only the included Theme, text-free UI textures and built-in font.

const ITEMS := [
	["Field tonic", "heart", "Restore 24 health in this preview.", "CONSUMABLE"],
	["Wayfarer's blade", "sword", "A travel blade with a rare slot frame.", "RARE GEAR"],
	["Guard emblem", "shield", "A shield glyph for character sheets.", "EQUIPMENT"],
	["Folded map", "map", "A route map for the next chapter.", "QUEST ITEM"],
	["Silver coin", "coin", "Currency for a menu or shop HUD.", "CURRENCY"],
	["Trail pack", "backpack", "A simple equipment slot example.", "EQUIPMENT"],
	["Field journal", "quest", "A journal glyph for your quest log.", "QUEST ITEM"],
	["Manual save", "save", "An icon for your own save command.", "SYSTEM"]
]
const METER_NAMES := ["health", "mana", "stamina", "experience"]

var palettes: Array = []
var skin: Dictionary
var view: Control
var hp: ProgressBar
var use_button: Button
var rest_button: Button
var slot_buttons: Array[Button] = []
var meter_labels: Array[Label] = []
var inspector_icon: TextureRect
var inspector_name: Label
var inspector_detail: Label
var inspector_status: Label
var notice: Label
var local_options: CheckButton
var selected := 0
var health := 72.0
var style_index := 0

func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://themes/index.json"))
	assert(parsed is Array and not parsed.is_empty(), "The package must include a theme index.")
	palettes = parsed
	if palettes.size() > 1:
		style_index = 1
	switch_style(style_index)

func place(node: Control, container: Control, bounds: Rect2) -> Control:
	container.add_child(node)
	node.position = bounds.position
	node.size = bounds.size
	return node

func tint(field: String) -> Color:
	return Color(skin[field])

func make_layer(container: Control, bounds: Rect2, color: Color) -> ColorRect:
	var layer := ColorRect.new()
	layer.color = color
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(layer, container, bounds)
	return layer

func asset(id: String, fixed := false) -> Texture2D:
	var folder := "fixed" if fixed else "nine_slice"
	var key: String = skin["slug"]
	var path := "res://art/%s/png/1x/%s/sh_%s_%s@1x.png" % [key, folder, key, id]
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

func box(id: String, margin: float) -> StyleBoxTexture:
	var styled := StyleBoxTexture.new()
	styled.texture = asset(id)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		styled.set_texture_margin(side, margin)
		styled.set_content_margin(side, 0)
	return styled

func panel(id: String, bounds: Rect2, host: Control) -> Panel:
	var node := Panel.new()
	node.add_theme_stylebox_override("panel", box(id, 17))
	place(node, host, bounds)
	return node

func label(text_value: String, pixels: int, bounds: Rect2, host: Control, paint: Color) -> Label:
	var node := Label.new()
	node.text = text_value
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_color_override("font_color", paint)
	node.add_theme_font_size_override("font_size", pixels)
	place(node, host, bounds)
	return node

func glyph(id: String, bounds: Rect2, host: Control) -> TextureRect:
	var node := TextureRect.new()
	node.texture = asset("icon-" + id, true)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	place(node, host, bounds)
	return node

func action(text_value: String, bounds: Rect2, host: Control, kind: StringName = &"Button") -> Button:
	var button := Button.new()
	button.text = text_value
	button.theme_type_variation = kind
	place(button, host, bounds)
	return button

func make_header() -> void:
	var banner := panel("title-bar", Rect2(54, 38, 1172, 112), view)
	label("SMALL HOURS   /   UI WORKSHOP", 13, Rect2(35, 16, 400, 22), banner, tint("accent"))
	label("Wayfarer's Camp", 38, Rect2(34, 38, 540, 54), banner, tint("text"))
	var selector := OptionButton.new()
	selector.tooltip_text = "Swap a native Godot Theme resource"
	for p in palettes:
		selector.add_item(p["name"])
	selector.select(style_index)
	selector.item_selected.connect(switch_style)
	place(selector, banner, Rect2(846, 36, 286, 43))
	label("GODOT 4.6 • LIVE CONTROL DEMO", 13, Rect2(54, 158, 530, 26), view, tint("accent").lightened(.32))

func make_status() -> void:
	var host := panel("main-panel", Rect2(54, 197, 294, 534), view)
	label("Status", 25, Rect2(24, 19, 238, 38), host, tint("text"))
	label("Mira · Trail warden", 17, Rect2(24, 64, 244, 27), host, tint("quiet"))
	var badge := panel("title-bar", Rect2(24, 105, 246, 63), host)
	glyph("shield", Rect2(12, 10, 40, 40), badge)
	label("Level 08", 18, Rect2(65, 6, 139, 28), badge, tint("text"))
	label("Alder Crossing", 14, Rect2(65, 34, 165, 22), badge, tint("quiet"))
	meter_labels.clear()
	for i in METER_NAMES.size():
		var id: String = METER_NAMES[i]
		var y := 191 + i * 71
		label(id.capitalize(), 16, Rect2(24, y, 130, 23), host, tint("text"))
		var number := label("", 14, Rect2(153, y, 117, 23), host, tint("quiet"))
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		meter_labels.append(number)
		var meter := ProgressBar.new()
		meter.show_percentage = false
		meter.add_theme_stylebox_override("background", box(id + "-track", 7))
		meter.add_theme_stylebox_override("fill", box(id + "-fill", 7))
		meter.value = health if i == 0 else [0, 54, 85, 42][i]
		number.text = "%d / 100" % meter.value
		place(meter, host, Rect2(24, y + 29, 246, 17))
		if i == 0:
			hp = meter
	label("Meters use separate track and fill.", 13, Rect2(24, 490, 246, 25), host, tint("quiet"))

func make_inventory() -> void:
	var host := panel("inventory-panel", Rect2(372, 197, 522, 534), view)
	label("Inventory", 25, Rect2(24, 19, 242, 40), host, tint("text"))
	glyph("backpack", Rect2(459, 21, 34, 34), host)
	label("Select a slot to inspect an item.", 16, Rect2(24, 66, 471, 27), host, tint("quiet"))
	slot_buttons.clear()
	for i in ITEMS.size():
		var item: Array = ITEMS[i]
		var slot := action("", Rect2(24 + (i % 4) * 119, 116 + (i / 4) * 100, 108, 87), host, &"KitIcon")
		slot.tooltip_text = item[0]
		slot.pressed.connect(select_item.bind(i))
		glyph(item[1], Rect2(33, 9, 42, 42), slot)
		var name := label(item[0], 13, Rect2(4, 52, 100, 27), slot, tint("text"))
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		slot_buttons.append(slot)
	var dialogue := panel("dialogue-box", Rect2(24, 345, 474, 161), host)
	glyph("quest", Rect2(21, 18, 32, 32), dialogue)
	label("The old ferry", 19, Rect2(66, 15, 360, 35), dialogue, tint("text"))
	var caption := label("Bring a tonic to the ferry keeper. The trail is quiet tonight.", 16, Rect2(23, 62, 420, 65), dialogue, tint("text"))
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label("DIALOGUE FRAME / LIVE TEXT", 12, Rect2(23, 126, 394, 21), dialogue, tint("quiet"))

func make_inspector() -> void:
	var host := panel("main-panel", Rect2(918, 197, 308, 534), view)
	label("Item details", 25, Rect2(24, 19, 242, 38), host, tint("text"))
	var framed := panel("title-bar", Rect2(24, 72, 260, 98), host)
	inspector_icon = glyph("heart", Rect2(22, 21, 54, 54), framed)
	inspector_name = label("", 17, Rect2(90, 17, 151, 31), framed, tint("text"))
	inspector_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	inspector_status = label("", 13, Rect2(90, 50, 157, 26), framed, tint("quiet"))
	inspector_detail = label("", 16, Rect2(24, 177, 260, 72), host, tint("text"))
	inspector_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	use_button = action("Use field tonic", Rect2(24, 251, 260, 45), host)
	use_button.pressed.connect(apply_item)
	rest_button = action("Rest at camp", Rect2(24, 306, 260, 45), host, &"KitSecondary")
	rest_button.pressed.connect(rest_at_camp)
	local_options = CheckButton.new()
	local_options.text = "Quiet mode"
	local_options.tooltip_text = "Preview a themed toggle"
	local_options.toggled.connect(func(enabled: bool) -> void:
		notice.text = "Quiet mode on." if enabled else "Quiet mode off.")
	place(local_options, host, Rect2(24, 372, 260, 40))
	var slider := HSlider.new()
	slider.value = 66
	slider.tooltip_text = "Preview a themed slider"
	slider.value_changed.connect(func(value: float) -> void: notice.text = "Preview volume  %d%%" % value)
	place(slider, host, Rect2(24, 433, 260, 29))
	notice = label("Preview session ready.", 14, Rect2(24, 476, 261, 25), host, tint("quiet"))

func switch_style(index: int) -> void:
	if index < 0 or index >= palettes.size():
		return
	style_index = index
	skin = palettes[index]
	if is_instance_valid(view):
		remove_child(view)
		view.queue_free()
	view = Control.new()
	place(view, self, Rect2(0, 0, 1280, 800))
	view.theme = load("res://" + str(skin["resource"])) as Theme
	make_layer(view, Rect2(0, 0, 1280, 800), tint("backdrop"))
	for x in range(24, 1280, 24):
		for y in range(22, 800, 24):
			make_layer(view, Rect2(x, y, 2, 2), Color(tint("edge"), 0.15))
	make_header()
	make_status()
	make_inventory()
	make_inspector()
	label("TEXTURE SKIN STUDIO", 13, Rect2(54, 749, 500, 26), view, tint("accent").lightened(.35))
	var mode := "6 native themes" if palettes.size() == 6 else "Free Dark Slate Gold starter"
	var footer := label(mode + "   /   PNG + SVG", 14, Rect2(696, 748, 530, 26), view, tint("accent").lightened(.35))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	select_item(selected)

func select_item(index: int) -> void:
	if index < 0 or index >= ITEMS.size():
		return
	selected = index
	for i in slot_buttons.size():
		var base := "slot-selected" if i == index else ("slot-rare" if i == 1 else "slot-normal")
		var slot := slot_buttons[i]
		slot.add_theme_stylebox_override("normal", box(base, 11))
		slot.add_theme_stylebox_override("hover", box("slot-selected", 11))
		slot.add_theme_stylebox_override("pressed", box("slot-selected", 11))
	var item: Array = ITEMS[index]
	inspector_name.text = item[0]
	inspector_icon.texture = asset("icon-" + item[1], true)
	inspector_detail.text = item[2]
	inspector_status.text = item[3]
	use_button.text = "Use field tonic" if index == 0 else "Use field tonic · select first"
	use_button.disabled = index != 0
	notice.text = "Selected  " + str(item[0])

func apply_item() -> void:
	if selected != 0:
		return
	change_health(minf(100, health + 24))
	notice.text = "Tonic used. Health restored."

func rest_at_camp() -> void:
	change_health(45.0)
	notice.text = "Health reset for the demo."

func change_health(next: float) -> void:
	health = next
	meter_labels[0].text = "%d / 100" % health
	create_tween().tween_property(hp, "value", health, 0.28)

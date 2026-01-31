@tool
extends Node3D
class_name Note3D

const CATEGORY_SETTING := "godot_scene_notes/categories"

@export var title: String = "":
	set(value):
		title = value
		if Engine.is_editor_hint():
			update_configuration_warnings()
			_update_label()
@export var font_size: int = 200:
	set(value):
		font_size = value
		if Engine.is_editor_hint():
			_update_label()
@export_multiline var description: String = ""

var category: String = "General":
	set(value):
		category = value
		_update_indicator(value)
@export_multiline var comments: Array[String] = []

var label: Label3D
var indicator: Sprite3D

func _ready():
	if not Engine.is_editor_hint():
		queue_free()
		return

	add_to_group("scene_note")

	notify_property_list_changed()

	label = get_node_or_null("Label3D")
	if label == null:
		_create_label()

	indicator = get_node_or_null("Indicator")
	if indicator == null:
		_create_indicator()

	_update_label()
	_validate_category()
	update_configuration_warnings()

func _create_label():
	label = Label3D.new()
	label.name = "Label3D"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	#label.modulate = Color(1, 0.9, 0.4)
	#label.no_depth_test = true
	#label.render_priority = 1
	add_child(label)

func _update_label():
	if not label:
		return

	label.text = title
	label.font_size = font_size

func _create_indicator():
	indicator = Sprite3D.new()
	indicator.name = "Indicator"
	indicator.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	indicator.no_depth_test = true
	indicator.position.y = 1.2
	indicator.pixel_size = clamp(indicator.pixel_size, 0.005, 0.02)
	_update_indicator(category)
	add_child(indicator)

func _update_indicator(value):
	if indicator == null:
		return

	if value == "TODO":
		indicator.texture = preload("res://addons/godot_scene_notes/nodes/icons/note_todo.png")
		return
	if value == "Bug":
		indicator.texture = preload("res://addons/godot_scene_notes/nodes/icons/note_bug.png")
		return
	if value == "Idea":
		indicator.texture = preload("res://addons/godot_scene_notes/nodes/icons/note_idea.png")
		return

	indicator.texture = preload("res://addons/godot_scene_notes/nodes/icons/note_general.png")

func _validate_category():
	var categories: Array = ProjectSettings.get_setting(CATEGORY_SETTING, [])
	if categories.is_empty():
		return

	if category not in categories:
		category = categories[0]

func _get_property_list():
	var properties := []

	var categories: Array = ProjectSettings.get_setting(CATEGORY_SETTING)

	properties.append({
		"name": "category",
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_ENUM,
		"hint_string": ",".join(categories),
		"usage": PROPERTY_USAGE_DEFAULT
	})

	return properties

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()

	if title.is_empty():
		warnings.append("Title is empty")

	var categories: Array = ProjectSettings.get_setting(CATEGORY_SETTING, [])
	if category not in categories:
		warnings.append("Invalid category")

	return warnings

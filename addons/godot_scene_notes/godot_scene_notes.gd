@tool
extends EditorPlugin

const CATEGORY_SETTING := "godot_scene_notes/categories"
const DEFAULT_CATEGORIES: Array[String] = ["General", "TODO", "Bug", "Idea"]

const NOTE_3D_NAME: String = "Note3D"
const NOTE_3D_NODE = preload("res://addons/godot_scene_notes/nodes/note_3d.gd")
const NOTE_3D_ICON = preload("res://addons/godot_scene_notes/nodes/icons/note-icon.svg")

var control = preload("res://addons/godot_scene_notes/controls/control.tscn").instantiate()

func _enter_tree() -> void:
	_build_categories()
	_add_nodes()

	#add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_UR, control)

func _exit_tree() -> void:
	remove_custom_type(NOTE_3D_NAME)
	#remove_control_from_docks(control)

func _build_categories():
	if not ProjectSettings.has_setting(CATEGORY_SETTING):
		ProjectSettings.set_setting(
			CATEGORY_SETTING,
			DEFAULT_CATEGORIES
		)

	ProjectSettings.set_initial_value(
		CATEGORY_SETTING,
		DEFAULT_CATEGORIES
	)
	ProjectSettings.add_property_info({
		"name": CATEGORY_SETTING,
		"type": TYPE_ARRAY,
		"hint": PROPERTY_HINT_NONE,
		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_EDITOR
	})

	ProjectSettings.save()

func _add_nodes():
	add_custom_type(
		NOTE_3D_NAME,
		"Node3D",
		NOTE_3D_NODE,
		NOTE_3D_ICON
	)

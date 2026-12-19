@tool
class_name NodeOverrideInspector
extends EditorInspectorPlugin

var undo_redo : EditorUndoRedoManager

### --- Events --- ###

func _on_fix_button_pressed(node_override : NodeOverride) -> void:
	var dialog : NodeOverrideFixDialog = NodeOverrideFixDialog.new()
	EditorInterface.get_base_control().add_child(dialog)
	dialog.setup(node_override, undo_redo)
	dialog.popup_centered(Vector2i(600, 400))

func _on_add_animation_override_pressed(node_override : NodeOverride) -> void:
	var dialog : NodeOverrideAnimationDialog = NodeOverrideAnimationDialog.new()
	EditorInterface.get_base_control().add_child(dialog)
	dialog.setup(node_override, undo_redo)
	dialog.popup_centered(Vector2i(500, 150))

### --- Public --- ###

func _can_handle(object : Object) -> bool:
	return object is NodeOverride

func _parse_begin(object : Object) -> void:
	var node_override : NodeOverride = object
	var add_button : Button = Button.new()
	add_button.text = "Add animation override"
	add_button.disabled = node_override.data == null
	add_button.pressed.connect(_on_add_animation_override_pressed.bind(node_override))
	add_custom_control(add_button)
	var broken : int = node_override.get_broken_tracks().size()
	if broken == 0:
		return
	var fix_button : Button = Button.new()
	var editor_theme : Theme = EditorInterface.get_editor_theme()
	fix_button.text = "Fix broken tracks (%d)" % broken
	fix_button.icon = editor_theme.get_icon(&"NodeWarning", &"EditorIcons")
	fix_button.modulate = editor_theme.get_color(&"warning_color", &"Editor")
	fix_button.pressed.connect(_on_fix_button_pressed.bind(node_override))
	add_custom_control(fix_button)

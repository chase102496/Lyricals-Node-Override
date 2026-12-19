@tool
extends EditorPlugin

var _inspector : NodeOverrideInspector

func _enter_tree() -> void:
	_inspector = NodeOverrideInspector.new()
	_inspector.undo_redo = get_undo_redo()
	add_inspector_plugin(_inspector)

func _exit_tree() -> void:
	remove_inspector_plugin(_inspector)

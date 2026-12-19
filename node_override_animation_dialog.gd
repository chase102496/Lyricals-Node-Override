@tool
class_name NodeOverrideAnimationDialog
extends ConfirmationDialog

## Picks an AnimationPlayer under the override's root and one of its animations,
## then copies that animation into the override library for editing.

var _node_override : NodeOverride
var _undo_redo : EditorUndoRedoManager
var _players : Array[AnimationPlayer] = []
var _player_picker : OptionButton
var _animation_picker : OptionButton

### --- Events --- ###

func _on_player_selected(_index : int) -> void:
	_populate_animations()
	_refresh_ok_button()

func _on_confirmed() -> void:
	var player : AnimationPlayer = _players[_player_picker.selected]
	var source : Animation = player.get_animation_library("").get_animation(StringName(_get_animation_text()))
	var copy : Animation = source.duplicate()
	# the copy is authored relative to our root, and converted back to the player's at runtime
	var root : Node = _node_override.get_node(_node_override.root_node)
	var player_root : Node = player.get_node_or_null(player.root_node)
	if player_root:
		for i : int in copy.get_track_count():
			var path : NodePath = copy.track_get_path(i)
			var node : Node = player_root.get_node_or_null(NodePath(path.get_concatenated_names()))
			if node == null:
				continue
			var subnames : String = path.get_concatenated_subnames()
			var node_part : String = str(root.get_path_to(node))
			copy.track_set_path(i, NodePath(node_part if subnames.is_empty() else node_part + ":" + subnames))
	var library : AnimationLibrary = _node_override.data.override_library
	var override_name : String = _get_override_name()
	_undo_redo.create_action("Add animation override", UndoRedo.MERGE_DISABLE, _node_override)
	_undo_redo.add_do_method(library, "add_animation", override_name, copy)
	_undo_redo.add_undo_method(library, "remove_animation", override_name)
	_undo_redo.commit_action()
	queue_free()

### --- Private --- ###

func _get_animation_text() -> String:
	return _animation_picker.get_item_text(_animation_picker.selected)

func _get_override_name() -> String:
	var root : Node = _node_override.get_node(_node_override.root_node)
	return NodeOverrideResource.make_override_name(root.get_path_to(_players[_player_picker.selected]), _get_animation_text())

func _populate_animations() -> void:
	_animation_picker.clear()
	if _player_picker.selected < 0:
		return
	var player : AnimationPlayer = _players[_player_picker.selected]
	if !player.has_animation_library(""):
		return
	for each : StringName in player.get_animation_library("").get_animation_list():
		_animation_picker.add_item(each)

func _is_valid() -> bool:
	if _player_picker.selected < 0 or _animation_picker.selected < 0:
		return false
	return !_node_override.data.override_library.has_animation(_get_override_name())

func _refresh_ok_button() -> void:
	get_ok_button().disabled = !_is_valid()

### --- Public --- ###

func setup(node_override : NodeOverride, undo_redo : EditorUndoRedoManager) -> void:
	_node_override = node_override
	_undo_redo = undo_redo
	title = "Add animation override"
	var root : Node = node_override.get_node(node_override.root_node)
	for node : Node in root.find_children("*", "AnimationPlayer", true, false):
		if node is not NodeOverride:
			_players.append(node as AnimationPlayer)
	var editor_theme : Theme = EditorInterface.get_editor_theme()
	var box : VBoxContainer = VBoxContainer.new()
	_player_picker = OptionButton.new()
	for player : AnimationPlayer in _players:
		_player_picker.add_icon_item(editor_theme.get_icon(&"AnimationPlayer", &"EditorIcons"), str(root.get_path_to(player)))
	_player_picker.selected = 0 if !_players.is_empty() else -1
	_player_picker.item_selected.connect(_on_player_selected)
	_animation_picker = OptionButton.new()
	_animation_picker.item_selected.connect(_refresh_ok_button.unbind(1))
	box.add_child(_player_picker)
	box.add_child(_animation_picker)
	add_child(box)
	confirmed.connect(_on_confirmed)
	canceled.connect(queue_free)
	_populate_animations()
	_refresh_ok_button()

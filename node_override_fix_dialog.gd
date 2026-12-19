@tool
class_name NodeOverrideFixDialog
extends AcceptDialog

## Lists broken tracks in a NodeOverride, grouped by node, so each node is reassigned once.

const animation_name : StringName = &"edited_properties"
const suggestion_threshold : float = 0.6

var _modifier : NodeOverride
var _undo_redo : EditorUndoRedoManager
var _list : VBoxContainer
var _candidates : Array[Node] = []

### --- Events --- ###

func _on_fix_suggested_pressed() -> void:
	var groups : Dictionary = _get_groups()
	for node_part : String in groups:
		var suggestion : Node = _find_suggestion(node_part)
		if suggestion:
			_apply(groups[node_part], suggestion)
	_rebuild()

func _on_picker_item_selected(index : int, node_part : String) -> void:
	_apply(_get_groups()[node_part], _candidates[index])
	_rebuild()

### --- Private --- ###

func _get_root() -> Node:
	return _modifier.get_node_or_null(_modifier.root_node)

## Broken track indices keyed by the node part of their path
func _get_groups() -> Dictionary:
	var groups : Dictionary = {}
	var anim : Animation = _modifier.get_animation(animation_name)
	for i : int in _modifier.get_broken_tracks():
		var key : String = anim.track_get_path(i).get_concatenated_names()
		if !groups.has(key):
			groups[key] = []
		groups[key].append(i)
	return groups

func _get_properties_text(tracks : Array) -> String:
	var anim : Animation = _modifier.get_animation(animation_name)
	var names : PackedStringArray = []
	for i : int in tracks:
		names.append(str(anim.track_get_path(i).get_concatenated_subnames()))
	return ", ".join(names)

func _get_icon(node : Node) -> Texture2D:
	var editor_theme : Theme = EditorInterface.get_editor_theme()
	var node_class : StringName = node.get_class()
	return editor_theme.get_icon(node_class if editor_theme.has_icon(node_class, "EditorIcons") else &"Node", "EditorIcons")

## Best fuzzy name match among the dropdown candidates. Null if none is close enough.
func _find_suggestion(node_part : String) -> Node:
	var path : NodePath = NodePath(node_part)
	if path.get_name_count() == 0:
		return null
	var old_name : String = String(path.get_name(path.get_name_count() - 1)).to_lower()
	var best : Node = null
	var best_score : float = suggestion_threshold
	for candidate : Node in _candidates:
		if candidate == _get_root():
			continue
		var score : float = old_name.similarity(String(candidate.name).to_lower())
		if score > best_score:
			best = candidate
			best_score = score
	return best

func _apply(tracks : Array, target : Node) -> void:
	var anim : Animation = _modifier.get_animation(animation_name)
	var new_node_part : String = str(_get_root().get_path_to(target))
	_undo_redo.create_action("Fix NodeOverride tracks", UndoRedo.MERGE_DISABLE, _modifier)
	for i : int in tracks:
		var old_path : NodePath = anim.track_get_path(i)
		var subnames : String = old_path.get_concatenated_subnames()
		var new_path : NodePath = NodePath(new_node_part if subnames.is_empty() else new_node_part + ":" + subnames)
		_undo_redo.add_do_method(anim, "track_set_path", i, new_path)
		_undo_redo.add_undo_method(anim, "track_set_path", i, old_path)
	_undo_redo.commit_action()

func _rebuild() -> void:
	for child : Node in _list.get_children():
		child.queue_free()
	var groups : Dictionary = _get_groups()
	if groups.is_empty():
		var done_label : Label = Label.new()
		done_label.text = "All tracks resolve."
		_list.add_child(done_label)
		return
	var root : Node = _get_root()
	var editor_theme : Theme = EditorInterface.get_editor_theme()
	_candidates = [root]
	# owned = false so nodes inside a non-editable instance are included
	for node : Node in root.find_children("*", "", true, false):
		if node != _modifier:
			_candidates.append(node)
	for node_part : String in groups:
		var suggestion : Node = _find_suggestion(node_part)
		var row : HBoxContainer = HBoxContainer.new()
		var icon : TextureRect = TextureRect.new()
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.texture = _get_icon(suggestion) if suggestion else editor_theme.get_icon(&"NodeWarning", &"EditorIcons")
		var info : VBoxContainer = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var path_label : Label = Label.new()
		path_label.text = node_part
		var property_label : Label = Label.new()
		property_label.text = _get_properties_text(groups[node_part])
		property_label.modulate = Color(1, 1, 1, 0.6)
		info.add_child(path_label)
		info.add_child(property_label)
		var picker : OptionButton = OptionButton.new()
		picker.fit_to_longest_item = false
		picker.custom_minimum_size.x = 220
		for candidate : Node in _candidates:
			picker.add_icon_item(_get_icon(candidate), str(root.get_path_to(candidate)))
		picker.selected = _candidates.find(suggestion) if suggestion else -1
		picker.item_selected.connect(_on_picker_item_selected.bind(node_part))
		row.add_child(icon)
		row.add_child(info)
		row.add_child(picker)
		_list.add_child(row)

### --- Public --- ###

func setup(modifier : NodeOverride, undo_redo : EditorUndoRedoManager) -> void:
	_modifier = modifier
	_undo_redo = undo_redo
	title = "Fix broken tracks"
	ok_button_text = "Done"
	var box : VBoxContainer = VBoxContainer.new()
	var fix_all : Button = Button.new()
	fix_all.text = "Fix all suggested"
	fix_all.pressed.connect(_on_fix_suggested_pressed)
	_list = VBoxContainer.new()
	box.add_child(fix_all)
	box.add_child(_list)
	add_child(box)
	confirmed.connect(queue_free)
	close_requested.connect(queue_free)
	_rebuild()

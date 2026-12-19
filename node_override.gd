@icon("res://addons/node_override/icon_node_override.svg")
@tool
class_name NodeOverride
extends AnimationPlayer

enum ApplyTiming {
	TREE_ENTERED,
	READY,
	## Waits for the chosen signal, once
	SIGNAL
}

enum SignalSource {
	NODE,
	AUTOLOAD
}

## Applies a NodeOverrideResource to the nodes under root_node.
@export var apply_timing : ApplyTiming = ApplyTiming.READY:
	set(value):
		apply_timing = value
		notify_property_list_changed()
		update_configuration_warnings()
## For ApplyTiming.SIGNAL. AUTOLOAD picks a registered autoload, NODE picks any node.
@export var signal_source : SignalSource = SignalSource.AUTOLOAD:
	set(value):
		signal_source = value
		notify_property_list_changed()
		_rebuild_signal_list()
		update_configuration_warnings()
@export var signal_autoload : String:
	set(value):
		signal_autoload = value
		_rebuild_signal_list()
		update_configuration_warnings()
## Relative to this node
@export var signal_node_path : NodePath:
	set(value):
		signal_node_path = value
		_rebuild_signal_list()
		update_configuration_warnings()
@export var signal_name : String:
	set(value):
		signal_name = value
		update_configuration_warnings()

## The data of the entire apply.
@export var data : NodeOverrideResource:
	set(value):
		data = value
		if is_inside_tree():
			_build_library()
			_update()
			update_configuration_warnings()

var _applied_on_enter : bool = false
var _signal_options : PackedStringArray = []

### --- Events --- ###

func _enter_tree() -> void:
	_build_library()
	_update()
	# _ready runs after tree_entered, so a signal connected there would never fire on first load
	if !Engine.is_editor_hint() and !_applied_on_enter and data and apply_timing == ApplyTiming.TREE_ENTERED:
		_applied_on_enter = true
		assert(_validate())
		_apply()

func _notification(what : int) -> void:
	match what:
		NOTIFICATION_EDITOR_PRE_SAVE:
			if data:
				for each : NodeOverrideInsertResource in data.inserts:
					if each:
						each.capture(self)
		NOTIFICATION_EDITOR_POST_SAVE:
			_update()

func _ready() -> void:
	if !_applied_on_enter:
		assert(_validate())
	if data == null:
		return
	if data.animation:
		data.animation.resource_local_to_scene = true
	if Engine.is_editor_hint():
		_apply()
	else:
		match apply_timing:
			ApplyTiming.TREE_ENTERED:
				pass # already applied in _enter_tree
			ApplyTiming.READY:
				_apply()
			ApplyTiming.SIGNAL:
				_connect_apply_signal()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings : PackedStringArray = []
	if apply_timing == ApplyTiming.SIGNAL and (get_signal_source_path().is_empty() or signal_name.is_empty()):
		warnings.append("Apply timing is Signal, but the signal source or signal name is empty.")
	if data == null:
		warnings.append("No NodeOverrideResource assigned.")
		return warnings
	var broken : int = get_broken_tracks().size()
	if broken > 0:
		warnings.append("%d track(s) point at missing nodes. Select this node and use 'Fix broken tracks' in the inspector." % broken)
	for each : String in data.get_broken_overrides(get_node_or_null(root_node)):
		warnings.append("Animation override '%s' points at a missing AnimationPlayer." % each)
	for each : NodeOverrideInsertResource in data.inserts:
		if each and !each.is_valid(self):
			warnings.append("Insert '%s' is missing its child or its target." % each.child_path)
	return warnings

func _on_insert_changed(insert : NodeOverrideInsertResource) -> void:
	insert.preview(self)
	update_configuration_warnings()

## Shows only the signal fields that apply (hidden ones keep their values),
## and turns the autoload and signal name fields into dropdowns when options exist.
func _validate_property(property : Dictionary) -> void:
	if not property.name in ["signal_source", "signal_autoload", "signal_node_path", "signal_name"]:
		return
	var shown : bool = apply_timing == ApplyTiming.SIGNAL
	if property.name == "signal_autoload":
		shown = shown and signal_source == SignalSource.AUTOLOAD
	elif property.name == "signal_node_path":
		shown = shown and signal_source == SignalSource.NODE
	if !shown:
		property.usage = PROPERTY_USAGE_STORAGE
	elif property.name == "signal_autoload":
		var autoloads : PackedStringArray = get_autoload_names()
		if !autoloads.is_empty():
			property.hint = PROPERTY_HINT_ENUM
			property.hint_string = ",".join(autoloads)
	elif property.name == "signal_name" and !_signal_options.is_empty():
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(_signal_options)

### --- Private --- ###

## Editor: lists the signals of the signal source for the dropdown.
## Autoloads aren't in the editor tree, so they're read from the project settings instead.
func _rebuild_signal_list() -> void:
	if !Engine.is_editor_hint() or !is_inside_tree():
		return
	_signal_options.clear()
	for each : Dictionary in _get_source_signals():
		_signal_options.append(each.name)
	_signal_options.sort()
	notify_property_list_changed()

func _get_source_signals() -> Array:
	var source_path : NodePath = get_signal_source_path()
	if source_path.is_empty():
		return []
	var source : Node = get_node_or_null(source_path)
	if source:
		return source.get_signal_list()
	var path_text : String = str(source_path)
	if !path_text.begins_with("/root/"):
		return []
	var setting : String = "autoload/" + path_text.trim_prefix("/root/")
	if !ProjectSettings.has_setting(setting):
		return []
	var loaded : Resource = load(str(ProjectSettings.get_setting(setting)).trim_prefix("*"))
	if loaded is Script:
		return loaded.get_script_signal_list()
	if loaded is PackedScene:
		var instance : Node = loaded.instantiate()
		var result : Array = instance.get_signal_list()
		instance.free()
		return result
	return []

## The AnimationPlayer needs libraries, so wrap the resource's animations in them
func _build_library() -> void:
	for library_name : StringName in [&"", NodeOverrideResource.override_library_name]:
		if has_animation_library(library_name):
			remove_animation_library(library_name)
	if data == null:
		return
	var library : AnimationLibrary = AnimationLibrary.new()
	if data.animation:
		library.add_animation(NodeOverrideResource.animation_name, data.animation)
	add_animation_library("", library)
	if data.override_library:
		add_animation_library(NodeOverrideResource.override_library_name, data.override_library)

## Applies once when the configured signal fires. The signal's arguments are dropped.
func _connect_apply_signal() -> void:
	var source_path : NodePath = get_signal_source_path()
	var source : Node = get_node_or_null(source_path)
	if source == null or !source.has_signal(signal_name):
		push_error("node_override '%s': signal '%s' not found on '%s'." % [name, signal_name, source_path])
		return
	var arg_count : int = 0
	for each : Dictionary in source.get_signal_list():
		if each.name == signal_name:
			arg_count = each.args.size()
			break
	# unbind() needs at least 1 argument, so a signal with none connects directly
	var callback : Callable = _apply.unbind(arg_count) if arg_count > 0 else _apply
	source.connect(signal_name, callback, CONNECT_ONE_SHOT)

func _validate() -> bool:
	if data == null:
		push_error("node_override '%s': no NodeOverrideResource assigned." % name)
		return false
	var valid : bool = true
	for i : int in get_broken_tracks():
		push_error("node_override '%s': track %d points at missing node '%s'." % [name, i, data.animation.track_get_path(i)])
		valid = false
	for i : int in data.node_references.size():
		var reference : NodeOverrideReferenceResource = data.node_references[i]
		if reference == null:
			continue
		for path : NodePath in [reference.internal_node_path, reference.replacement_node_path]:
			if not path.is_empty() and not has_node(path):
				push_error("node_override '%s': reference %d has missing path '%s'." % [name, i, path])
				valid = false
	for i : int in data.inserts.size():
		if data.inserts[i] and !data.inserts[i].is_valid(self):
			push_error("node_override '%s': insert %d is missing its child or its target." % [name, i])
			valid = false
	return valid

func _update() -> void:
	if !Engine.is_editor_hint():
		return
	_rebuild_signal_list()
	if data == null:
		return
	if has_animation("RESET"):
		get_animation_library("").remove_animation("RESET")
	for each : NodeOverrideReferenceResource in data.node_references:
		if each:
			each.rebuild_property_list(self)
	for each : NodeOverrideInsertResource in data.inserts:
		if each == null:
			continue
		var callback : Callable = _on_insert_changed.bind(each)
		if !each.node_insert_changed.is_connected(callback):
			each.node_insert_changed.connect(callback)
	update_configuration_warnings()

func _apply() -> void:
	if data == null or !active:
		return
	set_current_animation(NodeOverrideResource.animation_name)
	seek(0, true)
	for each : NodeOverrideReferenceResource in data.node_references:
		if each:
			each.apply(self)
	# inserts go first, so animation overrides can follow moved children to their new spot
	_apply_animation_overrides(_apply_inserts())

## Editor keeps the children where they are and only previews their position,
## so they stay editable. The game moves them for real.
## Returns each moved child, keyed by its path under root before the move.
func _apply_inserts() -> Dictionary:
	var moved : Dictionary = {}
	var root : Node = get_node_or_null(root_node)
	for each : NodeOverrideInsertResource in data.inserts:
		if each == null:
			continue
		if Engine.is_editor_hint():
			each.preview(self)
			continue
		var child : Node3D = each.get_child_node(self)
		if child and root:
			moved[str(root.get_path_to(child))] = child
		each.apply(self)
	return moved

## Copies each override into its target AnimationPlayer. Runtime only, since the
## targets sit inside the instance and shouldn't be edited in the editor.
## moved is the result of _apply_inserts, so tracks on moved children get their new path.
func _apply_animation_overrides(moved : Dictionary) -> void:
	if Engine.is_editor_hint():
		return
	var root : Node = get_node_or_null(root_node)
	if root == null or data.override_library == null:
		return
	for override_name : String in data.override_library.get_animation_list():
		var target : AnimationPlayer = root.get_node_or_null(NodeOverrideResource.get_override_player_path(override_name)) as AnimationPlayer
		if target == null:
			push_warning("node_override '%s': no AnimationPlayer for '%s'." % [name, override_name])
			continue
		# our tracks are relative to our root, the target's are relative to its own
		var target_root : Node = target.get_node_or_null(target.root_node)
		if target_root == null:
			continue
		var converted : Animation = data.override_library.get_animation(override_name).duplicate()
		for i : int in converted.get_track_count():
			var path : NodePath = converted.track_get_path(i)
			var old_node_part : String = str(path.get_concatenated_names())
			var node : Node = moved.get(old_node_part, root.get_node_or_null(NodePath(old_node_part)))
			if node == null:
				continue
			var subnames : String = path.get_concatenated_subnames()
			var node_part : String = str(target_root.get_path_to(node))
			converted.track_set_path(i, NodePath(node_part if subnames.is_empty() else node_part + ":" + subnames))
		# duplicate the library so other instances sharing the original keep theirs
		var library : AnimationLibrary = AnimationLibrary.new()
		if target.has_animation_library(""):
			library = target.get_animation_library("").duplicate()
			target.remove_animation_library("")
		var animation_name : String = NodeOverrideResource.get_override_animation(override_name)
		if library.has_animation(animation_name):
			library.remove_animation(animation_name)
		library.add_animation(animation_name, converted)
		target.add_animation_library("", library)

### --- Public --- ###

## Names of the autoloads registered in the project settings
static func get_autoload_names() -> PackedStringArray:
	var names : PackedStringArray = []
	for each : Dictionary in ProjectSettings.get_property_list():
		if str(each.name).begins_with("autoload/"):
			names.append(str(each.name).trim_prefix("autoload/"))
	names.sort()
	return names

## Where to find the signal's node: /root/<autoload>, or signal_node_path relative to this node
func get_signal_source_path() -> NodePath:
	if signal_source == SignalSource.AUTOLOAD:
		return NodePath("/root/" + signal_autoload) if !signal_autoload.is_empty() else NodePath()
	return signal_node_path

## Indices of tracks in the resource's animation whose node doesn't resolve
func get_broken_tracks() -> Array[int]:
	if data == null:
		return []
	return data.get_broken_tracks(get_node_or_null(root_node))

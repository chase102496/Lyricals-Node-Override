@icon("res://addons/node_override/icon_node_reference_resource.svg")
@tool
class_name NodeOverrideReferenceResource
extends Resource

signal node_reference_changed

@export var internal_node_path : NodePath:
	set(value):
		internal_node_path = value
		node_reference_changed.emit()
@export var property_name : String
@export var replacement_node_path : NodePath:
	set(value):
		replacement_node_path = value
		node_reference_changed.emit()

var _property_options : PackedStringArray = []

### --- Events --- ###

func _init() -> void:
	resource_local_to_scene = true

## Turns property_name into a dropdown of the options built by rebuild_property_list
func _validate_property(property : Dictionary) -> void:
	if property.name == "property_name" and !_property_options.is_empty():
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(_property_options)

### --- Public --- ###

func rebuild_property_list(component : Node) -> void:
	_property_options.clear()
	var internal_node : Node = component.get_node_or_null(internal_node_path)
	if !internal_node:
		if !internal_node_path.is_empty():
			push_error("NodeOverrideReferenceResource: internal_node_path is invalid! Cannot build the property list!")
		notify_property_list_changed()
		return
	for prop : Dictionary in internal_node.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_STORAGE):
			continue
		if prop.type != TYPE_OBJECT:
			continue
		if internal_node.get(prop.name) is not Resource:
			_property_options.append(prop.name)
	_property_options.sort()
	notify_property_list_changed()

func apply(component : Node) -> void:
	var internal : Node = component.get_node_or_null(internal_node_path)
	var replacement : Node = component.get_node_or_null(replacement_node_path)
	if internal and property_name and replacement:
		internal.set(property_name, replacement)

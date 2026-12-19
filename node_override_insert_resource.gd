@icon("res://addons/node_override/icon_node_override_insert_resource.svg")
@tool
class_name NodeOverrideInsertResource
extends Resource

## Moves a child of the NodeOverride under target_path at a transform local to that target.
## A plain Node breaks transform inheritance, so the transform has to be stored here.

signal node_insert_changed

## Relative to the NodeOverride, and must be one of its direct children
@export var child_path : NodePath:
	set(value):
		child_path = value
		node_insert_changed.emit()
## Relative to the NodeOverride, like NodeOverrideReferenceResource paths
@export var target_path : NodePath:
	set(value):
		target_path = value
		node_insert_changed.emit()
@export var local_transform : Transform3D = Transform3D.IDENTITY:
	set(value):
		local_transform = value
		node_insert_changed.emit()

## Where preview last put the child. Capture compares against it, so moving the
## target (or scrubbing an animation on it) isn't baked in. Only moving the child is.
var _preview_global : Transform3D
var _has_preview : bool = false

### --- Events --- ###

func _init() -> void:
	resource_local_to_scene = true

### --- Public --- ###

## Null unless the path resolves to a direct child of the component
func get_child_node(component : Node) -> Node3D:
	var child : Node3D = component.get_node_or_null(child_path) as Node3D
	if child and child.get_parent() != component:
		return null
	return child

func get_target_node(component : Node) -> Node3D:
	return component.get_node_or_null(target_path) as Node3D

func is_valid(component : Node) -> bool:
	return get_child_node(component) != null and get_target_node(component) != null

## Editor: places the child where it will end up in the game
func preview(component : Node) -> void:
	var child : Node3D = get_child_node(component)
	var target : Node3D = get_target_node(component)
	if child and target and child.is_inside_tree() and target.is_inside_tree():
		child.global_transform = target.global_transform * local_transform
		_preview_global = child.global_transform
		_has_preview = true

## Editor: reads back wherever the child was dragged to
func capture(component : Node) -> void:
	var child : Node3D = get_child_node(component)
	var target : Node3D = get_target_node(component)
	if child == null or target == null or !child.is_inside_tree() or !target.is_inside_tree():
		return
	# the child wasn't dragged since the last preview, so there is nothing to read back
	if _has_preview and child.global_transform.is_equal_approx(_preview_global):
		return
	var captured : Transform3D = target.global_transform.affine_inverse() * child.global_transform
	if !captured.is_equal_approx(local_transform):
		local_transform = captured
	_preview_global = child.global_transform
	_has_preview = true

## Runtime: moves the child under the target
func apply(component : Node) -> void:
	var child : Node3D = get_child_node(component)
	var target : Node3D = get_target_node(component)
	if child == null or target == null:
		return
	child.reparent(target, false)
	child.transform = local_transform

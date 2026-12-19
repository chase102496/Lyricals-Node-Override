@icon("res://addons/node_override/icon_node_override_resource.svg")
@tool
class_name NodeOverrideResource
extends Resource

## What a NodeOverride applies. Drop one onto any NodeOverride to give it the same behavior.
## When and where it applies (timing, signal) is set on the NodeOverride itself.

const animation_name : StringName = &"edited_properties"
const override_library_name : StringName = &"overrides"

@export var animation : Animation
## Animations injected into AnimationPlayers under the root. See make_override_name.
@export var override_library : AnimationLibrary
@export var node_references : Array[NodeOverrideReferenceResource] = []
## Children of the NodeOverride to move under another node. Paths are relative to the NodeOverride.
@export var inserts : Array[NodeOverrideInsertResource] = []

### --- Events --- ###

func _init() -> void:
	animation = Animation.new()
	override_library = AnimationLibrary.new()

### --- Public --- ###

## Override animations are named "<player path with / as |>@<animation name>".
## Animation names can't hold "/", and node names can't hold "@", so the split is safe.
static func make_override_name(player_path : NodePath, target_animation : String) -> String:
	return "%s@%s" % [str(player_path).replace("/", "|"), target_animation]

static func get_override_player_path(override_name : String) -> NodePath:
	return NodePath(override_name.substr(0, override_name.find("@")).replace("|", "/"))

static func get_override_animation(override_name : String) -> String:
	return override_name.substr(override_name.find("@") + 1)

## Indices of tracks whose node doesn't resolve under root
func get_broken_tracks(root : Node) -> Array[int]:
	var broken : Array[int] = []
	if animation == null:
		return broken
	for i : int in animation.get_track_count():
		var node_part : NodePath = NodePath(animation.track_get_path(i).get_concatenated_names())
		if root == null or !root.has_node(node_part):
			broken.append(i)
	return broken

## Override animations whose target AnimationPlayer doesn't resolve under root
func get_broken_overrides(root : Node) -> PackedStringArray:
	var broken : PackedStringArray = []
	if override_library == null:
		return broken
	for each : String in override_library.get_animation_list():
		if root == null or root.get_node_or_null(get_override_player_path(each)) is not AnimationPlayer:
			broken.append(each)
	return broken

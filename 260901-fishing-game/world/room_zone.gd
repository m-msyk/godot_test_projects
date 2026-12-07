class_name RoomZone extends Area3D
## A trigger volume that shows and hides parts of a building while the player is
## inside it, so walls and other rooms don't block the camera.
##
## Setup: instance world/room_zone.tscn, resize/move the box to cover the room, then in
## the Inspector add nodes to "Show When Inside" and "Hide When Inside" (click
## "Add Element", then "Assign..." and pick a node, e.g. a room from the building's glb).
##
## When the player leaves every zone, everything goes back to how it looks in the
## editor. When zones overlap (e.g. standing in a doorway between two rooms), the zone
## the player entered most recently wins.

## Nodes made visible while the player is inside.
@export var show_when_inside: Array[NodePath] = []
## Nodes hidden while the player is inside.
@export var hide_when_inside: Array[NodePath] = []

# Shared by every RoomZone: the zones the player is in (oldest first), and each
# affected node's original visibility so it can be put back.
static var _active: Array[RoomZone] = []
static var _defaults: Dictionary = {}

var _inside: int = 0
var _show_nodes: Array[Node3D] = []
var _hide_nodes: Array[Node3D] = []

func _ready() -> void:
	collision_layer = 0 # nothing needs to detect the zone; it only looks for the player
	_show_nodes = _resolve(show_when_inside)
	_hide_nodes = _resolve(hide_when_inside)
	for n in _show_nodes + _hide_nodes:
		if not _defaults.has(n):
			_defaults[n] = n.visible
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _exit_tree() -> void:
	if _active.has(self):
		_active.erase(self)

func _resolve(paths: Array[NodePath]) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for p in paths:
		var n := get_node_or_null(p) as Node3D
		if n == null:
			push_warning("RoomZone %s: can't find node %s (was it renamed in Blender?)" % [name, p])
		else:
			out.append(n)
	return out

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	_inside += 1
	_active.erase(self)
	_active.append(self) # most recent goes last, so it wins
	_refresh()

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	_inside = max(_inside - 1, 0)
	if _inside == 0:
		_active.erase(self)
		_refresh()

static func _refresh() -> void:
	for n in _defaults.keys():
		if is_instance_valid(n):
			n.visible = _defaults[n]
		else:
			_defaults.erase(n)
	for zone in _active:
		for n in zone._show_nodes:
			if is_instance_valid(n):
				n.visible = true
		for n in zone._hide_nodes:
			if is_instance_valid(n):
				n.visible = false

class_name CameraZone extends Area3D
## A trigger volume that hands the camera to its own PhantomCamera3D while the player
## is inside, then hands it back when they leave. The camera blends using the tween
## on whichever PhantomCamera3D it is blending TO.
##
## Setup: instance world/camera_zone.tscn, resize the box to cover the area, and move/
## rotate the child "View" PhantomCamera3D to frame the shot you want.
##  * View's Look At Mode = None   -> fixed postcard shot.
##  * View's Look At Mode = Simple -> camera stays put but turns to watch the player
##    (the player is filled in as the look-at target automatically).
##  * View's Follow Mode = Simple  -> camera trails the player at follow_offset
##    (player filled in as follow target automatically).
## Overlapping zones: the one with the higher active_priority wins.

## The view to switch to. Defaults to a child node named "View".
@export var pcam: PhantomCamera3D
## Priority while the player is inside. The player's free-roam view is 1.
@export var active_priority: int = 10

var _inside: int = 0

func _ready() -> void:
	collision_layer = 0 # nothing needs to detect the zone; it only looks for the player
	if pcam == null:
		pcam = get_node_or_null("View") as PhantomCamera3D
	if pcam == null:
		push_warning("CameraZone %s has no PhantomCamera3D assigned" % name)
		return
	pcam.priority = 0
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if pcam.look_at_mode != PhantomCamera3D.LookAtMode.NONE and pcam.look_at_target == null:
		pcam.look_at_target = body
	if pcam.follow_mode != PhantomCamera3D.FollowMode.NONE and pcam.follow_target == null:
		pcam.follow_target = body
	_inside += 1
	pcam.priority = active_priority

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	_inside = max(_inside - 1, 0)
	if _inside == 0:
		pcam.priority = 0

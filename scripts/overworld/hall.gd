class_name Hall
extends AreaScene
## Owner: feat/hall. The barangay hall (GDD §2), the last area: a lit room with a tiled floor, with
## rival 6 at her table and two residents at the markers under NpcSpots.

## How far past the hall's walls the camera may look, in metres.
const CAMERA_MARGIN := 2.5
## Radians a second the ceiling fan turns.
const FAN_SPEED := 3.0

var _blades: Node3D


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	var builder := HallBuilder.new(blocks)
	builder.build()
	_blades = builder.blades
	# The view may run past the walls, so the door's prompt is not cut off when the player stands at it.
	_camera.half_length = HallBuilder.HALF_WIDTH + CAMERA_MARGIN


func _process(delta: float) -> void:
	if _blades:
		_blades.rotate_y(FAN_SPEED * delta)

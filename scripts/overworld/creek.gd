class_name Creek
extends AreaScene
## Owner: feat/creek. The creek (GDD §2): basang lupa (damp packed dirt) at golden hour, when the
## fireflies come out over the water, with rival 5 and two creek kids at the markers under NpcSpots.

## How far past the fences the camera may look, in metres.
const CAMERA_MARGIN := 2.5


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	CreekBuilder.new(blocks).build()
	# The view may run past the fences, so the gate's prompt is not cut off when the player stands at it.
	_camera.half_length = CreekBuilder.HALF_WIDTH + CAMERA_MARGIN

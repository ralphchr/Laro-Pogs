class_name Alley
extends AreaScene
## Owner: feat/alley. The alley (GDD §2): a narrow eskinita in the golden hour, with rival 4 at the
## plywood mesa and two residents at the markers under NpcSpots.

## How far past the end walls the camera may look, in metres.
const CAMERA_MARGIN := 2.5


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	AlleyBuilder.new(blocks).build()
	AmbientGames.add_alley(blocks)
	# The view may run past the walls, so the gate's prompt is not cut off when the player stands at it.
	_camera.half_length = AlleyBuilder.HALF_WIDTH + CAMERA_MARGIN

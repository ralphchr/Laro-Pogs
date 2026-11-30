class_name SchoolYard
extends AreaScene
## Owner: feat/school-yard. The school yard (GDD §2), the third area: lupa (packed dirt) under a grey
## afternoon, with rival 3 and two yard kids at the markers under NpcSpots.

## How far past the yard's walls the camera may look, in metres.
const CAMERA_MARGIN := 2.5


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	SchoolYardBuilder.new(blocks).build()
	AmbientGames.add_school_yard(blocks)
	# The view may run past the walls, so the gate's prompt is not cut off when the player stands at it.
	_camera.half_length = SchoolYardBuilder.HALF_WIDTH + CAMERA_MARGIN

class_name Plaza
extends AreaScene
## Owner: feat/plaza-finale. The barangay plaza on fiesta night (GDD §2, §6), where the tournament
## is played: the kagawad who runs it and a few neighbours stand at the markers under NpcSpots.

## How far past the plaza's walls the camera may look, in metres.
const CAMERA_MARGIN := 2.5


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	PlazaBuilder.new(blocks).build()
	AmbientGames.add_plaza(blocks)
	# The view may run past the walls, so the arch's prompt is not cut off when the player stands at it.
	_camera.half_length = PlazaBuilder.HALF_WIDTH + CAMERA_MARGIN

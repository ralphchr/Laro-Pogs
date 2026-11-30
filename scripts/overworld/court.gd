class_name Court
extends AreaScene
## Owner: feat/areas. The basketball court (GDD §2), the second area. A painted-semento half court
## in the morning light. It has no residents yet: the markers under NpcSpots wait for them.


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	CourtBuilder.new(blocks).build()
	AmbientGames.add_court(blocks)
	_camera.half_length = CourtBuilder.HALF_WIDTH

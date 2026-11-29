class_name SchoolYard
extends AreaScene
## Owner: feat/school-yard. The school yard (GDD §2), the third area: lupa (packed dirt) under a grey
## afternoon, with rival 3 and two yard kids at the markers under NpcSpots.


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	SchoolYardBuilder.new(blocks).build()
	_camera.half_length = SchoolYardBuilder.HALF_WIDTH

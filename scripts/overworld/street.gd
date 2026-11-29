class_name Street
extends AreaScene
## Owner: feat/overworld. The barangay street (GDD §2, §7). Builds its blocks and background kids;
## AreaScene spawns the player at PlayerSpawn. NPCs go at the markers under NpcSpots.

const PIKO_CENTER := Vector3(-9.4, 0.0, 0.6)


func _build() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	StreetBuilder.new(blocks).build()
	_add_piko_kids()


## Two kids taking turns hopping the piko grid.
func _add_piko_kids() -> void:
	var squares := PackedVector3Array()
	for column: int in 6:
		# Column centres of PixelTextures.piko_grid(), in metres from its middle.
		squares.append(PIKO_CENTER + Vector3((column * 10 + 6 - 32) * BlockKit.PIXEL_SIZE, 0.0, 0.0))
	var looks: Array[CharacterLook] = [CharacterLook.new(), CharacterLook.new()]
	looks[0].shirt = PixelTextures.YELLOW
	looks[0].shorts = PixelTextures.PINK
	looks[0].hair_style = 1
	looks[1].shirt = PixelTextures.GREEN
	looks[1].shorts = Color("5a3a6a")
	looks[1].skin = Color("a86a42")
	looks[1].hair_style = 2
	var waits: Array[float] = [-0.65, 0.75]
	for index: int in looks.size():
		var kid := PikoKid.new()
		kid.look = looks[index]
		kid.path = PackedVector3Array([PIKO_CENTER + Vector3(-2.5, 0.0, waits[index])])
		kid.path.append_array(squares)
		kid.head_start = index * PikoKid.turn_length(kid.path)
		add_child(kid)

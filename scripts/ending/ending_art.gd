class_name EndingArt
extends RefCounted
## Owner: feat/plaza-finale. The ending's four still pictures, painted in code from the game's own
## sprites and textures: the fiesta night, the cheering barangay, the champion and the summer's end.

const SIZE := Vector2i(160, 90)
const GROUND_Y := 72
## Top and bottom of each picture's sky.
const _SKIES: Array[Array] = [
	[Color("100c28"), Color("34245a")], [Color("181040"), Color("5a2c62")],
	[Color("241448"), Color("a8562c")], [Color("5a4a86"), Color("f2a05a")],
]


## The still for a beat, 0..3.
static func picture(beat: int) -> ImageTexture:
	var image := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	var top: Color = _SKIES[beat][0]
	var bottom: Color = _SKIES[beat][1]
	for y: int in SIZE.y:
		image.fill_rect(Rect2i(0, y, SIZE.x, 1), top.lerp(bottom, float(y) / SIZE.y))
	match beat:
		0:
			_fiesta(image)
		1:
			_crowd(image)
		2:
			_champion(image)
		_:
			_summers_end(image)
	return ImageTexture.create_from_image(image)


## The long table under the flags, with neighbours gathering behind it.
static func _fiesta(image: Image) -> void:
	_ground(image)
	_banderitas(image, 6)
	_stamp(image, PlazaTextures.parol(PixelTextures.YELLOW), Vector2i(16, 18))
	_stamp(image, PlazaTextures.parol(PixelTextures.PINK), Vector2i(120, 18))
	var looks := _looks()
	for index: int in 6:
		var x := 30 + index * 20
		_person(image, looks[index % looks.size()], Vector2i(x, GROUND_Y - 2))
	image.fill_rect(Rect2i(36, 66, 88, 4), PixelTextures.CREAM)
	image.fill_rect(Rect2i(36, 70, 88, 5), PixelTextures.RED)
	for leg_x: int in [40, 117]:
		image.fill_rect(Rect2i(leg_x, 75, 3, 8), PixelTextures.WOOD)


## Everyone, shoulder to shoulder, with confetti in the air.
static func _crowd(image: Image) -> void:
	_ground(image)
	_banderitas(image, 3)
	var looks := _looks()
	for row: int in 2:
		for index: int in 11:
			var feet := Vector2i(7 + index * 14 + row * 6, 66 + row * 16 - index % 2 * 3)
			_person(image, looks[(index + row * 7) % looks.size()], feet)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1996
	for bit: int in 130:
		var at := Vector2i(rng.randi_range(0, SIZE.x - 2), rng.randi_range(14, 62))
		var color := PlazaTextures.PENNANT_COLORS[bit % PlazaTextures.PENNANT_COLORS.size()]
		image.fill_rect(Rect2i(at, Vector2i(1 + bit % 2, 1)), color.lightened(0.25))


## The player, large, under a gold parol and beside the champion's cup.
static func _champion(image: Image) -> void:
	_ground(image)
	_banderitas(image, 3)
	_stamp(image, PlazaTextures.parol(PixelTextures.YELLOW), Vector2i(68, 10))
	_person(image, _player_look(), Vector2i(64, 84), &"idle_down", 2)
	var gold := PixelTextures.YELLOW
	image.fill_rect(Rect2i(96, 56, 18, 12), gold)
	image.fill_rect(Rect2i(98, 68, 14, 2), gold.darkened(0.15))
	image.fill_rect(Rect2i(103, 70, 4, 8), gold.darkened(0.15))
	image.fill_rect(Rect2i(98, 78, 14, 4), PixelTextures.WOOD)
	image.fill_rect(Rect2i(99, 58, 3, 8), gold.lightened(0.5))
	# The two handles.
	for left: int in [92, 114]:
		image.fill_rect(Rect2i(left, 58, 4, 2), gold)
		image.fill_rect(Rect2i(left, 64, 4, 2), gold)
		image.fill_rect(Rect2i(left if left < 100 else left + 2, 58, 2, 8), gold)


## A low sun over the rooftops and three friends heading home.
static func _summers_end(image: Image) -> void:
	var sun := Vector2(112, 52)
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if Vector2(x, y).distance_to(sun) < 18.0:
				image.set_pixel(x, y, Color("ffd878"))
	var roof := Color("42285a")
	var heights: Array[int] = [16, 24, 12, 20, 10, 18, 26, 14]
	for house: int in heights.size():
		var left := house * 21 - 3
		var top := GROUND_Y - heights[house]
		image.fill_rect(Rect2i(left, top, 19, heights[house]), roof)
		image.fill_rect(Rect2i(left - 1, top - 2, 21, 2), roof.darkened(0.25))
		image.fill_rect(Rect2i(left + 5, top + 4, 3, 3), Color("ffb050"))
	image.fill_rect(Rect2i(0, GROUND_Y, SIZE.x, SIZE.y - GROUND_Y), PixelTextures.SOIL.darkened(0.2))
	var looks := _looks()
	_person(image, looks[0], Vector2i(36, 84), &"idle_up")
	_person(image, _player_look(), Vector2i(54, 85), &"idle_up")
	_person(image, looks[1], Vector2i(72, 84), &"idle_up")


static func _ground(image: Image) -> void:
	var paving := PlazaTextures.paving()
	for x: int in range(0, SIZE.x, paving.get_width()):
		for y: int in range(GROUND_Y, SIZE.y, paving.get_height()):
			_stamp(image, paving, Vector2i(x, y))
	image.fill_rect(Rect2i(0, GROUND_Y, SIZE.x, 1), PixelTextures.INK)


## Two sagging strings of paper flags across the top, the second `gap` pixels below the first.
static func _banderitas(image: Image, gap: int) -> void:
	var colors := PlazaTextures.PENNANT_COLORS
	for strand: int in 2:
		for x: int in SIZE.x:
			var y := 1 + strand * gap + roundi(sin(PI * ((x + strand * 40) % 80) / 80.0) * 7.0)
			image.set_pixel(x, y, PixelTextures.INK)
			if x % 9 == 4 + strand * 4:
				_stamp(image, PlazaTextures.pennant(colors[(x / 9 + strand) % colors.size()]), Vector2i(x - 4, y + 1))


## A character standing with their feet centred on `feet`.
static func _person(image: Image, look: CharacterLook, feet: Vector2i,
		animation: StringName = &"idle_down", zoom: int = 1) -> void:
	var frame := PixelSprites.character_frames(look).get_frame_texture(animation, 0).get_image()
	frame.clear_mipmaps()
	frame.convert(Image.FORMAT_RGBA8)
	frame.resize(frame.get_width() * zoom, frame.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	var at := feet - Vector2i(frame.get_width() / 2, frame.get_height())
	image.blend_rect(frame, Rect2i(Vector2i.ZERO, frame.get_size()), at)


static func _stamp(image: Image, texture: ImageTexture, at: Vector2i) -> void:
	var stamp := texture.get_image()
	stamp.clear_mipmaps()
	image.blend_rect(stamp, Rect2i(Vector2i.ZERO, stamp.get_size()), at)


## The looks of everyone in the barangay.
static func _looks() -> Array[CharacterLook]:
	var looks: Array[CharacterLook] = []
	for npc: NpcData in TournamentScreen.residents():
		looks.append(npc.look)
	return looks


## The look the player walks around with.
static func _player_look() -> CharacterLook:
	var player := AreaScene.PLAYER_SCENE.instantiate() as OverworldPlayer
	var look := player.look
	player.free()
	return look

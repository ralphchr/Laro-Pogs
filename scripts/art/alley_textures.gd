class_name AlleyTextures
extends RefCounted
## Owner: feat/alley. The code-generated pixel textures only the alley uses (GDD §7), in the shared
## palette of PixelTextures. Every call is deterministic.

const PLY := Color("c9a468")


## A sheet of bare plywood: pale wood with long, wavy grain and a few knots. 16x16.
static func plywood() -> ImageTexture:
	var image := _blank()
	image.fill(PLY)
	for line: int in 5:
		var y := 1 + line * 3
		for x: int in PixelTextures.TILE:
			@warning_ignore("integer_division")
			var wave := ((x + line * 5) / 6) % 2
			image.set_pixel(x, y + wave, PLY.darkened(0.16))
	for knot: Vector2i in [Vector2i(3, 5), Vector2i(11, 12)]:
		image.fill_rect(Rect2i(knot, Vector2i(2, 1)), PixelTextures.WOOD)
	return _texture(image)


## A blue tarpaulin: broad folds, a seam and a row of grommets. 16x16.
static func tarp() -> ImageTexture:
	var blue := PixelTextures.BLUE.lightened(0.15)
	var image := _blank()
	var folds: Array[Color] = [blue.lightened(0.18), blue, blue, blue.darkened(0.18)]
	for x: int in PixelTextures.TILE:
		@warning_ignore("integer_division")
		var shade := folds[(x / 4) % folds.size()]
		image.fill_rect(Rect2i(x, 0, 1, PixelTextures.TILE), shade)
	image.fill_rect(Rect2i(0, 8, PixelTextures.TILE, 1), blue.darkened(0.3))
	for x: int in range(2, PixelTextures.TILE, 6):
		image.set_pixel(x, 14, PixelTextures.ZINC)
	return _texture(image)


## A washed shirt on the line, on a transparent background. 16x16.
static func shirt(color: Color) -> ImageTexture:
	var image := _blank()
	image.fill_rect(Rect2i(2, 2, 12, 4), color)
	image.fill_rect(Rect2i(4, 2, 8, 12), color)
	image.fill_rect(Rect2i(6, 2, 4, 1), Color(0, 0, 0, 0))
	image.fill_rect(Rect2i(10, 4, 2, 10), color.darkened(0.2))
	return _pegged(image)


## A pair of shorts pegged by the waist. 16x16.
static func shorts(color: Color) -> ImageTexture:
	var image := _blank()
	image.fill_rect(Rect2i(4, 2, 8, 4), color)
	image.fill_rect(Rect2i(4, 6, 3, 5), color)
	image.fill_rect(Rect2i(9, 6, 3, 5), color.darkened(0.2))
	image.fill_rect(Rect2i(4, 3, 8, 1), color.lightened(0.3))
	return _pegged(image)


## A striped towel, the longest thing on the line. 16x16.
static func towel(color: Color) -> ImageTexture:
	var image := _blank()
	image.fill_rect(Rect2i(3, 2, 10, 13), color)
	for y: int in [10, 12]:
		image.fill_rect(Rect2i(3, y, 10, 1), PixelTextures.CHALK)
	image.fill_rect(Rect2i(11, 2, 2, 13), color.darkened(0.2))
	return _pegged(image)


## A stray cat sitting up, facing the camera, its tail curled to one side. 16x16.
static func cat_sitting(coat: Color) -> ImageTexture:
	var image := _blank()
	# Head with two ears.
	image.fill_rect(Rect2i(5, 5, 6, 4), coat)
	for ear_x: int in [5, 10]:
		image.fill_rect(Rect2i(ear_x, 3, 1, 2), coat)
	# Body, chest patch, paws and tail.
	image.fill_rect(Rect2i(5, 9, 6, 6), coat.darkened(0.08))
	image.fill_rect(Rect2i(7, 9, 2, 3), coat.lightened(0.4))
	for paw_x: int in [5, 9]:
		image.fill_rect(Rect2i(paw_x, 14, 2, 1), coat.lightened(0.4))
	image.fill_rect(Rect2i(11, 13, 3, 2), coat.darkened(0.2))
	image.fill_rect(Rect2i(13, 10, 1, 3), coat.darkened(0.2))
	for eye_x: int in [6, 9]:
		image.set_pixel(eye_x, 6, PixelTextures.YELLOW)
	image.set_pixel(8, 7, PixelTextures.PINK)
	PixelTextures.outline(image, PixelTextures.INK)
	return _texture(image)


## A stray cat asleep, curled into a loaf. 16x16.
static func cat_asleep(coat: Color) -> ImageTexture:
	var image := _blank()
	# A round back, the head resting on the left, the tail wrapped along the bottom.
	image.fill_rect(Rect2i(7, 8, 5, 1), coat)
	image.fill_rect(Rect2i(5, 9, 9, 1), coat)
	image.fill_rect(Rect2i(4, 10, 11, 4), coat)
	image.fill_rect(Rect2i(5, 14, 9, 1), coat)
	for stripe_x: int in [8, 10, 12]:
		image.fill_rect(Rect2i(stripe_x, 9, 1, 3), coat.darkened(0.25))
	image.fill_rect(Rect2i(2, 11, 6, 3), coat.lightened(0.15))
	image.fill_rect(Rect2i(3, 14, 4, 1), coat.lightened(0.15))
	for ear_x: int in [2, 7]:
		image.fill_rect(Rect2i(ear_x, 9, 1, 2), coat.lightened(0.15))
	for eye_x: int in [3, 5]:
		image.fill_rect(Rect2i(eye_x, 12, 2, 1), PixelTextures.INK)
	image.set_pixel(4, 13, PixelTextures.PINK)
	image.fill_rect(Rect2i(7, 13, 6, 1), coat.darkened(0.3))
	PixelTextures.outline(image, PixelTextures.INK)
	return _texture(image)


## Two wooden pegs over the top edge of a piece of washing, then an outline.
static func _pegged(image: Image) -> ImageTexture:
	for peg_x: int in [4, 11]:
		image.fill_rect(Rect2i(peg_x, 1, 1, 3), PixelTextures.WOOD.lightened(0.25))
	PixelTextures.outline(image, PixelTextures.INK)
	return _texture(image)


## One empty, fully transparent tile.
static func _blank() -> Image:
	return Image.create(PixelTextures.TILE, PixelTextures.TILE, false, Image.FORMAT_RGBA8)


static func _texture(image: Image) -> ImageTexture:
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

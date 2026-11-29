class_name PlazaTextures
extends RefCounted
## Owner: feat/plaza-finale. Code-generated textures for the fiesta plaza (GDD §7), on the same
## palette as PixelTextures. Every call is deterministic.

## Colours the paper flags cycle through.
const PENNANT_COLORS: Array[Color] = [
	PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.BLUE, PixelTextures.GREEN, PixelTextures.PINK,
]


## Plaza paving: clay and cement slabs, half a metre square, in a checker. 16x16.
static func paving() -> ImageTexture:
	var image := _blank(16, 16)
	var rng := RandomNumberGenerator.new()
	rng.seed = 201
	for y: int in 16:
		for x: int in 16:
			var color := Color("a8786a") if (x / 8 + y / 8) % 2 == 0 else PixelTextures.CONCRETE
			if x % 8 == 0 or y % 8 == 0:
				color = color.darkened(0.25)
			elif rng.randf() < 0.15:
				color = color.darkened(0.08)
			image.set_pixel(x, y, color)
	return _finish(image)


## One paper flag of the banderitas, pointing down, on a transparent background. 8x8.
static func pennant(color: Color) -> ImageTexture:
	var image := _blank(8, 8)
	for y: int in 8:
		var inset := y / 2
		image.fill_rect(Rect2i(inset, y, 8 - inset * 2, 1), color)
	image.fill_rect(Rect2i(0, 0, 8, 1), color.lightened(0.35))
	return _finish(image)


## A parol: the five-pointed fiesta lantern, with two paper tails. 24x24.
static func parol(paper: Color) -> ImageTexture:
	var image := _blank(24, 24)
	var center := Vector2(11.5, 10.0)
	var points := PackedVector2Array()
	for tip: int in 10:
		var radius := 10.0 if tip % 2 == 0 else 4.5
		points.append(center + Vector2.from_angle(TAU * tip / 10.0 - PI / 2.0) * radius)
	for y: int in 24:
		for x: int in 24:
			var at := Vector2(x, y)
			if not Geometry2D.is_point_in_polygon(at, points):
				continue
			var away := at.distance_to(center)
			if away < 2.5:
				image.set_pixel(x, y, PixelTextures.CHALK)
			else:
				image.set_pixel(x, y, paper.lightened(0.35) if away < 4.5 else paper)
	for tail_x: int in [7, 16]:
		for y: int in range(17, 24):
			image.set_pixel(tail_x + y % 2, y, paper.lightened(0.2))
	PixelTextures.outline(image, PixelTextures.INK)
	return _finish(image)


## The cloth banner across the stage. 96x24.
static func stage_banner() -> ImageTexture:
	var image := _blank(96, 24)
	image.fill(PixelTextures.YELLOW)
	image.fill_rect(Rect2i(1, 1, 94, 22), PixelTextures.RED)
	PixelFont.draw_centered(image, "MALIGAYANG PIYESTA", 5, PixelTextures.CHALK)
	PixelFont.draw_centered(image, "POGS TOURNAMENT 1996", 14, PixelTextures.YELLOW)
	return _finish(image)


## A hand-painted board for a food stall or the plaza arch. 48x12; up to eleven letters.
static func stall_sign(text: String, board: Color) -> ImageTexture:
	var image := _blank(48, 12)
	image.fill(PixelTextures.CREAM)
	image.fill_rect(Rect2i(1, 1, 46, 10), board)
	PixelFont.draw_centered(image, text, 3, PixelTextures.CHALK)
	return _finish(image)


## Striped tarpaulin for a stall's awning. 16x16.
static func awning(stripe: Color) -> ImageTexture:
	var image := _blank(16, 16)
	for x: int in 16:
		image.fill_rect(Rect2i(x, 0, 1, 16), stripe if (x / 4) % 2 == 0 else PixelTextures.CREAM)
	return _finish(image)


## Checked tablecloth. 16x16.
static func tablecloth() -> ImageTexture:
	var image := _blank(16, 16)
	var half := PixelTextures.CREAM.lerp(PixelTextures.GREEN, 0.5)
	var tones: Array[Color] = [PixelTextures.CREAM, half, PixelTextures.GREEN]
	for y: int in 16:
		for x: int in 16:
			image.set_pixel(x, y, tones[int(x % 8 < 4) + int(y % 8 < 4)])
	return _finish(image)


static func _blank(width: int, height: int) -> Image:
	return Image.create(width, height, false, Image.FORMAT_RGBA8)


static func _finish(image: Image) -> ImageTexture:
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

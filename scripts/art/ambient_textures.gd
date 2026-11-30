class_name AmbientTextures
extends RefCounted
## Owner: feat/ambient-games. Tiny props for the background street games (GDD §2): marbles, teks
## cards and a sipa. Code-generated in the shared palette of PixelTextures. Deterministic.


## A round marble, 5 px wide, with a bright speck.
static func marble(color: Color) -> ImageTexture:
	var image := Image.create_empty(5, 5, false, Image.FORMAT_RGBA8)
	for y: int in 5:
		for x: int in 5:
			if absi(x - 2) + absi(y - 2) <= 3 and not (absi(x - 2) == 2 and absi(y - 2) == 2):
				image.set_pixel(x, y, color)
	image.set_pixel(1, 1, PixelTextures.CHALK)
	return ImageTexture.create_from_image(image)


## A pile of flat teks cards, 8 x 6 px: three stacked slips in the palette's colours.
static func teks_pile() -> ImageTexture:
	var image := Image.create_empty(8, 6, false, Image.FORMAT_RGBA8)
	var colors: Array[Color] = [PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.BLUE]
	for layer: int in colors.size():
		image.fill_rect(Rect2i(layer % 2, 4 - layer * 2, 7, 2), colors[layer])
		image.fill_rect(Rect2i(layer % 2, 4 - layer * 2, 7, 1), PixelTextures.CHALK)
	return ImageTexture.create_from_image(image)


## One flicked teks card, 6 x 4 px.
static func teks_card() -> ImageTexture:
	var image := Image.create_empty(6, 4, false, Image.FORMAT_RGBA8)
	image.fill(PixelTextures.PINK)
	image.fill_rect(Rect2i(0, 0, 6, 1), PixelTextures.CHALK)
	return ImageTexture.create_from_image(image)


## A sipa: a washer with a tuft of coloured feathers, 7 x 9 px.
static func sipa() -> ImageTexture:
	var image := Image.create_empty(7, 9, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(2, 7, 3, 2), PixelTextures.ZINC)
	image.fill_rect(Rect2i(3, 4, 1, 3), PixelTextures.IRON)
	image.fill_rect(Rect2i(1, 0, 1, 5), PixelTextures.RED)
	image.fill_rect(Rect2i(3, 0, 1, 5), PixelTextures.YELLOW)
	image.fill_rect(Rect2i(5, 1, 1, 4), PixelTextures.GREEN)
	return ImageTexture.create_from_image(image)

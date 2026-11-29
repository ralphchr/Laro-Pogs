class_name HallTextures
extends RefCounted
## Owner: feat/hall. The code-generated pixel textures only the barangay hall uses (GDD §7), in the
## shared palette of PixelTextures. Every call is deterministic. The patterns are invented.

const CREAM := Color("ecdcb4")
const TERRACOTTA := Color("b4553a")
const TEAL := Color("3d7f84")
const CORK := Color("b48c5c")
## Pixels along one baldosa tile's side.
const TILE_PX := 8


## Machuca-style floor tiles: four tiles to a half-metre block, 2x2 blocks to the texture. Two blocks hold
## a terracotta ring (a quarter of it on each tile), the other two a cream diamond on teal. 32x32.
static func baldosa() -> ImageTexture:
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		for x: int in 32:
			@warning_ignore("integer_division")
			var ring_block := (x / 16 + y / 16) % 2 == 0
			var local := Vector2(x % 16, y % 16) + Vector2(0.5, 0.5) - Vector2(8.0, 8.0)
			var color: Color
			if ring_block:
				var reach := local.length()
				color = TERRACOTTA if reach > 3.0 and reach < 6.6 else CREAM
			else:
				color = CREAM if absf(local.x) + absf(local.y) < 5.2 else TEAL
			if x % TILE_PX == 0 or y % TILE_PX == 0:
				color = color.darkened(0.3)
			image.set_pixel(x, y, color)
	return _texture(image)


## Plain dark-red tiles for the border along the walls. 16x16.
static func baldosa_border() -> ImageTexture:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			var color := TERRACOTTA.darkened(0.12)
			if x % TILE_PX == 0 or y % TILE_PX == 0:
				color = color.darkened(0.3)
			image.set_pixel(x, y, color)
	return _texture(image)


## The notice board: pale papers pinned to cork, a few with a heading and the rest with hand-written
## lines (scribbles, no real words and no names). 96x48.
static func notice_board() -> ImageTexture:
	var image := Image.create(96, 48, false, Image.FORMAT_RGBA8)
	image.fill(CORK)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1996
	# x, y, width, height, paper, heading ("" for a hand-written one).
	var papers: Array = [
		[2, 3, 24, 20, PixelTextures.CHALK, "LINIS"], [30, 2, 20, 16, PixelTextures.YELLOW.lightened(0.5), ""],
		[54, 3, 19, 22, PixelTextures.PINK.lightened(0.55), ""], [76, 2, 20, 18, PixelTextures.CHALK, "ABISO"],
		[4, 27, 24, 19, PixelTextures.PINK.lightened(0.55), ""], [32, 22, 26, 24, PixelTextures.CHALK, ""],
		[62, 29, 30, 17, PixelTextures.YELLOW.lightened(0.5), ""]]
	for paper: Array in papers:
		var rect := Rect2i(paper[0], paper[1], paper[2], paper[3])
		image.fill_rect(Rect2i(rect.position + Vector2i(1, 1), rect.size), CORK.darkened(0.25))
		image.fill_rect(rect, paper[4])
		var line_y := rect.position.y + 2
		if paper[5] != "":
			PixelFont.draw(image, paper[5], Vector2i(rect.position.x + 1, line_y), PixelTextures.RED.darkened(0.2))
			line_y += 7
		while line_y < rect.end.y - 1:
			_scribble(image, rng, Vector2i(rect.position.x + 1, line_y), rect.size.x - 2 - rng.randi_range(0, 3))
			line_y += 2
		@warning_ignore("integer_division")
		var pin_x := rect.position.x + rect.size.x / 2
		image.set_pixel(pin_x, rect.position.y, PixelTextures.RED)
	return _texture(image)


## A line of hand-writing: a run of short, wobbling dashes.
static func _scribble(image: Image, rng: RandomNumberGenerator, from: Vector2i, length: int) -> void:
	var y := from.y
	var x := from.x
	while x < from.x + length:
		var dash := rng.randi_range(1, 3)
		for step: int in dash:
			if x + step < from.x + length:
				image.set_pixel(x + step, y, PixelTextures.INK.lightened(0.15))
		x += dash + 1
		if rng.randf() < 0.2:
			y = from.y + rng.randi_range(0, 1)


static func _texture(image: Image) -> ImageTexture:
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

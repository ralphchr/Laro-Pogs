class_name CreekTextures
extends PixelTextures
## Owner: feat/creek. The creek's own code-generated textures (GDD §7), in the street's palette and
## drawn with its helpers.

const WATER := Color("3f7f86")
const MUD := Color("6e5640")
const BAMBOO := Color("9aac4c")


## Basang lupa: packed dirt that never quite dries, darker than the yard's, with a few wet shines.
static func damp_dirt() -> ImageTexture:
	var image := _speckled(MUD, 0.06, 201)
	_scatter(image, MUD.darkened(0.3), 10, 202)
	_scatter(image, MUD.lightened(0.25), 6, 203)
	var rng := _rng(204)
	for shine: int in 3:
		var at := Vector2i(rng.randi_range(0, 13), rng.randi_range(0, 15))
		_rect(image, Rect2i(at, Vector2i(rng.randi_range(2, 3), 1)), MUD.lerp(WATER, 0.35))
	return _finish(image)


## Shallow creek water seen from above: short ripple lines over a teal bed.
static func water() -> ImageTexture:
	var image := _speckled(WATER, 0.04, 211)
	var rng := _rng(212)
	for ripple: int in 7:
		var at := Vector2i(rng.randi_range(0, 11), rng.randi_range(0, 15))
		_rect(image, Rect2i(at, Vector2i(rng.randi_range(3, 5), 1)), WATER.lightened(rng.randf_range(0.18, 0.34)))
	_scatter(image, WATER.darkened(0.25), 6, 213)
	return _finish(image)


## A bamboo stalk: green with light along one side and a joint every half metre.
static func bamboo() -> ImageTexture:
	var image := _speckled(BAMBOO, 0.04, 221)
	for x: int in range(0, TILE, 4):
		_rect(image, Rect2i(x, 0, 1, TILE), BAMBOO.lightened(0.2))
	for y: int in [0, 8]:
		_rect(image, Rect2i(0, y, TILE, 1), BAMBOO.darkened(0.4))
		_rect(image, Rect2i(0, y + 1, TILE, 1), BAMBOO.lightened(0.3))
	return _finish(image)


## A spray of narrow bamboo leaves on a transparent background. 24x16.
static func bamboo_leaves() -> ImageTexture:
	var image := _blank(24, TILE)
	var rng := _rng(231)
	for leaf: int in 16:
		var at := Vector2i(rng.randi_range(5, 16), rng.randi_range(1, 9))
		var lean := 1 if rng.randf() < 0.5 else -1
		var color := LEAF.lightened(rng.randf_range(0.0, 0.35))
		for step: int in rng.randi_range(4, 6):
			_rect(image, Rect2i(at + Vector2i(step * lean, step), Vector2i(2, 1)), color)
	outline(image, INK)
	return _finish(image)


## One broad banana leaf pointing up, its midrib pale and its edges torn. 12x24.
static func banana_leaf() -> ImageTexture:
	var image := _blank(12, 24)
	var green := Color("63a340")
	for y: int in range(1, 22):
		var half := roundi(5.0 * sin(PI * (y + 1) / 24.0))
		_rect(image, Rect2i(6 - half, y, half * 2, 1), green if y % 4 else green.darkened(0.18))
	for tear: Vector2i in [Vector2i(1, 7), Vector2i(2, 8), Vector2i(10, 12), Vector2i(9, 13), Vector2i(1, 16)]:
		image.set_pixelv(tear, Color.TRANSPARENT)
	_rect(image, Rect2i(5, 2, 1, 22), green.lightened(0.45))
	outline(image, INK)
	return _finish(image)


## Tall grass and reeds for the water's edge: thin separate blades on a transparent background.
static func reeds() -> ImageTexture:
	var image := _blank(TILE, TILE)
	var rng := _rng(241)
	for x: int in [1, 3, 6, 8, 11, 13]:
		var top := rng.randi_range(3, 10)
		var color := LEAF.lightened(rng.randf_range(0.05, 0.35))
		_rect(image, Rect2i(x, top + 2, 1, 14 - top), color)
		_rect(image, Rect2i(x + (1 if x % 2 else -1), top, 1, 2), color.lightened(0.15))
	for head: Vector2i in [Vector2i(4, 2), Vector2i(10, 4)]:
		_rect(image, Rect2i(head, Vector2i(1, 4)), WOOD)
		_rect(image, Rect2i(head + Vector2i(0, 4), Vector2i(1, 16 - head.y - 4)), LEAF.darkened(0.1))
	return _finish(image)


## A red dragonfly seen from above: two pairs of slender pale wings and a long thin tail. 11x9.
static func dragonfly() -> ImageTexture:
	var image := _blank(11, 9)
	var wing := Color(0.85, 0.94, 1.0)
	# The left wings, mirrored to the right.
	for pixel: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2),
			Vector2i(4, 4), Vector2i(3, 4), Vector2i(2, 5), Vector2i(1, 5)]:
		image.set_pixelv(pixel, wing)
		image.set_pixel(10 - pixel.x, pixel.y, wing)
	_rect(image, Rect2i(5, 2, 1, 7), RED)
	_rect(image, Rect2i(4, 1, 3, 1), RED.darkened(0.35))
	_rect(image, Rect2i(4, 3, 3, 1), RED.darkened(0.15))
	return _finish(image)

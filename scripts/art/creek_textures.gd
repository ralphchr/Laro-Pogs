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


## Tall grass and reeds for the water's edge, on a transparent background.
static func reeds() -> ImageTexture:
	var image := _blank(TILE, TILE)
	var rng := _rng(241)
	for blade: int in 9:
		var x := 2 + blade + rng.randi_range(0, 3)
		var top := rng.randi_range(2, 9)
		_rect(image, Rect2i(x, top, 1, 15 - top), LEAF.lightened(rng.randf_range(0.0, 0.35)))
	for head: Vector2i in [Vector2i(4, 2), Vector2i(10, 4)]:
		_rect(image, Rect2i(head, Vector2i(2, 4)), WOOD)
	outline(image, INK)
	return _finish(image)


## A red dragonfly seen from above, wings spread. 9x7.
static func dragonfly() -> ImageTexture:
	var image := _blank(9, 7)
	var wing := Color(0.85, 0.94, 1.0)
	for wing_part: Rect2i in [Rect2i(0, 1, 4, 2), Rect2i(5, 1, 4, 2), Rect2i(1, 4, 3, 1), Rect2i(5, 4, 3, 1)]:
		_rect(image, wing_part, wing)
	_rect(image, Rect2i(4, 0, 1, 7), RED)
	_rect(image, Rect2i(3, 0, 3, 1), RED.darkened(0.3))
	return _finish(image)

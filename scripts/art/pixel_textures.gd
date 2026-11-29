class_name PixelTextures
extends RefCounted
## Owner: feat/overworld. Code-generated environment textures (GDD §7): 16 px = 1 m, one shared
## limited palette, nearest filtering. Every call is deterministic.

const TILE := 16

const INK := Color("1a1020")
const CHALK := Color("f4ecd8")
const CREAM := Color("f2e2b8")
const CONCRETE := Color("9c9288")
const PAVEMENT := Color("bcae9a")
const BLOCK := Color("a9a49a")
const SOIL := Color("857058")
const LEAF := Color("4e8a3c")
const WOOD := Color("8a5a34")
const RUST := Color("a8542c")
const ZINC := Color("a8b4bc")
const IRON := Color("4a4450")
const RED := Color("c23a2e")
const YELLOW := Color("f0b838")
const BLUE := Color("2f5a9a")
const PINK := Color("e8809a")
const GREEN := Color("3f8a62")


## Concrete road with expansion joints.
static func road() -> ImageTexture:
	return _finish(_road())


## The same road with a crack running across it, so neighbouring tiles join up.
static func road_cracked() -> ImageTexture:
	var image := _road()
	var rows: Array[int] = [8, 8, 9, 9, 9, 10, 9, 8, 7, 7, 6, 7, 7, 8, 8, 8]
	for x: int in TILE:
		image.set_pixel(x, rows[x], CONCRETE.darkened(0.28))
	return _finish(image)


## Sidewalk slabs, 1 m square.
static func sidewalk() -> ImageTexture:
	var image := _speckled(PAVEMENT, 0.04, 21)
	_rect(image, Rect2i(0, 0, TILE, 1), PAVEMENT.darkened(0.2))
	_rect(image, Rect2i(0, 0, 1, TILE), PAVEMENT.darkened(0.2))
	return _finish(image)


## Packed dirt with pebbles.
static func dirt() -> ImageTexture:
	var image := _speckled(SOIL, 0.07, 31)
	_scatter(image, SOIL.lightened(0.2), 7, 32)
	_scatter(image, SOIL.darkened(0.25), 7, 33)
	return _finish(image)


## Patchy grass.
static func grass() -> ImageTexture:
	var image := _speckled(LEAF, 0.08, 41)
	var rng := _rng(42)
	for blade: int in 14:
		var at := Vector2i(rng.randi_range(0, 15), rng.randi_range(1, 15))
		image.set_pixelv(at, LEAF.lightened(0.25))
		image.set_pixelv(at + Vector2i(0, -1), LEAF.lightened(0.15))
	_scatter(image, SOIL, 4, 43)
	return _finish(image)


## Bare hollow-block wall: staggered blocks with mortar lines.
static func hollow_block() -> ImageTexture:
	var image := _speckled(BLOCK, 0.05, 51)
	var mortar := BLOCK.darkened(0.28)
	for y: int in TILE:
		var row := y / 4
		for x: int in TILE:
			if y % 4 == 3 or (x + row * 4) % 8 == 0:
				image.set_pixel(x, y, mortar)
			elif y % 4 == 0:
				image.set_pixel(x, y, BLOCK.lightened(0.1))
	return _finish(image)


## Painted concrete wall with a few chips showing the cement underneath.
static func painted_wall(paint: Color) -> ImageTexture:
	var image := _speckled(paint, 0.025, 61)
	var rng := _rng(62)
	for chip: int in 3:
		var at := Vector2i(rng.randi_range(0, 13), rng.randi_range(0, 14))
		_rect(image, Rect2i(at, Vector2i(rng.randi_range(1, 2), 1)), BLOCK)
	return _finish(image)


## Rusty corrugated iron roofing.
static func yero_rusty() -> ImageTexture:
	var image := _yero(ZINC.darkened(0.15))
	var rng := _rng(71)
	# Rust runs down the ridges in uneven streaks.
	for x: int in TILE:
		var start := rng.randi_range(0, TILE - 1)
		for step: int in rng.randi_range(2, 11):
			var y := (start + step) % TILE
			image.set_pixel(x, y, image.get_pixel(x, y).lerp(RUST, rng.randf_range(0.35, 0.7)))
	return _finish(image)


## New corrugated iron roofing; tint it for painted roofs.
static func yero_fresh() -> ImageTexture:
	return _finish(_yero(ZINC))


## Horizontal wood planks with grain and nails.
static func wood_planks() -> ImageTexture:
	var image := _speckled(WOOD, 0.05, 81)
	var rng := _rng(82)
	for plank: int in 4:
		var top := plank * 4
		_rect(image, Rect2i(0, top, TILE, 1), WOOD.lightened(0.15))
		_rect(image, Rect2i(0, top + 3, TILE, 1), WOOD.darkened(0.35))
		_rect(image, Rect2i(rng.randi_range(1, 8), top + rng.randi_range(1, 2), rng.randi_range(3, 6), 1), WOOD.darkened(0.18))
		image.set_pixel((plank * 7 + 2) % TILE, top + 1, IRON)
	return _finish(image)


## Capiz shell window: a wooden lattice of pearly panes.
static func capiz_window() -> ImageTexture:
	var image := _blank(TILE, TILE)
	var rng := _rng(91)
	var shells: Array[Color] = [CREAM, CREAM.lightened(0.3), Color("e8d8c8"), Color("d8e0c8")]
	for row: int in 4:
		for column: int in 4:
			_rect(image, Rect2i(column * 4, row * 4, 4, 4), shells[rng.randi_range(0, 3)])
			image.set_pixel(column * 4 + 1, row * 4 + 1, Color.WHITE)
	for y: int in TILE:
		for x: int in TILE:
			if x % 4 == 0 or y % 4 == 0 or x == 15 or y == 15:
				image.set_pixel(x, y, WOOD.darkened(0.2))
	return _finish(image)


## Iron window grille on a transparent background.
static func window_grille() -> ImageTexture:
	var image := _blank(TILE, TILE)
	for x: int in range(1, TILE, 4):
		_rect(image, Rect2i(x, 0, 1, TILE), IRON)
	for y: int in [0, 8, 15]:
		_rect(image, Rect2i(0, y, TILE, 1), IRON)
	for x: int in range(3, TILE, 8):
		for offset: Vector2i in [Vector2i(0, 7), Vector2i(-1, 8), Vector2i(1, 8), Vector2i(0, 9)]:
			image.set_pixelv(Vector2i(x, 0) + offset, IRON.lightened(0.2))
	return _finish(image)


## What shows behind the sari-sari store grille: shelves of jars and hanging sachets. 32x16.
static func store_shelves() -> ImageTexture:
	var image := _blank(32, TILE)
	image.fill(Color("3a2418"))
	var rng := _rng(95)
	var goods: Array[Color] = [RED, YELLOW, BLUE, PINK, GREEN, CREAM]
	for x: int in range(1, 31, 2):
		_rect(image, Rect2i(x, 0, 1, rng.randi_range(2, 4)), goods[rng.randi_range(0, 5)])
	for shelf: int in [9, 15]:
		_rect(image, Rect2i(0, shelf, 32, 1), WOOD)
		for x: int in range(1, 29, 4):
			var color := goods[rng.randi_range(0, 5)]
			var height := rng.randi_range(3, 4)
			_rect(image, Rect2i(x, shelf - height, 3, height), color)
			_rect(image, Rect2i(x, shelf - height, 3, 1), color.lightened(0.45))
	return _finish(image)


## The hand-painted sari-sari store sign. 64x24.
static func store_sign() -> ImageTexture:
	var image := _blank(64, 24)
	image.fill(CREAM)
	_rect(image, Rect2i(1, 1, 62, 22), RED)
	PixelFont.draw_centered(image, "ALING BINING", 5, YELLOW)
	PixelFont.draw_centered(image, "SARI-SARI STORE", 14, Color.WHITE)
	return _finish(image)


## A hand-painted direction board for the way out of an area. 48x16.
static func direction_sign(text: String) -> ImageTexture:
	var image := _blank(48, 16)
	image.fill(CREAM)
	_rect(image, Rect2i(1, 1, 46, 14), BLUE)
	PixelFont.draw_centered(image, text, 5, Color.WHITE)
	return _finish(image)


## Poster for an invented soft drink. 32x32.
static func soda_poster() -> ImageTexture:
	var image := _poster(YELLOW, BLUE)
	PixelFont.draw_centered(image, "SINAG", 4, RED)
	PixelFont.draw_centered(image, "SODA", 11, BLUE)
	_rect(image, Rect2i(15, 18, 2, 3), GREEN.darkened(0.2))
	_rect(image, Rect2i(13, 21, 6, 8), GREEN)
	_rect(image, Rect2i(13, 23, 6, 3), CREAM)
	return _finish(image)


## The wall warning every barangay has. 32x32.
static func bawal_sign() -> ImageTexture:
	var image := _poster(CHALK, RED)
	PixelFont.draw_centered(image, "BAWAL", 5, RED)
	PixelFont.draw_centered(image, "UMIHI", 13, RED)
	PixelFont.draw_centered(image, "DITO!", 21, INK)
	return _finish(image)


## Poster for the barangay fiesta, with little flags. 32x32.
static func fiesta_poster() -> ImageTexture:
	var image := _poster(PINK, CREAM)
	var flags: Array[Color] = [YELLOW, BLUE, GREEN, RED]
	for index: int in 6:
		var x := 3 + index * 5
		_rect(image, Rect2i(x, 3, 3, 2), flags[index % 4])
		image.set_pixel(x + 1, 5, flags[index % 4])
	PixelFont.draw_centered(image, "PIYESTA", 10, INK)
	PixelFont.draw_centered(image, "NA!", 17, Color.WHITE)
	PixelFont.draw_centered(image, "1996", 24, INK)
	return _finish(image)


## The painted side panel of the jeepney. 64x16.
static func jeepney_side() -> ImageTexture:
	var image := _speckled(ZINC.lightened(0.25), 0.02, 101, 64, TILE)
	_rect(image, Rect2i(0, 1, 64, 3), RED)
	_rect(image, Rect2i(0, 4, 64, 1), YELLOW)
	_rect(image, Rect2i(0, 12, 64, 2), BLUE)
	_rect(image, Rect2i(0, 14, 64, 2), IRON)
	for step: int in 5:
		_rect(image, Rect2i(step * 3, 5 + step, 2, 7 - step), GREEN)
		_rect(image, Rect2i(62 - step * 3, 5 + step, 2, 7 - step), GREEN)
	PixelFont.draw_centered(image, "SINTA", 6, RED.darkened(0.2))
	return _finish(image)


## Chalk basketball key and arc drawn on the road, hoop at the top edge. 80x56.
static func chalk_court() -> ImageTexture:
	var image := _blank(80, 56)
	_frame(image, Rect2i(0, 0, 80, 56), CHALK)
	_frame(image, Rect2i(28, 0, 24, 28), CHALK)
	_arc(image, Vector2(40, 28), 11.0, CHALK)
	_arc(image, Vector2(40, 4), 36.0, CHALK)
	return _finish(image)


## Chalk piko grid, hopped from left to right: single, single, double, single, double, single. 64x32.
static func piko_grid() -> ImageTexture:
	var image := _blank(64, 32)
	var number := 1
	for column: int in 6:
		var left := 1 + column * 10
		var tops: Array[int] = [11]
		if column == 2 or column == 4:
			tops = [6, 16]
		for top: int in tops:
			_frame(image, Rect2i(left, top, 11, 11), CHALK)
			PixelFont.draw(image, str(number), Vector2i(left + 4, top + 3), CHALK)
			number += 1
	return _finish(image)


## Lupa: the school yard's dry, trampled earth. Paler than the street's verge, with cracks and pebbles.
static func lupa() -> ImageTexture:
	var image := _speckled(Color("9c7c5a"), 0.06, 141)
	_scatter(image, SOIL.lightened(0.35), 8, 142)
	_scatter(image, SOIL.darkened(0.3), 9, 143)
	var rng := _rng(144)
	for crack: int in 3:
		var at := Vector2i(rng.randi_range(1, 10), rng.randi_range(1, 13))
		for step: int in rng.randi_range(2, 4):
			image.set_pixelv(at + Vector2i(step, step % 2), SOIL.darkened(0.4))
	return _finish(image)


## Jalousie window: slanted glass louvres in a painted frame. 16x16.
static func jalousie_window() -> ImageTexture:
	var image := _blank(TILE, TILE)
	var glass := Color("a8c8c0")
	for slat: int in 5:
		var top := 1 + slat * 3
		_rect(image, Rect2i(1, top, 14, 1), glass.lightened(0.35))
		_rect(image, Rect2i(1, top + 1, 14, 1), glass)
		_rect(image, Rect2i(1, top + 2, 14, 1), glass.darkened(0.35))
	_frame(image, Rect2i(0, 0, TILE, TILE), GREEN.darkened(0.2))
	_rect(image, Rect2i(7, 1, 2, 14), GREEN.darkened(0.2))
	return _finish(image)


## The national flag: blue over red, a white triangle at the hoist with a sun and three stars. 24x12.
static func flag() -> ImageTexture:
	var image := _blank(24, 12)
	_rect(image, Rect2i(0, 0, 24, 6), BLUE)
	_rect(image, Rect2i(0, 6, 24, 6), RED)
	for column: int in 10:
		var half := 6 - int(column * 0.6)
		_rect(image, Rect2i(column, 6 - half, 1, half * 2), Color.WHITE)
	for star: Vector2i in [Vector2i(1, 2), Vector2i(1, 9), Vector2i(7, 5), Vector2i(3, 5), Vector2i(3, 6)]:
		image.set_pixelv(star, YELLOW)
	return _finish(image)


## Chalk doodles on the ground: a tic-tac-toe game in progress and a sun. 48x24.
static func chalk_doodles() -> ImageTexture:
	var image := _blank(48, 24)
	for line: int in [6, 12]:
		_rect(image, Rect2i(1, line, 17, 1), CHALK)
		_rect(image, Rect2i(line, 1, 1, 17), CHALK)
	for cross: Vector2i in [Vector2i(2, 2), Vector2i(8, 8), Vector2i(14, 2)]:
		for step: int in 3:
			image.set_pixelv(cross + Vector2i(step, step), CHALK)
			image.set_pixelv(cross + Vector2i(2 - step, step), CHALK)
	for ring: Vector2i in [Vector2i(8, 2), Vector2i(2, 14)]:
		_frame(image, Rect2i(ring, Vector2i(3, 3)), CHALK)
	_frame(image, Rect2i(30, 6, 7, 7), CHALK)
	for ray: Vector2i in [Vector2i(33, 3), Vector2i(33, 15), Vector2i(27, 9), Vector2i(39, 9)]:
		image.set_pixelv(ray, CHALK)
	return _finish(image)


## Dense leaves for trees and bushes.
static func leaves() -> ImageTexture:
	var image := _speckled(LEAF.darkened(0.15), 0.1, 111)
	var rng := _rng(112)
	for leaf: int in 16:
		var at := Vector2i(rng.randi_range(0, 13), rng.randi_range(0, 14))
		_rect(image, Rect2i(at, Vector2i(3, 1)), LEAF.lightened(rng.randf_range(0.05, 0.3)))
		image.set_pixelv(at + Vector2i(1, 1), LEAF.darkened(0.35))
	return _finish(image)


## A plant growing in an old tin can, on a transparent background.
static func plant_in_can(can: Color) -> ImageTexture:
	var image := _blank(TILE, TILE)
	var rng := _rng(121)
	for leaf: int in 9:
		var at := Vector2i(rng.randi_range(4, 9), rng.randi_range(5, 9))
		_rect(image, Rect2i(at, Vector2i(3, 2)), LEAF.lightened(rng.randf_range(-0.1, 0.3)))
	for flower: Vector2i in [Vector2i(5, 6), Vector2i(9, 8)]:
		image.set_pixelv(flower, RED)
	_rect(image, Rect2i(5, 11, 6, 4), can)
	_rect(image, Rect2i(5, 11, 6, 1), ZINC)
	_rect(image, Rect2i(5, 13, 6, 1), can.lightened(0.3))
	_rect(image, Rect2i(9, 12, 2, 3), can.darkened(0.25))
	outline(image, INK)
	return _finish(image)


## A junk item lying in the street: &"bote", &"dyaryo" or &"tansan".
static func junk(kind: StringName) -> ImageTexture:
	var image := _blank(TILE, TILE)
	match kind:
		&"dyaryo":
			_rect(image, Rect2i(3, 10, 10, 5), CREAM)
			for y: int in [11, 13]:
				_rect(image, Rect2i(4, y, 8, 1), CREAM.darkened(0.3))
			_rect(image, Rect2i(8, 10, 1, 5), RED)
		&"tansan":
			var caps: Array[Color] = [YELLOW, RED, ZINC]
			var spots: Array[Vector2i] = [Vector2i(2, 12), Vector2i(11, 12), Vector2i(7, 10)]
			for index: int in 3:
				_rect(image, Rect2i(spots[index], Vector2i(3, 3)), caps[index])
				image.set_pixelv(spots[index], Color.WHITE)
		_:
			_rect(image, Rect2i(7, 6, 2, 1), RED)
			_rect(image, Rect2i(7, 7, 2, 2), GREEN)
			_rect(image, Rect2i(6, 9, 4, 6), GREEN)
			_rect(image, Rect2i(6, 11, 4, 2), CREAM)
			_rect(image, Rect2i(7, 9, 1, 6), GREEN.lightened(0.45))
	outline(image, INK)
	return _finish(image)


## Surrounds every opaque shape with a 1 px line on the transparent pixels touching it.
static func outline(image: Image, color: Color) -> void:
	var source := image.duplicate() as Image
	var bounds := Rect2i(Vector2i.ZERO, source.get_size())
	for y: int in bounds.size.y:
		for x: int in bounds.size.x:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := Vector2i(x, y) + step
				if bounds.has_point(next) and source.get_pixelv(next).a > 0.0:
					image.set_pixel(x, y, color)
					break


static func _road() -> Image:
	var image := _speckled(CONCRETE, 0.04, 11)
	_rect(image, Rect2i(0, 0, TILE, 1), CONCRETE.darkened(0.12))
	return image


static func _yero(base: Color) -> Image:
	var image := _blank(TILE, TILE)
	var ridges: Array[Color] = [base.lightened(0.25), base, base.darkened(0.28), base]
	for x: int in TILE:
		_rect(image, Rect2i(x, 0, 1, TILE), ridges[x % 4])
	_rect(image, Rect2i(0, 15, TILE, 1), base.darkened(0.4))
	for x: int in range(0, TILE, 8):
		image.set_pixel(x, 13, IRON)
	return image


static func _poster(paper: Color, border: Color) -> Image:
	var image := _blank(32, 32)
	image.fill(border)
	_rect(image, Rect2i(1, 1, 30, 30), paper)
	return image


static func _blank(width: int, height: int) -> Image:
	return Image.create(width, height, false, Image.FORMAT_RGBA8)


## A tile of one colour broken up into three close tones.
static func _speckled(base: Color, spread: float, seed_value: int, width: int = TILE, height: int = TILE) -> Image:
	var image := _blank(width, height)
	var rng := _rng(seed_value)
	var tones: Array[Color] = [base, base, base.lightened(spread), base.darkened(spread)]
	for y: int in height:
		for x: int in width:
			image.set_pixel(x, y, tones[rng.randi_range(0, 3)])
	return image


static func _scatter(image: Image, color: Color, count: int, seed_value: int) -> void:
	var rng := _rng(seed_value)
	for pebble: int in count:
		image.set_pixel(rng.randi_range(0, image.get_width() - 1), rng.randi_range(0, image.get_height() - 1), color)


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


static func _rect(image: Image, rect: Rect2i, color: Color) -> void:
	image.fill_rect(rect, color)


static func _frame(image: Image, rect: Rect2i, color: Color) -> void:
	_rect(image, Rect2i(rect.position, Vector2i(rect.size.x, 1)), color)
	_rect(image, Rect2i(rect.position.x, rect.end.y - 1, rect.size.x, 1), color)
	_rect(image, Rect2i(rect.position, Vector2i(1, rect.size.y)), color)
	_rect(image, Rect2i(rect.end.x - 1, rect.position.y, 1, rect.size.y), color)


## The lower half of a circle.
static func _arc(image: Image, center: Vector2, radius: float, color: Color) -> void:
	var steps := int(radius * 4.0)
	for step: int in steps + 1:
		var point := Vector2i((center + Vector2.from_angle(PI * step / steps) * radius).round())
		if Rect2i(Vector2i.ZERO, image.get_size()).has_point(point):
			image.set_pixelv(point, color)


static func _finish(image: Image) -> ImageTexture:
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

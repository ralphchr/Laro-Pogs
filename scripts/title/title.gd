extends Control
## Owner: feat/title. The first thing the player sees: the logo over a golden-hour sky, with a row
## of bobbing pogs. All art is drawn in code from the PixelTextures palette.

const _LOGO := "LARO, POGS!"
## Screen pixels per art pixel.
const _LOGO_SCALE := 14
const _POG_SCALE := 5
## Width and height of one pog, in art pixels.
const _POG_SIZE := 16
const _POG_COLORS: Array[Color] = [
	PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.GREEN, PixelTextures.BLUE, PixelTextures.PINK,
]
const _BOB_HEIGHT := 6.0
## Radians per second.
const _BOB_SPEED := 2.0
## How far each pog trails the one on its left, in radians.
const _BOB_LAG := 0.9

var _pog_textures: Array[ImageTexture] = []
var _time := 0.0

@onready var _sky: TextureRect = %Sky
@onready var _logo: TextureRect = %Logo
@onready var _pogs: Control = %Pogs


func _ready() -> void:
	_sky.texture = _sky_art()
	_logo.texture = _logo_art()
	_logo.custom_minimum_size = _logo.texture.get_size() * _LOGO_SCALE
	for color: Color in _POG_COLORS:
		_pog_textures.append(_pog_art(color))
	_pogs.draw.connect(_draw_pogs)


func _process(delta: float) -> void:
	_time += delta
	_pogs.queue_redraw()


func _draw_pogs() -> void:
	var drawn := Vector2.ONE * _POG_SIZE * _POG_SCALE
	var slot := _pogs.size.x / _pog_textures.size()
	for i: int in _pog_textures.size():
		var bob := sin(_time * _BOB_SPEED - i * _BOB_LAG) * _BOB_HEIGHT
		var at := Vector2(slot * (i + 0.5), _pogs.size.y / 2.0 + bob) - drawn / 2.0
		_pogs.draw_texture_rect(_pog_textures[i], Rect2(at.round(), drawn), false)


## Bands of late-afternoon sky over a strip of bare soil, one pixel per band.
static func _sky_art() -> ImageTexture:
	var bands: Array[Color] = [
		PixelTextures.RUST.darkened(0.2),
		PixelTextures.RUST,
		PixelTextures.RUST.lerp(PixelTextures.PINK, 0.5),
		PixelTextures.PINK,
		PixelTextures.PINK.lerp(PixelTextures.YELLOW, 0.5),
		PixelTextures.YELLOW,
		PixelTextures.YELLOW.lerp(PixelTextures.CREAM, 0.5),
		PixelTextures.CREAM,
		PixelTextures.SOIL,
		PixelTextures.SOIL.darkened(0.2),
	]
	var image := Image.create(1, bands.size(), false, Image.FORMAT_RGBA8)
	for y: int in bands.size():
		image.set_pixel(0, y, bands[y])
	return ImageTexture.create_from_image(image)


## The game's name in the pixel font, with a 1 px drop shadow.
static func _logo_art() -> ImageTexture:
	var image := Image.create(PixelFont.width(_LOGO) + 1, PixelFont.GLYPH_HEIGHT + 1, false, Image.FORMAT_RGBA8)
	_draw_logo_layer(image, Vector2i.ONE, PixelTextures.INK)
	_draw_logo_layer(image, Vector2i.ZERO, PixelTextures.CHALK)
	return ImageTexture.create_from_image(image)


static func _draw_logo_layer(image: Image, origin: Vector2i, color: Color) -> void:
	PixelFont.draw(image, _LOGO, origin, color)
	# PixelFont has no comma, so its two pixels go in the blank left after "LARO".
	var comma := origin + Vector2i(PixelFont.width("LARO") + 1, 0)
	image.set_pixelv(comma + Vector2i(1, 3), color)
	image.set_pixelv(comma + Vector2i(0, 4), color)


## A round cap seen from above: a coloured face, a chalk ring and an ink outline.
static func _pog_art(color: Color) -> ImageTexture:
	var image := Image.create(_POG_SIZE, _POG_SIZE, false, Image.FORMAT_RGBA8)
	var center := Vector2.ONE * _POG_SIZE / 2.0
	for y: int in _POG_SIZE:
		for x: int in _POG_SIZE:
			var distance := (Vector2(x, y) + Vector2(0.5, 0.5)).distance_to(center)
			if distance <= 7.0:
				var ring := distance > 3.5 and distance <= 5.0
				image.set_pixel(x, y, PixelTextures.CHALK if ring else color)
	PixelTextures.outline(image, PixelTextures.INK)
	return ImageTexture.create_from_image(image)

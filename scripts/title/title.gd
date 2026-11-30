extends Control
## Owner: feat/title. The first thing the player sees: the logo over a golden-hour sky, with a row
## of bobbing pogs, and the way into the game: continue the save or type a name for a new one.
## All art is drawn in code from the PixelTextures palette.

## Longest name the player can have.
const NAME_MAX := 12
## Filled in for a controller player, who has no way to type one.
const PAD_NAME := "Jojo"

const _SETTINGS_MENU := preload("res://scenes/menus/settings_menu.tscn")
const _HOW_TO_PLAY := preload("res://scenes/menus/how_to_play.tscn")
const _CREDITS := preload("res://scenes/menus/credits.tscn")
const _LOGO :="LARO, POGS!"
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
## Whether the last button pressed was on a controller.
var _on_pad := false

@onready var _sky: TextureRect = %Sky
@onready var _logo: TextureRect = %Logo
@onready var _pogs: Control = %Pogs
@onready var _continue: Button = %Continue
@onready var _name: LineEdit = %Name
@onready var _new_game: Button = %NewGame
@onready var _message: Label = %Message
@onready var _menu: Control = %Menu
@onready var _confirm: Control = %Confirm
@onready var _yes: Button = %Yes
@onready var _no: Button = %No


## The name as it is saved: no spaces at the ends, at most NAME_MAX characters. "" if there is none.
static func clean_name(text: String) -> String:
	return text.strip_edges().left(NAME_MAX).strip_edges()


func _ready() -> void:
	Settings.load_and_apply()
	_add_settings_button()
	_sky.texture = _sky_art()
	_logo.texture = _logo_art()
	_logo.custom_minimum_size = _logo.texture.get_size() * _LOGO_SCALE
	for color: Color in _POG_COLORS:
		_pog_textures.append(_pog_art(color))
	_pogs.draw.connect(_draw_pogs)
	_name.max_length = NAME_MAX
	_name.text_submitted.connect(func(_text: String) -> void: _on_new_game_pressed())
	_new_game.pressed.connect(_on_new_game_pressed)
	_continue.pressed.connect(_on_continue_pressed)
	_yes.pressed.connect(_start_new_game)
	_no.pressed.connect(_close_confirm)
	Audio.play_music(Audio.MUSIC_TITLE)
	_continue.visible = GameState.has_save()
	if _continue.visible:
		_continue.grab_focus()
	else:
		_name.grab_focus()


func _process(delta: float) -> void:
	_time += delta
	_pogs.queue_redraw()


func _input(event: InputEvent) -> void:
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton
			or event is InputEventJoypadButton):
		_on_pad = event is InputEventJoypadButton


func _unhandled_input(event: InputEvent) -> void:
	if _confirm.visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_confirm()


func _on_new_game_pressed() -> void:
	if clean_name(_name.text).is_empty():
		if _on_pad:
			_name.text = PAD_NAME
			_message.text = "You'll play as %s. Press New game again." % PAD_NAME
			_new_game.grab_focus()
		else:
			_message.text = "Type your name first"
			_name.grab_focus()
		return
	if not GameState.has_save():
		_start_new_game()
		return
	# Hiding the menu keeps focus inside the question. "No" gets it, so a double press is harmless.
	_menu.hide()
	_confirm.show()
	_no.grab_focus()


func _close_confirm() -> void:
	Audio.play_sfx(Audio.SFX_UI_BACK)
	_confirm.hide()
	_menu.show()
	_new_game.grab_focus()


func _start_new_game() -> void:
	SceneFlow.new_game(clean_name(_name.text))


func _on_continue_pressed() -> void:
	if not SceneFlow.continue_game():
		_message.text = "Couldn't read the save. Start a new game."


## Under New game.
func _add_settings_button() -> void:
	var after: Control = _new_game
	for entry: Array in [["Settings", _SETTINGS_MENU], ["How to play", _HOW_TO_PLAY], ["Credits", _CREDITS]]:
		var button := Button.new()
		button.name = String(entry[0]).replace(" ", "")
		button.text = entry[0]
		var scene: PackedScene = entry[1]
		button.pressed.connect(func() -> void:
			SettingsMenu.open_over(self, scene.instantiate() as MenuScreen, _menu, button))
		after.add_sibling(button)
		after = button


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

class_name PixelSprites
extends RefCounted
## Owner: feat/overworld. Code-generated pixel-art characters (GDD §7).
## Scale: 16 px = 1 m. Sprite3D nodes showing these frames use pixel_size = 1.0 / 16.0.
## Animations: idle_down, idle_up, idle_left, idle_right, walk_down, walk_up, walk_left, walk_right.
## Hair styles: 0 short, 1 long, 2 cap (in the shorts colour), 3 bald.

const ANIMATIONS: Array[StringName] = [
	&"idle_down", &"idle_up", &"idle_left", &"idle_right",
	&"walk_down", &"walk_up", &"walk_left", &"walk_right",
]

const WIDTH := 16
const KID_HEIGHT := 24
const ADULT_HEIGHT := 32
const IDLE_FRAMES := 2
const WALK_FRAMES := 4
const IDLE_FPS := 2.0
const WALK_FPS := 8.0

const HEAD_TOP := 2
const HEAD_HEIGHT := 11
const SHOES := Color("5a3a2a")


## All eight animations for a character.
static func character_frames(look: CharacterLook) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for animation: StringName in ANIMATIONS:
		var parts := String(animation).split("_")
		var walking := parts[0] == "walk"
		frames.add_animation(animation)
		frames.set_animation_speed(animation, WALK_FPS if walking else IDLE_FPS)
		for step: int in (WALK_FRAMES if walking else IDLE_FRAMES):
			var image := _frame(look, parts[1], walking, step)
			frames.add_frame(animation, ImageTexture.create_from_image(image))
	return frames


static func _frame(look: CharacterLook, direction: String, walking: bool, step: int) -> Image:
	var height := ADULT_HEIGHT if look.is_adult else KID_HEIGHT
	var image := Image.create(WIDTH, height, false, Image.FORMAT_RGBA8)
	var side := direction == "left" or direction == "right"
	# Walking rises on the passing frames; standing still sinks a little, like breathing.
	var bob := 0
	if walking and step % 2 == 1:
		bob = -1
	elif not walking and step == 1:
		bob = 1
	var torso_top := HEAD_TOP + HEAD_HEIGHT
	var hip := torso_top + (9 if look.is_adult else 5)
	if side:
		_side_legs(image, look, hip, walking, step)
		_side_torso(image, look, torso_top + bob, hip - torso_top, walking, step)
	else:
		_front_legs(image, look, hip, walking, step)
		_front_torso(image, look, torso_top + bob, hip - torso_top, walking, step)
	_head(image, look, direction, HEAD_TOP + bob)
	PixelTextures.outline(image, PixelTextures.INK)
	# Side views are drawn facing left.
	if direction == "right":
		image.flip_x()
	return image


static func _front_legs(image: Image, look: CharacterLook, hip: int, walking: bool, step: int) -> void:
	_block(image, Rect2i(5, hip - 1, 6, 2), look.shorts)
	for leg: int in 2:
		var lifted := 1 if walking and step == leg * 2 else 0
		_leg(image, look, 5 + leg * 4, hip, lifted, look.skin)


static func _side_legs(image: Image, look: CharacterLook, hip: int, walking: bool, step: int) -> void:
	var near_x := 7
	var far_x := 7
	if walking and step % 2 == 0:
		near_x = 5 if step == 0 else 9
		far_x = 14 - near_x
	_leg(image, look, far_x, hip, 0, look.skin.darkened(0.25))
	_leg(image, look, near_x, hip, 0, look.skin)
	_block(image, Rect2i(6, hip - 1, 4, 2), look.shorts)


## A two-pixel-wide leg from the hip to the foot: shorts (long trousers on adults), skin, tsinelas.
static func _leg(image: Image, look: CharacterLook, x: int, hip: int, lifted: int, skin: Color) -> void:
	var foot := image.get_height() - 2 - lifted
	_block(image, Rect2i(x, hip, 2, foot - hip), skin)
	var cloth := foot - hip if look.is_adult else 2
	_block(image, Rect2i(x, hip, 2, cloth), look.shorts)
	_block(image, Rect2i(x, foot, 2, 1), SHOES)


static func _front_torso(image: Image, look: CharacterLook, top: int, length: int, walking: bool, step: int) -> void:
	_block(image, Rect2i(4, top, 8, length), look.shirt)
	_block(image, Rect2i(4, top + length - 1, 8, 1), look.shirt.darkened(0.25))
	for arm: int in 2:
		var swing := -1 if walking and step == (1 - arm) * 2 else 0
		var x := 3 + arm * 9
		_block(image, Rect2i(x, top + swing, 1, 2), look.shirt.darkened(0.15))
		_block(image, Rect2i(x, top + 2 + swing, 1, length - 2), look.skin)


static func _side_torso(image: Image, look: CharacterLook, top: int, length: int, walking: bool, step: int) -> void:
	_block(image, Rect2i(5, top, 6, length), look.shirt)
	var swing := 0
	if walking and step % 2 == 0:
		swing = 2 if step == 0 else -2
	_block(image, Rect2i(7 + swing / 2, top, 2, 3), look.shirt.darkened(0.3))
	_block(image, Rect2i(7 + swing, top + 3, 2, length - 3), look.skin)


static func _head(image: Image, look: CharacterLook, direction: String, top: int) -> void:
	_rounded(image, Rect2i(3, top, 10, HEAD_HEIGHT), look.skin)
	_block(image, Rect2i(5, top + HEAD_HEIGHT - 1, 6, 1), look.skin.darkened(0.25))
	var eye_row := top + 6
	var blush := look.skin.lerp(Color("e0605a"), 0.4)
	var mouth := look.skin.darkened(0.45)
	if direction == "down":
		for x: int in [5, 10]:
			_block(image, Rect2i(x, eye_row, 1, 2), PixelTextures.INK)
		for x: int in [4, 11]:
			image.set_pixel(x, eye_row + 2, blush)
		_block(image, Rect2i(7, eye_row + 3, 2, 1), mouth)
	elif direction != "up":
		_block(image, Rect2i(4, eye_row, 1, 2), PixelTextures.INK)
		image.set_pixel(2, eye_row + 1, look.skin)
		image.set_pixel(6, eye_row + 2, blush)
		_block(image, Rect2i(4, eye_row + 3, 2, 1), mouth)
	_hair(image, look, direction, top)


static func _hair(image: Image, look: CharacterLook, direction: String, top: int) -> void:
	var front := direction == "down"
	var back := direction == "up"
	var hair := look.hair
	var shine := hair.lightened(0.25)
	match look.hair_style:
		0:
			_rounded(image, Rect2i(3, top, 10, 9 if back else 4), hair)
			if front:
				_block(image, Rect2i(3, top + 4, 1, 2), hair)
				_block(image, Rect2i(12, top + 4, 1, 2), hair)
				_block(image, Rect2i(4, top + 4, 3, 1), hair)
			elif not back:
				_block(image, Rect2i(8, top + 4, 5, 4), hair)
			_block(image, Rect2i(5, top + 1, 2, 1), shine)
		1:
			_rounded(image, Rect2i(3, top, 10, 4), hair)
			if back:
				_rounded(image, Rect2i(2, top + 1, 12, 13), hair)
			elif front:
				_block(image, Rect2i(2, top + 2, 2, 12), hair)
				_block(image, Rect2i(12, top + 2, 2, 12), hair)
				_block(image, Rect2i(8, top + 4, 4, 1), hair)
			else:
				_block(image, Rect2i(8, top + 2, 6, 12), hair)
			_block(image, Rect2i(5, top + 1, 3, 1), shine)
		2:
			var cap := look.shorts.lightened(0.2)
			if back:
				_block(image, Rect2i(3, top + 3, 10, 7), hair)
			elif front:
				_block(image, Rect2i(3, top + 4, 1, 2), hair)
				_block(image, Rect2i(12, top + 4, 1, 2), hair)
			else:
				_block(image, Rect2i(8, top + 4, 5, 4), hair)
			_rounded(image, Rect2i(3, top - 1, 10, 4), cap)
			if front:
				_block(image, Rect2i(3, top + 3, 10, 1), cap.darkened(0.35))
			elif not back:
				_block(image, Rect2i(1, top + 3, 8, 1), cap.darkened(0.35))
			_block(image, Rect2i(6, top, 2, 1), cap.lightened(0.35))
		_:
			# Bald on top, with a thin fringe over the ears and round the nape.
			var fringe := hair.lerp(look.skin, 0.4)
			if back:
				_rounded(image, Rect2i(3, top + 7, 10, 3), fringe)
			elif front:
				_block(image, Rect2i(3, top + 4, 1, 3), fringe)
				_block(image, Rect2i(12, top + 4, 1, 3), fringe)
			else:
				_rounded(image, Rect2i(9, top + 6, 4, 3), fringe)
			_block(image, Rect2i(5, top + 1, 2, 1), look.skin.lightened(0.35))


## Fills a rectangle in two tones: the colour, with its right-hand column in shade.
static func _block(image: Image, rect: Rect2i, color: Color) -> void:
	image.fill_rect(rect, color)
	if rect.size.x > 1:
		image.fill_rect(Rect2i(rect.end.x - 1, rect.position.y, 1, rect.size.y), color.darkened(0.22))


## A block with its four corner pixels left untouched, so heads and hair read as round.
static func _rounded(image: Image, rect: Rect2i, color: Color) -> void:
	_block(image, Rect2i(rect.position + Vector2i(1, 0), rect.size - Vector2i(2, 0)), color)
	_block(image, Rect2i(rect.position + Vector2i(0, 1), rect.size - Vector2i(0, 2)), color)

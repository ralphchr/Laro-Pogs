class_name AmbientKid
extends Node3D
## Owner: feat/ambient-games. A background kid at one of the street games that are never playable
## (GDD §2): sipa, holen, teks and patintero. Decoration only: no collision, nothing to interact with,
## no sound. Every frame only moves existing nodes.

enum Act { PATROL, KEEP_UP, CROUCH, WAIT }

const WALK_SPEED := 1.3
const HOP_PERIOD := 0.7
const HOP_HEIGHT := 0.22
const SIPA_RISE := 0.55
const FLICK_CYCLE := 2.4
## The part of a flick cycle the marble or card is in the air or rolling.
const FLICK_SHARE := 0.25
const CROUCH_SCALE := 0.7
const PROP_PIXEL_SIZE := 1.0 / 16.0

var look: CharacterLook
var act: Act = Act.WAIT
## PATROL: the points walked in order, then back. Other acts stay at path[0].
var path: PackedVector3Array = PackedVector3Array([Vector3.ZERO])
## Seconds this kid starts ahead, so a group does not move in step.
var head_start: float = 0.0
## What the kid plays with: the sipa (KEEP_UP) or the marble or card (CROUCH). Optional.
var prop_texture: Texture2D
## CROUCH: where the prop starts and where it ends, relative to the kid.
var flick_from := Vector3(0.35, 0.1, 0.1)
var flick_to := Vector3(0.95, 0.1, 0.1)

var _time := 0.0
var _sprite := AnimatedSprite3D.new()
var _prop := Sprite3D.new()


## Length of the walk along the points, one way.
static func path_length(points: PackedVector3Array) -> float:
	var total := 0.0
	for index: int in range(1, points.size()):
		total += points[index - 1].distance_to(points[index])
	return total


## Where a patroller is after walking this far, going up the points and back.
static func patrol_position(points: PackedVector3Array, distance: float) -> Vector3:
	var length := path_length(points)
	if length <= 0.0:
		return points[0]
	var left := pingpong(distance, length)
	for index: int in range(1, points.size()):
		var leg := points[index - 1].distance_to(points[index])
		if left <= leg and leg > 0.0:
			return points[index - 1].lerp(points[index], left / leg)
		left -= leg
	return points[points.size() - 1]


func _ready() -> void:
	BlockKit.stand_up(_sprite, PixelSprites.KID_HEIGHT)
	BlockKit.add_shadow(self, PixelSprites.KID_HEIGHT)
	_sprite.sprite_frames = PixelSprites.character_frames(look)
	_sprite.animation = &"idle_down"
	add_child(_sprite)
	if prop_texture:
		_prop.texture = prop_texture
		_prop.pixel_size = PROP_PIXEL_SIZE
		_prop.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_prop.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_prop.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		_prop.shaded = false
		add_child(_prop)
		_prop.visible = act == Act.KEEP_UP or act == Act.CROUCH
	_time = head_start
	position = path[0]
	_process(0.0)


func _process(delta: float) -> void:
	_time += delta
	match act:
		Act.PATROL:
			var before := position
			position = patrol_position(path, _time * WALK_SPEED)
			var step := position - before
			if step.length_squared() > 0.0:
				var moving_x := absf(step.x) > absf(step.z)
				var heading := &"walk_down"
				if moving_x:
					heading = &"walk_right" if step.x > 0.0 else &"walk_left"
				elif step.z < 0.0:
					heading = &"walk_up"
				if _sprite.animation != heading or not _sprite.is_playing():
					_sprite.play(heading)
		Act.KEEP_UP:
			var rise := absf(sin(_time * PI / HOP_PERIOD))
			position = path[0] + Vector3(0.0, rise * HOP_HEIGHT, 0.0)
			_prop.position = Vector3(0.3, 0.45 + rise * SIPA_RISE - position.y + path[0].y, 0.05)
		Act.CROUCH:
			_sprite.scale.y = CROUCH_SCALE
			var share := fposmod(_time, FLICK_CYCLE) / FLICK_CYCLE / FLICK_SHARE
			if share < 1.0:
				_prop.position = flick_from.lerp(flick_to, share) + Vector3(0.0, sin(share * PI) * 0.12, 0.0)
			else:
				_prop.position = flick_to
		Act.WAIT:
			pass

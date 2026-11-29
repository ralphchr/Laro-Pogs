class_name PikoKid
extends Node3D
## Owner: feat/overworld. A background kid taking turns on the piko grid (GDD §2). Decoration only:
## no collision and nothing to interact with.

const HOP_TIME := 0.45
const HOP_HEIGHT := 0.35

var look: CharacterLook
## Where the kid waits, followed by the squares in hopping order.
var path: PackedVector3Array
## Seconds this kid starts ahead, so two kids take turns.
var head_start: float = 0.0

var _time := 0.0
var _sprite := AnimatedSprite3D.new()


## Seconds one turn takes: up the path and back.
static func turn_length(points: PackedVector3Array) -> float:
	return (points.size() - 1) * 2 * HOP_TIME


## Where a hopping kid is, this long into a turn.
static func hop_position(points: PackedVector3Array, time: float) -> Vector3:
	var last := points.size() - 1
	var hops := clampf(time / HOP_TIME, 0.0, last * 2.0)
	var hop := mini(int(hops), last * 2 - 1)
	var part := hops - hop
	var from := points[int(pingpong(hop, last))]
	var to := points[int(pingpong(hop + 1, last))]
	return from.lerp(to, part) + Vector3(0.0, sin(part * PI) * HOP_HEIGHT, 0.0)


func _ready() -> void:
	BlockKit.stand_up(_sprite, PixelSprites.KID_HEIGHT)
	BlockKit.add_shadow(self, PixelSprites.KID_HEIGHT)
	_sprite.sprite_frames = PixelSprites.character_frames(look)
	add_child(_sprite)
	_time = head_start
	_process(0.0)


func _process(delta: float) -> void:
	_time += delta
	var turn := turn_length(path)
	var time := fposmod(_time, turn * 2.0)
	if time >= turn:
		position = path[0]
		if _sprite.animation != &"idle_right":
			_sprite.play(&"idle_right")
		return
	var before := position
	position = hop_position(path, time)
	var heading := &"walk_left" if position.x < before.x else &"walk_right"
	_sprite.animation = heading
	_sprite.pause()
	# Legs apart on landing, one foot up in the air.
	_sprite.frame = 2 if position.y > HOP_HEIGHT * 0.4 else 1

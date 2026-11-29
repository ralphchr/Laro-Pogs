class_name CreekDragonfly
extends Sprite3D
## Owner: feat/creek. A dragonfly darting in small loops around the spot where it was placed.

## Offsets this one's path, so the dragonflies don't move together.
var phase: float = 0.0

var _home: Vector3
var _time: float = 0.0


func _ready() -> void:
	_home = position


func _process(delta: float) -> void:
	_time += delta
	var t := _time + phase
	position = _home + Vector3(sin(t * 0.9) * 0.6, sin(t * 3.1) * 0.08, sin(t * 1.7) * 0.3)

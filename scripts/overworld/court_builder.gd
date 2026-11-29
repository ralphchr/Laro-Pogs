class_name CourtBuilder
extends StreetBuilder
## Owner: feat/areas. Builds the basketball court (GDD §2): a painted-semento half court inside
## hollow-block walls, with a hoop nailed to a post. It borrows the street's materials, trees and
## fences, so both areas share one palette. The court runs along x (14 m); the hoop is at the back (-z).

const HALF_WIDTH := 7.0
const BACK_WALL_Z := -5.3
## The wall on the left has a gap for the way back to the street, from GATE_FROM_Z to GATE_TO_Z.
const GATE_FROM_Z := 0.0
const GATE_TO_Z := 2.0
const WALL_HEIGHT := 1.4
## The wall on the right has a gap too, the way into the alley.
const ALLEY_FROM_Z := -2.2
const ALLEY_TO_Z := -0.2
## Invisible blocks stand this far out from the wall's middle, so the player stops at its face.
const LIMIT_X := 7.25
const HOOP_POST := Vector3(0.0, 0.0, -4.55)


func build() -> void:
	_floor()
	_walls()
	BlockKit.hoop(_root, HOOP_POST)
	_bench(Vector3(-5.5, 0.0, -4.6))
	_details()
	_lamps_over_court()
	_foreground()
	_background()
	_court_limits()


func _floor() -> void:
	BlockKit.box(_root, Vector3(70.0, 0.2, 28.0), Vector3(0.0, -0.14, -3.0), BlockKit.tiled(PixelTextures.grass()))
	var semento := BlockKit.tiled(PixelTextures.painted_wall(Color("5f8f86")))
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.1, 9.5), Vector3(0.0, -0.05, BACK_WALL_Z + 4.75), semento)
	# The key, painted red, with the chalk lines over it. The lines are drawn at twice the street's size.
	BlockKit.box(_root, Vector3(3.0, 0.02, 3.5), Vector3(0.0, 0.005, -3.25), BlockKit.tiled(PixelTextures.painted_wall(Color("b8453a"))))
	BlockKit.quad(_root, Vector2(10.0, 7.0), Vector3(0.0, 0.015, -1.5), BlockKit.picture(PixelTextures.chalk_court()), Vector3(-90.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.1, 1.0), Vector3(0.0, -0.06, 4.7), BlockKit.tiled(PixelTextures.dirt()))


func _walls() -> void:
	var length := FRONT_LIMIT_Z - BACK_WALL_Z
	_wall(Vector3(HALF_WIDTH * 2.0 + 0.5, 2.0, 0.25), Vector3(0.0, 1.0, BACK_WALL_Z))
	var posters: Array[ImageTexture] = [PixelTextures.bawal_sign(), PixelTextures.soda_poster(), PixelTextures.fiesta_poster()]
	var places: Array[float] = [-2.6, 3.0, 5.2]
	for index: int in posters.size():
		BlockKit.quad(_root, Vector2(1.7, 1.9), Vector3(places[index], 1.02, BACK_WALL_Z + 0.16), BlockKit.picture(posters[index]))
	_side_wall(-HALF_WIDTH - 0.2, GATE_FROM_Z, GATE_TO_Z)
	_side_wall(HALF_WIDTH + 0.2, ALLEY_FROM_Z, ALLEY_TO_Z)


## A side wall at x with a gate from from_z to to_z.
func _side_wall(x: float, from_z: float, to_z: float) -> void:
	var upper := from_z - BACK_WALL_Z
	_wall(Vector3(0.25, WALL_HEIGHT, upper), Vector3(x, WALL_HEIGHT / 2.0, BACK_WALL_Z + upper / 2.0))
	var lower := FRONT_LIMIT_Z - to_z
	_wall(Vector3(0.25, WALL_HEIGHT, lower), Vector3(x, WALL_HEIGHT / 2.0, to_z + lower / 2.0))
	# The gap is a gate: two posts and a lintel, closed to the player by an unseen block.
	for post_z: float in [from_z - 0.1, to_z + 0.1]:
		BlockKit.box(_root, Vector3(0.3, 2.3, 0.3), Vector3(x, 1.15, post_z), _concrete)
	BlockKit.box(_root, Vector3(0.3, 0.25, to_z - from_z + 0.5), Vector3(x, 2.4, (from_z + to_z) / 2.0), _concrete)


## A hollow-block wall with a concrete cap.
func _wall(size: Vector3, center: Vector3) -> void:
	BlockKit.box(_root, size, center, _block)
	BlockKit.box(_root, Vector3(maxf(size.x, 0.4), 0.12, maxf(size.z, 0.4)), center + Vector3(0.0, size.y / 2.0 + 0.06, 0.0), _concrete)


## A deflated ball, a pair of tsinelas, a hopscotch left in chalk.
func _details() -> void:
	BlockKit.cylinder(_root, 0.22, 0.05, Vector3(2.6, 0.04, 0.8), BlockKit.flat(Color("c8681e")))
	BlockKit.box(_root, Vector3(0.36, 0.02, 0.04), Vector3(2.6, 0.07, 0.8), BlockKit.flat(Color("3a2418")), Vector3(0.0, 30.0, 0.0))
	var colors: Array[Color] = [PixelTextures.BLUE, PixelTextures.PINK]
	for index: int in 2:
		var at := Vector3(-3.2 + index * 0.3, 0.02, 2.4 + index * 0.08)
		BlockKit.box(_root, Vector3(0.13, 0.03, 0.3), at, BlockKit.flat(colors[index]), Vector3(0.0, 20.0 - index * 40.0, 0.0))
		BlockKit.box(_root, Vector3(0.04, 0.05, 0.1), at + Vector3(0.0, 0.03, -0.06), _black, Vector3(0.0, 20.0 - index * 40.0, 0.0))
	BlockKit.quad(_root, Vector2(4.0, 2.0), Vector3(4.6, 0.017, 3.0), BlockKit.picture(PixelTextures.piko_grid()), Vector3(-90.0, 0.0, 0.0))


## Warm bulbs on the back wall, for the court at night.
func _lamps_over_court() -> void:
	var glow := BlockKit.flat(Color("ffd080"), 3.0)
	for x: float in [-4.0, 4.0]:
		var at := Vector3(x, 2.6, BACK_WALL_Z + 0.4)
		BlockKit.box(_root, Vector3(0.18, 0.22, 0.18), at, glow)
		BlockKit.box(_root, Vector3(0.32, 0.06, 0.32), at + Vector3(0.0, 0.15, 0.0), _iron)
		var light := OmniLight3D.new()
		light.light_color = Color("ffb050")
		light.light_energy = 1.6
		light.omni_range = 4.5
		light.position = at + Vector3(0.0, -0.1, 0.35)
		_root.add_child(light)


## Unseen blocks along the walls, the gate and the front, so there is nowhere to fall out of.
func _court_limits() -> void:
	var width := HALF_WIDTH * 2.0 + 1.0
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, BACK_WALL_Z))
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_LIMIT_Z + 0.25))
	var length := FRONT_LIMIT_Z - BACK_WALL_Z
	BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(LIMIT_X, 1.5, BACK_WALL_Z + length / 2.0))
	# The gates are shut by the same kind of block.
	BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(-LIMIT_X, 1.5, BACK_WALL_Z + length / 2.0))

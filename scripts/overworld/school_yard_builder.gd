class_name SchoolYardBuilder
extends StreetBuilder
## Owner: feat/school-yard. Builds the school yard (GDD §2), the third area: a packed-dirt (lupa)
## yard in front of a hollow-block classroom block, with a flagpole, a big shade tree, monkey bars,
## half-buried tyres, a school bell and a water jug. It borrows the street's materials and its house
## measurements (the classrooms stand where the street's houses do), so every area shares one palette.
## The yard runs along x (20 m); the classrooms are at the back (-z).

const HALF_WIDTH := 10.0
## The classroom block, like a street house: its front wall is at FACADE_Z and its collider ends at HOUSE_FRONT_Z.
const CLASSROOM_X := -4.8
const CLASSROOM_WIDTH := 10.8
const CLASSROOM_HEIGHT := 2.8
## The wall that closes the back of the yard past the classrooms.
const BACK_WALL_Z := -3.85
const WALL_HEIGHT := 1.4
## Both end walls have a gap for a way out, from GATE_FROM_Z to GATE_TO_Z.
const GATE_FROM_Z := 0.0
const GATE_TO_Z := 2.0
## Invisible blocks stand this far out from the wall's middle, so the player stops at its face.
const LIMIT_X := HALF_WIDTH + 0.25
const FLAGPOLE := Vector3(-7.2, 0.0, -1.2)
const TREE := Vector3(5.6, 0.0, -2.9)
const PLAY_PATCH := Vector3(3.4, 0.0, 0.6)

var _lupa := BlockKit.tiled(PixelTextures.lupa())
var _brass := BlockKit.flat(Color("c8962e"))


func build() -> void:
	_floor()
	_classrooms()
	_walls()
	_flagpole()
	_shade_tree()
	_monkey_bars()
	_tyres()
	_bell_post()
	_water_stand()
	_details()
	_foreground()
	_background()
	_yard_limits()


func _floor() -> void:
	BlockKit.box(_root, Vector3(70.0, 0.2, 28.0), Vector3(0.0, -0.14, -3.0), BlockKit.tiled(PixelTextures.grass()))
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.1, 9.0), Vector3(0.0, -0.05, 0.7), _lupa)
	# Where the kids play, the ground is trodden darker and bare.
	BlockKit.box(_root, Vector3(5.0, 0.02, 3.2), Vector3(PLAY_PATCH.x, 0.005, PLAY_PATCH.z), BlockKit.tiled(PixelTextures.lupa(), Color(0.82, 0.76, 0.7)))
	# The concrete walk along the classrooms.
	BlockKit.box(_root, Vector3(CLASSROOM_WIDTH, 0.12, 1.0), Vector3(CLASSROOM_X, -0.04, -2.95), BlockKit.tiled(PixelTextures.sidewalk()))
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.1, 1.0), Vector3(0.0, -0.06, 4.7), BlockKit.tiled(PixelTextures.dirt()))


## A long single-storey block of bare hollow blocks, jalousie windows, two green doors and a corrugated roof.
func _classrooms() -> void:
	var paint := BlockKit.tiled(PixelTextures.painted_wall(PixelTextures.GREEN.lightened(0.55)))
	BlockKit.box(_root, Vector3(CLASSROOM_WIDTH, CLASSROOM_HEIGHT, 2.4), Vector3(CLASSROOM_X, CLASSROOM_HEIGHT / 2.0, HOUSE_Z), _block)
	# A painted band along the foot of the wall.
	BlockKit.box(_root, Vector3(CLASSROOM_WIDTH + 0.04, 0.9, 0.06), Vector3(CLASSROOM_X, 0.45, FACADE_Z), paint)
	_roof(CLASSROOM_X, CLASSROOM_WIDTH, CLASSROOM_HEIGHT, BlockKit.tiled(PixelTextures.yero_fresh(), Color(0.9, 0.95, 0.9)))
	var doors: Array[float] = [-8.3, -1.3]
	var green := BlockKit.flat(PixelTextures.GREEN.darkened(0.15))
	for door_x: float in doors:
		BlockKit.box(_root, Vector3(1.2, 2.1, 0.08), Vector3(door_x, 1.05, FACADE_Z + 0.03), green)
		BlockKit.box(_root, Vector3(0.08, 0.08, 0.06), Vector3(door_x + 0.38, 1.0, FACADE_Z + 0.1), _chrome)
		BlockKit.box(_root, Vector3(1.5, 0.12, 0.45), Vector3(door_x, 0.06, FACADE_Z + 0.22), _concrete)
		_lamp(Vector3(door_x + 0.9, 2.45, FACADE_Z + 0.25))
	var louvres := BlockKit.picture(PixelTextures.jalousie_window(), Vector2.ONE, 0.2)
	for window_x: float in [-6.4, -4.9, -3.4, -0.1, -9.6]:
		_jalousie(window_x, louvres)
	var board := BlockKit.picture(PixelTextures.direction_sign("GRADE 3"))
	BlockKit.box(_root, Vector3(1.7, 0.6, 0.06), Vector3(-1.3, 2.4, FACADE_Z + 0.04), _dark_wood)
	BlockKit.quad(_root, Vector2(1.5, 0.5), Vector3(-1.3, 2.4, FACADE_Z + 0.08), board)
	BlockKit.solid(_root, Vector3(CLASSROOM_WIDTH, 3.0, 2.65), Vector3(CLASSROOM_X, 1.5, HOUSE_FRONT_Z - 1.325))


func _jalousie(x: float, louvres: Material) -> void:
	BlockKit.box(_root, Vector3(1.2, 1.0, 0.06), Vector3(x, 1.55, FACADE_Z + 0.01), BlockKit.flat(PixelTextures.GREEN.darkened(0.2)))
	BlockKit.quad(_root, Vector2(1.05, 0.85), Vector3(x, 1.55, FACADE_Z + 0.05), louvres)
	BlockKit.box(_root, Vector3(1.3, 0.07, 0.14), Vector3(x, 1.0, FACADE_Z + 0.07), _concrete)


## A bulb over a door: the afternoon is grey, so the lights are on.
func _lamp(at: Vector3) -> void:
	BlockKit.box(_root, Vector3(0.18, 0.22, 0.18), at, BlockKit.flat(Color("ffd080"), 3.0))
	BlockKit.box(_root, Vector3(0.32, 0.06, 0.32), at + Vector3(0.0, 0.15, 0.0), _iron)
	var light := OmniLight3D.new()
	light.light_color = Color("ffb050")
	light.light_energy = 1.6
	light.omni_range = 4.5
	light.position = at + Vector3(0.0, -0.1, 0.35)
	_root.add_child(light)


## Hollow-block walls: the back past the classrooms, and both ends, each with a gate for a way out
## (the street on the right, the creek on the left).
func _walls() -> void:
	var back_from := CLASSROOM_X + CLASSROOM_WIDTH / 2.0 - 0.2
	var back_length := HALF_WIDTH + 0.3 - back_from
	_wall(Vector3(back_length, 2.0, 0.25), Vector3(back_from + back_length / 2.0, 1.0, BACK_WALL_Z))
	for side: float in [-1.0, 1.0]:
		_gated_wall(side * (HALF_WIDTH + 0.2))


## One end wall with its gate.
func _gated_wall(x: float) -> void:
	var upper := GATE_FROM_Z - HOUSE_FRONT_Z
	_wall(Vector3(0.25, WALL_HEIGHT, upper), Vector3(x, WALL_HEIGHT / 2.0, HOUSE_FRONT_Z + upper / 2.0))
	var lower := FRONT_LIMIT_Z - GATE_TO_Z
	_wall(Vector3(0.25, WALL_HEIGHT, lower), Vector3(x, WALL_HEIGHT / 2.0, GATE_TO_Z + lower / 2.0))
	# The gap is a gate: two posts and a lintel, closed to the player by an unseen block.
	for post_z: float in [GATE_FROM_Z - 0.1, GATE_TO_Z + 0.1]:
		BlockKit.box(_root, Vector3(0.3, 2.3, 0.3), Vector3(x, 1.15, post_z), _concrete)
	BlockKit.box(_root, Vector3(0.3, 0.25, GATE_TO_Z - GATE_FROM_Z + 0.5), Vector3(x, 2.4, (GATE_FROM_Z + GATE_TO_Z) / 2.0), _concrete)


## A hollow-block wall with a concrete cap.
func _wall(size: Vector3, center: Vector3) -> void:
	BlockKit.box(_root, size, center, _block)
	BlockKit.box(_root, Vector3(maxf(size.x, 0.4), 0.12, maxf(size.z, 0.4)), center + Vector3(0.0, size.y / 2.0 + 0.06, 0.0), _concrete)


func _flagpole() -> void:
	BlockKit.cylinder(_root, 0.4, 0.2, FLAGPOLE + Vector3(0.0, 0.1, 0.0), _concrete)
	BlockKit.cylinder(_root, 0.06, 4.4, FLAGPOLE + Vector3(0.0, 2.3, 0.0), _chrome)
	BlockKit.cylinder(_root, 0.1, 0.1, FLAGPOLE + Vector3(0.0, 4.5, 0.0), _brass)
	BlockKit.quad(_root, Vector2(1.3, 0.65), FLAGPOLE + Vector3(0.72, 4.0, 0.0), BlockKit.picture(PixelTextures.flag(), Vector2.ONE, 0.15))
	BlockKit.solid(_root, Vector3(0.5, 3.0, 0.5), FLAGPOLE + Vector3(0.0, 1.5, 0.0))


## The big tree the kids sit under, with a bench in front of its trunk.
func _shade_tree() -> void:
	BlockKit.cylinder(_root, 0.32, 3.2, TREE + Vector3(0.0, 1.6, 0.0), _dark_wood)
	_bush(TREE + Vector3(0.0, 2.6, 0.0), 2.6)
	# Kept clear of the bell post to the left so its leaves never hide the bell.
	_bush(TREE + Vector3(-0.7, 2.8, -0.15), 1.5)
	_bush(TREE + Vector3(1.3, 2.4, -0.1), 1.8)
	BlockKit.solid(_root, Vector3(0.7, 3.0, 0.7), TREE + Vector3(0.0, 1.5, 0.0))
	_bench(TREE + Vector3(0.0, 0.0, 1.1))


## Monkey bars of galvanised pipe: a ladder laid flat on four legs.
func _monkey_bars() -> void:
	var pipe := BlockKit.flat(Color("8a929a"))
	var from_x := 7.3
	var to_x := 9.3
	for leg_x: float in [from_x, to_x]:
		for leg_z: float in [-1.6, -2.2]:
			BlockKit.cylinder(_root, 0.04, 1.9, Vector3(leg_x, 0.95, leg_z), pipe)
			BlockKit.solid(_root, Vector3(0.14, 2.0, 0.14), Vector3(leg_x, 1.0, leg_z))
	for rail_z: float in [-1.6, -2.2]:
		BlockKit.cylinder(_root, 0.04, to_x - from_x, Vector3((from_x + to_x) / 2.0, 1.9, rail_z), pipe, Vector3(0.0, 0.0, 90.0))
	for rung: int in 6:
		BlockKit.cylinder(_root, 0.03, 0.6, Vector3(from_x + 0.2 + rung * 0.32, 1.9, -1.9), pipe, Vector3(90.0, 0.0, 0.0))


## Old tyres buried to the middle, in a row to hop along.
func _tyres() -> void:
	var rubber := BlockKit.flat(Color("2a2630"))
	var colors: Array[Color] = [PixelTextures.RED.darkened(0.2), PixelTextures.YELLOW.darkened(0.2), PixelTextures.BLUE]
	for index: int in 4:
		var at := Vector3(-9.0 + index * 0.62, 0.26, 3.4)
		BlockKit.ring(_root, 0.14, 0.3, at, rubber, Vector3(90.0, 0.0, 0.0))
		BlockKit.cylinder(_root, 0.2, 0.05, at + Vector3(0.0, 0.02, 0.0), BlockKit.flat(colors[index % colors.size()]), Vector3(90.0, 0.0, 0.0))
	BlockKit.solid(_root, Vector3(2.7, 0.7, 0.5), Vector3(-8.0, 0.35, 3.4))


## A brass bell hung from a crossbeam: the school's one bell, struck by hand.
func _bell_post() -> void:
	var at := Vector3(2.55, 0.0, -2.9)
	for post_x: float in [-0.35, 0.35]:
		BlockKit.box(_root, Vector3(0.12, 2.1, 0.12), at + Vector3(post_x, 1.05, 0.0), _dark_wood)
	BlockKit.box(_root, Vector3(0.95, 0.12, 0.14), at + Vector3(0.0, 2.1, 0.0), _dark_wood)
	BlockKit.cylinder(_root, 0.17, 0.26, at + Vector3(0.0, 1.78, 0.0), _brass)
	BlockKit.cylinder(_root, 0.09, 0.14, at + Vector3(0.0, 1.94, 0.0), _brass)
	BlockKit.cylinder(_root, 0.04, 0.12, at + Vector3(0.0, 1.62, 0.0), _iron)
	BlockKit.solid(_root, Vector3(0.9, 2.2, 0.3), at + Vector3(0.0, 1.1, 0.0))


## A wooden stand with a blue plastic jug and a tin cup, by the end of the classrooms.
func _water_stand() -> void:
	var at := Vector3(1.45, 0.0, -3.0)
	for leg_x: float in [-0.3, 0.3]:
		BlockKit.box(_root, Vector3(0.08, 0.8, 0.08), at + Vector3(leg_x, 0.4, 0.0), _dark_wood)
	BlockKit.box(_root, Vector3(0.8, 0.08, 0.5), at + Vector3(0.0, 0.82, 0.0), _wood)
	BlockKit.cylinder(_root, 0.2, 0.55, at + Vector3(0.0, 1.13, 0.0), BlockKit.flat(Color("3a74c0"), 0.1))
	BlockKit.cylinder(_root, 0.08, 0.1, at + Vector3(0.0, 1.45, 0.0), BlockKit.flat(Color("3a74c0")))
	BlockKit.cylinder(_root, 0.06, 0.1, at + Vector3(0.36, 0.9, 0.0), _chrome)
	BlockKit.solid(_root, Vector3(0.9, 1.5, 0.6), at + Vector3(0.0, 0.75, 0.0))


## Chalk on the ground, a deflated ball, a lost tsinelas, and the class's plants in cans along the walk.
func _details() -> void:
	var flat_down := Vector3(-90.0, 0.0, 0.0)
	BlockKit.quad(_root, Vector2(4.0, 2.0), Vector3(-4.3, 0.017, 2.3), BlockKit.picture(PixelTextures.piko_grid()), flat_down)
	BlockKit.quad(_root, Vector2(3.0, 1.5), Vector3(-0.6, 0.017, 1.6), BlockKit.picture(PixelTextures.chalk_doodles()), flat_down)
	BlockKit.cylinder(_root, 0.22, 0.05, Vector3(0.8, 0.04, 3.3), BlockKit.flat(Color("c8a21e")))
	BlockKit.box(_root, Vector3(0.13, 0.03, 0.3), Vector3(6.6, 0.02, 2.6), BlockKit.flat(PixelTextures.PINK), Vector3(0.0, 35.0, 0.0))
	var cans: Array[ImageTexture] = [PixelTextures.plant_in_can(PixelTextures.RUST), PixelTextures.plant_in_can(PixelTextures.BLUE)]
	var spots: Array[float] = [-9.3, -5.4, -3.0, 0.2]
	for index: int in spots.size():
		var plant := Sprite3D.new()
		BlockKit.stand_up(plant, PixelTextures.TILE)
		plant.texture = cans[index % cans.size()]
		plant.position += Vector3(spots[index], 0.0, -2.65)
		_root.add_child(plant)


## Unseen blocks along the walls, the gate and the front, so there is nowhere to fall out of.
func _yard_limits() -> void:
	var width := HALF_WIDTH * 2.0 + 1.0
	var length := FRONT_LIMIT_Z - HOUSE_FRONT_Z
	# The back past the classrooms overlaps their collider, so there is no gap between them.
	var back_from := CLASSROOM_X + CLASSROOM_WIDTH / 2.0 - 0.3
	var back_length := HALF_WIDTH + 0.5 - back_from
	BlockKit.solid(_root, Vector3(back_length, 3.0, 0.7), Vector3(back_from + back_length / 2.0, 1.5, BACK_WALL_Z + 0.05))
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_LIMIT_Z + 0.25))
	for side: float in [-1.0, 1.0]:
		BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(side * LIMIT_X, 1.5, HOUSE_FRONT_Z + length / 2.0))

class_name HallBuilder
extends StreetBuilder
## Owner: feat/hall. Builds the barangay hall (GDD §2), the last area: a low concrete hall with a
## machuca-style tiled floor, seen as a cutaway (no ceiling, a low wall along the front) so the fixed
## camera looks in. A trophy shelf, a notice board, a long bench, a table for pogs, a ceiling fan and
## potted palms by the door; the flag on its pole stands outside. It borrows the street's materials,
## so every area shares one palette. The hall runs along x (18 m); the back wall is at -z.

const HALF_WIDTH := 9.0
const WALL_HEIGHT := 3.5
## The back wall's middle, and the face the player stops at.
const BACK_WALL_Z := -3.3
const BACK_FACE_Z := -3.15
## The low wall along the front, and where the unseen block in front of it begins.
const FRONT_WALL_Z := 3.1
const FRONT_FACE_Z := 2.85
const FRONT_WALL_HEIGHT := 0.6
## The left wall has a doorway for the way back to the alley, from DOOR_FROM_Z to DOOR_TO_Z.
const DOOR_FROM_Z := -0.4
const DOOR_TO_Z := 1.6
## Invisible blocks stand this far out from the middle, so the player stops at the walls' faces.
const LIMIT_X := HALF_WIDTH + 0.25
const BEAM_Y := 3.45
const FLAGPOLE := Vector3(-10.9, 0.0, -2.3)
const TABLE := Vector3(4.6, 0.0, -1.3)
const TABLE_TOP := 0.76
const SHELF := Vector3(-7.0, 0.0, -2.85)
const BENCH := Vector3(2.9, 0.0, -2.8)
const FAN := Vector3(0.6, 3.0, -2.2)
## Heights of the trophy shelf's three shelves' tops.
const SHELF_TOPS: Array[float] = [0.125, 0.645, 1.125]

## The fan's blades, spun by the Hall scene. Set by build().
var blades: Node3D

var _tiles := BlockKit.tiled(HallTextures.baldosa())
var _border := BlockKit.tiled(HallTextures.baldosa_border())
var _brass := BlockKit.flat(Color("c8962e"), 0.15)
var _plastic := BlockKit.flat(Color("e8e4dc"))
var _clay := BlockKit.flat(PixelTextures.RUST.lightened(0.1))
var _paint := BlockKit.tiled(PixelTextures.painted_wall(Color("a8c8b4")))


func build() -> void:
	_floor()
	_shell()
	_back_wall_details()
	_trophy_shelf()
	_long_bench()
	_table_and_chairs()
	_stacked_chairs()
	_ceiling()
	_palms()
	_flagpole()
	_foreground()
	_background()
	_hall_limits()


## Grass round about, a concrete walk to the door, and the baldosa inside with a plain border.
func _floor() -> void:
	BlockKit.box(_root, Vector3(70.0, 0.2, 28.0), Vector3(0.0, -0.14, -3.0), BlockKit.tiled(PixelTextures.grass()))
	BlockKit.box(_root, Vector3(4.4, 0.1, 5.0), Vector3(-11.4, -0.05, 0.6), BlockKit.tiled(PixelTextures.sidewalk()))
	var depth := FRONT_WALL_Z - BACK_WALL_Z
	var middle_z := (FRONT_WALL_Z + BACK_WALL_Z) / 2.0
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.5, 0.12, depth), Vector3(0.0, -0.04, middle_z), _tiles)
	for border_z: float in [BACK_FACE_Z + 0.2, FRONT_FACE_Z - 0.2]:
		BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0, 0.125, 0.4), Vector3(0.0, -0.037, border_z), _border)
	# A worn threshold of concrete in the doorway.
	BlockKit.box(_root, Vector3(0.6, 0.13, DOOR_TO_Z - DOOR_FROM_Z), Vector3(-HALF_WIDTH - 0.2, -0.035, (DOOR_FROM_Z + DOOR_TO_Z) / 2.0), _concrete)


## The walls: tall at the back and at both ends (the left with its doorway), low along the front.
func _shell() -> void:
	_wall(Vector3(HALF_WIDTH * 2.0 + 0.9, WALL_HEIGHT, 0.3), Vector3(0.0, WALL_HEIGHT / 2.0, BACK_WALL_Z))
	# A painted band along the foot of the back wall, and a flat concrete roof running off behind it.
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 - 0.1, 1.1, 0.05), Vector3(0.0, 0.55, BACK_FACE_Z + 0.02), _paint)
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 1.4, 0.28, 3.6), Vector3(0.0, WALL_HEIGHT + 0.1, BACK_WALL_Z - 1.6), _concrete)
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 1.4, 0.3, 0.2), Vector3(0.0, WALL_HEIGHT + 0.32, BACK_WALL_Z - 3.3), _concrete)
	var side_length := FRONT_WALL_Z - BACK_WALL_Z
	_wall(Vector3(0.25, WALL_HEIGHT, side_length), Vector3(HALF_WIDTH + 0.2, WALL_HEIGHT / 2.0, BACK_WALL_Z + side_length / 2.0))
	var upper := DOOR_FROM_Z - BACK_WALL_Z
	_wall(Vector3(0.25, WALL_HEIGHT, upper), Vector3(-HALF_WIDTH - 0.2, WALL_HEIGHT / 2.0, BACK_WALL_Z + upper / 2.0))
	var lower := FRONT_WALL_Z - DOOR_TO_Z
	_wall(Vector3(0.25, WALL_HEIGHT, lower), Vector3(-HALF_WIDTH - 0.2, WALL_HEIGHT / 2.0, DOOR_TO_Z + lower / 2.0))
	# The doorway: two posts and a lintel, closed to the player by an unseen block.
	for post_z: float in [DOOR_FROM_Z - 0.1, DOOR_TO_Z + 0.1]:
		BlockKit.box(_root, Vector3(0.34, 2.5, 0.26), Vector3(-HALF_WIDTH - 0.2, 1.25, post_z), _concrete)
	BlockKit.box(_root, Vector3(0.34, 0.5, DOOR_TO_Z - DOOR_FROM_Z + 0.46), Vector3(-HALF_WIDTH - 0.2, 2.6, (DOOR_FROM_Z + DOOR_TO_Z) / 2.0), _concrete)
	# The front: a low wall with a pillar every few metres, like an open-sided hall.
	_wall(Vector3(HALF_WIDTH * 2.0 + 0.5, FRONT_WALL_HEIGHT, 0.25), Vector3(0.0, FRONT_WALL_HEIGHT / 2.0, FRONT_WALL_Z))
	for pillar_x: float in [-8.9, -3.0, 3.0, 8.9]:
		BlockKit.box(_root, Vector3(0.34, 1.0, 0.34), Vector3(pillar_x, 0.5, FRONT_WALL_Z), _concrete)


## A hollow-block wall with a concrete cap.
func _wall(size: Vector3, center: Vector3) -> void:
	BlockKit.box(_root, size, center, _block)
	BlockKit.box(_root, Vector3(maxf(size.x, 0.36), 0.1, maxf(size.z, 0.36)), center + Vector3(0.0, size.y / 2.0 + 0.05, 0.0), _concrete)


## Jalousie windows, the notice board, a fiesta poster and a clock along the back wall.
func _back_wall_details() -> void:
	var louvres := BlockKit.picture(PixelTextures.jalousie_window(), Vector2.ONE, 0.2)
	for window_x: float in [-5.2, 2.9]:
		BlockKit.box(_root, Vector3(1.5, 1.1, 0.06), Vector3(window_x, 1.75, BACK_FACE_Z + 0.02), BlockKit.flat(PixelTextures.GREEN.darkened(0.2)))
		BlockKit.quad(_root, Vector2(1.35, 0.95), Vector3(window_x, 1.75, BACK_FACE_Z + 0.06), louvres)
		BlockKit.box(_root, Vector3(1.6, 0.07, 0.14), Vector3(window_x, 1.18, BACK_FACE_Z + 0.08), _concrete)
	BlockKit.box(_root, Vector3(3.1, 1.55, 0.07), Vector3(-2.2, 1.75, BACK_FACE_Z + 0.03), _dark_wood)
	BlockKit.quad(_root, Vector2(2.9, 1.45), Vector3(-2.2, 1.75, BACK_FACE_Z + 0.08), BlockKit.picture(HallTextures.notice_board()))
	BlockKit.quad(_root, Vector2(1.3, 1.45), Vector3(6.3, 1.7, BACK_FACE_Z + 0.06), BlockKit.picture(PixelTextures.fiesta_poster()))
	var face := BlockKit.flat(PixelTextures.CHALK)
	BlockKit.cylinder(_root, 0.26, 0.06, Vector3(4.6, 2.3, BACK_FACE_Z + 0.05), BlockKit.flat(PixelTextures.INK), Vector3(90.0, 0.0, 0.0))
	BlockKit.cylinder(_root, 0.22, 0.07, Vector3(4.6, 2.3, BACK_FACE_Z + 0.06), face, Vector3(90.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(0.03, 0.17, 0.02), Vector3(4.6, 2.35, BACK_FACE_Z + 0.1), BlockKit.flat(PixelTextures.INK))
	BlockKit.box(_root, Vector3(0.12, 0.03, 0.02), Vector3(4.65, 2.3, BACK_FACE_Z + 0.1), BlockKit.flat(PixelTextures.INK))


## A wooden cabinet of three shelves with cups, a shield and a ribbon-hung medal.
func _trophy_shelf() -> void:
	var at := SHELF
	for side: float in [-0.75, 0.75]:
		BlockKit.box(_root, Vector3(0.06, 1.75, 0.5), at + Vector3(side, 0.875, 0.0), _dark_wood)
	BlockKit.box(_root, Vector3(1.5, 1.75, 0.04), at + Vector3(0.0, 0.875, -0.23), _dark_wood)
	for shelf_y: float in [0.1, 0.62, 1.1, 1.74]:
		BlockKit.box(_root, Vector3(1.56, 0.05, 0.5), at + Vector3(0.0, shelf_y, 0.0), _wood)
	for row: int in 3:
		var y := SHELF_TOPS[row]
		for cup: int in 3:
			var x := -0.45 + cup * 0.45
			if (row + cup) % 4 == 3:
				# A wooden shield on a stand.
				BlockKit.box(_root, Vector3(0.26, 0.3, 0.04), at + Vector3(x, y + 0.17, 0.05), _clay)
				BlockKit.box(_root, Vector3(0.18, 0.2, 0.05), at + Vector3(x, y + 0.17, 0.06), _brass)
				continue
			var metal := _brass if (row + cup) % 2 == 0 else _chrome
			BlockKit.cylinder(_root, 0.1, 0.05, at + Vector3(x, y + 0.025, 0.0), _black)
			BlockKit.cylinder(_root, 0.025, 0.12, at + Vector3(x, y + 0.11, 0.0), metal)
			BlockKit.cylinder(_root, 0.1, 0.16, at + Vector3(x, y + 0.25, 0.0), metal)
			for handle: float in [-0.12, 0.12]:
				BlockKit.box(_root, Vector3(0.04, 0.1, 0.03), at + Vector3(x + handle, y + 0.26, 0.0), metal)
	BlockKit.solid(_root, Vector3(1.6, 1.8, 0.55), at + Vector3(0.0, 0.9, 0.0))


## The long wooden bench against the back wall, with a drawer-less lower rail.
func _long_bench() -> void:
	var length := 3.6
	BlockKit.box(_root, Vector3(length, 0.08, 0.46), BENCH + Vector3(0.0, 0.5, 0.0), _wood)
	BlockKit.box(_root, Vector3(length - 0.2, 0.06, 0.05), BENCH + Vector3(0.0, 0.22, 0.2), _dark_wood)
	for leg_x: float in [-length / 2.0 + 0.2, 0.0, length / 2.0 - 0.2]:
		for leg_z: float in [-0.17, 0.17]:
			BlockKit.box(_root, Vector3(0.09, 0.46, 0.09), BENCH + Vector3(leg_x, 0.23, leg_z), _dark_wood)
	BlockKit.solid(_root, Vector3(length, 0.7, 0.52), BENCH + Vector3(0.0, 0.35, 0.0))


## A folding table under a plastic cloth, with a few pogs, a slammer and a ledger, and two chairs behind it.
func _table_and_chairs() -> void:
	var cloth := BlockKit.flat(PixelTextures.BLUE.lightened(0.1))
	BlockKit.box(_root, Vector3(2.0, 0.05, 0.8), TABLE + Vector3(0.0, TABLE_TOP, 0.0), _dark_wood)
	BlockKit.box(_root, Vector3(2.06, 0.03, 0.86), TABLE + Vector3(0.0, TABLE_TOP + 0.04, 0.0), cloth)
	for leg_x: float in [-0.9, 0.9]:
		for leg_z: float in [-0.33, 0.33]:
			BlockKit.box(_root, Vector3(0.05, TABLE_TOP, 0.05), TABLE + Vector3(leg_x, TABLE_TOP / 2.0, leg_z), _chrome)
	var top := TABLE_TOP + 0.055
	var colors: Array[Color] = [PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.GREEN, PixelTextures.PINK]
	for pog: int in 6:
		BlockKit.cylinder(_root, 0.12, 0.025, TABLE + Vector3(-0.5 + (pog % 2) * 0.03, top + pog * 0.025, 0.05), BlockKit.flat(colors[pog % colors.size()]))
	BlockKit.cylinder(_root, 0.14, 0.07, TABLE + Vector3(0.1, top + 0.035, 0.12), _chrome)
	BlockKit.box(_root, Vector3(0.34, 0.03, 0.24), TABLE + Vector3(0.65, top + 0.015, -0.05), BlockKit.flat(PixelTextures.RED.darkened(0.3)), Vector3(0.0, 12.0, 0.0))
	BlockKit.solid(_root, Vector3(2.1, 1.0, 0.9), TABLE + Vector3(0.0, 0.5, 0.0))
	for chair_x: float in [-0.5, 0.6]:
		_chair(TABLE + Vector3(chair_x, 0.0, -0.8))


func _chair(at: Vector3) -> void:
	BlockKit.box(_root, Vector3(0.42, 0.05, 0.42), at + Vector3(0.0, 0.45, 0.0), _plastic)
	BlockKit.box(_root, Vector3(0.4, 0.4, 0.04), at + Vector3(0.0, 0.7, -0.2), _plastic)
	for leg_x: float in [-0.17, 0.17]:
		for leg_z: float in [-0.17, 0.17]:
			BlockKit.box(_root, Vector3(0.04, 0.45, 0.04), at + Vector3(leg_x, 0.225, leg_z), _plastic)
	BlockKit.solid(_root, Vector3(0.46, 0.9, 0.46), at + Vector3(0.0, 0.45, 0.0))


## Spare chairs piled in the back corner.
func _stacked_chairs() -> void:
	var at := Vector3(7.9, 0.0, -2.55)
	for level: int in 4:
		BlockKit.box(_root, Vector3(0.42, 0.05, 0.42), at + Vector3(0.0, 0.45 + level * 0.12, level * 0.03), _plastic)
		BlockKit.box(_root, Vector3(0.4, 0.4, 0.04), at + Vector3(0.0, 0.7 + level * 0.12, -0.2 + level * 0.03), _plastic)
	for leg_x: float in [-0.17, 0.17]:
		for leg_z: float in [-0.17, 0.17]:
			BlockKit.box(_root, Vector3(0.04, 0.9, 0.04), at + Vector3(leg_x, 0.45, leg_z), _plastic)
	BlockKit.solid(_root, Vector3(0.5, 1.2, 0.5), at + Vector3(0.0, 0.6, 0.0))


## The open rafters: a tie-beam across the hall, close under the top of the back wall so the camera
## still sees the wall below it, two fluorescent tubes under it and the ceiling fan.
func _ceiling() -> void:
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.3, 0.2, 0.22), Vector3(0.0, BEAM_Y, FAN.z), _dark_wood)
	for tube_x: float in [-4.6, 5.2]:
		var at := Vector3(tube_x, BEAM_Y - 0.2, FAN.z)
		BlockKit.box(_root, Vector3(1.3, 0.05, 0.16), at + Vector3(0.0, 0.06, 0.0), _iron)
		BlockKit.box(_root, Vector3(1.2, 0.05, 0.1), at, BlockKit.flat(Color("f4f8ff"), 3.0))
		var light := OmniLight3D.new()
		light.light_color = Color("fff0d8")
		light.light_energy = 1.7
		light.omni_range = 6.5
		light.position = at + Vector3(0.0, -0.3, 0.8)
		_root.add_child(light)
	var motor := FAN
	BlockKit.cylinder(_root, 0.025, BEAM_Y - FAN.y, Vector3(motor.x, (BEAM_Y + FAN.y) / 2.0, motor.z), _iron)
	BlockKit.cylinder(_root, 0.13, 0.14, motor, _iron)
	blades = Node3D.new()
	blades.name = "FanBlades"
	blades.position = motor + Vector3(0.0, -0.08, 0.0)
	_root.add_child(blades)
	for blade: int in 4:
		var arm := Node3D.new()
		arm.rotation_degrees = Vector3(0.0, blade * 90.0, 0.0)
		blades.add_child(arm)
		BlockKit.box(arm, Vector3(0.5, 0.02, 0.15), Vector3(0.4, 0.0, 0.0), _wood, Vector3(0.0, 0.0, -4.0))


## Two big potted palms either side of the door.
func _palms() -> void:
	for at: Vector3 in [Vector3(-8.35, 0.0, -1.1), Vector3(-8.35, 0.0, 2.4)]:
		BlockKit.cylinder(_root, 0.3, 0.5, at + Vector3(0.0, 0.25, 0.0), _clay)
		BlockKit.cylinder(_root, 0.33, 0.08, at + Vector3(0.0, 0.5, 0.0), _clay)
		BlockKit.cylinder(_root, 0.04, 1.0, at + Vector3(0.0, 1.0, 0.0), _dark_wood)
		var crown := Node3D.new()
		crown.position = at + Vector3(0.0, 1.5, 0.0)
		_root.add_child(crown)
		for frond: int in 7:
			var arm := Node3D.new()
			arm.rotation_degrees = Vector3(0.0, frond * 51.0, 0.0)
			crown.add_child(arm)
			BlockKit.box(arm, Vector3(0.95, 0.03, 0.2), Vector3(0.45, -0.05, 0.0), _leaves, Vector3(0.0, 0.0, -24.0))
		BlockKit.solid(_root, Vector3(0.7, 1.0, 0.7), at + Vector3(0.0, 0.5, 0.0))


## The flag on its pole by the door, outside.
func _flagpole() -> void:
	BlockKit.cylinder(_root, 0.4, 0.2, FLAGPOLE + Vector3(0.0, 0.1, 0.0), _concrete)
	BlockKit.cylinder(_root, 0.06, 4.4, FLAGPOLE + Vector3(0.0, 2.3, 0.0), _chrome)
	BlockKit.cylinder(_root, 0.1, 0.1, FLAGPOLE + Vector3(0.0, 4.5, 0.0), _brass)
	BlockKit.quad(_root, Vector2(1.3, 0.65), FLAGPOLE + Vector3(0.72, 4.0, 0.0), BlockKit.picture(PixelTextures.flag(), Vector2.ONE, 0.15))
	BlockKit.solid(_root, Vector3(0.5, 3.0, 0.5), FLAGPOLE + Vector3(0.0, 1.5, 0.0))


## Unseen blocks along the back, the front and both ends, so there is nowhere to fall out of.
func _hall_limits() -> void:
	var width := HALF_WIDTH * 2.0 + 1.0
	BlockKit.solid(_root, Vector3(width, 3.0, 1.0), Vector3(0.0, 1.5, BACK_FACE_Z - 0.5))
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_FACE_Z + 0.25))
	var length := FRONT_FACE_Z - BACK_FACE_Z + 1.0
	for side: float in [-1.0, 1.0]:
		BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(side * LIMIT_X, 1.5, (FRONT_FACE_Z + BACK_FACE_Z) / 2.0))

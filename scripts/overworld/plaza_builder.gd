class_name PlazaBuilder
extends StreetBuilder
## Owner: feat/plaza-finale. Builds the barangay plaza on fiesta night (GDD §2, §6): a covered stage
## at the back, banderitas and parols overhead, food stalls, folding chairs, the long table the
## tournament is played on and a basketball ring off to the side. It borrows the street's materials
## and depth, so every area shares one palette. The plaza runs along x (22 m); the camera looks from +z.

const HALF_WIDTH := 11.0
## The wall that closes the back of the plaza, behind the stage.
const BACK_WALL_Z := -4.6
const WALL_HEIGHT := 1.3
## The left wall has a gap for the way back to the street, from GATE_FROM_Z to GATE_TO_Z.
const GATE_FROM_Z := 0.0
const GATE_TO_Z := 2.0
## Invisible blocks stand this far out from the wall's middle, so the player stops at its face.
const LIMIT_X := HALF_WIDTH + 0.25
const STAGE_X := -0.6
const STAGE_WIDTH := 8.0
## The stage's front edge; it reaches back to the wall.
const STAGE_FRONT_Z := -2.5
const TABLE := Vector3(1.4, 0.0, 0.6)
const HOOP_POST := Vector3(9.3, 0.0, -3.3)
const BULB_COLOR := Color("ffd080")

var _paving := BlockKit.tiled(PlazaTextures.paving())
var _brass := BlockKit.flat(Color("c8962e"), 0.4)


func build() -> void:
	_floor()
	_stage()
	_walls()
	_gate_arch()
	_stall(Vector3(-7.9, 0.0, -3.1), "BIBINGKA", PixelTextures.RED)
	_stall(Vector3(5.6, 0.0, -3.1), "HALO-HALO", PixelTextures.BLUE)
	_court_corner()
	_chairs()
	_long_table()
	_banderitas()
	_neighbours()
	_foreground()
	_background()
	_plaza_limits()


func _floor() -> void:
	BlockKit.box(_root, Vector3(70.0, 0.2, 28.0), Vector3(0.0, -0.14, -3.0), BlockKit.tiled(PixelTextures.grass()))
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.1, 9.0), Vector3(0.0, -0.05, -0.1), _paving)
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.1, 1.0), Vector3(0.0, -0.06, 4.9), BlockKit.tiled(PixelTextures.dirt()))
	# The path in from the street, past the arch.
	BlockKit.box(_root, Vector3(6.0, 0.1, 2.0), Vector3(-HALF_WIDTH - 3.2, -0.04, 1.0), _concrete)


## A raised, covered stage: cement platform, painted backdrop, banner, four posts and a yero roof.
func _stage() -> void:
	var depth := STAGE_FRONT_Z - BACK_WALL_Z
	var middle_z := BACK_WALL_Z + depth / 2.0
	BlockKit.box(_root, Vector3(STAGE_WIDTH, 0.55, depth), Vector3(STAGE_X, 0.275, middle_z), _concrete)
	BlockKit.box(_root, Vector3(STAGE_WIDTH + 0.06, 0.14, 0.06), Vector3(STAGE_X, 0.45, STAGE_FRONT_Z + 0.02), BlockKit.flat(PixelTextures.YELLOW, 0.2))
	BlockKit.box(_root, Vector3(1.6, 0.28, 0.35), Vector3(STAGE_X, 0.14, STAGE_FRONT_Z + 0.17), _concrete)
	BlockKit.box(_root, Vector3(STAGE_WIDTH - 0.2, 2.5, 0.12), Vector3(STAGE_X, 1.8, BACK_WALL_Z + 0.25), _painted(Color("31508c")))
	# The banner stands on the roof's front edge: from the fixed camera the roof hides the backdrop.
	BlockKit.box(_root, Vector3(5.4, 1.4, 0.06), Vector3(STAGE_X, 3.7, STAGE_FRONT_Z + 0.34), _dark_wood)
	var banner := BlockKit.picture(PlazaTextures.stage_banner(), Vector2.ONE, 0.35)
	BlockKit.quad(_root, Vector2(5.2, 1.3), Vector3(STAGE_X, 3.7, STAGE_FRONT_Z + 0.39), banner)
	for side: float in [-1.0, 1.0]:
		var edge := STAGE_X + side * (STAGE_WIDTH / 2.0 - 0.15)
		for post_z: float in [BACK_WALL_Z + 0.3, STAGE_FRONT_Z - 0.15]:
			BlockKit.box(_root, Vector3(0.16, 3.0, 0.16), Vector3(edge, 1.5, post_z), _dark_wood)
		# A loudspeaker box on each side.
		var speaker_x := STAGE_X + side * 3.2
		BlockKit.box(_root, Vector3(0.7, 1.0, 0.5), Vector3(speaker_x, 1.05, STAGE_FRONT_Z - 0.5), _black)
		BlockKit.ring(_root, 0.12, 0.2, Vector3(speaker_x, 1.25, STAGE_FRONT_Z - 0.24), _chrome, Vector3(90.0, 0.0, 0.0))
		BlockKit.ring(_root, 0.06, 0.11, Vector3(speaker_x, 0.8, STAGE_FRONT_Z - 0.24), _chrome, Vector3(90.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(STAGE_WIDTH + 0.5, 0.1, depth + 0.7), Vector3(STAGE_X, 3.2, middle_z), _zinc, Vector3(9.0, 0.0, 0.0))
	# The microphone, waiting for the announcements.
	BlockKit.cylinder(_root, 0.03, 1.1, Vector3(STAGE_X + 0.9, 1.1, STAGE_FRONT_Z - 0.45), _chrome)
	BlockKit.box(_root, Vector3(0.12, 0.16, 0.12), Vector3(STAGE_X + 0.9, 1.72, STAGE_FRONT_Z - 0.45), _black)
	var papers: Array[Color] = [PixelTextures.YELLOW, PixelTextures.PINK, PixelTextures.GREEN.lightened(0.3)]
	for index: int in papers.size():
		_parol(Vector3(STAGE_X - 2.8 + index * 2.8, 2.45, STAGE_FRONT_Z + 0.42), papers[index])
	_light(Vector3(STAGE_X, 2.5, STAGE_FRONT_Z + 0.2), BULB_COLOR, 1.8, 6.0)
	BlockKit.solid(_root, Vector3(STAGE_WIDTH, 3.0, depth + 0.4), Vector3(STAGE_X, 1.5, middle_z + 0.2))


## A lit paper star with a small light of its own colour.
func _parol(at: Vector3, paper: Color) -> void:
	var star := BlockKit.picture(PlazaTextures.parol(paper), Vector2.ONE, 1.3)
	BlockKit.quad(_root, Vector2(0.95, 0.95), at, star)
	BlockKit.box(_root, Vector3(0.02, 0.4, 0.02), at + Vector3(0.0, 0.55, -0.02), _black)
	_light(at + Vector3(0.0, -0.2, 0.4), paper, 0.7, 3.0)


func _light(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.position = at
	_root.add_child(light)


## Low hollow-block walls: the back, the right, and the left with a gap for the way to the street.
func _walls() -> void:
	_wall(Vector3(HALF_WIDTH * 2.0 + 0.6, 1.8, 0.25), Vector3(0.0, 0.9, BACK_WALL_Z))
	var length := FRONT_LIMIT_Z - BACK_WALL_Z
	_wall(Vector3(0.25, WALL_HEIGHT, length), Vector3(HALF_WIDTH + 0.2, WALL_HEIGHT / 2.0, BACK_WALL_Z + length / 2.0))
	var upper := GATE_FROM_Z - BACK_WALL_Z
	_wall(Vector3(0.25, WALL_HEIGHT, upper), Vector3(-HALF_WIDTH - 0.2, WALL_HEIGHT / 2.0, BACK_WALL_Z + upper / 2.0))
	var lower := FRONT_LIMIT_Z - GATE_TO_Z
	_wall(Vector3(0.25, WALL_HEIGHT, lower), Vector3(-HALF_WIDTH - 0.2, WALL_HEIGHT / 2.0, GATE_TO_Z + lower / 2.0))


## A hollow-block wall with a concrete cap.
func _wall(size: Vector3, center: Vector3) -> void:
	BlockKit.box(_root, size, center, _block)
	BlockKit.box(_root, Vector3(maxf(size.x, 0.4), 0.12, maxf(size.z, 0.4)), center + Vector3(0.0, size.y / 2.0 + 0.06, 0.0), _concrete)


## The bamboo arch over the way in, with a lamp on each post.
func _gate_arch() -> void:
	var bamboo := BlockKit.flat(Color("b8a050"))
	var x := -HALF_WIDTH - 0.2
	var middle_z := (GATE_FROM_Z + GATE_TO_Z) / 2.0
	for post_z: float in [GATE_FROM_Z - 0.1, GATE_TO_Z + 0.1]:
		BlockKit.cylinder(_root, 0.12, 2.7, Vector3(x, 1.35, post_z), bamboo)
		BlockKit.box(_root, Vector3(0.2, 0.24, 0.2), Vector3(x, 2.82, post_z), BlockKit.flat(BULB_COLOR, 3.0))
	for rail_y: float in [2.35, 2.6]:
		BlockKit.cylinder(_root, 0.08, GATE_TO_Z - GATE_FROM_Z + 0.4, Vector3(x, rail_y, middle_z), bamboo, Vector3(90.0, 0.0, 0.0))
	_light(Vector3(x + 0.7, 2.3, middle_z), BULB_COLOR, 1.2, 4.0)


## A food stall: a counter with a pot and cups, a striped awning on posts, a board and a bulb.
func _stall(at: Vector3, board: String, stripe: Color) -> void:
	BlockKit.box(_root, Vector3(2.0, 0.85, 0.6), at + Vector3(0.0, 0.43, 0.2), _wood)
	BlockKit.box(_root, Vector3(2.15, 0.08, 0.75), at + Vector3(0.0, 0.9, 0.2), _dark_wood)
	var lettering := BlockKit.picture(PlazaTextures.stall_sign(board, stripe), Vector2.ONE, 0.5)
	BlockKit.quad(_root, Vector2(1.8, 0.45), at + Vector3(0.0, 0.5, 0.52), lettering)
	for pole_x: float in [-1.02, 1.02]:
		BlockKit.box(_root, Vector3(0.1, 2.4, 0.1), at + Vector3(pole_x, 1.2, -0.35), _dark_wood)
		BlockKit.box(_root, Vector3(0.07, 1.3, 0.07), at + Vector3(pole_x, 1.55, 0.45), _dark_wood)
	BlockKit.box(_root, Vector3(2.4, 0.06, 1.2), at + Vector3(0.0, 2.35, 0.05), BlockKit.flat(stripe.darkened(0.2)), Vector3(14.0, 0.0, 0.0))
	var cloth := BlockKit.picture(PlazaTextures.awning(stripe), Vector2(3.0, 1.0))
	BlockKit.quad(_root, Vector2(2.4, 1.2), at + Vector3(0.0, 2.39, 0.05), cloth, Vector3(-76.0, 0.0, 0.0))
	BlockKit.cylinder(_root, 0.22, 0.3, at + Vector3(-0.55, 1.09, 0.15), _chrome)
	BlockKit.cylinder(_root, 0.24, 0.05, at + Vector3(-0.55, 1.27, 0.15), _iron)
	var treats: Array[Color] = [PixelTextures.YELLOW, PixelTextures.PINK, Color("8a4ab0")]
	for index: int in treats.size():
		BlockKit.cylinder(_root, 0.09, 0.2, at + Vector3(0.05 + index * 0.32, 1.04, 0.25), BlockKit.flat(treats[index], 0.2))
	BlockKit.box(_root, Vector3(0.14, 0.18, 0.14), at + Vector3(0.7, 1.95, 0.3), BlockKit.flat(BULB_COLOR, 3.0))
	_light(at + Vector3(0.2, 1.7, 0.6), BULB_COLOR, 1.4, 4.0)
	BlockKit.solid(_root, Vector3(2.25, 2.0, 0.9), at + Vector3(0.0, 1.0, 0.1))


## The ring off to the side, with its chalk key and a ball left under it.
func _court_corner() -> void:
	BlockKit.hoop(_root, HOOP_POST)
	var chalk := BlockKit.picture(PixelTextures.chalk_court())
	BlockKit.quad(_root, Vector2(3.2, 2.24), Vector3(HOOP_POST.x, 0.015, -1.9), chalk, Vector3(-90.0, 0.0, 0.0))
	BlockKit.cylinder(_root, 0.18, 0.26, Vector3(10.3, 0.14, -2.4), BlockKit.flat(Color("d86a28")))


## Two rows of folding chairs facing the stage, their backs to the camera.
func _chairs() -> void:
	var paints: Array[Material] = [BlockKit.flat(PixelTextures.BLUE), BlockKit.flat(PixelTextures.RED)]
	var rows: Array[float] = [-0.9, 0.7]
	for row: int in rows.size():
		for seat: int in 5:
			var at := Vector3(-6.4 + seat * 0.8, 0.0, rows[row])
			var paint := paints[(row + seat) % paints.size()]
			BlockKit.box(_root, Vector3(0.5, 0.06, 0.45), at + Vector3(0.0, 0.46, 0.0), paint)
			BlockKit.box(_root, Vector3(0.5, 0.3, 0.05), at + Vector3(0.0, 0.82, 0.22), paint)
			for leg_x: float in [-0.21, 0.21]:
				BlockKit.box(_root, Vector3(0.05, 0.9, 0.05), at + Vector3(leg_x, 0.45, 0.2), _chrome)
				BlockKit.box(_root, Vector3(0.05, 0.46, 0.05), at + Vector3(leg_x, 0.23, -0.18), _chrome)
		BlockKit.solid(_root, Vector3(3.8, 1.0, 0.5), Vector3(-4.8, 0.5, rows[row]))


## The tournament table: a tablecloth, two waiting stacks of pogs and the champion's cup.
func _long_table() -> void:
	BlockKit.box(_root, Vector3(3.2, 0.08, 1.0), TABLE + Vector3(0.0, 0.8, 0.0), BlockKit.tiled(PlazaTextures.tablecloth()))
	BlockKit.box(_root, Vector3(3.24, 0.22, 0.04), TABLE + Vector3(0.0, 0.69, 0.51), BlockKit.flat(PixelTextures.RED))
	for leg_x: float in [-1.45, 1.45]:
		for leg_z: float in [-0.38, 0.38]:
			BlockKit.box(_root, Vector3(0.1, 0.76, 0.1), TABLE + Vector3(leg_x, 0.38, leg_z), _dark_wood)
	var faces: Array[Color] = [PixelTextures.YELLOW, PixelTextures.BLUE, PixelTextures.PINK, PixelTextures.CHALK]
	for stack_x: float in [-0.7, 0.5]:
		for pog: int in 6:
			var at := TABLE + Vector3(stack_x, 0.86 + pog * 0.04, 0.05)
			BlockKit.cylinder(_root, 0.16, 0.035, at, BlockKit.flat(faces[pog % faces.size()], 0.15))
	var cup := TABLE + Vector3(1.2, 0.84, -0.15)
	BlockKit.cylinder(_root, 0.14, 0.08, cup + Vector3(0.0, 0.04, 0.0), _dark_wood)
	BlockKit.cylinder(_root, 0.05, 0.16, cup + Vector3(0.0, 0.16, 0.0), _brass)
	BlockKit.cylinder(_root, 0.15, 0.22, cup + Vector3(0.0, 0.35, 0.0), _brass)
	_light(TABLE + Vector3(0.0, 2.0, 0.9), BULB_COLOR, 1.0, 3.5)
	BlockKit.solid(_root, Vector3(3.2, 1.0, 1.0), TABLE + Vector3(0.0, 0.5, 0.0))


## Strings of paper flags from the stage out to the walls and along its front, kept behind the
## walkway so they hang over the scene without hiding anyone. Bulbs run along the back wall.
func _banderitas() -> void:
	for side: float in [-1.0, 1.0]:
		var from := Vector3(STAGE_X + side * STAGE_WIDTH / 2.0, 3.15, STAGE_FRONT_Z)
		for pole_z: float in [-4.2, 0.3]:
			var pole := Vector3(side * (HALF_WIDTH + 0.2), 3.4, pole_z)
			BlockKit.cylinder(_root, 0.08, pole.y, Vector3(pole.x, pole.y / 2.0, pole.z), _dark_wood)
			_bunting(from, pole, 0.5)
	_bunting(Vector3(STAGE_X - STAGE_WIDTH / 2.0, 3.15, STAGE_FRONT_Z),
		Vector3(STAGE_X + STAGE_WIDTH / 2.0, 3.15, STAGE_FRONT_Z), 0.35)
	for bulb: int in 21:
		var part := bulb / 20.0
		var at := Vector3(lerpf(-HALF_WIDTH, HALF_WIDTH, part), 3.55 - pow(sin(part * PI * 4.0), 2.0) * 0.3, -4.35)
		var color := PlazaTextures.PENNANT_COLORS[bulb % PlazaTextures.PENNANT_COLORS.size()]
		BlockKit.box(_root, Vector3(0.1, 0.12, 0.1), at, BlockKit.flat(color.lightened(0.3), 2.2))


## A sagging string with a paper flag every half metre.
func _bunting(from: Vector3, to: Vector3, sag: float) -> void:
	_wire(from, to, sag)
	var papers: Array[Material] = []
	for color: Color in PlazaTextures.PENNANT_COLORS:
		papers.append(BlockKit.picture(PlazaTextures.pennant(color), Vector2.ONE, 0.45))
	var count := int(from.distance_to(to) / 0.5)
	for index: int in range(1, count):
		var part := float(index) / count
		var at := from.lerp(to, part) - Vector3(0.0, sag * 4.0 * part * (1.0 - part) + 0.17, 0.0)
		var paper := BlockKit.quad(_root, Vector2(0.3, 0.34), at, papers[index % papers.size()])
		paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Lit houses just past both side walls, so the plaza sits among neighbours.
func _neighbours() -> void:
	_house(-15.8, 4.4, _painted(Color("d89aa0")), _rusty, 0.8)
	_house(15.2, 4.6, _wood, _zinc, -0.7)
	for side: float in [-1.0, 1.0]:
		_tree(Vector3(side * 13.0, 0.0, 3.4))
		_bush(Vector3(side * 13.6, 0.0, -1.4), 1.3)


## Unseen blocks along the walls, the gate and the front, so there is nowhere to fall out of.
func _plaza_limits() -> void:
	var width := HALF_WIDTH * 2.0 + 1.0
	var length := FRONT_LIMIT_Z - BACK_WALL_Z + 0.5
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, BACK_WALL_Z - 0.1))
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_LIMIT_Z + 0.25))
	for side: float in [-1.0, 1.0]:
		BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(side * LIMIT_X, 1.5, BACK_WALL_Z - 0.25 + length / 2.0))

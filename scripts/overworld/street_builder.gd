class_name StreetBuilder
extends RefCounted
## Owner: feat/overworld. Builds the barangay street's blocks and collision. The street runs along x
## (40 m); houses stand on the -z side and the camera looks from +z.

const HALF_LENGTH := 20.0
## Centre z of the houses, and where their front walls and colliders end.
const HOUSE_Z := -5.0
const FACADE_Z := -3.8
const HOUSE_FRONT_Z := -3.45
const BACK_LIMIT_Z := -4.6
const FRONT_LIMIT_Z := 4.2

var _root: Node3D
var _rng := RandomNumberGenerator.new()

var _concrete := BlockKit.tiled(PixelTextures.road())
var _block := BlockKit.tiled(PixelTextures.hollow_block())
var _wood := BlockKit.tiled(PixelTextures.wood_planks())
var _dark_wood := BlockKit.tiled(PixelTextures.wood_planks(), Color(0.65, 0.55, 0.5))
var _rusty := BlockKit.tiled(PixelTextures.yero_rusty())
var _zinc := BlockKit.tiled(PixelTextures.yero_fresh())
var _leaves := BlockKit.tiled(PixelTextures.leaves())
var _capiz := PixelTextures.capiz_window()
var _grille := BlockKit.picture(PixelTextures.window_grille(), Vector2(2.0, 1.0))
var _iron := BlockKit.flat(PixelTextures.IRON)
var _black := BlockKit.flat(Color("221c26"))
var _chrome := BlockKit.flat(Color("d4d8de"))


func _init(root: Node3D) -> void:
	_root = root
	_rng.seed = 1996


func build() -> void:
	_ground()
	_house(-17.0, 4.6, _painted(Color("6fa8b8")), _zinc, -0.6)
	_house(-11.4, 4.4, _block, _rusty, 0.9)
	_store(-5.8)
	_back_wall()
	_house(10.2, 4.4, _wood, _rusty, -0.9)
	_house(15.8, 4.8, _painted(Color("d89aa0")), BlockKit.tiled(PixelTextures.yero_fresh(), Color(0.6, 0.85, 0.7)), 0.3)
	_basketball(2.5)
	_poso(Vector3(7.0, 0.0, -3.0))
	_jeepney(Vector3(15.4, 0.0, -1.75))
	_kariton(Vector3(11.2, 0.0, 2.1))
	_bench(Vector3(-2.2, 0.0, -2.9))
	_chalk()
	_poles_and_wires()
	_plants()
	_foreground()
	_background()
	_lamps()
	_limits()


func _ground() -> void:
	var grass := BlockKit.tiled(PixelTextures.grass())
	var dirt := BlockKit.tiled(PixelTextures.dirt())
	var sidewalk := BlockKit.tiled(PixelTextures.sidewalk())
	BlockKit.box(_root, Vector3(70.0, 0.2, 28.0), Vector3(0.0, -0.14, -3.0), grass)
	BlockKit.box(_root, Vector3(60.0, 0.1, 4.4), Vector3(0.0, -0.05, 0.4), _concrete)
	BlockKit.box(_root, Vector3(60.0, 0.1, 2.0), Vector3(0.0, -0.02, -2.8), sidewalk)
	BlockKit.box(_root, Vector3(60.0, 0.1, 1.5), Vector3(0.0, -0.03, 3.35), dirt)
	BlockKit.box(_root, Vector3(60.0, 0.1, 3.0), Vector3(0.0, -0.06, -5.3), dirt)
	var cracked := BlockKit.tiled(PixelTextures.road_cracked())
	for at: Vector2 in [Vector2(-17.5, 0.5), Vector2(-16.5, 0.5), Vector2(-5.5, 1.5), Vector2(-4.5, 1.5),
			Vector2(-1.5, -0.5), Vector2(6.5, 0.5), Vector2(7.5, 0.5), Vector2(17.5, 1.5)]:
		BlockKit.box(_root, Vector3(1.0, 0.01, 1.0), Vector3(at.x, 0.001, at.y), cracked)


## A house with a door, capiz windows and a sloping yero roof.
func _house(x: float, width: float, wall: Material, roof: Material, door_x: float) -> void:
	var height := 2.6
	BlockKit.box(_root, Vector3(width, height, 2.4), Vector3(x, height / 2.0, HOUSE_Z), wall)
	_roof(x, width, height, roof)
	BlockKit.box(_root, Vector3(1.1, 2.0, 0.08), Vector3(x + door_x, 1.0, FACADE_Z + 0.02), _dark_wood)
	BlockKit.box(_root, Vector3(0.9, 1.8, 0.08), Vector3(x + door_x, 0.9, FACADE_Z + 0.04), _wood)
	BlockKit.box(_root, Vector3(0.08, 0.08, 0.06), Vector3(x + door_x + 0.28, 0.9, FACADE_Z + 0.1), _chrome)
	BlockKit.box(_root, Vector3(1.4, 0.14, 0.45), Vector3(x + door_x, 0.07, FACADE_Z + 0.2), _block)
	# Windows go on whichever sides of the door have room.
	for side: float in [-1.0, 1.0]:
		var window_x := side * (width / 2.0 - 0.95)
		if absf(window_x - door_x) > 1.4:
			_window(x + window_x, 1.3)
	BlockKit.solid(_root, Vector3(width, 3.0, 2.65), Vector3(x, 1.5, HOUSE_FRONT_Z - 1.325))


func _window(x: float, y: float) -> void:
	BlockKit.box(_root, Vector3(1.4, 1.12, 0.06), Vector3(x, y, FACADE_Z + 0.01), _dark_wood)
	var panes := BlockKit.picture(_capiz, Vector2.ONE, 0.25)
	BlockKit.quad(_root, Vector2(1.25, 1.0), Vector3(x, y, FACADE_Z + 0.05), panes)
	BlockKit.box(_root, Vector3(1.5, 0.08, 0.16), Vector3(x, y - 0.58, FACADE_Z + 0.07), _wood)


## A shed roof sloping down toward the street, with the wall filled in underneath at the back.
func _roof(x: float, width: float, wall_height: float, material: Material) -> void:
	BlockKit.box(_root, Vector3(width, 0.55, 1.2), Vector3(x, wall_height + 0.2, -5.6), _dark_wood)
	BlockKit.box(_root, Vector3(width + 0.4, 0.1, 3.0), Vector3(x, wall_height + 0.34, -4.95), material, Vector3(15.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(width + 0.4, 0.1, 0.14), Vector3(x, wall_height - 0.06, -3.52), _dark_wood)


func _store(x: float) -> void:
	var wall := _painted(Color("e0a848"))
	var trim := _painted(Color("3f8a62"))
	BlockKit.box(_root, Vector3(4.2, 2.6, 2.4), Vector3(x, 1.3, HOUSE_Z), wall)
	BlockKit.box(_root, Vector3(4.24, 0.7, 0.06), Vector3(x, 0.35, FACADE_Z), trim)
	_roof(x, 4.2, 2.6, BlockKit.tiled(PixelTextures.yero_fresh(), Color(0.85, 0.45, 0.35)))
	# The grille window, with the goods showing behind it.
	var shelves := BlockKit.picture(PixelTextures.store_shelves(), Vector2.ONE, 0.5)
	BlockKit.box(_root, Vector3(2.6, 1.2, 0.06), Vector3(x - 0.3, 1.6, FACADE_Z + 0.01), _dark_wood)
	BlockKit.quad(_root, Vector2(2.4, 1.05), Vector3(x - 0.3, 1.6, FACADE_Z + 0.05), shelves)
	BlockKit.quad(_root, Vector2(2.4, 1.05), Vector3(x - 0.3, 1.6, FACADE_Z + 0.12), _grille)
	# Counter, with candy jars on top.
	BlockKit.box(_root, Vector3(2.7, 0.95, 0.4), Vector3(x - 0.3, 0.48, -3.58), _wood)
	BlockKit.box(_root, Vector3(2.85, 0.1, 0.55), Vector3(x - 0.3, 1.0, -3.55), _dark_wood)
	var jars: Array[Color] = [PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.PINK]
	for index: int in jars.size():
		var jar_x := x - 1.35 + index * 0.35
		BlockKit.cylinder(_root, 0.12, 0.28, Vector3(jar_x, 1.19, -3.5), BlockKit.flat(jars[index], 0.15))
		BlockKit.cylinder(_root, 0.08, 0.06, Vector3(jar_x, 1.36, -3.5), _chrome)
	# Side door and the hand-painted sign on the roof edge.
	BlockKit.box(_root, Vector3(0.75, 1.8, 0.06), Vector3(x + 1.55, 0.9, FACADE_Z + 0.03), _dark_wood)
	BlockKit.box(_root, Vector3(3.36, 1.32, 0.08), Vector3(x, 3.2, -3.52), _dark_wood)
	var lettering := BlockKit.picture(PixelTextures.store_sign(), Vector2.ONE, 0.2)
	BlockKit.quad(_root, Vector2(3.2, 1.2), Vector3(x, 3.2, -3.47), lettering)
	BlockKit.solid(_root, Vector3(4.2, 3.0, 2.65), Vector3(x, 1.5, HOUSE_FRONT_Z - 1.325))
	BlockKit.solid(_root, Vector3(2.85, 1.1, 0.55), Vector3(x - 0.3, 0.55, -3.55))


## The hollow-block wall behind the court, pasted with signs.
func _back_wall() -> void:
	BlockKit.box(_root, Vector3(11.7, 2.0, 0.25), Vector3(2.05, 1.0, -4.6), _block)
	BlockKit.box(_root, Vector3(11.7, 0.12, 0.4), Vector3(2.05, 2.06, -4.6), _concrete)
	var posters: Array[ImageTexture] = [
		PixelTextures.soda_poster(), PixelTextures.bawal_sign(), PixelTextures.fiesta_poster()]
	var places: Array[float] = [-2.5, -0.4, 4.4]
	for index: int in posters.size():
		BlockKit.quad(_root, Vector2(1.7, 1.9), Vector3(places[index], 1.02, -4.46), BlockKit.picture(posters[index]))


## The ring nailed to a post, with its backboard.
func _basketball(x: float) -> void:
	var rim := BlockKit.flat(Color("e86a28"))
	var paint := BlockKit.flat(PixelTextures.RED)
	BlockKit.box(_root, Vector3(0.24, 3.4, 0.24), Vector3(x, 1.7, -3.85), _dark_wood)
	BlockKit.box(_root, Vector3(1.4, 0.95, 0.08), Vector3(x, 3.0, -3.68), BlockKit.tiled(PixelTextures.painted_wall(PixelTextures.CREAM)))
	for edge: float in [-1.0, 1.0]:
		BlockKit.box(_root, Vector3(0.6, 0.06, 0.02), Vector3(x, 2.93 + edge * 0.2, -3.63), paint)
		BlockKit.box(_root, Vector3(0.06, 0.44, 0.02), Vector3(x + edge * 0.28, 2.93, -3.63), paint)
	BlockKit.ring(_root, 0.24, 0.3, Vector3(x, 2.68, -3.32), rim)
	for strand: int in 8:
		var offset := Vector2.from_angle(TAU * strand / 8.0) * 0.22
		BlockKit.box(_root, Vector3(0.025, 0.36, 0.025), Vector3(x + offset.x, 2.5, -3.32 + offset.y), BlockKit.flat(PixelTextures.CHALK))
	BlockKit.solid(_root, Vector3(0.3, 3.0, 0.3), Vector3(x, 1.5, -3.85))


## The hand water pump on its concrete slab.
func _poso(at: Vector3) -> void:
	var green := BlockKit.flat(PixelTextures.GREEN.darkened(0.1))
	BlockKit.box(_root, Vector3(1.4, 0.12, 1.1), at + Vector3(0.1, 0.06, 0.0), _concrete)
	BlockKit.cylinder(_root, 0.11, 0.8, at + Vector3(0.0, 0.5, 0.0), green)
	BlockKit.cylinder(_root, 0.18, 0.4, at + Vector3(0.0, 1.0, 0.0), green)
	BlockKit.cylinder(_root, 0.07, 0.35, at + Vector3(0.28, 0.95, 0.0), green, Vector3(0.0, 0.0, 75.0))
	BlockKit.box(_root, Vector3(0.75, 0.08, 0.08), at + Vector3(-0.35, 1.32, 0.0), _iron, Vector3(0.0, 0.0, -25.0))
	BlockKit.cylinder(_root, 0.2, 0.34, at + Vector3(0.52, 0.29, 0.0), _chrome)
	BlockKit.cylinder(_root, 0.17, 0.02, at + Vector3(0.52, 0.47, 0.0), BlockKit.flat(Color("4a7ab0")))
	BlockKit.solid(_root, Vector3(1.0, 1.4, 0.6), at + Vector3(0.15, 0.7, 0.0))


## A parked jeepney, nose toward +x.
func _jeepney(at: Vector3) -> void:
	var red := BlockKit.flat(PixelTextures.RED)
	var glass := BlockKit.flat(Color("7ab0c8"), 0.15)
	BlockKit.box(_root, Vector3(3.4, 0.75, 1.5), at + Vector3(-0.5, 0.82, 0.0), _chrome)
	var side := BlockKit.picture(PixelTextures.jeepney_side())
	BlockKit.quad(_root, Vector2(3.4, 0.75), at + Vector3(-0.5, 0.82, 0.76), side)
	BlockKit.box(_root, Vector3(3.2, 0.62, 1.2), at + Vector3(-0.6, 1.5, -0.1), _black)
	for post_x: float in [-2.14, -1.35, -0.55, 0.25, 1.14]:
		BlockKit.box(_root, Vector3(0.09, 0.7, 0.09), at + Vector3(post_x, 1.52, 0.7), _chrome)
		BlockKit.box(_root, Vector3(0.09, 0.7, 0.09), at + Vector3(post_x, 1.52, -0.7), _chrome)
	BlockKit.box(_root, Vector3(3.5, 0.06, 0.04), at + Vector3(-0.5, 1.45, 0.74), _chrome)
	BlockKit.box(_root, Vector3(3.9, 0.16, 1.6), at + Vector3(-0.45, 1.94, 0.0), red)
	BlockKit.box(_root, Vector3(3.5, 0.08, 1.35), at + Vector3(-0.45, 2.06, 0.0), BlockKit.flat(PixelTextures.YELLOW))
	for rail: float in [-0.62, 0.62]:
		BlockKit.box(_root, Vector3(3.4, 0.06, 0.06), at + Vector3(-0.5, 2.22, rail), _chrome)
	for stripe: float in [-0.2, 0.2]:
		BlockKit.box(_root, Vector3(3.5, 0.02, 0.1), at + Vector3(-0.45, 2.11, stripe), BlockKit.flat(PixelTextures.BLUE))
	var sack := BlockKit.tiled(PixelTextures.painted_wall(PixelTextures.CREAM.darkened(0.2)))
	BlockKit.box(_root, Vector3(0.7, 0.36, 0.6), at + Vector3(-1.6, 2.28, 0.1), sack, Vector3(0.0, 15.0, 0.0))
	BlockKit.box(_root, Vector3(0.5, 0.28, 0.5), at + Vector3(-0.9, 2.24, -0.2), sack, Vector3(0.0, -20.0, 0.0))
	BlockKit.box(_root, Vector3(0.08, 0.62, 1.4), at + Vector3(1.22, 1.52, 0.0), glass)
	# Hood, grille, bumper, headlights and the little horses.
	BlockKit.box(_root, Vector3(1.15, 0.55, 1.15), at + Vector3(1.75, 0.76, 0.0), red)
	BlockKit.box(_root, Vector3(0.1, 0.5, 1.0), at + Vector3(2.36, 0.74, 0.0), _chrome)
	for bar: float in [-0.3, -0.1, 0.1, 0.3]:
		BlockKit.box(_root, Vector3(0.04, 0.4, 0.05), at + Vector3(2.43, 0.74, bar), _iron)
	BlockKit.box(_root, Vector3(0.18, 0.16, 1.6), at + Vector3(2.45, 0.42, 0.0), _chrome)
	for lamp: float in [-0.5, 0.5]:
		BlockKit.box(_root, Vector3(0.12, 0.18, 0.18), at + Vector3(2.4, 0.9, lamp), BlockKit.flat(Color("ffe8a0"), 1.2))
	for horse: float in [1.6, 2.05]:
		BlockKit.box(_root, Vector3(0.22, 0.12, 0.05), at + Vector3(horse, 1.14, 0.25), _chrome)
		BlockKit.box(_root, Vector3(0.07, 0.16, 0.05), at + Vector3(horse + 0.1, 1.24, 0.25), _chrome)
	for wheel_x: float in [-1.55, 1.7]:
		for wheel_z: float in [-0.74, 0.8]:
			BlockKit.cylinder(_root, 0.4, 0.26, at + Vector3(wheel_x, 0.4, wheel_z), _black, Vector3(90.0, 0.0, 0.0))
			BlockKit.cylinder(_root, 0.16, 0.3, at + Vector3(wheel_x, 0.4, wheel_z), _chrome, Vector3(90.0, 0.0, 0.0))
	# Solid back to the house fronts: a kid squeezed behind it would be out of sight.
	var front_z := at.z + 0.875
	var depth := front_z - HOUSE_FRONT_Z
	BlockKit.solid(_root, Vector3(4.85, 2.0, depth), Vector3(at.x + 0.15, 1.0, front_z - depth / 2.0))


## The magbobote's pushcart, loaded with bottles and old newspapers.
func _kariton(at: Vector3) -> void:
	BlockKit.box(_root, Vector3(1.5, 0.12, 0.95), at + Vector3(0.0, 0.55, 0.0), _wood)
	for side: float in [-0.48, 0.48]:
		BlockKit.box(_root, Vector3(1.5, 0.34, 0.08), at + Vector3(0.0, 0.76, side), _wood)
		BlockKit.cylinder(_root, 0.38, 0.1, at + Vector3(0.1, 0.38, side * 1.2), _black, Vector3(90.0, 0.0, 0.0))
		BlockKit.cylinder(_root, 0.12, 0.14, at + Vector3(0.1, 0.38, side * 1.2), _wood, Vector3(90.0, 0.0, 0.0))
		BlockKit.box(_root, Vector3(0.7, 0.07, 0.07), at + Vector3(-1.05, 0.7, side * 0.8), _dark_wood)
	BlockKit.box(_root, Vector3(0.08, 0.34, 0.95), at + Vector3(0.72, 0.76, 0.0), _wood)
	BlockKit.box(_root, Vector3(0.55, 0.45, 0.6), at + Vector3(0.38, 0.84, 0.0), BlockKit.tiled(PixelTextures.painted_wall(PixelTextures.CREAM.darkened(0.15))))
	var glass := BlockKit.flat(PixelTextures.GREEN, 0.15)
	for bottle: int in 6:
		var spot := at + Vector3(-0.55 + (bottle % 3) * 0.22, 0.82, -0.2 + (bottle / 3) * 0.35)
		BlockKit.cylinder(_root, 0.08, 0.34, spot, glass)
		BlockKit.cylinder(_root, 0.035, 0.14, spot + Vector3(0.0, 0.23, 0.0), glass)
	BlockKit.solid(_root, Vector3(1.7, 1.2, 1.25), at + Vector3(0.0, 0.6, 0.0))


func _bench(at: Vector3) -> void:
	BlockKit.box(_root, Vector3(1.8, 0.1, 0.45), at + Vector3(0.0, 0.5, 0.0), _wood)
	for leg_x: float in [-0.75, 0.75]:
		for leg_z: float in [-0.15, 0.15]:
			BlockKit.box(_root, Vector3(0.1, 0.46, 0.1), at + Vector3(leg_x, 0.23, leg_z), _dark_wood)
	BlockKit.solid(_root, Vector3(1.8, 0.7, 0.5), at + Vector3(0.0, 0.35, 0.0))


## Chalk lines on the road: the basketball court and the piko grid.
func _chalk() -> void:
	var flat_down := Vector3(-90.0, 0.0, 0.0)
	BlockKit.quad(_root, Vector2(5.0, 3.5), Vector3(2.5, 0.015, -1.15), BlockKit.picture(PixelTextures.chalk_court()), flat_down)
	BlockKit.quad(_root, Vector2(4.0, 2.0), Vector3(Street.PIKO_CENTER.x, 0.017, Street.PIKO_CENTER.z), BlockKit.picture(PixelTextures.piko_grid()), flat_down)


func _poles_and_wires() -> void:
	var tops: Array[float] = [-19.6, -8.55, 5.9, 12.9, 19.4]
	for x: float in tops:
		BlockKit.cylinder(_root, 0.12, 4.7, Vector3(x, 2.35, -3.75), _dark_wood)
		for arm_y: float in [4.45, 4.0]:
			BlockKit.box(_root, Vector3(0.1, 0.1, 1.2), Vector3(x, arm_y, -3.75), _dark_wood)
		BlockKit.ring(_root, 0.17, 0.2, Vector3(x + 0.1, 3.75, -3.6), _black, Vector3(80.0, 0.0, 25.0))
		BlockKit.solid(_root, Vector3(0.3, 3.0, 0.3), Vector3(x, 1.5, -3.75))
	BlockKit.cylinder(_root, 0.2, 0.45, Vector3(-8.55, 3.5, -3.5), BlockKit.flat(Color("55585e")))
	var ends: Array[float] = [-30.0]
	ends.append_array(tops)
	ends.append(30.0)
	for span: int in ends.size() - 1:
		for strand: int in 3:
			var from := Vector3(ends[span], 4.5 - _rng.randf() * 0.55, -3.75 + _rng.randf_range(-0.55, 0.55))
			var to := Vector3(ends[span + 1], 4.5 - _rng.randf() * 0.55, -3.75 + _rng.randf_range(-0.55, 0.55))
			_wire(from, to, _rng.randf_range(0.15, 0.9))
	# Drop lines to the roofs, crossing every which way.
	for x: float in tops:
		for side: float in [-1.0, 1.0]:
			_wire(Vector3(x, 4.0, -3.75), Vector3(x + side * _rng.randf_range(1.5, 3.5), 2.9, -4.2), _rng.randf_range(0.2, 0.5))


## A sagging wire made of short straight pieces.
func _wire(from: Vector3, to: Vector3, sag: float) -> void:
	var previous := from
	for step: int in range(1, 11):
		var part := step / 10.0
		var next := from.lerp(to, part) - Vector3(0.0, sag * 4.0 * part * (1.0 - part), 0.0)
		var piece := BlockKit.box(_root, Vector3(0.02, 0.02, previous.distance_to(next)), (previous + next) / 2.0, _black)
		piece.basis = Basis.looking_at(next - previous)
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		previous = next


func _plants() -> void:
	var cans: Array[ImageTexture] = [
		PixelTextures.plant_in_can(PixelTextures.RUST), PixelTextures.plant_in_can(PixelTextures.BLUE),
		PixelTextures.plant_in_can(PixelTextures.RED)]
	var spots: Array[Vector2] = [
		Vector2(-19.1, -3.35), Vector2(-15.2, -3.4), Vector2(-13.1, -3.4), Vector2(-8.1, -3.3),
		Vector2(8.4, -3.35), Vector2(11.9, -3.4), Vector2(19.0, -3.3),
		Vector2(-18.7, 3.9), Vector2(-6.2, 4.3), Vector2(-5.5, 4.35),
		Vector2(1.2, 4.3), Vector2(7.6, 4.3), Vector2(8.3, 4.35), Vector2(16.5, 4.3)]
	for index: int in spots.size():
		var plant := Sprite3D.new()
		BlockKit.stand_up(plant, PixelTextures.TILE)
		plant.texture = cans[index % cans.size()]
		plant.position += Vector3(spots[index].x, 0.0, spots[index].y)
		_root.add_child(plant)


## Fences and bushes in front of the walkway, close to the camera so they blur.
func _foreground() -> void:
	for start: float in [-23.0, -14.0, -3.0, 4.0, 13.0, 20.0]:
		for post: int in 6:
			BlockKit.box(_root, Vector3(0.12, 0.8, 0.12), Vector3(start + post * 0.7, 0.4, 4.55), _wood)
		for rail_y: float in [0.35, 0.65]:
			BlockKit.box(_root, Vector3(3.7, 0.09, 0.06), Vector3(start + 1.75, rail_y, 4.61), _wood)
	for x: float in [-21.0, -16.0, -8.5, -0.5, 9.5, 18.5, 22.0]:
		_bush(Vector3(x, 0.0, 5.4), _rng.randf_range(0.9, 1.3))


func _bush(at: Vector3, size: float) -> void:
	for lump: int in 4:
		var offset := Vector3(_rng.randf_range(-0.6, 0.6), 0.3 + lump * 0.22, _rng.randf_range(-0.3, 0.3)) * size
		var side := (1.0 - lump * 0.14) * size
		BlockKit.box(_root, Vector3(side, side * 0.7, side), at + offset, _leaves, Vector3(0.0, _rng.randf_range(0.0, 45.0), 0.0))


func _tree(at: Vector3) -> void:
	BlockKit.cylinder(_root, 0.22, 2.6, at + Vector3(0.0, 1.3, 0.0), _dark_wood)
	_bush(at + Vector3(0.0, 2.0, 0.0), 2.0)


## Rooftops and trees behind the street and past both ends, so the view never runs out.
func _background() -> void:
	var paints: Array[Material] = [
		_block, _wood, _painted(Color("b8a0c8")), _painted(Color("a8c888")), _painted(Color("d8b888"))]
	var roofs: Array[Material] = [_rusty, _zinc]
	for index: int in 12:
		var x := -33.0 + index * 6.0 + _rng.randf_range(-0.6, 0.6)
		var z := -9.5 + _rng.randf_range(-0.8, 0.5)
		var height := _rng.randf_range(1.8, 2.8)
		BlockKit.box(_root, Vector3(4.2, height, 2.4), Vector3(x, height / 2.0, z), paints[index % paints.size()])
		BlockKit.box(_root, Vector3(4.7, 0.1, 3.0), Vector3(x, height + 0.3, z), roofs[index % 2], Vector3(14.0, 0.0, 0.0))
		_tree(Vector3(x + 3.0, 0.0, -7.2 - _rng.randf_range(0.0, 1.0)))
	for end: float in [-1.0, 1.0]:
		BlockKit.box(_root, Vector3(0.3, 1.6, 6.0), Vector3(end * 20.6, 0.8, -1.8), _block)
		BlockKit.box(_root, Vector3(4.0, 2.6, 3.2), Vector3(end * 24.5, 1.3, -3.6), paints[2 if end < 0.0 else 3])
		BlockKit.box(_root, Vector3(4.6, 0.1, 3.8), Vector3(end * 24.5, 2.9, -3.6), _rusty, Vector3(10.0, 0.0, 0.0))
		_tree(Vector3(end * 22.5, 0.0, 0.8))
		_tree(Vector3(end * 26.0, 0.0, 3.5))
		_bush(Vector3(end * 21.5, 0.0, 3.8), 1.4)


## Warm bulbs by the doors and over the court.
func _lamps() -> void:
	var glow := BlockKit.flat(Color("ffd080"), 3.0)
	for at: Vector3 in [Vector3(-16.6, 2.25, -3.45), Vector3(-3.95, 2.2, -3.45),
			Vector3(5.65, 3.4, -3.4), Vector3(9.25, 2.25, -3.45)]:
		BlockKit.box(_root, Vector3(0.18, 0.22, 0.18), at, glow)
		BlockKit.box(_root, Vector3(0.32, 0.06, 0.32), at + Vector3(0.0, 0.15, 0.0), _iron)
		var light := OmniLight3D.new()
		light.light_color = Color("ffb050")
		light.light_energy = 1.6
		light.omni_range = 4.5
		light.position = at + Vector3(0.0, -0.1, 0.35)
		_root.add_child(light)


## Invisible walls that keep the player on the street.
func _limits() -> void:
	BlockKit.solid(_root, Vector3(41.0, 3.0, 0.5), Vector3(0.0, 1.5, BACK_LIMIT_Z - 0.25))
	BlockKit.solid(_root, Vector3(41.0, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_LIMIT_Z + 0.25))
	for end: float in [-1.0, 1.0]:
		BlockKit.solid(_root, Vector3(0.5, 3.0, 10.0), Vector3(end * (HALF_LENGTH + 0.25), 1.5, 0.0))


func _painted(color: Color) -> StandardMaterial3D:
	return BlockKit.tiled(PixelTextures.painted_wall(color))

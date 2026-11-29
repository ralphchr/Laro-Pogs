class_name AlleyBuilder
extends StreetBuilder
## Owner: feat/alley. Builds the alley (GDD §2), the eskinita: a narrow cement path between houses,
## with a plywood mesa under a tarp, laundry lines, plants in cans, a tricycle backed half into a gap
## and a couple of stray cats. It borrows the street's materials, so every area shares one palette.
## The alley runs along x (16 m); the tall houses are at the back (-z), and everything in front of the
## path stays low so the fixed camera sees over it.

const HALF_WIDTH := 8.0
## Where the back houses' front walls stand, and where their collider ends.
const HOUSE_WALL_Z := -1.65
const BACK_FACE_Z := -1.55
## The low wall along the front, and where the unseen block in front of it begins.
const FRONT_WALL_Z := 2.45
const FRONT_FACE_Z := 2.2
## The end wall on the left has a gap for the way back to the court, from GATE_FROM_Z to GATE_TO_Z.
const GATE_FROM_Z := -0.4
const GATE_TO_Z := 1.4
const END_WALL_HEIGHT := 1.3
## Invisible blocks stand this far out from the middle, so the player stops at the end walls' faces.
const LIMIT_X := HALF_WIDTH + 0.25
const MESA := Vector3(0.2, 0.0, -0.95)
const MESA_TOP := 0.78
## The gap between two houses where the tricycle is parked.
const TRICYCLE := Vector3(4.9, 0.0, -1.5)

var _plywood := BlockKit.tiled(AlleyTextures.plywood())
var _tarp := BlockKit.tiled(AlleyTextures.tarp())


func build() -> void:
	_floor()
	_houses()
	_end_walls()
	_front_wall()
	_mesa()
	_awning()
	_tricycle(TRICYCLE)
	_drum_and_crates()
	_laundry()
	_plants()
	_cats()
	_beyond()
	_alley_limits()


## Packed earth everywhere, the narrow cement path over it, and a covered drain along the front.
func _floor() -> void:
	BlockKit.box(_root, Vector3(70.0, 0.2, 28.0), Vector3(0.0, -0.16, -3.0), BlockKit.tiled(PixelTextures.dirt()))
	var length := HALF_WIDTH * 2.0 + 0.4
	var path := BlockKit.tiled(PixelTextures.sidewalk(), Color(0.82, 0.8, 0.78))
	BlockKit.box(_root, Vector3(length, 0.1, 4.2), Vector3(0.0, -0.05, 0.35), path)
	BlockKit.box(_root, Vector3(length, 0.02, 0.3), Vector3(0.0, 0.005, 2.0), _black)
	for slab: int in 16:
		BlockKit.box(_root, Vector3(0.14, 0.03, 0.34), Vector3(-7.5 + slab, 0.01, 2.0), _concrete)
	var cracked := BlockKit.tiled(PixelTextures.road_cracked(), Color(0.9, 0.86, 0.82))
	for at: Vector2 in [Vector2(-5.5, 0.5), Vector2(-4.5, 0.5), Vector2(1.5, 1.5), Vector2(6.5, 0.5)]:
		BlockKit.box(_root, Vector3(1.0, 0.01, 1.0), Vector3(at.x, 0.001, at.y), cracked)


## The row of houses along the back, shoulder to shoulder except for the tricycle's gap.
func _houses() -> void:
	_alley_house(-6.4, 3.6, 2.7, _block, _rusty, 0.7)
	_alley_house(-2.9, 3.4, 2.4, _painted(Color("a8c888")), _zinc, -0.9)
	_alley_house(1.3, 5.0, 2.9, _block, _rusty, -1.7)
	_alley_house(7.3, 2.4, 2.5, _painted(Color("d89aa0")), _zinc, 0.2)
	# The gap: a dark back wall of old planks under a short roof.
	BlockKit.box(_root, Vector3(2.4, 2.2, 0.2), Vector3(TRICYCLE.x, 1.1, -3.0), _dark_wood)
	BlockKit.box(_root, Vector3(2.5, 0.08, 1.3), Vector3(TRICYCLE.x, 2.35, -2.5), _rusty, Vector3(12.0, 0.0, 0.0))


## One house front facing the path: a door, a barred window and a sheet of yero for a roof.
func _alley_house(x: float, width: float, height: float, wall: Material, roof: Material, door_x: float) -> void:
	var depth := 2.0
	BlockKit.box(_root, Vector3(width, height, depth), Vector3(x, height / 2.0, HOUSE_WALL_Z - depth / 2.0), wall)
	BlockKit.box(_root, Vector3(width + 0.15, 0.1, depth + 0.5), Vector3(x, height + 0.25, HOUSE_WALL_Z - depth / 2.0), roof, Vector3(11.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(0.95, 1.85, 0.08), Vector3(x + door_x, 0.92, HOUSE_WALL_Z + 0.02), _dark_wood)
	BlockKit.box(_root, Vector3(0.75, 1.7, 0.08), Vector3(x + door_x, 0.85, HOUSE_WALL_Z + 0.04), _wood)
	BlockKit.box(_root, Vector3(0.08, 0.08, 0.06), Vector3(x + door_x + 0.24, 0.9, HOUSE_WALL_Z + 0.1), _chrome)
	# The window goes on the side of the door with more room.
	var window_x := x - signf(door_x) * (width / 2.0 - 0.8)
	BlockKit.box(_root, Vector3(1.15, 0.95, 0.06), Vector3(window_x, 1.35, HOUSE_WALL_Z + 0.01), _dark_wood)
	BlockKit.quad(_root, Vector2(1.0, 0.82), Vector3(window_x, 1.35, HOUSE_WALL_Z + 0.05), BlockKit.picture(_capiz, Vector2.ONE, 0.35))
	BlockKit.quad(_root, Vector2(1.0, 0.82), Vector3(window_x, 1.35, HOUSE_WALL_Z + 0.1), _grille)


## Hollow-block walls shut both ends; the left one has the gate back to the court.
func _end_walls() -> void:
	var length := FRONT_WALL_Z - HOUSE_WALL_Z
	_wall(Vector3(0.25, 2.0, length), Vector3(HALF_WIDTH + 0.2, 1.0, HOUSE_WALL_Z + length / 2.0))
	var upper := GATE_FROM_Z - HOUSE_WALL_Z
	_wall(Vector3(0.25, END_WALL_HEIGHT, upper), Vector3(-HALF_WIDTH - 0.2, END_WALL_HEIGHT / 2.0, HOUSE_WALL_Z + upper / 2.0))
	var lower := FRONT_WALL_Z - GATE_TO_Z
	_wall(Vector3(0.25, END_WALL_HEIGHT, lower), Vector3(-HALF_WIDTH - 0.2, END_WALL_HEIGHT / 2.0, GATE_TO_Z + lower / 2.0))
	# The gap is a gate: two posts and a lintel, closed to the player by an unseen block.
	for post_z: float in [GATE_FROM_Z - 0.1, GATE_TO_Z + 0.1]:
		BlockKit.box(_root, Vector3(0.28, 2.2, 0.24), Vector3(-HALF_WIDTH - 0.2, 1.1, post_z), _concrete)
	BlockKit.box(_root, Vector3(0.28, 0.22, GATE_TO_Z - GATE_FROM_Z + 0.44), Vector3(-HALF_WIDTH - 0.2, 2.3, (GATE_FROM_Z + GATE_TO_Z) / 2.0), _concrete)


func _front_wall() -> void:
	_wall(Vector3(HALF_WIDTH * 2.0 + 0.5, 0.6, 0.25), Vector3(0.0, 0.3, FRONT_WALL_Z))


## A hollow-block wall with a concrete cap.
func _wall(size: Vector3, center: Vector3) -> void:
	BlockKit.box(_root, size, center, _block)
	BlockKit.box(_root, Vector3(maxf(size.x, 0.36), 0.1, maxf(size.z, 0.36)), center + Vector3(0.0, size.y / 2.0 + 0.05, 0.0), _concrete)


## The mesa: a sheet of plywood nailed to a lumber frame, a few pogs and a slammer left on it,
## a folded wad of cardboard under one leg, and two crates to sit on.
func _mesa() -> void:
	BlockKit.box(_root, Vector3(1.6, 0.08, 0.9), MESA + Vector3(0.0, MESA_TOP, 0.0), _plywood)
	BlockKit.box(_root, Vector3(1.45, 0.1, 0.75), MESA + Vector3(0.0, MESA_TOP - 0.09, 0.0), _dark_wood)
	for leg_x: float in [-0.68, 0.68]:
		for leg_z: float in [-0.34, 0.34]:
			BlockKit.box(_root, Vector3(0.1, MESA_TOP - 0.08, 0.1), MESA + Vector3(leg_x, (MESA_TOP - 0.08) / 2.0, leg_z), _wood)
	BlockKit.box(_root, Vector3(0.18, 0.05, 0.18), MESA + Vector3(0.68, 0.025, 0.34), BlockKit.flat(Color("b08a58")))
	var top := MESA_TOP + 0.06
	var colors: Array[Color] = [PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.GREEN, PixelTextures.PINK]
	for pog: int in 6:
		var at := MESA + Vector3(-0.25 + (pog % 3) * 0.04, top + pog * 0.025, 0.05 - (pog % 2) * 0.03)
		BlockKit.cylinder(_root, 0.12, 0.025, at, BlockKit.flat(colors[pog % colors.size()]))
	for loose: int in 3:
		BlockKit.cylinder(_root, 0.11, 0.02, MESA + Vector3(0.18 + loose * 0.2, top, 0.2 - loose * 0.18), BlockKit.flat(colors[(loose + 1) % colors.size()]))
	BlockKit.cylinder(_root, 0.14, 0.07, MESA + Vector3(0.52, top + 0.02, 0.22), _chrome)
	BlockKit.solid(_root, Vector3(1.6, 1.0, 0.9), MESA + Vector3(0.0, 0.5, 0.0))
	for crate_x: float in [-1.35, -2.0]:
		_crate(Vector3(MESA.x + crate_x, 0.0, -1.25))


func _crate(at: Vector3) -> void:
	BlockKit.box(_root, Vector3(0.42, 0.4, 0.42), at + Vector3(0.0, 0.2, 0.0), _wood)
	BlockKit.box(_root, Vector3(0.46, 0.05, 0.46), at + Vector3(0.0, 0.42, 0.0), _dark_wood)
	BlockKit.solid(_root, Vector3(0.46, 0.8, 0.46), at + Vector3(0.0, 0.4, 0.0))


## A blue tarp tied out from the wall over the mesa, with a bulb hanging under it. It reaches only
## just past the wall, so the camera still sees the table and whoever stands by it.
func _awning() -> void:
	var middle := MESA.x
	BlockKit.box(_root, Vector3(3.4, 0.05, 0.95), Vector3(middle, 2.45, -1.25), _tarp, Vector3(14.0, 0.0, 0.0))
	for side: float in [-1.65, 1.65]:
		_wire(Vector3(middle + side, 2.34, -0.8), Vector3(middle + side * 1.15, 2.9, HOUSE_WALL_Z), 0.02)
	var bulb := Vector3(middle - 0.55, 1.95, -1.15)
	BlockKit.box(_root, Vector3(0.02, 0.4, 0.02), bulb + Vector3(0.0, 0.28, 0.0), _black)
	BlockKit.box(_root, Vector3(0.14, 0.18, 0.14), bulb, BlockKit.flat(Color("ffd080"), 3.0))
	var light := OmniLight3D.new()
	light.light_color = Color("ffb050")
	light.light_energy = 1.4
	light.omni_range = 3.5
	light.position = bulb + Vector3(0.0, -0.15, 0.35)
	_root.add_child(light)


## A tricycle backed into the gap, its nose and sidecar sticking out into the path.
func _tricycle(at: Vector3) -> void:
	var body := BlockKit.flat(PixelTextures.GREEN)
	var trim := BlockKit.flat(PixelTextures.YELLOW)
	var red := BlockKit.flat(PixelTextures.RED)
	# The sidecar: a tub with a sloped nose, four posts, a short roof and a windscreen.
	var car := at + Vector3(-0.45, 0.0, -0.15)
	BlockKit.box(_root, Vector3(0.85, 0.55, 1.2), car + Vector3(0.0, 0.58, 0.0), body)
	BlockKit.box(_root, Vector3(0.87, 0.08, 1.22), car + Vector3(0.0, 0.7, 0.0), trim)
	BlockKit.box(_root, Vector3(0.7, 0.3, 0.45), car + Vector3(0.0, 0.5, 0.74), body, Vector3(24.0, 0.0, 0.0))
	for post_x: float in [-0.38, 0.38]:
		for post_z: float in [-0.55, 0.5]:
			BlockKit.box(_root, Vector3(0.06, 0.65, 0.06), car + Vector3(post_x, 1.17, post_z), _chrome)
	BlockKit.box(_root, Vector3(0.95, 0.08, 0.95), car + Vector3(0.0, 1.52, -0.18), body)
	BlockKit.box(_root, Vector3(0.85, 0.04, 0.85), car + Vector3(0.0, 1.58, -0.18), trim)
	BlockKit.box(_root, Vector3(0.74, 0.36, 0.04), car + Vector3(0.0, 1.03, 0.54), BlockKit.flat(Color("7ab0c8"), 0.15))
	BlockKit.cylinder(_root, 0.28, 0.14, car + Vector3(-0.5, 0.28, 0.2), _black, Vector3(0.0, 0.0, 90.0))
	# The motorcycle beside it, nosing further out: wheels, fender, tank, seat, handlebars, headlight.
	var bike := at + Vector3(0.45, 0.0, 0.35)
	BlockKit.box(_root, Vector3(0.2, 0.07, 0.5), bike + Vector3(0.0, 0.64, 0.8), red)
	for wheel_z: float in [-0.55, 0.75]:
		BlockKit.cylinder(_root, 0.3, 0.14, bike + Vector3(0.0, 0.3, wheel_z), _black, Vector3(0.0, 0.0, 90.0))
		BlockKit.cylinder(_root, 0.1, 0.17, bike + Vector3(0.0, 0.3, wheel_z), _chrome, Vector3(0.0, 0.0, 90.0))
	BlockKit.box(_root, Vector3(0.24, 0.26, 0.55), bike + Vector3(0.0, 0.68, 0.25), red)
	BlockKit.box(_root, Vector3(0.22, 0.12, 0.6), bike + Vector3(0.0, 0.72, -0.35), _black)
	BlockKit.box(_root, Vector3(0.14, 0.3, 0.75), bike + Vector3(0.0, 0.45, 0.05), _iron)
	BlockKit.box(_root, Vector3(0.08, 0.6, 0.08), bike + Vector3(0.0, 0.65, 0.68), _chrome, Vector3(-18.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(0.62, 0.06, 0.06), bike + Vector3(0.0, 0.98, 0.6), _iron)
	BlockKit.box(_root, Vector3(0.18, 0.16, 0.1), bike + Vector3(0.0, 0.85, 0.74), BlockKit.flat(Color("ffe8a0"), 1.2))
	# Its front half is all that blocks the path.
	var front := at.z + 1.4
	var depth := front - BACK_FACE_Z
	BlockKit.solid(_root, Vector3(2.0, 1.8, depth), Vector3(at.x - 0.05, 0.9, front - depth / 2.0))


## A blue water drum with its lid and a dipper, and a stack of crates in the far corner.
func _drum_and_crates() -> void:
	var drum := Vector3(-4.7, 0.0, -1.15)
	var blue := BlockKit.flat(Color("3a74c0"), 0.05)
	BlockKit.cylinder(_root, 0.36, 0.9, drum + Vector3(0.0, 0.45, 0.0), blue)
	for band: float in [0.25, 0.65]:
		BlockKit.cylinder(_root, 0.38, 0.05, drum + Vector3(0.0, band, 0.0), BlockKit.flat(Color("2a5890")))
	BlockKit.cylinder(_root, 0.39, 0.05, drum + Vector3(0.0, 0.92, 0.0), _wood)
	BlockKit.cylinder(_root, 0.1, 0.1, drum + Vector3(0.12, 1.0, 0.05), BlockKit.flat(PixelTextures.RED))
	BlockKit.solid(_root, Vector3(0.75, 1.2, 0.75), drum + Vector3(0.0, 0.6, 0.0))
	_crate(Vector3(7.5, 0.0, -1.25))
	_crate(Vector3(7.45, 0.0, -0.75))
	BlockKit.box(_root, Vector3(0.42, 0.4, 0.42), Vector3(7.48, 0.65, -1.2), _wood, Vector3(0.0, 20.0, 0.0))


## Washing along the back wall, high over the doors, and low lines in front of the path.
func _laundry() -> void:
	_line(Vector3(-7.9, 2.3, -1.35), Vector3(-1.9, 2.3, -1.35), 7)
	_line(Vector3(6.1, 2.25, -1.35), Vector3(8.2, 2.25, -1.35), 2)
	var posts: Array[Vector2] = [Vector2(-6.5, 3.5), Vector2(-2.2, 3.5), Vector2(2.8, 3.6), Vector2(6.6, 3.6)]
	_line(Vector3(posts[0].x, 1.35, posts[0].y), Vector3(posts[1].x, 1.35, posts[1].y), 5)
	_line(Vector3(posts[2].x, 1.35, posts[2].y), Vector3(posts[3].x, 1.35, posts[3].y), 4)
	for post: Vector2 in posts:
		BlockKit.box(_root, Vector3(0.1, 1.4, 0.1), Vector3(post.x, 0.7, post.y), _dark_wood)


## A sagging line with `count` pieces of washing pegged along it.
func _line(from: Vector3, to: Vector3, count: int) -> void:
	var sag := 0.12
	_wire(from, to, sag)
	var wash: Array[ImageTexture] = [
		AlleyTextures.shirt(PixelTextures.CHALK), AlleyTextures.shorts(PixelTextures.BLUE),
		AlleyTextures.towel(PixelTextures.RED), AlleyTextures.shirt(PixelTextures.YELLOW),
		AlleyTextures.shorts(PixelTextures.RUST), AlleyTextures.towel(PixelTextures.GREEN),
		AlleyTextures.shirt(PixelTextures.PINK)]
	for piece: int in count:
		var part := (piece + 0.5) / count
		var at := from.lerp(to, part) - Vector3(0.0, sag * 4.0 * part * (1.0 - part), 0.0)
		var size := _rng.randf_range(0.62, 0.78)
		# The pegs are near the picture's top, so the quad hangs below the line.
		BlockKit.quad(_root, Vector2(size, size), at + Vector3(0.0, -size * 0.38, 0.0),
			BlockKit.picture(wash[_rng.randi_range(0, wash.size() - 1)]))


## Plants in old tin cans: by the doors, on the front wall and in the corners.
func _plants() -> void:
	var cans: Array[ImageTexture] = [
		PixelTextures.plant_in_can(PixelTextures.RUST), PixelTextures.plant_in_can(PixelTextures.BLUE),
		PixelTextures.plant_in_can(PixelTextures.RED)]
	var spots: Array[Vector3] = [
		Vector3(-7.6, 0.0, -1.35), Vector3(-6.7, 0.0, -1.4), Vector3(-2.3, 0.0, -1.35), Vector3(2.6, 0.0, -1.4),
		Vector3(3.0, 0.0, -1.3), Vector3(6.4, 0.0, -1.35),
		Vector3(-5.8, 0.7, FRONT_WALL_Z), Vector3(-5.3, 0.7, FRONT_WALL_Z), Vector3(-1.1, 0.7, FRONT_WALL_Z),
		Vector3(4.2, 0.7, FRONT_WALL_Z), Vector3(4.7, 0.7, FRONT_WALL_Z), Vector3(5.2, 0.7, FRONT_WALL_Z)]
	for index: int in spots.size():
		_cut_out(cans[index % cans.size()], spots[index])


## Two strays: a ginger one on the front wall, a grey one asleep beside the far crates.
func _cats() -> void:
	_cut_out(AlleyTextures.cat_sitting(Color("d8883a")), Vector3(1.7, 0.7, FRONT_WALL_Z))
	_cut_out(AlleyTextures.cat_asleep(Color("8a8490")), Vector3(6.75, 0.0, -0.95))


## A 1 m pixel picture standing at `at`.
func _cut_out(texture: Texture2D, at: Vector3) -> void:
	var sprite := Sprite3D.new()
	BlockKit.stand_up(sprite, PixelTextures.TILE)
	sprite.texture = texture
	sprite.position += at
	_root.add_child(sprite)


## The neighbours: roofs behind the houses and past both ends, and low ones in front of the alley.
func _beyond() -> void:
	var walls: Array[Material] = [
		_block, _wood, _painted(Color("b8a0c8")), _painted(Color("6fa8b8")), _painted(Color("d8b888"))]
	var roofs: Array[Material] = [_rusty, _zinc]
	for index: int in 10:
		var x := -22.5 + index * 5.0 + _rng.randf_range(-0.5, 0.5)
		var z := -6.4 + _rng.randf_range(-0.6, 0.4)
		var height := _rng.randf_range(2.6, 3.8)
		BlockKit.box(_root, Vector3(4.4, height, 2.6), Vector3(x, height / 2.0, z), walls[index % walls.size()])
		BlockKit.box(_root, Vector3(4.8, 0.1, 3.0), Vector3(x, height + 0.3, z), roofs[index % 2], Vector3(13.0, 0.0, 0.0))
		_tree(Vector3(x + 2.5, 0.0, -9.0 - _rng.randf_range(0.0, 1.0)))
	for end: float in [-1.0, 1.0]:
		for row: int in 2:
			var at := Vector3(end * (10.6 + row * 0.8), 0.0, -2.2 + row * 4.4)
			var height := 2.2 - row * 0.9
			BlockKit.box(_root, Vector3(3.6, height, 3.4), at + Vector3(0.0, height / 2.0, 0.0), walls[(row * 2 + int(end > 0.0)) % walls.size()])
			BlockKit.box(_root, Vector3(4.0, 0.1, 3.8), at + Vector3(0.0, height + 0.18, 0.0), roofs[row], Vector3(8.0, 0.0, 0.0))
		_tree(Vector3(end * 15.0, 0.0, 0.5))
	# In front: low sheets of yero seen from above, held down with old tyres.
	for index: int in 6:
		var x := -10.5 + index * 4.2
		var height := _rng.randf_range(0.35, 0.6)
		BlockKit.box(_root, Vector3(3.7, height, 2.4), Vector3(x, height / 2.0, 5.5), walls[(index + 2) % walls.size()])
		BlockKit.box(_root, Vector3(4.0, 0.08, 2.7), Vector3(x, height + 0.12, 5.5), roofs[index % 2], Vector3(7.0, 0.0, 0.0))
		BlockKit.ring(_root, 0.14, 0.3, Vector3(x + _rng.randf_range(-1.2, 1.2), height + 0.36, 4.9), _black, Vector3(7.0, 0.0, 0.0))


## Unseen blocks along the houses, the front wall and both ends, so there is nowhere to fall out of.
func _alley_limits() -> void:
	var width := HALF_WIDTH * 2.0 + 1.0
	BlockKit.solid(_root, Vector3(width, 3.0, 1.0), Vector3(0.0, 1.5, BACK_FACE_Z - 0.5))
	BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_FACE_Z + 0.25))
	var length := FRONT_WALL_Z - HOUSE_WALL_Z + 0.5
	for side: float in [-1.0, 1.0]:
		BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(side * LIMIT_X, 1.5, (FRONT_WALL_Z + HOUSE_WALL_Z) / 2.0))

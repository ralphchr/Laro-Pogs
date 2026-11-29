class_name CreekBuilder
extends StreetBuilder
## Owner: feat/creek. Builds the creek at the edge of the barangay (GDD §2): a damp packed-dirt bank,
## a shallow creek with a concrete footbridge, bamboo, banana plants, a tire swing on a big tree, a
## plank where pogs are played and dragonflies over the water. It borrows the street's materials, so
## every area shares one palette. The bank runs along x (20 m); the water is at the back (-z).

const HALF_WIDTH := 10.0
## The creek runs between the near bank, where the player walks, and the far bank behind it.
const BANK_Z := -1.6
const FAR_BANK_Z := -4.4
const WATER_Y := -0.2
const BRIDGE_X := -2.0
const BRIDGE_WIDTH := 1.9
## The bamboo fence on the right has a gap for the way to the school yard.
const GATE_FROM_Z := 0.0
const GATE_TO_Z := 2.0
## Invisible blocks stand this far out from the fence's middle, so the player stops at it.
const LIMIT_X := HALF_WIDTH + 0.25
const SWING_TREE := Vector3(-8.6, 0.0, -0.8)
const BOARD := Vector3(3.6, 0.0, 0.9)

var _damp := BlockKit.tiled(CreekTextures.damp_dirt())
var _mud := BlockKit.tiled(CreekTextures.damp_dirt(), Color(0.68, 0.64, 0.6))
var _grass := BlockKit.tiled(PixelTextures.grass())
var _stone := BlockKit.tiled(PixelTextures.road(), Color(0.8, 0.82, 0.8))
var _cane := BlockKit.tiled(CreekTextures.bamboo())
var _cane_leaves := BlockKit.picture(CreekTextures.bamboo_leaves(), Vector2.ONE, 0.1)
var _banana := BlockKit.picture(CreekTextures.banana_leaf(), Vector2.ONE, 0.1)
var _reeds := CreekTextures.reeds()


func build() -> void:
	_ground()
	_water()
	_footbridge()
	_swing_tree()
	_pog_board()
	_washing_spot()
	_banana_plants()
	_bamboo_groves()
	_fences()
	_far_bank()
	_details()
	_dragonflies()
	_creek_limits()


func _ground() -> void:
	# The near bank, its grass around it, and the muddy strip along the water.
	var near := 9.0 - BANK_Z
	BlockKit.box(_root, Vector3(70.0, 0.3, near), Vector3(0.0, -0.17, BANK_Z + near / 2.0), _grass)
	var walk := FRONT_LIMIT_Z + 0.4 - BANK_Z
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.3, walk), Vector3(0.0, -0.15, BANK_Z + walk / 2.0), _damp)
	BlockKit.box(_root, Vector3(HALF_WIDTH * 2.0 + 0.4, 0.02, 0.55), Vector3(0.0, -0.005, BANK_Z + 0.275), _mud)
	# The way out runs on past the gate.
	BlockKit.box(_root, Vector3(6.0, 0.3, GATE_TO_Z - GATE_FROM_Z), Vector3(HALF_WIDTH + 3.2, -0.148, (GATE_FROM_Z + GATE_TO_Z) / 2.0), _damp)


## Opaque water below both banks, with stones along the edges and a few floating leaves.
func _water() -> void:
	var width := BANK_Z - FAR_BANK_Z
	var middle := (BANK_Z + FAR_BANK_Z) / 2.0
	var water := BlockKit.tiled(CreekTextures.water())
	water.roughness = 0.35
	BlockKit.box(_root, Vector3(70.0, 0.1, width), Vector3(0.0, WATER_Y - 0.05, middle), water)
	for index: int in 46:
		var near := index % 2 == 0
		var z := BANK_Z - 0.18 if near else FAR_BANK_Z + 0.22
		var size := Vector3(_rng.randf_range(0.18, 0.55), _rng.randf_range(0.12, 0.26), _rng.randf_range(0.18, 0.4))
		var at := Vector3(_rng.randf_range(-15.0, 15.0), WATER_Y + 0.03, z + _rng.randf_range(-0.15, 0.1))
		BlockKit.box(_root, size, at, _stone, Vector3(0.0, _rng.randf_range(0.0, 90.0), 0.0))
	var pad := BlockKit.flat(PixelTextures.LEAF.lightened(0.1))
	for at: Vector2 in [Vector2(-6.6, -2.4), Vector2(-6.1, -2.7), Vector2(1.4, -3.6), Vector2(5.8, -2.3),
			Vector2(6.3, -2.55), Vector2(8.9, -3.5)]:
		BlockKit.cylinder(_root, _rng.randf_range(0.14, 0.24), 0.02, Vector3(at.x, WATER_Y + 0.015, at.y), pad)


## A low concrete footbridge with a pipe rail. Its far end is shut with a bamboo gate.
func _footbridge() -> void:
	var length := BANK_Z - FAR_BANK_Z + 0.5
	var middle := (BANK_Z + FAR_BANK_Z) / 2.0
	var deck := BlockKit.tiled(PixelTextures.sidewalk())
	BlockKit.box(_root, Vector3(BRIDGE_WIDTH, 0.14, length), Vector3(BRIDGE_X, -0.05, middle), deck)
	var pipe := BlockKit.flat(Color("8a929a"))
	for side: float in [-1.0, 1.0]:
		var x := BRIDGE_X + side * (BRIDGE_WIDTH / 2.0 - 0.08)
		BlockKit.cylinder(_root, 0.14, 0.5, Vector3(x, -0.25, middle), _concrete)
		for z: float in [BANK_Z - 0.15, middle, FAR_BANK_Z + 0.15]:
			BlockKit.cylinder(_root, 0.035, 0.6, Vector3(x, 0.3, z), pipe)
		BlockKit.cylinder(_root, 0.035, length - 0.5, Vector3(x, 0.6, middle), pipe, Vector3(90.0, 0.0, 0.0))
	for x: int in 5:
		BlockKit.cylinder(_root, 0.05, 0.8, Vector3(BRIDGE_X - 0.6 + x * 0.3, 0.45, FAR_BANK_Z), _cane)
	BlockKit.box(_root, Vector3(1.6, 0.08, 0.06), Vector3(BRIDGE_X, 0.6, FAR_BANK_Z + 0.07), _dark_wood)


## The big tree at the left end, with an old tire on a rope from its long branch.
func _swing_tree() -> void:
	BlockKit.cylinder(_root, 0.34, 3.4, SWING_TREE + Vector3(0.0, 1.7, 0.0), _dark_wood)
	_bush(SWING_TREE + Vector3(-0.2, 2.9, -0.3), 2.5)
	_bush(SWING_TREE + Vector3(-1.5, 2.5, 0.0), 1.8)
	_bush(SWING_TREE + Vector3(1.0, 3.1, -0.6), 1.6)
	var hang := SWING_TREE + Vector3(2.0, 0.0, 0.5)
	BlockKit.box(_root, Vector3(2.5, 0.18, 0.18), SWING_TREE + Vector3(1.1, 2.7, 0.5), _dark_wood)
	BlockKit.box(_root, Vector3(0.05, 1.7, 0.05), hang + Vector3(0.0, 1.8, 0.0), BlockKit.flat(Color("c8a878")))
	BlockKit.ring(_root, 0.26, 0.48, hang + Vector3(0.0, 0.62, 0.0), BlockKit.flat(Color("2a2630")), Vector3(90.0, 0.0, 0.0))
	BlockKit.solid(_root, Vector3(0.7, 3.0, 0.7), SWING_TREE + Vector3(0.0, 1.5, 0.0))
	BlockKit.solid(_root, Vector3(1.0, 1.2, 0.35), hang + Vector3(0.0, 0.6, 0.0))


## A dry plank propped on two flat stones, the one place here where pogs don't land in mud. It is low
## enough to step over, so it has no collider.
func _pog_board() -> void:
	for side: float in [-0.55, 0.55]:
		BlockKit.box(_root, Vector3(0.35, 0.1, 0.8), BOARD + Vector3(side, 0.05, 0.0), _stone)
	BlockKit.box(_root, Vector3(1.7, 0.07, 0.95), BOARD + Vector3(0.0, 0.13, 0.0), BlockKit.tiled(PixelTextures.wood_planks(), Color(1.15, 1.08, 0.95)))
	var faces: Array[Color] = [PixelTextures.RED, PixelTextures.YELLOW, PixelTextures.BLUE, PixelTextures.PINK, PixelTextures.GREEN]
	for index: int in 6:
		BlockKit.cylinder(_root, 0.11, 0.025, BOARD + Vector3(-0.1, 0.18 + index * 0.027, 0.0), BlockKit.flat(faces[index % faces.size()]))
	BlockKit.cylinder(_root, 0.14, 0.05, BOARD + Vector3(0.45, 0.19, 0.2), BlockKit.flat(Color("d4d8de")))
	for index: int in 2:
		BlockKit.cylinder(_root, 0.11, 0.025, BOARD + Vector3(-0.55 + index * 0.18, 0.18, 0.22 - index * 0.4), BlockKit.flat(faces[index + 2]))


## Where the laundry is done: a flat stone, a basin of wash, a paddle, soap, and the wash hung to dry.
func _washing_spot() -> void:
	var at := Vector3(6.9, 0.0, -1.0)
	BlockKit.box(_root, Vector3(1.1, 0.14, 0.7), at + Vector3(0.0, 0.07, 0.0), _stone)
	BlockKit.cylinder(_root, 0.34, 0.28, at + Vector3(1.0, 0.14, 0.1), BlockKit.flat(Color("3a74c0")))
	var cloths: Array[Color] = [PixelTextures.CREAM, PixelTextures.PINK, PixelTextures.YELLOW]
	for index: int in cloths.size():
		BlockKit.box(_root, Vector3(0.26, 0.1, 0.22), at + Vector3(0.85 + index * 0.15, 0.31, 0.05 + index * 0.04), BlockKit.flat(cloths[index]), Vector3(0.0, index * 35.0, 0.0))
	BlockKit.box(_root, Vector3(0.5, 0.07, 0.14), at + Vector3(-0.2, 0.18, 0.05), _wood, Vector3(0.0, 25.0, 0.0))
	BlockKit.box(_root, Vector3(0.18, 0.08, 0.12), at + Vector3(0.3, 0.18, 0.15), BlockKit.flat(Color("d8d070")))
	BlockKit.solid(_root, Vector3(2.0, 0.6, 0.75), at + Vector3(0.45, 0.3, 0.0))
	# The sampayan on the far bank.
	var line := Vector3(3.4, 0.0, FAR_BANK_Z - 0.9)
	for post_x: float in [-1.7, 1.7]:
		BlockKit.cylinder(_root, 0.05, 1.7, line + Vector3(post_x, 0.95, 0.0), _cane)
	BlockKit.box(_root, Vector3(3.4, 0.025, 0.025), line + Vector3(0.0, 1.75, 0.0), _iron)
	var wash: Array[Color] = [PixelTextures.RED, PixelTextures.CHALK, PixelTextures.BLUE, PixelTextures.YELLOW, PixelTextures.CHALK]
	for index: int in wash.size():
		var height := 0.45 + (index % 3) * 0.12
		BlockKit.box(_root, Vector3(0.46, height, 0.03), line + Vector3(-1.3 + index * 0.65, 1.74 - height / 2.0, 0.0), BlockKit.flat(wash[index]))


func _banana_plants() -> void:
	_banana_plant(Vector3(8.8, 0.0, -1.2), 1.3)
	_banana_plant(Vector3(-10.9, 0.0, 2.8), 1.5)
	_banana_plant(Vector3(-4.7, 0.12, -5.5), 1.8)
	_banana_plant(Vector3(0.6, 0.12, -5.9), 1.5)
	_banana_plant(Vector3(7.2, 0.12, -5.6), 1.9)
	_banana_plant(Vector3(11.2, 0.0, -0.4), 1.5)


## A soft green trunk with broad leaves fanning out of its top.
func _banana_plant(at: Vector3, height: float) -> void:
	BlockKit.cylinder(_root, 0.13, height, at + Vector3(0.0, height / 2.0, 0.0), BlockKit.flat(Color("8aa850")))
	var leaves: Array[float] = [-70.0, -32.0, 4.0, 38.0, 74.0]
	for index: int in leaves.size():
		var tilt := leaves[index] + _rng.randf_range(-8.0, 8.0)
		var reach := Vector3(0.0, 0.62, 0.0).rotated(Vector3.BACK, deg_to_rad(tilt))
		var center := at + Vector3(0.0, height, (index % 2) * 0.08 - 0.04) + reach
		BlockKit.quad(_root, Vector2(0.75, 1.4), center, _banana, Vector3(-20.0, 0.0, tilt))
	if height > 1.4:
		BlockKit.box(_root, Vector3(0.22, 0.3, 0.2), at + Vector3(0.22, height - 0.2, 0.12), BlockKit.flat(Color("c8c040")))
	if at.z > FAR_BANK_Z:
		BlockKit.solid(_root, Vector3(0.4, 2.0, 0.4), at + Vector3(0.0, 1.0, 0.0))


func _bamboo_groves() -> void:
	for x: float in [-11.5, -8.2, -6.3, 2.4, 5.2, 9.4, 12.6]:
		_bamboo(Vector3(x, 0.12, -6.6 + _rng.randf_range(-0.6, 0.6)), 7, 3.6)
	for at: Vector3 in [Vector3(-11.4, 0.0, -0.2), Vector3(11.3, 0.0, 3.6), Vector3(-12.6, 0.12, -5.2)]:
		_bamboo(at, 5, 3.0)


## A clump of leaning stalks with sprays of leaves up them.
func _bamboo(at: Vector3, stalks: int, height: float) -> void:
	for stalk: int in stalks:
		var tall := height * _rng.randf_range(0.7, 1.15)
		var lean := _rng.randf_range(-9.0, 9.0)
		var foot := at + Vector3(_rng.randf_range(-0.6, 0.6), 0.0, _rng.randf_range(-0.35, 0.35))
		var up := Vector3.UP.rotated(Vector3.BACK, deg_to_rad(lean))
		BlockKit.cylinder(_root, _rng.randf_range(0.05, 0.08), tall, foot + up * tall / 2.0, _cane, Vector3(0.0, 0.0, lean))
		for part: float in [0.62, 0.95]:
			var leaf_at := foot + up * tall * part + Vector3(_rng.randf_range(-0.25, 0.25), 0.0, 0.12)
			BlockKit.quad(_root, Vector2(1.2, 0.8), leaf_at, _cane_leaves, Vector3(-30.0, _rng.randf_range(-25.0, 25.0), _rng.randf_range(-20.0, 20.0)))


## Bamboo fences close both ends; the right one has the gap to the school yard.
func _fences() -> void:
	_fence(-HALF_WIDTH - 0.2, BANK_Z, FRONT_LIMIT_Z)
	_fence(HALF_WIDTH + 0.2, BANK_Z, GATE_FROM_Z)
	_fence(HALF_WIDTH + 0.2, GATE_TO_Z, FRONT_LIMIT_Z)
	for z: float in [GATE_FROM_Z - 0.1, GATE_TO_Z + 0.1]:
		BlockKit.cylinder(_root, 0.12, 1.7, Vector3(HALF_WIDTH + 0.2, 0.85, z), _cane)


## Upright bamboo posts and two rails along z.
func _fence(x: float, from_z: float, to_z: float) -> void:
	var length := to_z - from_z
	var posts := ceili(length / 0.45) + 1
	for post: int in posts:
		var z := from_z + length * post / (posts - 1)
		BlockKit.cylinder(_root, 0.06, 0.95, Vector3(x, 0.475, z), _cane)
	for y: float in [0.35, 0.75]:
		BlockKit.cylinder(_root, 0.04, length, Vector3(x, y, (from_z + to_z) / 2.0), _cane, Vector3(90.0, 0.0, 0.0))


## The other side: a raised earth bank, trees, a nipa hut and rooftops beyond, so the view never runs out.
func _far_bank() -> void:
	var depth := FAR_BANK_Z + 18.0
	BlockKit.box(_root, Vector3(70.0, 0.4, depth), Vector3(0.0, -0.08, FAR_BANK_Z - depth / 2.0), _grass)
	# The bank's earth face, toward the camera.
	BlockKit.box(_root, Vector3(70.0, 0.36, 0.05), Vector3(0.0, -0.08, FAR_BANK_Z + 0.02), _mud)
	for index: int in 11:
		var x := -30.0 + index * 6.0 + _rng.randf_range(-1.0, 1.0)
		_tree(Vector3(x, 0.1, -9.6 + _rng.randf_range(-0.8, 0.8)))
		_bush(Vector3(x + 2.8, 0.1, -7.8 + _rng.randf_range(-0.6, 0.6)), _rng.randf_range(0.9, 1.4))
	_hut(Vector3(-1.2, 0.12, -7.8))
	for end: float in [-1.0, 1.0]:
		_tree(Vector3(end * 13.6, 0.0, 1.0))
		_tree(Vector3(end * 15.5, 0.0, 3.8))
		_bamboo(Vector3(end * 13.0, 0.12, -5.8), 6, 3.4)


## A bahay kubo on stilts, with a thatch roof.
func _hut(at: Vector3) -> void:
	var thatch := BlockKit.tiled(PixelTextures.wood_planks(), Color(1.1, 0.9, 0.5))
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.6, 0.6]:
			BlockKit.cylinder(_root, 0.08, 0.7, at + Vector3(x, 0.35, z), _cane)
	BlockKit.box(_root, Vector3(2.4, 1.2, 1.6), at + Vector3(0.0, 1.3, 0.0), BlockKit.tiled(PixelTextures.wood_planks(), Color(1.0, 0.92, 0.7)))
	BlockKit.box(_root, Vector3(0.6, 0.8, 0.05), at + Vector3(-0.4, 1.1, 0.82), _dark_wood)
	BlockKit.quad(_root, Vector2(0.7, 0.55), at + Vector3(0.55, 1.4, 0.82), BlockKit.picture(_capiz, Vector2.ONE, 0.5))
	for side: float in [-1.0, 1.0]:
		BlockKit.box(_root, Vector3(2.9, 0.16, 1.35), at + Vector3(0.0, 2.2, side * 0.52), thatch, Vector3(side * 32.0, 0.0, 0.0))


## Reeds by the water and at the front, a fishing pole, lost tsinelas and a can of bait.
func _details() -> void:
	var spots: Array[Vector2] = [
		Vector2(-6.9, -1.45), Vector2(-5.9, -1.4), Vector2(-3.4, -1.4), Vector2(0.2, -1.45),
		Vector2(1.0, -1.4), Vector2(5.3, -1.45), Vector2(-4.4, -4.5), Vector2(-0.4, -4.55),
		Vector2(6.2, -4.5), Vector2(9.8, -4.5),
		Vector2(-9.2, 4.7), Vector2(-6.4, 5.0), Vector2(-3.0, 4.7), Vector2(0.8, 5.1),
		Vector2(4.4, 4.7), Vector2(7.5, 5.0), Vector2(10.6, 4.8)]
	for spot: Vector2 in spots:
		var tuft := Sprite3D.new()
		BlockKit.stand_up(tuft, PixelTextures.TILE)
		tuft.texture = _reeds
		tuft.position += Vector3(spot.x, 0.0 if spot.y > FAR_BANK_Z else 0.12, spot.y)
		_root.add_child(tuft)
	for x: float in [-12.0, -7.6, -1.5, 2.8, 8.6, 12.4]:
		_bush(Vector3(x, 0.0, 6.0), _rng.randf_range(0.8, 1.2))
	# A fishing pole stuck in the bank, its line down to the water.
	BlockKit.cylinder(_root, 0.025, 1.7, Vector3(0.6, 0.55, -1.95), _cane, Vector3(-55.0, 0.0, 0.0))
	BlockKit.box(_root, Vector3(0.012, 1.2, 0.012), Vector3(0.6, 0.42, -2.66), BlockKit.flat(PixelTextures.CHALK))
	BlockKit.cylinder(_root, 0.12, 0.2, Vector3(0.95, 0.1, -1.35), BlockKit.flat(PixelTextures.RUST))
	var rubber := BlockKit.flat(PixelTextures.BLUE)
	BlockKit.box(_root, Vector3(0.13, 0.03, 0.3), Vector3(-3.5, 0.02, -0.7), rubber, Vector3(0.0, 20.0, 0.0))
	BlockKit.box(_root, Vector3(0.13, 0.03, 0.3), Vector3(-3.2, 0.02, -0.55), rubber, Vector3(0.0, -35.0, 0.0))
	# Puddles that never dry: muddy water in two overlapping pools each.
	var puddle := BlockKit.flat(CreekTextures.MUD.lerp(CreekTextures.WATER, 0.4).darkened(0.2))
	puddle.roughness = 0.15
	for at: Vector2 in [Vector2(-6.4, 1.9), Vector2(-0.9, 2.9), Vector2(6.0, 3.1)]:
		BlockKit.cylinder(_root, 0.34, 0.012, Vector3(at.x, 0.004, at.y), puddle)
		BlockKit.cylinder(_root, 0.2, 0.012, Vector3(at.x + 0.38, 0.003, at.y + 0.12), puddle)
	# Pebbles and tufts of grass trodden into the bank.
	var grass := BlockKit.tiled(PixelTextures.grass(), Color(0.85, 0.85, 0.75))
	for index: int in 28:
		var at := Vector3(_rng.randf_range(-9.6, 9.6), 0.004, _rng.randf_range(-0.8, 3.9))
		if index % 3 == 0:
			BlockKit.box(_root, Vector3(_rng.randf_range(0.3, 0.8), 0.008, _rng.randf_range(0.2, 0.5)), at, grass, Vector3(0.0, _rng.randf_range(0.0, 90.0), 0.0))
		else:
			BlockKit.box(_root, Vector3(0.12, 0.06, 0.09), at + Vector3(0.0, 0.025, 0.0), _stone, Vector3(0.0, _rng.randf_range(0.0, 90.0), 0.0))


func _dragonflies() -> void:
	var picture := CreekTextures.dragonfly()
	var spots: Array[Vector3] = [Vector3(-5.2, 0.8, -2.2), Vector3(0.9, 1.1, -3.0), Vector3(4.6, 0.7, -1.9), Vector3(8.0, 1.0, -2.8)]
	for index: int in spots.size():
		var dragonfly := CreekDragonfly.new()
		BlockKit.stand_up(dragonfly, PixelTextures.TILE)
		dragonfly.texture = picture
		dragonfly.position = spots[index]
		dragonfly.phase = index * 2.3
		_root.add_child(dragonfly)


## Unseen blocks along the water, the footbridge, the fences and the front, so nobody falls in or out.
func _creek_limits() -> void:
	var length := FRONT_LIMIT_Z - BANK_Z + 0.5
	for side: float in [-1.0, 1.0]:
		BlockKit.solid(_root, Vector3(0.5, 3.0, length), Vector3(side * LIMIT_X, 1.5, BANK_Z - 0.5 + length / 2.0))
		# The water, from the fence to the footbridge's edge.
		var edge := BRIDGE_X + side * (BRIDGE_WIDTH / 2.0 - 0.15)
		var width := absf(side * (HALF_WIDTH + 0.5) - edge)
		BlockKit.solid(_root, Vector3(width, 3.0, 0.5), Vector3(edge + side * width / 2.0, 1.5, BANK_Z - 0.25))
		# The footbridge's rails, back to the gate at its far end.
		var rail := BANK_Z - FAR_BANK_Z
		BlockKit.solid(_root, Vector3(0.3, 3.0, rail), Vector3(BRIDGE_X + side * BRIDGE_WIDTH / 2.0, 1.5, FAR_BANK_Z + rail / 2.0))
	BlockKit.solid(_root, Vector3(BRIDGE_WIDTH + 0.3, 3.0, 0.5), Vector3(BRIDGE_X, 1.5, FAR_BANK_Z - 0.2))
	BlockKit.solid(_root, Vector3(HALF_WIDTH * 2.0 + 1.0, 3.0, 0.5), Vector3(0.0, 1.5, FRONT_LIMIT_Z + 0.25))

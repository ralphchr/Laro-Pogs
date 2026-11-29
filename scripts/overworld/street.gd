class_name Street
extends Node3D
## Owner: feat/overworld. The barangay street (GDD §2, §7). Builds its blocks, particles and
## background kids, and spawns the player at PlayerSpawn. NPCs go at the markers under NpcSpots.

const PLAYER_SCENE := preload("res://scenes/overworld/player.tscn")
const PIKO_CENTER := Vector3(-9.4, 0.0, 0.6)

## The player this street spawned.
var player: OverworldPlayer

@onready var _spawn: Marker3D = $PlayerSpawn
@onready var _camera: StreetCamera = $Camera


func _ready() -> void:
	var blocks := Node3D.new()
	blocks.name = "Blocks"
	add_child(blocks)
	StreetBuilder.new(blocks).build()
	_add_dust()
	_add_fireflies()
	_add_piko_kids()
	player = PLAYER_SCENE.instantiate() as OverworldPlayer
	player.position = _spawn.position
	add_child(player)
	_camera.target = player
	_camera.snap()


## Two kids taking turns hopping the piko grid.
func _add_piko_kids() -> void:
	var squares := PackedVector3Array()
	for column: int in 6:
		# Column centres of PixelTextures.piko_grid(), in metres from its middle.
		squares.append(PIKO_CENTER + Vector3((column * 10 + 6 - 32) * BlockKit.PIXEL_SIZE, 0.0, 0.0))
	var looks: Array[CharacterLook] = [CharacterLook.new(), CharacterLook.new()]
	looks[0].shirt = PixelTextures.YELLOW
	looks[0].shorts = PixelTextures.PINK
	looks[0].hair_style = 1
	looks[1].shirt = PixelTextures.GREEN
	looks[1].shorts = Color("5a3a6a")
	looks[1].skin = Color("a86a42")
	looks[1].hair_style = 2
	var waits: Array[float] = [-0.65, 0.75]
	for index: int in looks.size():
		var kid := PikoKid.new()
		kid.look = looks[index]
		kid.path = PackedVector3Array([PIKO_CENTER + Vector3(-2.5, 0.0, waits[index])])
		kid.path.append_array(squares)
		kid.head_start = index * PikoKid.turn_length(kid.path)
		add_child(kid)


## Slow motes drifting in the low sun.
func _add_dust() -> void:
	var dust := _particles(220, 12.0, 0.035, Color(1.0, 0.86, 0.6, 0.8))
	dust.name = "Dust"
	dust.position = Vector3(0.0, 1.8, 0.0)
	dust.emission_box_extents = Vector3(21.0, 1.6, 4.5)
	dust.initial_velocity_min = 0.04
	dust.initial_velocity_max = 0.15
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	dust.color_ramp = fade
	add_child(dust)


## A few fireflies, blinking.
func _add_fireflies() -> void:
	# Brighter than white, so the glow picks them up.
	var flies := _particles(28, 7.0, 0.07, Color(2.4, 2.8, 0.7))
	flies.name = "Fireflies"
	flies.position = Vector3(0.0, 1.0, 0.5)
	flies.emission_box_extents = Vector3(19.0, 0.7, 4.0)
	flies.initial_velocity_min = 0.15
	flies.initial_velocity_max = 0.4
	var blink := Gradient.new()
	blink.offsets = PackedFloat32Array([0.0, 0.2, 0.35, 0.55, 0.7, 0.85, 1.0])
	var off := Color(1, 1, 1, 0)
	blink.colors = PackedColorArray([off, Color.WHITE, off, Color.WHITE, off, Color.WHITE, off])
	flies.color_ramp = blink
	add_child(flies)


## Add the result to the tree only once it is fully set up, or its head start uses the defaults.
func _particles(amount: int, lifetime: float, size: float, color: Color) -> CPUParticles3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_color = color
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	mesh.material = material
	var particles := CPUParticles3D.new()
	particles.mesh = mesh
	particles.amount = amount
	particles.lifetime = lifetime
	# Already in the air when the street appears.
	particles.preprocess = lifetime
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.direction = Vector3(1.0, 0.2, 0.0)
	particles.spread = 180.0
	particles.gravity = Vector3.ZERO
	return particles

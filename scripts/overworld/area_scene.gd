class_name AreaScene
extends Node3D
## Owner: feat/areas. What every area of the barangay shares (GDD §2, §6): the lighting preset its
## AreaData names, light particles, the player and the camera. An area scene has a WorldEnvironment,
## a Sun, a Camera (StreetCamera), a PlayerSpawn marker, an optional Entries node of named markers
## and an NpcSpots node of named markers.

const PLAYER_SCENE := preload("res://scenes/overworld/player.tscn")

## The AreaData this scene shows: data/areas/<area_id>.tres.
@export var area_id: StringName
## Half the size of the ground the light particles drift over.
@export var particle_half_size: Vector2 = Vector2(20.0, 4.5)

## The player this area spawned, at PlayerSpawn.
var player: OverworldPlayer

@onready var _camera: StreetCamera = $Camera


func _ready() -> void:
	var data := SceneFlow.area_data(area_id)
	var lighting := data.lighting if data else AreaEnums.Lighting.GOLDEN_HOUR
	AreaLighting.apply(lighting, ($WorldEnvironment as WorldEnvironment).environment, $Sun as DirectionalLight3D)
	_add_light_particles(lighting)
	_build()
	player = PLAYER_SCENE.instantiate() as OverworldPlayer
	player.position = ($PlayerSpawn as Marker3D).position
	add_child(player)
	_camera.target = player
	_camera.snap()


## Where the player stands when they arrive through the named entry; PlayerSpawn if it has none.
func entry_position(entry: StringName) -> Vector3:
	var marker := get_node_or_null("Entries/%s" % entry) as Marker3D
	return marker.position if marker else ($PlayerSpawn as Marker3D).position


## Builds the area's own blocks. Runs before the player spawns.
func _build() -> void:
	pass


## Dust in the sun, fireflies at dusk. Rain and the dark of the fiesta night get none of the dust.
func _add_light_particles(lighting: AreaEnums.Lighting) -> void:
	var half := particle_half_size
	if lighting == AreaEnums.Lighting.GOLDEN_HOUR or lighting == AreaEnums.Lighting.MORNING:
		var dust := _particles(220, 12.0, 0.035, Color(1.0, 0.86, 0.6, 0.8))
		dust.name = "Dust"
		dust.position = Vector3(0.0, 1.8, 0.0)
		dust.emission_box_extents = Vector3(half.x + 1.0, 1.6, half.y)
		dust.initial_velocity_min = 0.04
		dust.initial_velocity_max = 0.15
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
		dust.color_ramp = fade
		add_child(dust)
	if lighting == AreaEnums.Lighting.GOLDEN_HOUR or lighting == AreaEnums.Lighting.FIESTA_NIGHT:
		# Brighter than white, so the glow picks them up.
		var flies := _particles(28, 7.0, 0.07, Color(2.4, 2.8, 0.7))
		flies.name = "Fireflies"
		flies.position = Vector3(0.0, 1.0, 0.5)
		flies.emission_box_extents = Vector3(half.x - 1.0, 0.7, half.y - 0.5)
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
	# Already in the air when the area appears.
	particles.preprocess = lifetime
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.direction = Vector3(1.0, 0.2, 0.0)
	particles.spread = 180.0
	particles.gravity = Vector3.ZERO
	return particles

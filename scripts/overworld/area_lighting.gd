class_name AreaLighting
extends RefCounted
## Owner: feat/areas. The one place that turns an AreaEnums.Lighting preset into a scene's sun,
## ambient light, sky, fog and glow (GDD §2). A preset is fixed per area: no clock, no weather toggles.

## What a preset sets. Everything else (tonemap, fog depth, tilt-shift) stays as the scene has it.
class Look extends RefCounted:
	var sky: Color
	var ambient: Color
	var ambient_energy: float
	var fog: Color
	var sun: Color
	var sun_energy: float
	## The way the sunlight travels.
	var sun_direction: Vector3
	var glow: float
	var saturation: float

	func _init(p_sky: Color, p_ambient: Color, p_ambient_energy: float, p_fog: Color, p_sun: Color,
			p_sun_energy: float, p_sun_direction: Vector3, p_glow: float, p_saturation: float) -> void:
		sky = p_sky
		ambient = p_ambient
		ambient_energy = p_ambient_energy
		fog = p_fog
		sun = p_sun
		sun_energy = p_sun_energy
		sun_direction = p_sun_direction
		glow = p_glow
		saturation = p_saturation


## The values of a preset. GOLDEN_HOUR is the street's look, unchanged.
static func look(lighting: AreaEnums.Lighting) -> Look:
	match lighting:
		AreaEnums.Lighting.MORNING:
			return Look.new(Color(0.74, 0.87, 0.96), Color(0.78, 0.86, 0.95), 0.85, Color(0.84, 0.91, 0.96),
				Color(1.0, 0.96, 0.84), 1.7, Vector3(-0.45, -0.8, -0.4), 0.35, 1.05)
		AreaEnums.Lighting.RAINY_AFTERNOON:
			return Look.new(Color(0.5, 0.56, 0.6), Color(0.6, 0.66, 0.72), 1.0, Color(0.55, 0.6, 0.64),
				Color(0.78, 0.83, 0.9), 0.55, Vector3(0.2, -0.95, -0.25), 0.25, 0.75)
		AreaEnums.Lighting.FIESTA_NIGHT:
			return Look.new(Color(0.09, 0.07, 0.2), Color(0.34, 0.28, 0.55), 0.55, Color(0.2, 0.14, 0.34),
				Color(0.5, 0.56, 0.95), 0.4, Vector3(0.5, -0.7, -0.5), 1.1, 1.2)
	return Look.new(Color(0.96, 0.66, 0.44), Color(0.93, 0.7, 0.68), 0.6, Color(1.0, 0.7, 0.46),
		Color(1.0, 0.74, 0.46), 1.5, Vector3(0.70826, -0.438371, -0.553352), 0.7, 1.1)


## Sets the environment and the sun to the preset.
static func apply(lighting: AreaEnums.Lighting, environment: Environment, sun: DirectionalLight3D) -> void:
	var preset := look(lighting)
	environment.background_color = preset.sky
	environment.ambient_light_color = preset.ambient
	environment.ambient_light_energy = preset.ambient_energy
	environment.fog_light_color = preset.fog
	environment.glow_intensity = preset.glow
	environment.adjustment_saturation = preset.saturation
	sun.light_color = preset.sun
	sun.light_energy = preset.sun_energy
	sun.basis = Basis.looking_at(preset.sun_direction)

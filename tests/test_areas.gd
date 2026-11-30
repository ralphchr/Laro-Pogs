extends TestCase
## Areas (feat/areas): travel and gates, the lighting presets, the court and the exits between areas.
## Tests run synchronously and without a World, so travel only changes what SceneFlow remembers.

const STREET := preload("res://scenes/overworld/street.tscn")
const COURT := preload("res://scenes/areas/court.tscn")
const PLAYER_RADIUS := 0.3
const STEP := 0.2


func test_open_area_travels_and_is_remembered() -> void:
	check(SceneFlow.travel_to(&"street", &"from_court"), "the street is always open")
	check_eq(SceneFlow.current_area, &"street", "the street is current")
	check_eq(SceneFlow.current_entry, &"from_court", "the entry is remembered")
	_reset()


func test_gated_area_refuses_until_its_flag_is_set() -> void:
	check(not SceneFlow.travel_to(&"court", &"from_street"), "the court is closed at first")
	check_eq(SceneFlow.current_area, &"street", "a refused trip stays put")
	GameState.set_flag(&"beat_rival_1")
	check(SceneFlow.travel_to(&"court", &"from_street"), "the court opens after rival 1")
	check_eq(SceneFlow.current_area, &"court", "the court is current")
	check_eq(SceneFlow.current_entry, &"from_street", "arriving through the street gate")
	_reset()


func test_unknown_area_refuses() -> void:
	check(not SceneFlow.travel_to(&"nowhere"), "an unknown area refuses")
	check_eq(SceneFlow.current_area, &"street", "and stays put")
	check(SceneFlow.area_data(&"nowhere") == null, "no data for an unknown area")
	_reset()


func test_current_area_is_kept_in_the_save_state() -> void:
	GameState.set_flag(&"beat_rival_1")
	SceneFlow.travel_to(&"court")
	check_eq(GameState.current_area, &"court", "the court is the saved area")
	check_eq(SceneFlow._saved_area(), &"court", "continue puts the player back in the court")
	SceneFlow.travel_to(&"street")
	check_eq(GameState.current_area, &"street", "going back saves the street")
	check_eq(SceneFlow._saved_area(), &"street", "and continue opens the street")
	_reset()


func test_a_saved_area_that_is_still_shut_opens_the_street() -> void:
	GameState.current_area = &"court"
	check_eq(SceneFlow._saved_area(), &"street", "a gate that is closed is not walked through")
	_reset()


func test_area_data_files() -> void:
	var street := SceneFlow.area_data(&"street")
	var court := SceneFlow.area_data(&"court")
	check(street != null and court != null, "both areas have data")
	check_eq(street.id, &"street", "street id")
	check_eq(street.gate_flag, &"", "the street is always open")
	check_eq(street.lighting, AreaEnums.Lighting.GOLDEN_HOUR, "the street is golden hour")
	check_eq(court.id, &"court", "court id")
	check_eq(court.gate_flag, &"beat_rival_1", "the court opens after rival 1")
	check_eq(court.lighting, AreaEnums.Lighting.MORNING, "the court is morning")
	check(not court.closed_hint.is_empty(), "the court says why it is closed")
	for data: AreaData in [street, court]:
		check(ResourceLoader.exists(data.scene_path), "%s scene exists" % data.id)


func test_lighting_presets_are_distinct() -> void:
	var looks: Array[AreaLighting.Look] = []
	for lighting: int in AreaEnums.Lighting.values():
		looks.append(AreaLighting.look(lighting as AreaEnums.Lighting))
	for first: int in looks.size():
		for second: int in range(first + 1, looks.size()):
			check(looks[first].sky != looks[second].sky, "presets %d and %d differ in sky" % [first, second])
			check(looks[first].sun != looks[second].sun, "presets %d and %d differ in sun" % [first, second])
			check(looks[first].fog != looks[second].fog, "presets %d and %d differ in fog" % [first, second])
			check(looks[first].sun_direction != looks[second].sun_direction, "presets %d and %d differ in sun direction" % [first, second])


func test_golden_hour_is_the_look_the_street_had() -> void:
	var street := STREET.instantiate()
	var environment := (street.get_node(^"WorldEnvironment") as WorldEnvironment).environment
	var sun := street.get_node(^"Sun") as DirectionalLight3D
	var golden := AreaLighting.look(AreaEnums.Lighting.GOLDEN_HOUR)
	check_eq(golden.sky, environment.background_color, "sky")
	check_eq(golden.ambient, environment.ambient_light_color, "ambient colour")
	check(is_equal_approx(golden.ambient_energy, environment.ambient_light_energy), "ambient energy")
	check_eq(golden.fog, environment.fog_light_color, "fog")
	check(is_equal_approx(golden.glow, environment.glow_intensity), "glow")
	check(is_equal_approx(golden.saturation, environment.adjustment_saturation), "saturation")
	check_eq(golden.sun, sun.light_color, "sun colour")
	check(is_equal_approx(golden.sun_energy, sun.light_energy), "sun energy")
	check((golden.sun_direction - -sun.basis.z).length() < 0.001, "sun direction")
	street.free()


func test_apply_sets_the_scene_to_the_preset() -> void:
	for lighting: int in AreaEnums.Lighting.values():
		var environment := Environment.new()
		var sun := DirectionalLight3D.new()
		AreaLighting.apply(lighting as AreaEnums.Lighting, environment, sun)
		var preset := AreaLighting.look(lighting as AreaEnums.Lighting)
		check_eq(environment.background_color, preset.sky, "sky for preset %d" % lighting)
		check(is_equal_approx(sun.light_energy, preset.sun_energy), "sun for preset %d" % lighting)
		check((-sun.basis.z - preset.sun_direction.normalized()).length() < 0.001, "sun direction for preset %d" % lighting)
		sun.free()


func test_court_scene_has_its_markers() -> void:
	var court := COURT.instantiate() as AreaScene
	check(court is Court, "court.tscn is a Court")
	check_eq(court.area_id, &"court", "it names its area")
	check(court.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn")
	check(court.get_node_or_null("Entries/from_street") is Marker3D, "the entry from the street")
	for spot: String in ["rival_2", "court_kid_1", "court_kid_2"]:
		check(court.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s" % spot)
	check_eq(court.entry_position(&"from_street"), (court.get_node(^"Entries/from_street") as Marker3D).position, "entry position")
	check_eq(court.entry_position(&"unknown"), (court.get_node(^"PlayerSpawn") as Marker3D).position, "an unknown entry falls back to the spawn")
	court.free()


func test_every_exit_leads_to_a_real_area_and_entry() -> void:
	var found := 0
	for scene: PackedScene in [STREET, COURT]:
		var area := scene.instantiate() as AreaScene
		for exit: AreaExit in _exits(area):
			found += 1
			var data := SceneFlow.area_data(exit.area_id)
			check(data != null, "%s: exit to %s has data" % [area.area_id, exit.area_id])
			if data:
				var target := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
				check(target.get_node_or_null("Entries/%s" % exit.entry) is Marker3D,
					"%s: %s has an entry %s" % [area.area_id, exit.area_id, exit.entry])
				target.free()
		area.free()
	check(found >= 2, "the street and the court each have an exit")


func test_painted_exit_signs_use_barangay_terms_and_fit() -> void:
	var areas: Array[StringName] = [&"street", &"court", &"school_yard", &"alley", &"creek", &"hall", &"plaza"]
	for id: StringName in areas:
		var data := SceneFlow.area_data(id)
		check(data != null, "%s has area data" % id)
		if data == null:
			continue
		var area := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
		for exit: AreaExit in _exits(area):
			check(exit.sign_text != "STREET" and exit.sign_text != "ALLEY",
				"%s/%s painted sign stays Tagalog (got %s)" % [id, exit.name, exit.sign_text])
			if exit.area_id == &"street":
				check_eq(exit.sign_text, "KALYE", "%s exit to street says KALYE" % id)
			elif exit.area_id == &"alley":
				check_eq(exit.sign_text, "ESKINITA", "%s exit to alley says ESKINITA" % id)
			if not exit.sign_text.is_empty():
				check(PixelFont.width(exit.sign_text) <= 46,
					"%s/%s sign '%s' fits inside the 46 px board" % [id, exit.name, exit.sign_text])
		area.free()


func test_a_closed_exit_does_not_travel() -> void:
	var exit := AreaExit.new()
	exit.area_id = &"court"
	exit.entry = &"from_street"
	exit.interact()
	check_eq(SceneFlow.current_area, &"street", "still on the street")
	exit.free()
	_reset()


## Floods the court from its spawn: everything is reachable, nothing leaks out.
func test_court_is_walkable_and_closed_in() -> void:
	var court := COURT.instantiate() as AreaScene
	var blocks := Node3D.new()
	CourtBuilder.new(blocks).build()
	var walls := _walls(blocks)
	var spawn := court.get_node("PlayerSpawn") as Marker3D
	var start := Vector2i((Vector2(spawn.position.x, spawn.position.z) / STEP).round())
	check(_walkable(start, walls), "spawn is clear")
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var open: Array[Vector2i] = [start]
	var leaked := false
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var at := Vector2(next) * STEP
			if absf(at.x) > CourtBuilder.HALF_WIDTH + 0.5 or at.y < CourtBuilder.BACK_WALL_Z or at.y > StreetBuilder.FRONT_LIMIT_Z + 0.5:
				leaked = leaked or _walkable(next, walls)
			elif not reached.has(next) and _walkable(next, walls):
				reached[next] = true
				open.append(next)
	check(not leaked, "the court is closed in")
	var targets: Array[Node3D] = []
	for spot: Node in court.get_node(^"NpcSpots").get_children():
		targets.append(spot as Node3D)
	targets.append(court.get_node(^"Entries/from_street") as Node3D)
	for exit: AreaExit in _exits(court):
		targets.append(exit)
	for target: Node3D in targets:
		check(_near(reached, target.position, 1.2), "%s can be reached" % target.name)
	blocks.free()
	court.free()


func _exits(area: Node) -> Array[AreaExit]:
	var found: Array[AreaExit] = []
	for node: Node in area.find_children("*", "Area3D", true, false):
		if node is AreaExit:
			found.append(node)
	return found


func _reset() -> void:
	SceneFlow.current_area = SceneFlow.STREET
	SceneFlow.current_entry = &""
	GameState.flags.erase(&"beat_rival_1")


## Ground footprints of every solid block, grown by the player's radius.
func _walls(blocks: Node3D) -> Array[Rect2]:
	var walls: Array[Rect2] = []
	for node: Node in blocks.find_children("*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		var size := ((body.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
		walls.append(Rect2(body.position.x - size.x / 2.0, body.position.z - size.z / 2.0, size.x, size.z).grow(PLAYER_RADIUS))
	return walls


func _walkable(cell: Vector2i, walls: Array[Rect2]) -> bool:
	for wall: Rect2 in walls:
		if wall.has_point(Vector2(cell) * STEP):
			return false
	return true


func _near(reached: Dictionary[Vector2i, bool], at: Vector3, radius: float) -> bool:
	for cell: Vector2i in reached:
		if (Vector2(cell) * STEP).distance_to(Vector2(at.x, at.z)) <= radius:
			return true
	return false

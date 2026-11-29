extends TestCase
## The fiesta plaza (feat/plaza-finale): the area, its gate, its exits and its residents.
## Tests run synchronously and without a World.

const STREET := preload("res://scenes/overworld/street.tscn")
const PLAZA := preload("res://scenes/areas/plaza.tscn")
const SPOTS: Array[String] = ["plaza_host", "plaza_vendor", "plaza_lolo", "plaza_kid"]
const PLAYER_RADIUS := 0.3
const STEP := 0.2


func test_plaza_scene_has_its_markers() -> void:
	var plaza := PLAZA.instantiate() as AreaScene
	check(plaza is Plaza, "plaza.tscn is a Plaza")
	check_eq(plaza.area_id, &"plaza", "it names its area")
	check(plaza.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn")
	check(plaza.get_node_or_null("Entries/street") is Marker3D, "the entry from the street")
	for spot: String in SPOTS:
		check(plaza.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s" % spot)
	plaza.free()


func test_plaza_is_a_fiesta_night_gated_by_rival_6() -> void:
	var data := SceneFlow.area_data(&"plaza")
	check(data != null, "the plaza has area data")
	if data == null:
		return
	check_eq(data.id, &"plaza", "id")
	check_eq(data.lighting, AreaEnums.Lighting.FIESTA_NIGHT, "fiesta night")
	check_eq(data.gate_flag, &"beat_rival_6", "it opens after rival 6")
	check(data.closed_hint.to_lower().contains("barangay hall"), "the hint says who to beat")
	check(ResourceLoader.exists(data.scene_path), "the scene exists")


func test_travel_refuses_before_rival_6_and_works_after() -> void:
	check(not SceneFlow.travel_to(&"plaza", &"street"), "the plaza is closed at first")
	check_eq(SceneFlow.current_area, &"street", "a refused trip stays put")
	GameState.set_flag(&"beat_rival_6")
	check(SceneFlow.travel_to(&"plaza", &"street"), "the plaza opens after rival 6")
	check_eq(SceneFlow.current_area, &"plaza", "the plaza is current")
	check_eq(SceneFlow._saved_area(), &"plaza", "and Continue comes back to it")
	SceneFlow.current_area = SceneFlow.STREET
	SceneFlow.current_entry = &""
	GameState.flags.erase(&"beat_rival_6")


## One way from the street and one back, each arriving at a real marker, away from the other exits.
func test_the_exits_join_the_street_and_the_plaza() -> void:
	var street := STREET.instantiate() as AreaScene
	var plaza := PLAZA.instantiate() as AreaScene
	var there := _exits_to(street, &"plaza")
	var back := _exits_to(plaza, &"street")
	check_eq(there.size(), 1, "the street has one way to the plaza")
	check_eq(back.size(), 1, "the plaza has one way back")
	if there.size() == 1 and back.size() == 1:
		check(plaza.get_node_or_null("Entries/%s" % there[0].entry) is Marker3D, "it arrives at a plaza marker")
		check(street.get_node_or_null("Entries/%s" % back[0].entry) is Marker3D, "and back at a street marker")
		for other: AreaExit in _exits_to(street, &"court") + _exits_to(street, &"school_yard"):
			check(there[0].position.distance_to(other.position) > 4.0, "away from the %s exit" % other.area_id)
	plaza.free()
	street.free()


## Floods the street from its spawn, so the new way out and its arrival marker are in reach.
func test_the_street_exit_can_be_walked_to() -> void:
	var street := STREET.instantiate() as AreaScene
	var blocks := Node3D.new()
	StreetBuilder.new(blocks).build()
	var reached := _flood(street, _walls(blocks), StreetBuilder.HALF_LENGTH + 0.5, StreetBuilder.BACK_LIMIT_Z - 0.5)
	var there := _exits_to(street, &"plaza")
	check(not there.is_empty() and _near(reached, there[0].position, 0.4), "the plaza exit is reached")
	check(_near(reached, street.entry_position(&"from_plaza"), STEP), "the way back lands on open ground")
	blocks.free()
	street.free()


## Floods the plaza from its spawn: everything is reachable, nothing leaks out.
func test_plaza_is_walkable_and_closed_in() -> void:
	var plaza := PLAZA.instantiate() as AreaScene
	var blocks := Node3D.new()
	PlazaBuilder.new(blocks).build()
	var reached := _flood(plaza, _walls(blocks), PlazaBuilder.HALF_WIDTH + 0.5, PlazaBuilder.BACK_WALL_Z - 0.5)
	check(not reached.has(Vector2i.MAX), "the plaza is closed in")
	for spot: Node in plaza.get_node(^"NpcSpots").get_children():
		check(_near(reached, (spot as Node3D).position, STEP), "%s stands on open ground" % spot.name)
	check(_near(reached, plaza.entry_position(&"street"), STEP), "the entry is on open ground")
	var back := _exits_to(plaza, &"street")
	check(not back.is_empty() and _near(reached, back[0].position, 0.4), "the way back is reached")
	check(reached.size() > 900, "a roomy plaza (%d cells)" % reached.size())
	blocks.free()
	plaza.free()


func test_the_residents_load_and_none_plays_pogs() -> void:
	for id: String in SPOTS:
		var data := SceneFlow.npc_data(id)
		check(data != null, "%s has an NPC file" % id)
		if data:
			check_eq(data.id, StringName(id), "%s id" % id)
			check(data.opponent == null, "%s is not a tournament player" % id)
			check(data.dialogue is DialogueResource, "%s has dialogue" % id)


func test_the_host_explains_and_offers_the_tournament() -> void:
	var source := FileAccess.get_file_as_string("res://dialogue/plaza_host.dialogue")
	check(source.contains("do SceneFlow.open_screen(\"tournament\")"), "offers the screen")
	check(source.contains("{{Tournament.ENTRY_FEE}}"), "names the fee from the rules")
	check(source.contains("GameState.has_flag(\"%s\")" % Tournament.WON_FLAG), "speaks to a champion")


func test_plaza_textures_have_their_sizes() -> void:
	check_eq(PlazaTextures.paving().get_size(), Vector2(16, 16), "paving")
	check_eq(PlazaTextures.pennant(Color.RED).get_size(), Vector2(8, 8), "pennant")
	check_eq(PlazaTextures.parol(Color.RED).get_size(), Vector2(24, 24), "parol")
	check_eq(PlazaTextures.stage_banner().get_size(), Vector2(96, 24), "banner")
	check_eq(PlazaTextures.stall_sign("TAHO", Color.RED).get_size(), Vector2(48, 12), "stall sign")


## Every ground cell reachable from the area's spawn. Vector2i.MAX marks a walk past the limits.
func _flood(area: AreaScene, walls: Array[Rect2], limit_x: float, limit_back: float) -> Dictionary[Vector2i, bool]:
	var spawn := area.get_node("PlayerSpawn") as Marker3D
	var start := Vector2i((Vector2(spawn.position.x, spawn.position.z) / STEP).round())
	check(_walkable(start, walls), "spawn is clear")
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var open: Array[Vector2i] = [start]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var at := Vector2(next) * STEP
			if reached.has(next) or not _walkable(next, walls):
				continue
			if absf(at.x) > limit_x or at.y < limit_back or at.y > StreetBuilder.FRONT_LIMIT_Z + 0.5:
				reached[Vector2i.MAX] = true
				continue
			reached[next] = true
			open.append(next)
	return reached


func _exits_to(area: Node, area_id: StringName) -> Array[AreaExit]:
	var found: Array[AreaExit] = []
	for node: Node in area.find_children("*", "Area3D", true, false):
		if node is AreaExit and (node as AreaExit).area_id == area_id:
			found.append(node)
	return found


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

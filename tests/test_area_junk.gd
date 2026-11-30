extends TestCase
## Junk pickups across the barangay's outdoor areas (GDD §5): unique ids, valid kinds, and every
## new outdoor pickup sits on reachable, walkable ground clear of NPCs and exits.

const ALL_AREAS: Array[StringName] = [
	&"street", &"court", &"school_yard", &"alley", &"creek", &"hall", &"plaza",
]
const JUNK_AREAS: Array[StringName] = [&"street", &"court", &"school_yard", &"alley", &"creek"]
const OUTDOOR_AREAS: Array[StringName] = [&"court", &"school_yard", &"alley", &"creek"]
const PLAYER_RADIUS := 0.3
const STEP := 0.2
const CLEARANCE := 1.0


func test_every_junk_area_instantiates_cleanly() -> void:
	for id: StringName in JUNK_AREAS:
		var data := SceneFlow.area_data(id)
		check(data != null, "area data exists for %s" % id)
		if data == null:
			continue
		var area := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
		check(area != null, "%s instantiates as AreaScene" % id)
		if area == null:
			continue
		var pickups := _pickups(area)
		if id == &"street":
			check_eq(pickups.size(), 6, "street keeps its 6 pickups")
		else:
			check(area.get_node_or_null(^"Junk") is Node3D, "%s has a Junk container" % id)
			check(pickups.size() >= 2 and pickups.size() <= 3,
				"%s has 2-3 junk pickups (found %d)" % [id, pickups.size()])
		area.free()


func test_every_junk_pickup_across_the_game_is_unique_and_valid() -> void:
	var seen_ids: Dictionary[StringName, StringName] = {}
	var kinds_found: Dictionary[StringName, int] = {}
	var outdoor_count := 0
	for id: StringName in ALL_AREAS:
		var data := SceneFlow.area_data(id)
		check(data != null, "area data exists for %s" % id)
		if data == null:
			continue
		var area := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
		for pickup: JunkPickup in _pickups(area):
			check(pickup.pickup_id != &"", "%s/%s has a non-empty pickup_id" % [id, pickup.name])
			check(not seen_ids.has(pickup.pickup_id),
				"pickup_id %s is unique (already in %s)" % [pickup.pickup_id, seen_ids.get(pickup.pickup_id, &"")])
			seen_ids[pickup.pickup_id] = id
			check(GameState.JUNK_VALUES.has(pickup.kind),
				"%s has a valid junk kind: %s" % [pickup.pickup_id, pickup.kind])
			check(not pickup.prompt.is_empty(), "%s has a prompt" % pickup.pickup_id)
			kinds_found[pickup.kind] = kinds_found.get(pickup.kind, 0) + 1
			if id in OUTDOOR_AREAS:
				outdoor_count += 1
		area.free()
	check(outdoor_count >= 8, "new outdoor areas add at least 8 pickups (%d)" % outdoor_count)
	for kind: StringName in GameState.JUNK_VALUES:
		check(kinds_found.get(kind, 0) > 0, "at least one %s pickup exists in the world" % kind)


func test_court_junk_pickups_are_reachable_and_clear() -> void:
	var blocks := Node3D.new()
	CourtBuilder.new(blocks).build()
	_check_area_pickups(&"court", blocks, CourtBuilder.HALF_WIDTH + 0.5,
		CourtBuilder.BACK_WALL_Z, StreetBuilder.FRONT_LIMIT_Z + 0.5)
	blocks.free()


func test_school_yard_junk_pickups_are_reachable_and_clear() -> void:
	var blocks := Node3D.new()
	SchoolYardBuilder.new(blocks).build()
	_check_area_pickups(&"school_yard", blocks, SchoolYardBuilder.HALF_WIDTH + 0.5,
		StreetBuilder.HOUSE_FRONT_Z - 0.8, StreetBuilder.FRONT_LIMIT_Z + 0.5)
	blocks.free()


func test_alley_junk_pickups_are_reachable_and_clear() -> void:
	var blocks := Node3D.new()
	AlleyBuilder.new(blocks).build()
	_check_area_pickups(&"alley", blocks, AlleyBuilder.HALF_WIDTH + 0.5,
		AlleyBuilder.HOUSE_WALL_Z - 0.8, AlleyBuilder.FRONT_WALL_Z + 0.5)
	blocks.free()


func test_creek_junk_pickups_are_reachable_and_clear() -> void:
	var blocks := Node3D.new()
	CreekBuilder.new(blocks).build()
	_check_area_pickups(&"creek", blocks, CreekBuilder.HALF_WIDTH + 0.5,
		CreekBuilder.FAR_BANK_Z - 0.5, StreetBuilder.FRONT_LIMIT_Z + 0.5)
	blocks.free()


func _check_area_pickups(area_id: StringName, blocks: Node3D, limit_x: float,
		min_z: float, max_z: float) -> void:
	var data := SceneFlow.area_data(area_id)
	var area := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
	var walls := _walls(blocks)
	var spawn := area.get_node(^"PlayerSpawn") as Marker3D
	var reached := _flood(spawn, walls, limit_x, min_z, max_z)
	var pickups := _pickups(area)
	check(pickups.size() >= 2, "%s has junk pickups to verify" % area_id)
	var busy_spots: Array[Node3D] = []
	for spot: Node in area.get_node(^"NpcSpots").get_children():
		busy_spots.append(spot as Node3D)
	for exit: Node in area.get_node(^"Exits").get_children():
		busy_spots.append(exit as Node3D)
	for pickup: JunkPickup in pickups:
		check(_near(reached, pickup.position, STEP),
			"%s (%s) stands on reachable walkable ground" % [pickup.pickup_id, area_id])
		for spot: Node3D in busy_spots:
			var dist := Vector2(pickup.position.x, pickup.position.z).distance_to(
				Vector2(spot.position.x, spot.position.z))
			check(dist >= CLEARANCE,
				"%s is clear of %s (%.2f m)" % [pickup.pickup_id, spot.name, dist])
	area.free()


func _pickups(root: Node) -> Array[JunkPickup]:
	var found: Array[JunkPickup] = []
	for node: Node in root.find_children("*", "Area3D", true, false):
		if node is JunkPickup:
			found.append(node)
	return found


## Ground footprints of every solid block, grown by the player's radius.
func _walls(blocks: Node3D) -> Array[Rect2]:
	var walls: Array[Rect2] = []
	for node: Node in blocks.find_children("*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		var size := ((body.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
		walls.append(Rect2(body.position.x - size.x / 2.0, body.position.z - size.z / 2.0,
			size.x, size.z).grow(PLAYER_RADIUS))
	return walls


func _flood(spawn: Marker3D, walls: Array[Rect2], limit_x: float,
		min_z: float, max_z: float) -> Dictionary[Vector2i, bool]:
	var start := Vector2i((Vector2(spawn.position.x, spawn.position.z) / STEP).round())
	check(_walkable(start, walls), "spawn is clear")
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var open: Array[Vector2i] = [start]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var at := Vector2(next) * STEP
			if absf(at.x) <= limit_x and at.y >= min_z and at.y <= max_z:
				if not reached.has(next) and _walkable(next, walls):
					reached[next] = true
					open.append(next)
	return reached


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

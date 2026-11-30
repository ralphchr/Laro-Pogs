extends TestCase
## Overworld: code-generated art, the street's layout, the player's pick and junk pickups.

const STREET := preload("res://scenes/overworld/street.tscn")
const PICKUP := preload("res://scenes/overworld/junk_pickup.tscn")
const NPC_SPOTS: Array[String] = ["rival_1", "aling_bining", "mang_celso", "kid_1", "kid_2"]
const PLAYER_RADIUS := 0.3
## The player's reach plus a pickup's own radius, a little under their sum.
const PICKUP_REACH := 1.2
const STEP := 0.2


## Stands in for GameState and records what a pickup tells it.
class Spy extends Node:
	var junk: Array[StringName] = []
	var flags: Array[StringName] = []

	func has_flag(flag: StringName) -> bool:
		return flag in flags

	func add_junk(kind: StringName, _count: int = 1) -> void:
		junk.append(kind)

	func set_flag(flag: StringName, _value: bool = true) -> void:
		flags.append(flag)


func test_textures_have_the_expected_sizes() -> void:
	var tiles: Array[ImageTexture] = [
		PixelTextures.road(), PixelTextures.road_cracked(), PixelTextures.sidewalk(),
		PixelTextures.dirt(), PixelTextures.grass(), PixelTextures.hollow_block(),
		PixelTextures.painted_wall(PixelTextures.BLUE), PixelTextures.yero_rusty(),
		PixelTextures.yero_fresh(), PixelTextures.wood_planks(), PixelTextures.capiz_window(),
		PixelTextures.window_grille(), PixelTextures.leaves(),
		PixelTextures.plant_in_can(PixelTextures.RUST), PixelTextures.junk(&"bote"),
		PixelTextures.junk(&"dyaryo"), PixelTextures.junk(&"tansan")]
	for index: int in tiles.size():
		check_eq(tiles[index].get_size(), Vector2(16, 16), "tile %d" % index)
	check_eq(PixelTextures.store_shelves().get_size(), Vector2(32, 16), "store shelves")
	check_eq(PixelTextures.store_sign().get_size(), Vector2(64, 24), "store sign")
	check_eq(PixelTextures.soda_poster().get_size(), Vector2(32, 32), "soda poster")
	check_eq(PixelTextures.bawal_sign().get_size(), Vector2(32, 32), "bawal sign")
	check_eq(PixelTextures.fiesta_poster().get_size(), Vector2(32, 32), "fiesta poster")
	check_eq(PixelTextures.jeepney_side().get_size(), Vector2(64, 16), "jeepney side")
	check_eq(PixelTextures.chalk_court().get_size(), Vector2(80, 56), "chalk court")
	check_eq(PixelTextures.piko_grid().get_size(), Vector2(64, 32), "piko grid")


func test_textures_are_deterministic() -> void:
	check_eq(PixelTextures.yero_rusty().get_image().get_data(),
		PixelTextures.yero_rusty().get_image().get_data(), "same pixels every call")


func test_character_frames_cover_every_animation_at_scale() -> void:
	for style: int in 4:
		for adult: bool in [false, true]:
			var look := CharacterLook.new()
			look.hair_style = style
			look.is_adult = adult
			var frames := PixelSprites.character_frames(look)
			check_eq(frames.get_animation_names().size(), 8, "exactly the 8 animations")
			for animation: StringName in PixelSprites.ANIMATIONS:
				var count := frames.get_frame_count(animation)
				if String(animation).begins_with("walk"):
					check_eq(count, 4, "%s frames" % animation)
				else:
					check(count >= 1 and count <= 2, "%s has 1-2 frames" % animation)
				for frame: int in count:
					check_eq(frames.get_frame_texture(animation, frame).get_size(),
						Vector2(16, 32 if adult else 24), "%s frame %d size" % [animation, frame])


func test_street_has_spawn_spots_and_unique_pickups() -> void:
	var street := STREET.instantiate()
	check(street.name == &"Street", "root is named Street")
	check(street.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn marker")
	for spot: String in NPC_SPOTS:
		check(street.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s marker" % spot)
	var pickups := _pickups(street)
	check(pickups.size() >= 6, "at least 6 junk pickups")
	var ids: Dictionary[StringName, bool] = {}
	for pickup: JunkPickup in pickups:
		check(pickup.pickup_id != &"" and not ids.has(pickup.pickup_id), "unique id: %s" % pickup.pickup_id)
		check(pickup.kind in [&"bote", &"dyaryo", &"tansan"], "known kind: %s" % pickup.kind)
		check_eq(pickup.prompt, "Pick up", "pickup prompt")
		ids[pickup.pickup_id] = true
	street.free()


## Floods the street from the spawn point, so nothing is placed inside or behind something solid.
func test_everything_can_be_walked_to() -> void:
	var street := STREET.instantiate()
	var blocks := Node3D.new()
	StreetBuilder.new(blocks).build()
	var walls := _walls(blocks)
	var spawn := street.get_node("PlayerSpawn") as Marker3D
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
			if absf(at.x) > 20.0 or at.y < StreetBuilder.BACK_LIMIT_Z or at.y > StreetBuilder.FRONT_LIMIT_Z:
				leaked = leaked or _walkable(next, walls)
			elif not reached.has(next) and _walkable(next, walls):
				reached[next] = true
				open.append(next)
	check(not leaked, "the street is closed in")
	for spot: String in NPC_SPOTS:
		var marker := street.get_node("NpcSpots/" + spot) as Marker3D
		check(_near(reached, marker.position, STEP), "%s stands on open ground" % spot)
	for pickup: JunkPickup in _pickups(street):
		check(_near(reached, pickup.position, PICKUP_REACH), "%s is in reach" % pickup.pickup_id)
	blocks.free()
	street.free()


func test_nearest_index_picks_the_closest_on_the_ground() -> void:
	var points := PackedVector3Array([Vector3(3, 0, 0), Vector3(0, 9, 1), Vector3(-2, 0, 0)])
	check_eq(OverworldPlayer.nearest_index(Vector3.ZERO, points), 1, "closest, ignoring height")
	check_eq(OverworldPlayer.nearest_index(Vector3(-3, 0, 0), points), 2, "closest from elsewhere")
	check_eq(OverworldPlayer.nearest_index(Vector3.ZERO, PackedVector3Array()), -1, "nothing in reach")


func test_facing_follows_the_larger_axis() -> void:
	check_eq(OverworldPlayer.facing_for(Vector2(-1, 0.2)), &"left", "left")
	check_eq(OverworldPlayer.facing_for(Vector2(1, -0.2)), &"right", "right")
	check_eq(OverworldPlayer.facing_for(Vector2(0, -1)), &"up", "up")
	check_eq(OverworldPlayer.facing_for(Vector2(0.7, 0.7)), &"down", "diagonal faces down")


func test_camera_stays_inside_the_street_and_zoom_limits() -> void:
	check_eq(StreetCamera.clamp_focus(19.0, 20.0, 8.0), 12.0, "clamped at the right end")
	check_eq(StreetCamera.clamp_focus(-19.0, 20.0, 8.0), -12.0, "clamped at the left end")
	check_eq(StreetCamera.clamp_focus(3.0, 20.0, 8.0), 3.0, "free in the middle")
	check_eq(StreetCamera.clamp_focus(3.0, 20.0, 30.0), 0.0, "centred when the view is wider")
	check_eq(StreetCamera.zoomed(StreetCamera.DISTANCE_MIN, -1), StreetCamera.DISTANCE_MIN, "zoom in limit")
	check_eq(StreetCamera.zoomed(StreetCamera.DISTANCE_MAX, 1), StreetCamera.DISTANCE_MAX, "zoom out limit")
	check_eq(StreetCamera.focus_z(3.0, StreetCamera.DISTANCE_MAX), StreetCamera.FOCUS_Z, "fixed z when far")
	check(StreetCamera.focus_z(3.9, StreetCamera.DISTANCE_MIN) > 2.5, "leans after the target when close")


func test_piko_hop_goes_up_the_path_and_back() -> void:
	var path := PackedVector3Array([Vector3.ZERO, Vector3(1, 0, 0), Vector3(2, 0, 0)])
	var turn := PikoKid.turn_length(path)
	check(PikoKid.hop_position(path, 0.0).is_equal_approx(path[0]), "starts at the wait spot")
	check(PikoKid.hop_position(path, turn / 2.0).is_equal_approx(path[2]), "reaches the far square")
	check(PikoKid.hop_position(path, turn).is_equal_approx(path[0]), "comes back")
	check(PikoKid.hop_position(path, PikoKid.HOP_TIME / 2.0).y > 0.0, "leaves the ground mid-hop")


func test_picking_up_junk_adds_it_once_and_sets_the_flag() -> void:
	var spy := Spy.new()
	var pickup := PICKUP.instantiate() as JunkPickup
	pickup.kind = &"tansan"
	pickup.pickup_id = &"test_1"
	pickup.game_state = spy
	var hits: Array[int] = [0]
	pickup.interacted.connect(func() -> void: hits[0] += 1)
	pickup.interact()
	pickup.interact()
	check_eq(spy.junk, [&"tansan"] as Array[StringName], "junk added once")
	check_eq(spy.flags, [&"junk_test_1"] as Array[StringName], "flag set")
	check_eq(hits[0], 1, "interacted emitted")
	check(pickup.is_queued_for_deletion(), "pickup removes itself")
	pickup.free()
	spy.free()


func test_taken_junk_does_not_come_back() -> void:
	var spy := Spy.new()
	spy.flags = [&"junk_test_2"]
	var pickup := PICKUP.instantiate() as JunkPickup
	pickup.pickup_id = &"test_2"
	pickup.game_state = spy
	pickup._ready()
	check(pickup.is_queued_for_deletion(), "removed at once when its flag is set")
	pickup.free()
	spy.free()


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
		var footprint := Rect2(body.position.x - size.x / 2.0, body.position.z - size.z / 2.0, size.x, size.z)
		walls.append(footprint.grow(PLAYER_RADIUS))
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

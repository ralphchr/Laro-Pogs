extends TestCase
## Ambient street games: each group exists, its art builds, and it keeps clear of residents and exits.

const MIN_CLEAR := 1.4
const AREAS := {
	"court": ["res://scenes/areas/court.tscn", "add_court"],
	"school_yard": ["res://scenes/areas/school_yard.tscn", "add_school_yard"],
	"alley": ["res://scenes/areas/alley.tscn", "add_alley"],
	"plaza": ["res://scenes/areas/plaza.tscn", "add_plaza"],
}


func test_each_group_keeps_clear_of_npc_spots_and_exits() -> void:
	for id: String in AREAS:
		var area := (load(AREAS[id][0]) as PackedScene).instantiate() as AreaScene
		var holder := Node3D.new()
		var kids: Array[AmbientKid] = Callable(AmbientGames, AREAS[id][1]).call(holder)
		check(kids.size() >= 2, "%s has an ambient group" % id)
		var avoid: Array[Vector3] = []
		for spot: Node in area.get_node("NpcSpots").get_children():
			avoid.append((spot as Marker3D).position)
		for exit: Node in area.find_children("*", "AreaExit", true, false):
			avoid.append((exit as AreaExit).position)
		check(avoid.size() >= 3, "%s: found markers and exits to avoid" % id)
		for kid: AmbientKid in kids:
			check(kid.find_children("*", "CollisionObject3D").is_empty(), "%s: no collision" % id)
			for point: Vector3 in kid.path:
				for other: Vector3 in avoid:
					check(point.distance_to(other) >= MIN_CLEAR, "%s: %s clear of %s" % [id, point, other])
		holder.free()
		area.free()


func test_kid_art_and_props_build() -> void:
	var frames := PixelSprites.character_frames(CharacterLook.new())
	for animation: StringName in [&"idle_down", &"walk_left", &"walk_right", &"walk_up", &"walk_down"]:
		check(frames.has_animation(animation), "kid has %s" % animation)
	check_eq(AmbientTextures.sipa().get_size(), Vector2(7, 9), "sipa")
	check_eq(AmbientTextures.marble(Color.RED).get_size(), Vector2(5, 5), "marble")
	check_eq(AmbientTextures.teks_pile().get_size(), Vector2(8, 6), "teks pile")
	check_eq(AmbientTextures.teks_card().get_size(), Vector2(6, 4), "teks card")


func test_patrol_walks_the_points_and_back() -> void:
	var path := PackedVector3Array([Vector3.ZERO, Vector3(2, 0, 0), Vector3(2, 0, 2)])
	check_eq(AmbientKid.path_length(path), 4.0, "length")
	check(AmbientKid.patrol_position(path, 0.0).is_equal_approx(path[0]), "starts at the first point")
	check(AmbientKid.patrol_position(path, 3.0).is_equal_approx(Vector3(2, 0, 1)), "turns the corner")
	check(AmbientKid.patrol_position(path, 4.0).is_equal_approx(path[2]), "reaches the end")
	check(AmbientKid.patrol_position(path, 8.0).is_equal_approx(path[0]), "comes back")

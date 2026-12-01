extends TestCase
## The whole game in logic only (GDD §10 phase 4): a practiced player (accuracy 0.70, spread 0.10) beats
## the six rivals in story order, wins the fiesta tournament and plays one post-game rematch, on the real
## GameState, with a save and load between rivals. The player is test_playthrough_sim.gd.

const Sim := preload("res://tests/test_playthrough_sim.gd")
const SEED := 2026
const RIVALS: Array[StringName] = [&"rival_1", &"rival_2", &"rival_3", &"rival_4", &"rival_5", &"rival_6"]


func test_a_practiced_player_plays_the_whole_game() -> void:
	var sim := _play(SEED)
	for failure: String in sim.failures:
		failures.append(failure)
	for id: StringName in RIVALS:
		check(GameState.has_flag(StringName("beat_%s" % id)), "%s is beaten" % id)
		check_eq(sim.tally(String(id)).tries.size(), 1, "%s is beaten once, in a counted series" % id)
	check(GameState.has_flag(Tournament.WON_FLAG), "the fiesta tournament is won")
	check(GameState.tournament == null, "no tournament is left running")
	check_eq(GameState.reputation_title(), "Legend of the Barangay", "all six beaten")
	check(GameState.album.any(func(p: PogData) -> bool: return p.id == &"hari_ng_fiesta"), "the prize pog is in the album")
	check(GameState.slammers.any(func(s: SlammerData) -> bool: return s.id == &"pamato_ng_kampeon"), "the prize slammer is owned")
	check(GameState.equipped_slammer in GameState.slammers, "the equipped slammer is owned")
	check(not GameState.bag.is_empty(), "the bag is not empty at the end")
	check_eq(sim.tally("rival_6_post").matches, 1, "one post-game rematch with rival 6")
	check(sim.tally("resident").matches > 0, "residents were played on the way")
	sim.finish()


func test_the_save_survives_the_whole_game() -> void:
	var sim := _play(SEED + 1)
	for failure: String in sim.failures:
		failures.append(failure)
	# The last round trip was after the fiesta: a fresh load must still be the finished game.
	GameState.save_game()
	var album := GameState.album.size()
	GameState.new_game("Someone else")
	check(GameState.load_game(), "the save loads")
	check_eq(GameState.player_name, "Tester", "the name comes back")
	check_eq(GameState.album.size(), album, "the album comes back")
	check(GameState.has_flag(Tournament.WON_FLAG), "the win comes back")
	sim.finish()


func test_the_same_seed_plays_the_same_game() -> void:
	var first := _play(SEED)
	var first_bag := GameState.bag.size()
	var first_slams := first.tally("rival_1").slams
	first.finish()
	var second := _play(SEED)
	check_eq(GameState.bag.size(), first_bag, "same bag at the end")
	check_eq(second.tally("rival_1").slams, first_slams, "same slams against rival 1")
	second.finish()


func test_other_seeds_and_styles_also_finish() -> void:
	for style: int in 3:
		var sim := Sim.new()
		sim.random_stake = style == 1
		sim.buys_iron = style == 2
		for i: int in 5:
			sim.play_run(SEED + 100 * style + i, [&"rival_6"], 1)
		for failure: String in sim.failures:
			failures.append(failure)
		check_eq(sim.fiesta_won_runs, 5, "style %d: every run wins the fiesta" % style)
		sim.finish()


func test_area_junk_matches_scenes() -> void:
	check_eq(Sim.AREA_JUNK.size(), Sim.OPEN_ORDER.size(), "AREA_JUNK covers every area in OPEN_ORDER")
	var by_name := func(a: StringName, b: StringName) -> bool: return String(a) < String(b)
	for area_id: StringName in Sim.OPEN_ORDER:
		var data := SceneFlow.area_data(area_id)
		check(data != null, "area data exists for %s" % area_id)
		if data == null:
			continue
		var area := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
		check(area != null, "%s instantiates as AreaScene" % area_id)
		if area == null:
			continue
		var actual: Array[StringName] = []
		for node: Node in area.find_children("*", "Area3D", true, false):
			if node is JunkPickup:
				actual.append((node as JunkPickup).kind)
		area.free()
		var expected: Array[StringName] = []
		expected.assign(Sim.AREA_JUNK.get(area_id, []))
		actual.sort_custom(by_name)
		expected.sort_custom(by_name)
		check_eq(actual, expected, "AREA_JUNK[%s] matches JunkPickup nodes in %s" % [area_id, data.scene_path])


func _play(seed_value: int) -> Sim:
	var sim := Sim.new()
	sim.round_trips = true
	sim.play_run(seed_value, [&"rival_6"], 1)
	return sim

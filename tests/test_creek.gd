extends TestCase
## The creek and rival 5 (feat/creek): the area, its gate, its exits, its residents and matches under
## the two-slams, miss-hands-the-stack rule. Tests run synchronously and without a World.

const Ctl := preload("res://scripts/match/match_controller.gd")
const CREEK := preload("res://scenes/areas/creek.tscn")
const YARD := preload("res://scenes/areas/school_yard.tscn")
const RIVAL_PATH := "res://data/npcs/rival_5.tres"
const RESIDENTS: Array[String] = ["rival_5", "creek_kid_1", "creek_kid_2"]
const PLAYER_RADIUS := 0.3
const STEP := 0.2
const SEED := 1990
const MATCHES := 500
const LOOP_LIMIT := 200


func test_creek_scene_has_its_markers() -> void:
	var creek := CREEK.instantiate() as AreaScene
	check(creek is Creek, "creek.tscn is a Creek")
	check_eq(creek.area_id, &"creek", "it names its area")
	check(creek.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn")
	check(creek.get_node_or_null("Entries/school_yard") is Marker3D, "the entry from the school yard")
	check(creek.get_node_or_null("Exits") is Node3D, "an Exits node")
	for spot: String in RESIDENTS:
		check(creek.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s" % spot)
	creek.free()


func test_creek_data_is_gated_by_rival_2() -> void:
	var data := SceneFlow.area_data(&"creek")
	check(data != null, "the creek has area data")
	if data == null:
		return
	check_eq(data.id, &"creek", "id")
	check_eq(data.gate_flag, &"beat_rival_2", "the creek opens after rival 2")
	check(data.closed_hint.contains("Rina"), "the hint says who to beat")
	check_eq(data.lighting, AreaEnums.Lighting.GOLDEN_HOUR, "golden hour, with fireflies")
	check(ResourceLoader.exists(data.scene_path), "the scene exists")


func test_travel_refuses_before_rival_2_and_works_after() -> void:
	check(not SceneFlow.travel_to(&"creek", &"school_yard"), "the creek is closed at first")
	check_eq(SceneFlow.current_area, &"street", "a refused trip stays put")
	GameState.set_flag(&"beat_rival_2")
	check(SceneFlow.travel_to(&"creek", &"school_yard"), "the creek opens after rival 2")
	check_eq(SceneFlow.current_area, &"creek", "the creek is current")
	check_eq(SceneFlow.current_entry, &"school_yard", "arriving from the school yard")
	SceneFlow.current_area = SceneFlow.STREET
	SceneFlow.current_entry = &""
	GameState.flags.erase(&"beat_rival_2")


func test_the_creek_and_the_yard_have_one_way_to_each_other() -> void:
	for pair: Array in [[CREEK, &"school_yard"], [YARD, &"creek"]]:
		var area := (pair[0] as PackedScene).instantiate() as AreaScene
		var ways := 0
		for exit: AreaExit in _exits(area):
			if exit.area_id != pair[1]:
				continue
			ways += 1
			var target := (load(SceneFlow.area_data(exit.area_id).scene_path) as PackedScene).instantiate() as AreaScene
			check(target.get_node_or_null("Entries/%s" % exit.entry) is Marker3D,
				"%s: %s has an entry %s" % [area.area_id, exit.area_id, exit.entry])
			check_eq(exit.entry, area.area_id, "you arrive at the entry named after where you left")
			target.free()
		check_eq(ways, 1, "%s has one way to %s" % [area.area_id, pair[1]])
		area.free()


## Floods the creek from its spawn: everything is reachable, nothing leaks out, and only the
## footbridge goes over the water.
func test_creek_is_walkable_closed_in_and_dry() -> void:
	var creek := CREEK.instantiate() as AreaScene
	var blocks := Node3D.new()
	CreekBuilder.new(blocks).build()
	var walls := _walls(blocks)
	var spawn := creek.get_node("PlayerSpawn") as Marker3D
	var start := Vector2i((Vector2(spawn.position.x, spawn.position.z) / STEP).round())
	check(_walkable(start, walls), "spawn is clear")
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var open: Array[Vector2i] = [start]
	var leaked := false
	var wet := false
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var at := Vector2(next) * STEP
			if absf(at.x) > CreekBuilder.HALF_WIDTH + 0.5 or at.y < CreekBuilder.FAR_BANK_Z - 0.5 or at.y > StreetBuilder.FRONT_LIMIT_Z + 0.5:
				leaked = leaked or _walkable(next, walls)
			elif not reached.has(next) and _walkable(next, walls):
				reached[next] = true
				open.append(next)
				var off_bridge := absf(at.x - CreekBuilder.BRIDGE_X) > CreekBuilder.BRIDGE_WIDTH / 2.0
				wet = wet or (at.y < CreekBuilder.BANK_Z and off_bridge)
	check(not leaked, "the creek is closed in")
	check(not wet, "nobody walks on the water")
	var targets: Array[Node3D] = []
	for spot: Node in creek.get_node(^"NpcSpots").get_children():
		targets.append(spot as Node3D)
	targets.append(creek.get_node(^"Entries/school_yard") as Node3D)
	for exit: AreaExit in _exits(creek):
		targets.append(exit)
	for target: Node3D in targets:
		check(_near(reached, target.position, 1.2), "%s can be reached" % target.name)
	check(_near(reached, Vector3(CreekBuilder.BRIDGE_X, 0.0, CreekBuilder.FAR_BANK_Z + 0.6), 0.3), "the footbridge can be walked")
	check(reached.size() > 1000, "a roomy bank, not a closet (%d cells)" % reached.size())
	blocks.free()
	creek.free()


func test_the_residents_have_data_at_their_markers() -> void:
	var creek := CREEK.instantiate() as AreaScene
	var spots := creek.get_node(^"NpcSpots").get_children()
	check_eq(spots.size(), RESIDENTS.size(), "three residents")
	for spot: Node in spots:
		var data := SceneFlow.npc_data(spot.name)
		check(data != null, "%s has an NPC file" % spot.name)
		if data:
			check_eq(data.id, StringName(spot.name), "%s is named for its marker" % spot.name)
			check(data.opponent != null, "%s plays pogs" % spot.name)
			check_eq(data.is_rival, spot.name == &"rival_5", "%s rival or not" % spot.name)
	creek.free()


func test_rival_5_data_and_dialogue() -> void:
	var data := load(RIVAL_PATH) as NpcData
	check(data != null, "rival_5 loads")
	if data == null:
		return
	var rival_3 := load("res://data/npcs/rival_3.tres") as NpcData
	check_eq(data.house_rule, MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS, "house rule")
	check_eq(data.surface_name, "Basang Lupa", "surface")
	check(data.surface_bonus != 0.0 and absf(data.surface_bonus) <= 0.05, "a small surface bonus")
	check_eq(data.opponent.min_stake, 4, "min stake")
	check_eq(data.opponent.max_stake, 8, "max stake")
	check(data.opponent.accuracy_mean > rival_3.opponent.accuracy_mean, "a little stronger than rival 3")
	check(data.opponent.accuracy_mean < 0.8, "but not a wall")
	var dialogue := data.dialogue as DialogueResource
	check(dialogue != null and dialogue.titles.has("start"), "dialogue compiles with a start")
	var source := FileAccess.get_file_as_string("res://dialogue/rival_5.dialogue")
	check(source.contains("do SceneFlow.request_match(\"rival_5\")"), "starts the match")
	check(source.contains("GameState.has_flag(\"beat_rival_5\")"), "reacts to being beaten")


func test_the_creek_kids_react_to_a_flag() -> void:
	for id: String in ["creek_kid_1", "creek_kid_2"]:
		var source := FileAccess.get_file_as_string("res://dialogue/%s.dialogue" % id)
		check(source.contains("do SceneFlow.request_match(\"%s\")" % id), "%s starts a match" % id)
		check(source.contains("GameState.has_flag("), "%s reacts to a flag" % id)


## A seeded match with the real stake path: every pog is won by someone, by a miss or a flip.
func test_a_match_against_rival_5_finishes_and_adds_up() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	GameState.new_game("Luma")
	var staked := rival.opponent.min_stake
	check_eq(MatchRules.stake_size(rival.house_rule, staked), staked, "the stake is not doubled")
	check(Ctl.can_stake(GameState.bag.size(), rival.opponent, rival.house_rule), "the starting bag covers it")
	var mine: Array[PogData] = []
	mine.assign(GameState.bag.slice(0, staked))
	for pog: PogData in mine:
		GameState.bag.erase(pog)
	var before := GameState.bag.size()
	var rules := MatchRules.new(MatchTuning.new())
	var state := Ctl.new_state(rival, GameState.equipped_slammer, mine.size())
	state.stack = rules.build_stack(mine, GameState.opponent_stake(rival, mine.size(), rng), rng, state.house_rule)
	check_eq(state.house_rule, MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS, "the match plays the combined rule")
	var slams := 0
	while not state.is_over() and slams < LOOP_LIMIT:
		rules.resolve_slam(state, OpponentAI.make_attempt(state.opponent, rng), rng)
		slams += 1
	check(state.is_over(), "the match ends")
	check_eq(state.player_won.size() + state.opponent_won.size(), staked * 2, "every pog was won by someone")
	GameState.apply_match_result(rival, state)
	check_eq(GameState.bag.size(), before + state.player_won.size(), "bag = before + winnings")
	var player_won := state.player_won.size() > state.opponent_won.size()
	check_eq(GameState.has_flag(&"beat_rival_5"), player_won, "beat_rival_5 matches the result")
	GameState.flags.erase(&"beat_rival_5")


## The balance report for the PR (GDD §10: 4-8 slams). A practiced player with a neutral slammer
## against rival 5's real numbers and wet ground, at every stake they accept.
func test_balance_practiced_player_vs_rival_5() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rules := MatchRules.new(MatchTuning.new())
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var practiced := OpponentTemplate.new()
	practiced.id = &"practiced"
	practiced.accuracy_mean = 0.70
	practiced.accuracy_spread = 0.10
	var all_slams := 0
	var all_wins := 0
	var all_ties := 0
	var stakes := 0
	for staked: int in range(rival.opponent.min_stake, rival.opponent.max_stake + 1):
		var slams: Array[int] = []
		var wins := 0
		var ties := 0
		for _i: int in MATCHES:
			var state := Ctl.new_state(rival, SlammerData.new(), staked)
			state.stack = rules.build_stack(OpponentAI.pick_stake_pogs(practiced, staked, rng),
					OpponentAI.pick_stake_pogs(rival.opponent, staked, rng), rng, state.house_rule)
			state.turn = _first_turn(rng)
			while not state.is_over() and state.slam_count < LOOP_LIMIT:
				var thrower := practiced if state.turn == MatchEnums.Side.PLAYER else rival.opponent
				rules.resolve_slam(state, OpponentAI.make_attempt(thrower, rng), rng)
			if not state.is_over() or state.player_won.size() + state.opponent_won.size() != 2 * staked:
				check(false, "every match ends with all pogs won")
				return
			slams.append(state.slam_count)
			all_slams += state.slam_count
			if state.player_won.size() > state.opponent_won.size():
				wins += 1
			elif state.player_won.size() == state.opponent_won.size():
				ties += 1
		stakes += 1
		all_wins += wins
		all_ties += ties
		slams.sort()
		@warning_ignore("integer_division")
		var median := slams[MATCHES / 2]
		print("  BALANCE  rival_5, stake %d: median slams %d (min %d, max %d), win %.1f%% (ties %.1f%%), decided %.1f%%" % [
				staked, median, slams[0], slams[-1], 100.0 * wins / MATCHES, 100.0 * ties / MATCHES,
				100.0 * wins / (MATCHES - ties)])
		check(median >= 3 and median <= 8, "stake %d: median slams %d is within 3..8" % [staked, median])
	var matches := stakes * MATCHES
	var mean := float(all_slams) / matches
	var decided := float(all_wins) / (matches - all_ties)
	print("  BALANCE  rival_5, all stakes: mean slams %.2f, win %.1f%% (ties %.1f%%), decided %.1f%%" % [
			mean, 100.0 * all_wins / matches, 100.0 * all_ties / matches, 100.0 * decided])
	check(mean >= 4.0 and mean <= 8.0, "mean slams %.2f is within 4..8" % mean)
	check(decided >= 0.35 and decided <= 0.75, "decided win rate %.3f is within 0.35..0.75" % decided)


## Bato-bato-pik until someone wins; ties replay (GDD §3.1).
func _first_turn(rng: RandomNumberGenerator) -> MatchEnums.Side:
	for _i: int in LOOP_LIMIT:
		var result := MatchRules.bato_bato_pik(OpponentAI.pick_hand(rng), OpponentAI.pick_hand(rng))
		if result != 0:
			return MatchEnums.Side.PLAYER if result > 0 else MatchEnums.Side.OPPONENT
	check(false, "bato-bato-pik never decided")
	return MatchEnums.Side.PLAYER


func _exits(area: Node) -> Array[AreaExit]:
	var found: Array[AreaExit] = []
	for node: Node in area.find_children("*", "Area3D", true, false):
		if node is AreaExit:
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

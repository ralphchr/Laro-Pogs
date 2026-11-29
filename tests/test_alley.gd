extends TestCase
## The alley and rival 4 (feat/alley): the area, its gate, its exits, its residents and a match
## where the player chooses the top of the stack. Tests run synchronously and without a World.

const Ctl := preload("res://scripts/match/match_controller.gd")
const COURT := preload("res://scenes/areas/court.tscn")
const ALLEY := preload("res://scenes/areas/alley.tscn")
const RIVAL_PATH := "res://data/npcs/rival_4.tres"
const RESIDENTS: Array[String] = ["alley_kid_1", "alley_kid_2"]
const PLAYER_RADIUS := 0.3
const STEP := 0.2
const SEED := 1990
const MATCHES := 500
const LOOP_LIMIT := 200


func test_alley_scene_has_its_markers() -> void:
	var alley := ALLEY.instantiate() as AreaScene
	check(alley is Alley, "alley.tscn is an Alley")
	check_eq(alley.area_id, &"alley", "it names its area")
	check(alley.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn")
	check(alley.get_node_or_null("Entries/court") is Marker3D, "the entry from the court")
	check(alley.get_node_or_null("Exits") is Node3D, "an Exits node")
	for spot: String in ["rival_4"] + RESIDENTS:
		check(alley.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s" % spot)
	alley.free()


func test_alley_is_gated_by_rival_2_and_is_golden() -> void:
	var data := SceneFlow.area_data(&"alley")
	check(data != null, "the alley has area data")
	if data == null:
		return
	check_eq(data.id, &"alley", "id")
	check_eq(data.gate_flag, &"beat_rival_2", "the alley opens after rival 2")
	check(data.closed_hint.contains("Rina"), "the closed way names who to beat")
	check_eq(data.lighting, AreaEnums.Lighting.GOLDEN_HOUR, "golden hour")
	check(data.lighting != SceneFlow.area_data(&"court").lighting, "not the light next door")
	check(ResourceLoader.exists(data.scene_path), "the scene exists")


func test_travel_refuses_before_rival_2_and_works_after() -> void:
	check(not SceneFlow.travel_to(&"alley", &"court"), "the alley is closed at first")
	check_eq(SceneFlow.current_area, &"street", "a refused trip stays put")
	GameState.set_flag(&"beat_rival_2")
	check(SceneFlow.travel_to(&"alley", &"court"), "the alley opens after rival 2")
	check_eq(SceneFlow.current_area, &"alley", "the alley is current")
	check_eq(SceneFlow.current_entry, &"court", "arriving through the court gate")
	_reset()


func test_the_court_and_the_alley_lead_to_each_other() -> void:
	var to_alley := 0
	var to_court := 0
	for scene: PackedScene in [COURT, ALLEY]:
		var area := scene.instantiate() as AreaScene
		for exit: AreaExit in _exits(area):
			var data := SceneFlow.area_data(exit.area_id)
			check(data != null, "%s: exit to %s has data" % [area.area_id, exit.area_id])
			if data:
				var target := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
				check(target.get_node_or_null("Entries/%s" % exit.entry) is Marker3D,
					"%s: %s has an entry %s" % [area.area_id, exit.area_id, exit.entry])
				target.free()
			if area.area_id == &"court" and exit.area_id == &"alley":
				to_alley += 1
			if area.area_id == &"alley" and exit.area_id == &"court":
				to_court += 1
		area.free()
	check_eq(to_alley, 1, "the court has one way to the alley")
	check_eq(to_court, 1, "the alley has one way back")


## Floods the alley from its spawn: everything is reachable, nothing leaks out.
func test_alley_is_walkable_and_closed_in() -> void:
	var alley := ALLEY.instantiate() as AreaScene
	var blocks := Node3D.new()
	AlleyBuilder.new(blocks).build()
	var reached := _flood(alley.get_node("PlayerSpawn") as Marker3D, _walls(blocks),
			AlleyBuilder.HALF_WIDTH + 0.5, AlleyBuilder.HOUSE_WALL_Z - 0.8, AlleyBuilder.FRONT_WALL_Z + 0.5)
	var targets: Array[Node3D] = []
	for spot: Node in alley.get_node(^"NpcSpots").get_children():
		targets.append(spot as Node3D)
	targets.append(alley.get_node(^"Entries/court") as Node3D)
	for exit: AreaExit in _exits(alley):
		targets.append(exit)
	for target: Node3D in targets:
		check(_near(reached, target.position, 1.2), "%s can be reached" % target.name)
	check(reached.size() > 700, "tight, but walkable (%d cells)" % reached.size())
	check(_near(reached, Vector3(7.5, 0.0, 1.5), 0.6), "the far end is reachable past the mesa")
	blocks.free()
	alley.free()


func test_the_court_stays_closed_in_with_its_second_gate() -> void:
	var court := COURT.instantiate() as AreaScene
	var blocks := Node3D.new()
	CourtBuilder.new(blocks).build()
	var reached := _flood(court.get_node("PlayerSpawn") as Marker3D, _walls(blocks),
			CourtBuilder.HALF_WIDTH + 0.5, CourtBuilder.BACK_WALL_Z, StreetBuilder.FRONT_LIMIT_Z + 0.5)
	check(_near(reached, (court.get_node(^"Entries/from_alley") as Marker3D).position, 0.3), "the entry from the alley is clear")
	for exit: AreaExit in _exits(court):
		check(_near(reached, exit.position, 1.2), "%s can be reached" % exit.name)
	blocks.free()
	court.free()


func test_the_residents_have_data_at_their_markers() -> void:
	var alley := ALLEY.instantiate() as AreaScene
	var spots := alley.get_node(^"NpcSpots").get_children()
	check_eq(spots.size(), 3, "the rival and two residents")
	for spot: Node in spots:
		var data := SceneFlow.npc_data(spot.name)
		check(data != null, "%s has an NPC file" % spot.name)
		if data:
			check_eq(data.id, StringName(spot.name), "%s is named for its marker" % spot.name)
			check(data.opponent != null, "%s plays pogs" % spot.name)
	alley.free()


func test_rival_4_data() -> void:
	var data := load(RIVAL_PATH) as NpcData
	check(data != null, "rival_4 loads")
	if data == null:
		return
	var rival_3 := load("res://data/npcs/rival_3.tres") as NpcData
	check(data.is_rival, "is_rival")
	check_eq(data.house_rule, MatchEnums.HouseRule.CHOOSE_TOP, "house rule")
	check_eq(data.surface_name, "Mesang plywood", "surface")
	check(data.surface_bonus > 0.0 and data.surface_bonus <= 0.05, "a small surface bonus")
	check_eq(data.opponent.min_stake, 3, "min stake")
	check_eq(data.opponent.max_stake, 6, "max stake")
	check(data.opponent.accuracy_mean > rival_3.opponent.accuracy_mean, "a little stronger than rival 3")
	check(data.opponent.accuracy_mean < 0.8, "but not a wall")
	var dialogue := data.dialogue as DialogueResource
	check(dialogue != null and dialogue.titles.has("start"), "dialogue compiles with a start")
	var source := FileAccess.get_file_as_string("res://dialogue/rival_4.dialogue")
	check(source.contains("do SceneFlow.request_match(\"rival_4\")"), "starts the match")
	check(source.contains("GameState.has_flag(\"beat_rival_4\")"), "reacts to being beaten")


func test_the_residents_are_regulars_who_react_to_a_flag() -> void:
	for id: String in RESIDENTS:
		var data := SceneFlow.npc_data(StringName(id))
		check(data != null and not data.is_rival, "%s is a regular NPC" % id)
		if data:
			check_eq(data.house_rule, MatchEnums.HouseRule.NONE, "%s has no house rule" % id)
		var source := FileAccess.get_file_as_string("res://dialogue/%s.dialogue" % id)
		check(source.contains("do SceneFlow.request_match(\"%s\")" % id), "%s starts a match" % id)
		check(source.contains("GameState.has_flag("), "%s reacts to a flag" % id)


## A seeded match with the player's order kept on top: every pog is won by someone.
func test_a_match_against_rival_4_keeps_the_chosen_top_and_adds_up() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	GameState.new_game("Luma")
	var staked := MatchRules.stake_size(rival.house_rule, rival.opponent.min_stake)
	check(MatchRules.player_orders_top(rival.house_rule), "the player orders the top")
	check(Ctl.can_stake(GameState.bag.size(), rival.opponent, rival.house_rule), "the starting bag covers it")
	var mine: Array[PogData] = []
	mine.assign(GameState.bag.slice(0, staked))
	mine.reverse()
	for pog: PogData in mine:
		GameState.bag.erase(pog)
	var before := GameState.bag.size()
	var rules := MatchRules.new(MatchTuning.new())
	var state := Ctl.new_state(rival, GameState.equipped_slammer, mine.size())
	state.stack = rules.build_stack(mine, GameState.opponent_stake(rival, mine.size(), rng), rng, state.house_rule)
	check_eq(state.surface_bonus, rival.surface_bonus, "on the plywood")
	check_eq(state.stack.size(), staked * 2, "both sides' pogs are in the stack")
	check_eq(state.stack.slice(0, staked), mine, "the chosen order sits on top")
	while not state.is_over() and state.slam_count < LOOP_LIMIT:
		rules.resolve_slam(state, OpponentAI.make_attempt(state.opponent, rng), rng)
	check(state.is_over(), "the match ends")
	check_eq(state.player_won.size() + state.opponent_won.size(), staked * 2, "every pog was won by someone")
	GameState.apply_match_result(rival, state)
	check_eq(GameState.bag.size(), before + state.player_won.size(), "bag = before + winnings")
	var player_won := state.player_won.size() > state.opponent_won.size()
	check_eq(GameState.has_flag(&"beat_rival_4"), player_won, "beat_rival_4 matches the result")
	GameState.flags.erase(&"beat_rival_4")
	GameState.new_game("")


## The balance report for the PR (GDD §3.3: 4-8 slams). A practiced player with a neutral slammer
## against rival 4's real numbers, at every stake accepted.
func test_balance_practiced_player_vs_rival_4() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rules := MatchRules.new(MatchTuning.new())
	var practiced := OpponentTemplate.new()
	practiced.id = &"practiced"
	practiced.accuracy_mean = 0.70
	practiced.accuracy_spread = 0.10
	var all_slams := 0
	var all_wins := 0
	var all_ties := 0
	var all := 0
	for stake: int in range(rival.opponent.min_stake, rival.opponent.max_stake + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = SEED + stake
		var slams: Array[int] = []
		var wins := 0
		var ties := 0
		for _i: int in MATCHES:
			var state := Ctl.new_state(rival, SlammerData.new(), stake)
			state.stack = rules.build_stack(OpponentAI.pick_stake_pogs(practiced, stake, rng),
					OpponentAI.pick_stake_pogs(rival.opponent, stake, rng), rng, state.house_rule)
			state.turn = _first_turn(rng)
			while not state.is_over() and state.slam_count < LOOP_LIMIT:
				var thrower := practiced if state.turn == MatchEnums.Side.PLAYER else rival.opponent
				rules.resolve_slam(state, OpponentAI.make_attempt(thrower, rng), rng)
			if not state.is_over() or state.player_won.size() + state.opponent_won.size() != 2 * stake:
				check(false, "every match ends with all pogs won")
				return
			slams.append(state.slam_count)
			all_slams += state.slam_count
			if state.player_won.size() > state.opponent_won.size():
				wins += 1
			elif state.player_won.size() == state.opponent_won.size():
				ties += 1
		slams.sort()
		all_wins += wins
		all_ties += ties
		all += MATCHES
		@warning_ignore("integer_division")
		var median := slams[MATCHES / 2]
		print("  BALANCE  rival 4, %d a side: median slams %d (min %d, max %d), win %.1f%%, tie %.1f%%" % [
				stake, median, slams[0], slams[-1], 100.0 * wins / MATCHES, 100.0 * ties / MATCHES])
	var mean_slams := float(all_slams) / all
	var win_rate := float(all_wins) / all
	var decided := float(all_wins) / (all - all_ties)
	print("  BALANCE  rival 4 overall: %.1f slams, win %.1f%% of all, %.1f%% of decided (seed %d)" % [
			mean_slams, 100.0 * win_rate, 100.0 * decided, SEED])
	check(mean_slams >= 4.0 and mean_slams <= 8.0, "mean slams %.1f is within 4..8" % mean_slams)
	check(decided >= 0.35 and decided <= 0.75, "decided win rate %.3f is a close rival match" % decided)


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


func _reset() -> void:
	SceneFlow.current_area = SceneFlow.STREET
	SceneFlow.current_entry = &""
	GameState.flags.erase(&"beat_rival_2")


## Ground footprints of every solid block, grown by the player's radius.
func _walls(blocks: Node3D) -> Array[Rect2]:
	var walls: Array[Rect2] = []
	for node: Node in blocks.find_children("*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		var size := ((body.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
		walls.append(Rect2(body.position.x - size.x / 2.0, body.position.z - size.z / 2.0, size.x, size.z).grow(PLAYER_RADIUS))
	return walls


## Every cell walkable from the spawn. Fails if a walkable cell lies outside the bounds.
func _flood(spawn: Marker3D, walls: Array[Rect2], limit_x: float, min_z: float, max_z: float) -> Dictionary[Vector2i, bool]:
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
			if absf(at.x) > limit_x or at.y < min_z or at.y > max_z:
				leaked = leaked or _walkable(next, walls)
			elif not reached.has(next) and _walkable(next, walls):
				reached[next] = true
				open.append(next)
	check(not leaked, "the area is closed in")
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

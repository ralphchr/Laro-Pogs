extends TestCase
## The barangay hall and rival 6 (feat/hall): the area, its three-flag gate, its exits, its residents
## and a match under the double-height stack where the player chooses the top. Tests run
## synchronously and without a World.

const Ctl := preload("res://scripts/match/match_controller.gd")
const ALLEY := preload("res://scenes/areas/alley.tscn")
const HALL := preload("res://scenes/areas/hall.tscn")
const RIVAL_PATH := "res://data/npcs/rival_6.tres"
const RESIDENTS: Array[String] = ["hall_kid_1", "hall_kid_2"]
const GATE_FLAGS: Array[StringName] = [&"beat_rival_3", &"beat_rival_4", &"beat_rival_5"]
const PLAYER_RADIUS := 0.3
const STEP := 0.2
const SEED := 1990
const MATCHES := 500
const LOOP_LIMIT := 400


func test_hall_scene_has_its_markers() -> void:
	var hall := HALL.instantiate() as AreaScene
	check(hall is Hall, "hall.tscn is a Hall")
	check_eq(hall.area_id, &"hall", "it names its area")
	check(hall.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn")
	check(hall.get_node_or_null("Entries/alley") is Marker3D, "the entry from the alley")
	check(hall.get_node_or_null("Exits") is Node3D, "an Exits node")
	for spot: String in ["rival_6"] + RESIDENTS:
		check(hall.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s" % spot)
	hall.free()


func test_hall_data_needs_all_three_rivals_and_is_a_lit_room() -> void:
	var data := SceneFlow.area_data(&"hall")
	check(data != null, "the hall has area data")
	if data == null:
		return
	check_eq(data.id, &"hall", "id")
	check_eq(data.gate_flag, &"beat_rival_3", "the first flag")
	check_eq(data.also_requires, [&"beat_rival_4", &"beat_rival_5"], "the other two")
	check_eq(data.required_flags(), GATE_FLAGS, "all three are required")
	for who: String in ["Maricel", "Biboy", "Nonoy"]:
		check(data.closed_hint.contains(who), "the closed way names %s" % who)
	check_eq(data.lighting, AreaEnums.Lighting.RAINY_AFTERNOON, "grey daylight outside, lights on inside")
	check(ResourceLoader.exists(data.scene_path), "the scene exists")


func test_the_hall_stays_closed_with_any_one_rival_missing() -> void:
	for missing: StringName in GATE_FLAGS:
		_reset()
		for flag: StringName in GATE_FLAGS:
			if flag != missing:
				GameState.set_flag(flag)
		check(not SceneFlow.travel_to(&"hall", &"alley"), "closed without %s" % missing)
		check_eq(SceneFlow.current_area, &"street", "a refused trip stays put (%s)" % missing)
	_reset()
	check(not SceneFlow.travel_to(&"hall", &"alley"), "closed with none")
	for flag: StringName in GATE_FLAGS:
		GameState.set_flag(flag)
	check(SceneFlow.travel_to(&"hall", &"alley"), "open with all three")
	check_eq(SceneFlow.current_area, &"hall", "the hall is current")
	check_eq(SceneFlow.current_entry, &"alley", "arriving through the alley door")
	_reset()


func test_the_alley_and_the_hall_lead_to_each_other() -> void:
	var to_hall := 0
	var to_alley := 0
	for scene: PackedScene in [ALLEY, HALL]:
		var area := scene.instantiate() as AreaScene
		for exit: AreaExit in _exits(area):
			var data := SceneFlow.area_data(exit.area_id)
			check(data != null, "%s: exit to %s has data" % [area.area_id, exit.area_id])
			if data:
				var target := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
				check(target.get_node_or_null("Entries/%s" % exit.entry) is Marker3D,
					"%s: %s has an entry %s" % [area.area_id, exit.area_id, exit.entry])
				target.free()
			if area.area_id == &"alley" and exit.area_id == &"hall":
				to_hall += 1
			if area.area_id == &"hall" and exit.area_id == &"alley":
				to_alley += 1
		area.free()
	check_eq(to_hall, 1, "the alley has one way to the hall")
	check_eq(to_alley, 1, "the hall has one way back")


## Floods the hall from its spawn: everything is reachable, nothing leaks out.
func test_hall_is_walkable_and_closed_in() -> void:
	var hall := HALL.instantiate() as AreaScene
	var blocks := Node3D.new()
	HallBuilder.new(blocks).build()
	var reached := _flood(hall.get_node("PlayerSpawn") as Marker3D, _walls(blocks),
			HallBuilder.HALF_WIDTH + 0.5, HallBuilder.BACK_FACE_Z - 0.8, HallBuilder.FRONT_FACE_Z + 0.5)
	var targets: Array[Node3D] = []
	for spot: Node in hall.get_node(^"NpcSpots").get_children():
		targets.append(spot as Node3D)
	targets.append(hall.get_node(^"Entries/alley") as Node3D)
	for exit: AreaExit in _exits(hall):
		targets.append(exit)
	for target: Node3D in targets:
		check(_near(reached, target.position, 1.2), "%s can be reached" % target.name)
	check(reached.size() > 900, "roomy and walkable (%d cells)" % reached.size())
	check(_near(reached, Vector3(8.0, 0.0, 1.5), 0.6), "the far end is reachable past the table")
	blocks.free()
	hall.free()


## The alley's new east gate: its exit and the entry from the hall are reachable, and it is still closed in.
func test_the_alley_stays_closed_in_with_its_second_gate() -> void:
	var alley := ALLEY.instantiate() as AreaScene
	var blocks := Node3D.new()
	AlleyBuilder.new(blocks).build()
	var reached := _flood(alley.get_node("PlayerSpawn") as Marker3D, _walls(blocks),
			AlleyBuilder.HALF_WIDTH + 0.5, AlleyBuilder.HOUSE_WALL_Z - 0.8, AlleyBuilder.FRONT_WALL_Z + 0.5)
	check(_near(reached, (alley.get_node(^"Entries/hall") as Marker3D).position, 0.3), "the entry from the hall is clear")
	for exit: AreaExit in _exits(alley):
		check(_near(reached, exit.position, 1.2), "%s can be reached" % exit.name)
	blocks.free()
	alley.free()


func test_the_residents_have_data_at_their_markers() -> void:
	var hall := HALL.instantiate() as AreaScene
	var spots := hall.get_node(^"NpcSpots").get_children()
	check_eq(spots.size(), 3, "the rival and two residents")
	for spot: Node in spots:
		var data := SceneFlow.npc_data(spot.name)
		check(data != null, "%s has an NPC file" % spot.name)
		if data:
			check_eq(data.id, StringName(spot.name), "%s is named for its marker" % spot.name)
			check(data.opponent != null, "%s plays pogs" % spot.name)
	hall.free()


func test_rival_6_data() -> void:
	var data := load(RIVAL_PATH) as NpcData
	check(data != null, "rival_6 loads")
	if data == null:
		return
	var rival_3 := load("res://data/npcs/rival_3.tres") as NpcData
	var rival_4 := load("res://data/npcs/rival_4.tres") as NpcData
	var rival_5 := load("res://data/npcs/rival_5.tres") as NpcData
	check(data.is_rival, "is_rival")
	check_eq(data.house_rule, MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "house rule")
	check_eq(data.surface_name, "Tiles", "surface")
	check(data.surface_bonus > 0.0 and data.surface_bonus <= 0.05, "a small surface bonus")
	check_eq(data.opponent.min_stake, 2, "min stake")
	check_eq(data.opponent.max_stake, 4, "max stake")
	check(data.opponent.accuracy_mean > rival_3.opponent.accuracy_mean, "stronger than rival 3")
	check(data.opponent.accuracy_mean > rival_4.opponent.accuracy_mean, "stronger than rival 4")
	check(data.opponent.accuracy_mean > rival_5.opponent.accuracy_mean, "stronger than rival 5")
	check(data.opponent.accuracy_mean < 0.8, "but not a wall")
	check_eq(data.postgame_house_rule, MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "keeps her hardest double-tower rule after the fiesta")
	check(data.postgame_opponent != null, "a post-game opponent")
	if data.postgame_opponent:
		check(data.postgame_opponent.accuracy_mean > data.opponent.accuracy_mean, "sharper after the fiesta")
		check_eq(data.postgame_opponent.min_stake, 3, "post-game min stake in pairs")
		check_eq(data.postgame_opponent.max_stake, 5, "post-game max stake in pairs")
	var dialogue := data.dialogue as DialogueResource
	check(dialogue != null and dialogue.titles.has("start"), "dialogue compiles with a start")
	var source := FileAccess.get_file_as_string("res://dialogue/rival_6.dialogue")
	check(source.contains("do SceneFlow.request_match(\"rival_6\")"), "starts the match")
	check(source.contains("GameState.has_flag(\"beat_rival_6\")"), "reacts to being beaten")
	check(source.contains("plaza"), "tells the player the plaza is open")
	check(source.contains("Kagawad Liza"), "points to who runs the tournament")


func test_the_residents_are_regulars_who_react_to_a_flag() -> void:
	for id: String in RESIDENTS:
		var data := SceneFlow.npc_data(StringName(id))
		check(data != null and not data.is_rival, "%s is a regular NPC" % id)
		if data:
			check_eq(data.house_rule, MatchEnums.HouseRule.NONE, "%s has no house rule" % id)
			var dialogue := data.dialogue as DialogueResource
			check(dialogue != null and dialogue.titles.has("start"), "%s dialogue compiles" % id)
		var source := FileAccess.get_file_as_string("res://dialogue/%s.dialogue" % id)
		check(source.contains("do SceneFlow.request_match(\"%s\")" % id), "%s starts a match" % id)
		check(source.contains("GameState.has_flag("), "%s reacts to a flag" % id)


## A seeded match with the real stake path: 2n pogs a side, the player's order kept on top.
func test_a_match_against_rival_6_keeps_the_chosen_top_and_adds_up() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	GameState.new_game("Luma")
	var pairs := rival.opponent.min_stake
	var staked := MatchRules.stake_size(rival.house_rule, pairs)
	check_eq(staked, pairs * 2, "a double stack stakes twice the pogs")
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
	check_eq(state.house_rule, MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "the match plays the hall's rule")
	check_eq(state.surface_bonus, rival.surface_bonus, "on the baldosa")
	check_eq(state.stack.size(), staked * 2, "both sides' pogs are in the stack")
	check_eq(state.stack.slice(0, staked), mine, "the chosen order sits on top")
	while not state.is_over() and state.slam_count < LOOP_LIMIT:
		rules.resolve_slam(state, OpponentAI.make_attempt(state.opponent, rng), rng)
	check(state.is_over(), "the match ends")
	check_eq(state.player_won.size() + state.opponent_won.size(), staked * 2, "every pog was won by someone")
	GameState.apply_match_result(rival, state)
	check_eq(GameState.bag.size(), before + state.player_won.size(), "bag = before + winnings")
	var player_won := state.player_won.size() > state.opponent_won.size()
	check_eq(GameState.has_flag(&"beat_rival_6"), player_won, "beat_rival_6 matches the result")
	GameState.flags.erase(&"beat_rival_6")
	GameState.new_game("")


## The balance report for the PR (GDD §10: ~70% wins for a practiced player). A practiced player
## with a neutral slammer against rival 6's real numbers, at every stake accepted.
func test_balance_practiced_player_vs_rival_6() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var decided := _balance("rival 6", rival)
	check(decided >= 0.35 and decided <= 0.75, "decided win rate %.3f is a close rival match" % decided)
	var rival_5 := load("res://data/npcs/rival_5.tres") as NpcData
	check(decided <= _balance("rival 5", rival_5) + 0.005, "the last rival is the hardest so far")


## The same for the harder rematch after the fiesta (provisional rule, owner may veto).
func test_balance_practiced_player_vs_rival_6_after_the_fiesta() -> void:
	var story := load(RIVAL_PATH) as NpcData
	var post := story.duplicate() as NpcData
	post.house_rule = post.postgame_house_rule
	post.opponent = post.postgame_opponent
	var decided := _balance("rival 6 post-game", post)
	check(decided >= 0.3 and decided <= 0.75, "decided win rate %.3f is a hard but fair rematch" % decided)
	check(decided < _balance("rival 6", story), "post-game rematch is harder than the story match")


## Plays MATCHES matches at every stake the rival accepts and prints the report; returns the win rate of decided matches.
func _balance(label: String, rival: NpcData) -> float:
	var rules := MatchRules.new(MatchTuning.new())
	var practiced := OpponentTemplate.new()
	practiced.id = &"practiced"
	practiced.accuracy_mean = 0.70
	practiced.accuracy_spread = 0.10
	var all_slams := 0
	var all_wins := 0
	var all_ties := 0
	var all := 0
	for pairs: int in range(rival.opponent.min_stake, rival.opponent.max_stake + 1):
		var staked := MatchRules.stake_size(rival.house_rule, pairs)
		var rng := RandomNumberGenerator.new()
		rng.seed = SEED + pairs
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
				return 0.0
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
		print("  BALANCE  %s, %d pairs (%d a side): median slams %d (min %d, max %d), win %.1f%%, tie %.1f%%" % [
				label, pairs, staked, median, slams[0], slams[-1], 100.0 * wins / MATCHES, 100.0 * ties / MATCHES])
	var mean_slams := float(all_slams) / all
	var decided := float(all_wins) / (all - all_ties)
	print("  BALANCE  %s overall: %.1f slams, win %.1f%% of all, %.1f%% of decided (seed %d)" % [
			label, mean_slams, 100.0 * all_wins / all, 100.0 * decided, SEED])
	check(mean_slams >= 3.0 and mean_slams <= 20.0, "%s: mean slams %.1f is within 3..20" % [label, mean_slams])
	return decided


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
	for flag: StringName in GATE_FLAGS:
		GameState.flags.erase(flag)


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

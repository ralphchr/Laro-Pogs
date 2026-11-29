extends TestCase
## The school yard and rival 3 (feat/school-yard): the area, its gate, its exits, its residents and a
## match under the double-height stack. Tests run synchronously and without a World.

const Ctl := preload("res://scripts/match/match_controller.gd")
const STREET := preload("res://scenes/overworld/street.tscn")
const COURT := preload("res://scenes/areas/court.tscn")
const YARD := preload("res://scenes/areas/school_yard.tscn")
const RIVAL_PATH := "res://data/npcs/rival_3.tres"
const PLAYER_RADIUS := 0.3
const STEP := 0.2
const SEED := 1990
const MATCHES := 500
## Pairs staked in the balance report: the middle of rival 3's 2-4.
const PAIRS := 3
const LOOP_LIMIT := 400


func test_school_yard_scene_has_its_markers() -> void:
	var yard := YARD.instantiate() as AreaScene
	check(yard is SchoolYard, "school_yard.tscn is a SchoolYard")
	check_eq(yard.area_id, &"school_yard", "it names its area")
	check(yard.get_node_or_null("PlayerSpawn") is Marker3D, "PlayerSpawn")
	check(yard.get_node_or_null("Entries/street") is Marker3D, "the entry from the street")
	check(yard.get_node_or_null("Exits") is Node3D, "an Exits node")
	for spot: String in ["rival_3", "yard_kid_1", "yard_kid_2"]:
		check(yard.get_node_or_null("NpcSpots/" + spot) is Marker3D, "NpcSpots/%s" % spot)
	yard.free()


func test_school_yard_is_gated_by_rival_2_and_has_its_own_light() -> void:
	var data := SceneFlow.area_data(&"school_yard")
	check(data != null, "the yard has area data")
	if data == null:
		return
	check_eq(data.id, &"school_yard", "id")
	check_eq(data.gate_flag, &"beat_rival_2", "the yard opens after rival 2")
	check(not data.closed_hint.is_empty(), "the closed gate says what to do")
	check_eq(data.lighting, AreaEnums.Lighting.RAINY_AFTERNOON, "a grey afternoon")
	check(data.lighting != SceneFlow.area_data(&"court").lighting, "not the court's light")
	check(ResourceLoader.exists(data.scene_path), "the scene exists")


func test_travel_refuses_before_rival_2_and_works_after() -> void:
	check(not SceneFlow.travel_to(&"school_yard", &"street"), "the yard is closed at first")
	check_eq(SceneFlow.current_area, &"street", "a refused trip stays put")
	GameState.set_flag(&"beat_rival_2")
	check(SceneFlow.travel_to(&"school_yard", &"street"), "the yard opens after rival 2")
	check_eq(SceneFlow.current_area, &"school_yard", "the yard is current")
	check_eq(SceneFlow.current_entry, &"street", "arriving through the street gate")
	_reset()


func test_every_exit_leads_to_a_real_area_and_entry() -> void:
	var to_yard := 0
	var to_street := 0
	for scene: PackedScene in [STREET, COURT, YARD]:
		var area := scene.instantiate() as AreaScene
		for exit: AreaExit in _exits(area):
			var data := SceneFlow.area_data(exit.area_id)
			check(data != null, "%s: exit to %s has data" % [area.area_id, exit.area_id])
			if data:
				var target := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
				check(target.get_node_or_null("Entries/%s" % exit.entry) is Marker3D,
					"%s: %s has an entry %s" % [area.area_id, exit.area_id, exit.entry])
				target.free()
			if area.area_id == &"street" and exit.area_id == &"school_yard":
				to_yard += 1
			if area.area_id == &"school_yard" and exit.area_id == &"street":
				to_street += 1
		area.free()
	check_eq(to_yard, 1, "the street has one way to the yard")
	check_eq(to_street, 1, "the yard has one way back")


func test_the_yard_exit_is_at_the_west_end_of_the_street() -> void:
	var street := STREET.instantiate() as AreaScene
	var court_x := 0.0
	var yard_x := 0.0
	for exit: AreaExit in _exits(street):
		if exit.area_id == &"court":
			court_x = exit.position.x
		elif exit.area_id == &"school_yard":
			yard_x = exit.position.x
	check(yard_x < -10.0 and court_x > 10.0, "the yard is west, the court is east")
	check_eq(yard_x, -court_x, "the exits mirror each other")
	street.free()


func test_a_closed_exit_does_not_travel() -> void:
	var exit := AreaExit.new()
	exit.area_id = &"school_yard"
	exit.entry = &"street"
	exit.interact()
	check_eq(SceneFlow.current_area, &"street", "still on the street")
	exit.free()
	_reset()


## Floods the yard from its spawn: everything is reachable, nothing leaks out.
func test_school_yard_is_walkable_and_closed_in() -> void:
	var yard := YARD.instantiate() as AreaScene
	var blocks := Node3D.new()
	SchoolYardBuilder.new(blocks).build()
	var walls := _walls(blocks)
	var spawn := yard.get_node("PlayerSpawn") as Marker3D
	var start := Vector2i((Vector2(spawn.position.x, spawn.position.z) / STEP).round())
	check(_walkable(start, walls), "spawn is clear")
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var open: Array[Vector2i] = [start]
	var leaked := false
	var limit := SchoolYardBuilder.HALF_WIDTH + 0.5
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var at := Vector2(next) * STEP
			if absf(at.x) > limit or at.y < StreetBuilder.HOUSE_FRONT_Z - 0.8 or at.y > StreetBuilder.FRONT_LIMIT_Z + 0.5:
				leaked = leaked or _walkable(next, walls)
			elif not reached.has(next) and _walkable(next, walls):
				reached[next] = true
				open.append(next)
	check(not leaked, "the yard is closed in")
	var targets: Array[Node3D] = []
	for spot: Node in yard.get_node(^"NpcSpots").get_children():
		targets.append(spot as Node3D)
	targets.append(yard.get_node(^"Entries/street") as Node3D)
	for exit: AreaExit in _exits(yard):
		targets.append(exit)
	for target: Node3D in targets:
		check(_near(reached, target.position, 1.2), "%s can be reached" % target.name)
	check(reached.size() > 1000, "a roomy yard, not a closet (%d cells)" % reached.size())
	blocks.free()
	yard.free()


func test_the_residents_have_data_at_their_markers() -> void:
	var yard := YARD.instantiate() as AreaScene
	for spot: Node in yard.get_node(^"NpcSpots").get_children():
		var data := SceneFlow.npc_data(spot.name)
		check(data != null, "%s has an NPC file" % spot.name)
		if data:
			check_eq(data.id, StringName(spot.name), "%s is named for its marker" % spot.name)
			check(data.opponent != null, "%s plays pogs" % spot.name)
	yard.free()


func test_rival_3_data() -> void:
	var data := load(RIVAL_PATH) as NpcData
	check(data != null, "rival_3 loads")
	if data == null:
		return
	var rival_1 := load("res://data/npcs/rival_1.tres") as NpcData
	check(data.is_rival, "is_rival")
	check_eq(data.house_rule, MatchEnums.HouseRule.DOUBLE_STACK, "house rule")
	check_eq(data.surface_name, "Lupa", "surface")
	check(data.surface_bonus > 0.0 and data.surface_bonus <= 0.05, "a small surface bonus")
	check_eq(data.opponent.min_stake, 2, "min stake")
	check_eq(data.opponent.max_stake, 4, "max stake")
	check(data.opponent.accuracy_mean > rival_1.opponent.accuracy_mean, "a bit stronger than rival 1")
	check(data.opponent.accuracy_mean < 0.8, "but not a wall")
	check(data.display_name != rival_1.display_name, "not Jun-Jun")
	var dialogue := data.dialogue as DialogueResource
	check(dialogue != null and dialogue.titles.has("start"), "dialogue compiles with a start")
	var source := FileAccess.get_file_as_string("res://dialogue/rival_3.dialogue")
	check(source.contains("do SceneFlow.request_match(\"rival_3\")"), "starts the match")
	check(source.contains("GameState.has_flag(\"beat_rival_3\")"), "reacts to being beaten")
	check(Ctl.pre_match_text(data, 3).contains("4–8 pogs per side"), "the picker says 4–8 pogs per side")


func test_the_yard_kids_have_dialogue_and_a_flag_reaction() -> void:
	for id: String in ["yard_kid_1", "yard_kid_2"]:
		var data := SceneFlow.npc_data(StringName(id))
		check(data != null and not data.is_rival, "%s is a regular NPC" % id)
		var source := FileAccess.get_file_as_string("res://dialogue/%s.dialogue" % id)
		check(source.contains("do SceneFlow.request_match(\"%s\")" % id), "%s starts a match" % id)
		check(source.contains("GameState.has_flag("), "%s reacts to a flag" % id)


## A seeded match with the real stake path: 2n pogs a side, all of them won by someone.
func test_a_match_against_rival_3_finishes_under_double_stack() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	GameState.new_game("Luma")
	var pairs := rival.opponent.min_stake
	var staked := MatchRules.stake_size(rival.house_rule, pairs)
	check_eq(staked, pairs * 2, "double stack stakes twice the pogs")
	check(Ctl.can_stake(GameState.bag.size(), rival.opponent, rival.house_rule), "the starting bag covers it")
	var mine: Array[PogData] = []
	mine.assign(GameState.bag.slice(0, staked))
	for pog: PogData in mine:
		GameState.bag.erase(pog)
	var before := GameState.bag.size()
	var rules := MatchRules.new(MatchTuning.new())
	var state := Ctl.new_state(rival, GameState.equipped_slammer, mine.size())
	state.stack = rules.build_stack(mine, GameState.opponent_stake(rival, mine.size(), rng), rng, state.house_rule)
	check_eq(state.house_rule, MatchEnums.HouseRule.DOUBLE_STACK, "the match plays double stack")
	check_eq(state.surface_bonus, rival.surface_bonus, "on the lupa")
	check_eq(state.stack.size(), staked * 2, "both sides' pogs are in the stack")
	var slams := 0
	while not state.is_over() and slams < LOOP_LIMIT:
		rules.resolve_slam(state, OpponentAI.make_attempt(state.opponent, rng), rng)
		slams += 1
	check(state.is_over(), "the match ends")
	check_eq(state.player_won.size() + state.opponent_won.size(), staked * 2, "every pog was won by someone")
	GameState.apply_match_result(rival, state)
	check_eq(GameState.bag.size(), before + state.player_won.size(), "bag = before + winnings")
	var player_won := state.player_won.size() > state.opponent_won.size()
	check_eq(GameState.has_flag(&"beat_rival_3"), player_won, "beat_rival_3 matches the result")
	GameState.flags.erase(&"beat_rival_3")


## The balance report for the PR (GDD §10: 4-8 slams, ~70% wins). A practiced player with a neutral
## slammer, at the middle stake, against rival 3's real numbers and her lupa.
func test_balance_practiced_player_vs_rival_3() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rules := MatchRules.new(MatchTuning.new())
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var practiced := OpponentTemplate.new()
	practiced.id = &"practiced"
	practiced.accuracy_mean = 0.70
	practiced.accuracy_spread = 0.10
	var staked := MatchRules.stake_size(rival.house_rule, PAIRS)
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
		if state.player_won.size() > state.opponent_won.size():
			wins += 1
		elif state.player_won.size() == state.opponent_won.size():
			ties += 1
	slams.sort()
	@warning_ignore("integer_division")
	var middle := MATCHES / 2
	var median := (slams[middle - 1] + slams[middle]) / 2.0
	var win_rate := float(wins) / MATCHES
	var tie_rate := float(ties) / MATCHES
	print("  BALANCE  %d matches, %d pogs a side, practiced (0.70/0.10, neutral slammer) vs rival 3, seed %d" % [MATCHES, staked, SEED])
	print("  BALANCE  median slams per match: %.1f (min %d, max %d)" % [median, slams[0], slams[-1]])
	print("  BALANCE  player win rate: %.1f%% (ties %.1f%%, losses %.1f%%)" % [
			win_rate * 100.0, tie_rate * 100.0, (1.0 - win_rate - tie_rate) * 100.0])
	check(median >= 3.0 and median <= 20.0, "median slams %.1f is within 3..20" % median)
	check(win_rate >= 0.4 and win_rate <= 0.9, "win rate %.3f is within 0.4..0.9" % win_rate)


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
	GameState.flags.erase(&"area_school_yard")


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

extends TestCase
## Rival 2 on the basketball court, the court's residents and the saved area (feat/rival-2).

const DIALOGUE_DIR := "res://dialogue"
const COURT := preload("res://scenes/areas/court.tscn")
const SEED := 1990
const MATCHES := 400
const LOOP_LIMIT := 200
const RESIDENTS: Array[StringName] = [&"court_kid_1", &"court_kid_2"]


func test_rival_2_rules_the_court() -> void:
	var npc := SceneFlow.npc_data(&"rival_2")
	check(npc != null, "rival_2 loads as NpcData")
	if npc == null:
		return
	check_eq(npc.display_name, "Rina", "name")
	check(npc.is_rival, "is_rival")
	check_eq(npc.house_rule, MatchEnums.HouseRule.MISS_HANDS_STACK, "a missed slam hands over the stack")
	check_eq(npc.surface_name, "Pinturang semento", "surface")
	check(npc.surface_bonus > 0.0 and npc.surface_bonus <= 0.05, "a small surface bonus")
	check(npc.opponent != null, "has an opponent template")
	if npc.opponent == null:
		return
	var jun_jun := SceneFlow.npc_data(&"rival_1").opponent
	check(npc.opponent.accuracy_mean > jun_jun.accuracy_mean, "a little stronger than Jun-Jun")
	check(npc.opponent.min_stake >= 4 and npc.opponent.max_stake <= 8, "stakes within the GDD's 4..8")
	check(npc.opponent.min_stake < npc.opponent.max_stake, "a real stake range")
	check(OpponentAI.accepts_stake(npc.opponent, npc.opponent.min_stake), "accepts the smallest stake")
	check(not OpponentAI.accepts_stake(npc.opponent, npc.opponent.min_stake - 1), "refuses less")
	check(not OpponentAI.accepts_stake(npc.opponent, npc.opponent.max_stake + 1), "refuses more")


func test_court_kids_play_different_templates() -> void:
	var templates: Dictionary[StringName, bool] = {}
	for id: StringName in RESIDENTS:
		var npc := SceneFlow.npc_data(id)
		check(npc != null and npc.opponent != null, "%s plays pogs" % id)
		if npc and npc.opponent:
			check(not npc.is_rival, "%s is a regular NPC" % id)
			check_eq(npc.house_rule, MatchEnums.HouseRule.NONE, "%s has no house rule" % id)
			templates[npc.opponent.id] = true
	check_eq(templates.size(), RESIDENTS.size(), "each court kid plays a different template")


func test_every_court_marker_with_a_name_has_a_resident() -> void:
	var court := COURT.instantiate() as AreaScene
	var markers: Array[StringName] = []
	for spot: Node in court.get_node(^"NpcSpots").get_children():
		markers.append(spot.name)
		check(SceneFlow.npc_data(spot.name) != null, "%s has NPC data" % spot.name)
	for id: StringName in [&"rival_2"] + RESIDENTS:
		check(markers.has(id), "the court has a marker for %s" % id)
	court.free()


func test_every_requested_match_has_an_npc() -> void:
	var pattern := RegEx.create_from_string("request_match\\(\"(\\w+)\"\\)")
	var found := 0
	for file: String in DirAccess.get_files_at(DIALOGUE_DIR):
		if not file.ends_with(".dialogue"):
			continue
		var source := FileAccess.get_file_as_string(DIALOGUE_DIR.path_join(file))
		for hit: RegExMatch in pattern.search_all(source):
			found += 1
			var id := StringName(hit.get_string(1))
			check(SceneFlow.npc_data(id) != null, "%s asks for a match with %s, who has no data" % [file, id])
			check_eq(String(id), file.get_basename(), "%s only asks for its own match" % file)
	check(found >= 6, "found the match requests (%d)" % found)


func test_rival_2_dialogue_follows_the_flags() -> void:
	var source := FileAccess.get_file_as_string(DIALOGUE_DIR + "/rival_2.dialogue")
	check(source.contains("GameState.has_flag(\"beat_rival_2\")"), "rival_2 reacts to beating her")
	check(source.contains("request_match(\"rival_2\")"), "rival_2 starts her match")
	check(source.contains("school") and source.contains("eskinita"), "after the win she points to the school yard and the alley")
	var jun_jun := FileAccess.get_file_as_string(DIALOGUE_DIR + "/rival_1.dialogue")
	check(jun_jun.contains("court"), "Jun-Jun sends the player to the court")
	var reactions := 0
	for id: StringName in RESIDENTS:
		var kid := FileAccess.get_file_as_string("%s/%s.dialogue" % [DIALOGUE_DIR, id])
		if kid.contains("GameState.has_flag(\"beat_rival_"):
			reactions += 1
	check(reactions >= 1, "a court kid reacts to the rivals beaten")


## A seeded match against Rina through MatchRules and GameState: every pog is won by someone,
## and the flag says whether the player came out ahead.
func test_a_match_against_rina_adds_up_and_sets_the_flag() -> void:
	var npc := SceneFlow.npc_data(&"rival_2")
	var rules := MatchRules.new(MatchTuning.new())
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var player := _practiced()
	var wins := 0
	var losses := 0
	for _i: int in 40:
		GameState.new_game("Tester")
		var stake := rng.randi_range(npc.opponent.min_stake, npc.opponent.max_stake)
		var mine: Array[PogData] = GameState.bag.slice(0, stake)
		for pog: PogData in mine:
			GameState.bag.erase(pog)
		var bag_before := GameState.bag.size()
		var state := _new_match(npc, rules, mine, GameState.opponent_stake(npc, stake, rng), rng)
		_play(state, rules, player, npc.opponent, rng)
		check(state.is_over(), "the match ends")
		check_eq(state.player_won.size() + state.opponent_won.size(), 2 * stake, "every staked pog is won by someone")
		GameState.apply_match_result(npc, state)
		var won := state.player_won.size() > state.opponent_won.size()
		check_eq(GameState.has_flag(&"beat_rival_2"), won, "beat_rival_2 matches the result")
		check_eq(GameState.bag.size(), bag_before + state.player_won.size(), "the winnings reached the bag")
		if won:
			wins += 1
		else:
			losses += 1
	check(wins > 0 and losses > 0, "a practiced player both wins and loses (%d/%d)" % [wins, losses])
	GameState.new_game("")


## Prints the numbers behind Rina's stake range and accuracy, and keeps them near the GDD's targets.
func test_balance_against_rina() -> void:
	var npc := SceneFlow.npc_data(&"rival_2")
	var rules := MatchRules.new(MatchTuning.new())
	var player := _practiced()
	var total_slams := 0
	var total_wins := 0
	var total := 0
	for stake: int in range(npc.opponent.min_stake, npc.opponent.max_stake + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = SEED + stake
		var slams: Array[int] = []
		var wins := 0
		for _i: int in MATCHES:
			var state := _new_match(npc, rules, OpponentAI.pick_stake_pogs(player, stake, rng),
					OpponentAI.pick_stake_pogs(npc.opponent, stake, rng), rng)
			_play(state, rules, player, npc.opponent, rng)
			slams.append(state.slam_count)
			if state.player_won.size() > state.opponent_won.size():
				wins += 1
		slams.sort()
		var sum := 0
		for count: int in slams:
			sum += count
		@warning_ignore("integer_division")
		print("  BALANCE  rival_2, stake %d: mean slams %.1f (median %d), practiced win rate %.1f%%" % [
				stake, float(sum) / MATCHES, slams[MATCHES / 2], 100.0 * wins / MATCHES])
		total_slams += sum
		total_wins += wins
		total += MATCHES
	var mean_slams := float(total_slams) / total
	var win_rate := float(total_wins) / total
	print("  BALANCE  rival_2, all stakes: mean slams %.2f, practiced win rate %.1f%%" % [mean_slams, 100.0 * win_rate])
	check(mean_slams >= 3.0 and mean_slams <= 10.0, "mean slams %.2f within 3..10" % mean_slams)
	check(win_rate >= 0.4 and win_rate <= 0.9, "win rate %.3f within 0.4..0.9" % win_rate)


## The same skill the balance test uses for a player who has practiced.
func _practiced() -> OpponentTemplate:
	var player := OpponentTemplate.new()
	player.id = &"practiced"
	player.accuracy_mean = 0.70
	player.accuracy_spread = 0.10
	return player


func _new_match(npc: NpcData, rules: MatchRules, mine: Array[PogData], theirs: Array[PogData],
		rng: RandomNumberGenerator) -> MatchState:
	var state := MatchState.new()
	state.opponent = npc.opponent
	state.player_slammer = SlammerData.new()
	state.stake_per_side = mine.size()
	state.house_rule = npc.house_rule
	state.surface_bonus = npc.surface_bonus
	state.stack = rules.build_stack(mine, theirs, rng, npc.house_rule)
	state.turn = MatchEnums.Side.PLAYER if rng.randf() < 0.5 else MatchEnums.Side.OPPONENT
	return state


func _play(state: MatchState, rules: MatchRules, player: OpponentTemplate, rival: OpponentTemplate,
		rng: RandomNumberGenerator) -> void:
	while not state.is_over() and state.slam_count < LOOP_LIMIT:
		var thrower := player if state.turn == MatchEnums.Side.PLAYER else rival
		rules.resolve_slam(state, OpponentAI.make_attempt(thrower, rng), rng)

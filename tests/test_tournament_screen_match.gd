extends TestCase
## Tournament matches (feat/plaza-finale): staked pogs are never at risk, the bracket advances and
## the queue refuses without a tournament. Tests run synchronously and without a World.

const Ctl := preload("res://scripts/match/match_controller.gd")
const SEED := 1996
const RUNS := 60
const LOOP_LIMIT := 400


## Seeded matches played the way the controller plays them: whoever wins, the bag ends as it began.
func test_staked_pogs_all_come_back() -> void:
	var rng := _rng(SEED)
	var rules := MatchRules.new(MatchTuning.new())
	var npc := Ctl.tournament_npc(SceneFlow.npc_data(&"rival_3"))
	var results: Dictionary[String, int] = {}
	for run: int in RUNS:
		_enter(rng)
		var before := _ids(GameState.bag)
		var n := npc.opponent.min_stake
		var picked: Array[PogData] = []
		picked.assign(GameState.bag.slice(0, n))
		var staked := Ctl.take_stake(GameState.bag, picked)
		check_eq(staked.size(), n, "the whole stake came from the bag")
		check_eq(GameState.bag.size(), before.size() - n, "and left it")
		var state := Ctl.new_state(npc, GameState.equipped_slammer, n)
		state.stack = rules.build_stack(picked, GameState.opponent_stake(npc, n, rng), rng, state.house_rule)
		while not state.is_over() and state.slam_count < LOOP_LIMIT:
			rules.resolve_slam(state, OpponentAI.make_attempt(npc.opponent, rng), rng)
		var mine := state.player_won.size()
		var theirs := state.opponent_won.size()
		var round_before := GameState.tournament.bracket.round_name()
		Ctl.settle_tournament_match(staked, mine, theirs)
		check_eq(_ids(GameState.bag), before, "run %d: no pog gained or lost" % run)
		check(not GameState.has_flag(&"beat_rival_3"), "a tournament win beats nobody's area")
		check(not GameState.npc_pogs.has(&"rival_3"), "the opponent keeps nothing of yours")
		if mine == theirs:
			results["tie"] = 1
			check_eq(GameState.tournament.bracket.round_name(), round_before, "a tie replays the round")
		elif mine > theirs:
			results["won"] = 1
			check_eq(GameState.tournament.bracket.round_name(), "Semifinals", "a win advances")
		else:
			results["lost"] = 1
			check(GameState.tournament == null, "a loss ends the run")
	check_eq(results.size(), 3, "the seeds covered a win, a loss and a tie")


func test_three_won_matches_give_the_prize_once() -> void:
	var rng := _rng(SEED)
	_enter(rng)
	var bag := _ids(GameState.bag)
	var run := GameState.tournament
	var text := ""
	for round_index: int in 3:
		var staked := Ctl.take_stake(GameState.bag, GameState.bag.slice(0, 2))
		var line := Ctl.settle_tournament_match(staked, 3, 1)
		text = Ctl.tournament_result_text("Jun-Jun", 3, 1, line, run)
		check_eq(text.contains("Prize:"), round_index == 2, "the prize is named after the final only")
	check(GameState.has_flag(Tournament.WON_FLAG), "champion")
	check(GameState.tournament == null, "the run is cleared")
	check(text.contains(run.prize_pog().display_name), "the prize pog is named")
	check(text.contains(run.prize_slammer().display_name), "and the slammer")
	check_eq(_ids(GameState.bag), bag, "the bag is as it was")
	GameState.new_game("Luma")


func test_tournament_npc_plays_on_the_plaza_without_a_house_rule() -> void:
	var rival := SceneFlow.npc_data(&"rival_3")
	var entrant := Ctl.tournament_npc(rival)
	check_eq(entrant.id, rival.id, "the same resident")
	check_eq(entrant.opponent, rival.opponent, "playing their own way")
	check_eq(entrant.house_rule, MatchEnums.HouseRule.NONE, "no house rule")
	check_eq(entrant.surface_bonus, 0.0, "no surface bonus")
	check(entrant.surface_name != rival.surface_name, "the plaza's surface")
	check_eq(rival.house_rule, MatchEnums.HouseRule.DOUBLE_STACK, "the rival's own rule is untouched")


func test_a_thin_bag_is_lent_commons_that_are_never_kept() -> void:
	var template := SceneFlow.npc_data(&"rival_3").opponent
	check(Ctl.lent_pogs(template.min_stake, template).is_empty(), "enough pogs, nothing lent")
	var lent := Ctl.lent_pogs(0, template)
	check_eq(lent.size(), template.min_stake, "an empty bag is lent the smallest stake")
	var bag: Array[PogData] = []
	var staked := Ctl.take_stake(bag, lent)
	check(staked.is_empty() and bag.is_empty(), "lent pogs come from nowhere and return to nobody")


func test_no_tournament_queues_no_match() -> void:
	GameState.new_game("Luma")
	SceneFlow.request_tournament_match()
	check_eq(SceneFlow._pending.get_method(), &"_start_tournament_match", "a tournament match is queued")
	check(not SceneFlow.run_pending(), "but there is no tournament to play in")
	check(not SceneFlow.tournament_match, "and no match was started")


## A new game with a rich enough bag, entered into a seeded tournament.
func _enter(rng: RandomNumberGenerator) -> void:
	GameState.new_game("Luma")
	GameState.bag.append_array(PogCatalogue.commons(30))
	var npcs: Array[NpcData] = []
	for id: String in ["rival_1", "rival_2", "rival_3", "kid_1", "kid_2", "yard_kid_1", "yard_kid_2"]:
		npcs.append(SceneFlow.npc_data(id))
	check(GameState.enter_tournament(npcs, rng), "entered")


## The bag as a sorted list of pog ids, so order does not matter.
func _ids(pogs: Array[PogData]) -> Array[String]:
	var ids: Array[String] = []
	for pog: PogData in pogs:
		ids.append(String(pog.id))
	ids.sort()
	return ids


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

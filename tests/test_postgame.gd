extends TestCase
## The harder post-game rematches against rivals 1-5 (GDD §6, feat/postgame).

const Ctl := preload("res://scripts/match/match_controller.gd")
const RIVALS: Array[StringName] = [&"rival_1", &"rival_2", &"rival_3", &"rival_4", &"rival_5"]
const SEED := 1990
const LOOP_LIMIT := 500
const MATCHES := 40


func test_effective_rules_before_and_after_the_tournament() -> void:
	for id: StringName in RIVALS:
		var npc := SceneFlow.npc_data(id)
		check(Ctl.effective_rules(npc, false) == npc, "%s: normal rule and opponent before the flag" % id)
		var harder := Ctl.effective_rules(npc, true)
		check_eq(harder.id, npc.id, "%s: same id, so no new story flag" % id)
		check_eq(harder.house_rule, npc.postgame_house_rule, "%s: post-game rule after the flag" % id)
		check(harder.opponent == npc.postgame_opponent, "%s: post-game opponent after the flag" % id)
		check_eq(harder.surface_bonus, npc.surface_bonus, "%s: same surface" % id)


func test_effective_rules_falls_back_to_the_normal_ones() -> void:
	var npc := NpcData.new()
	npc.house_rule = MatchEnums.HouseRule.TWO_SLAMS
	npc.opponent = OpponentTemplate.new()
	check(Ctl.effective_rules(npc, true) == npc, "nothing post-game: the same npc")
	check(not Ctl.has_rematch(npc), "no rematch without post-game fields")
	npc.postgame_opponent = OpponentTemplate.new()
	var harder := Ctl.effective_rules(npc, true)
	check_eq(harder.house_rule, MatchEnums.HouseRule.TWO_SLAMS, "a NONE post-game rule keeps the normal rule")
	check(harder.opponent == npc.postgame_opponent, "the post-game opponent is used")
	npc.postgame_house_rule = MatchEnums.HouseRule.DOUBLE_STACK
	npc.postgame_opponent = null
	harder = Ctl.effective_rules(npc, true)
	check_eq(harder.house_rule, MatchEnums.HouseRule.DOUBLE_STACK, "the post-game rule is used")
	check(harder.opponent == npc.opponent, "a null post-game opponent keeps the normal one")
	check(npc.house_rule == MatchEnums.HouseRule.TWO_SLAMS, "the original npc is not changed")


func test_rivals_1_to_5_have_a_harder_rule_and_opponent() -> void:
	for id: StringName in RIVALS:
		var npc := SceneFlow.npc_data(id)
		check(npc.postgame_house_rule != MatchEnums.HouseRule.NONE, "%s has a post-game rule" % id)
		check(npc.postgame_house_rule != npc.house_rule, "%s: post-game rule differs from the normal one" % id)
		check(npc.postgame_opponent != null, "%s has a post-game opponent" % id)
		if npc.postgame_opponent == null:
			continue
		check_eq(npc.postgame_opponent.display_name, npc.opponent.display_name, "%s: same name" % id)
		check(npc.postgame_opponent.accuracy_mean > npc.opponent.accuracy_mean, "%s: a little more accurate" % id)
		check(npc.postgame_opponent.min_stake <= npc.postgame_opponent.max_stake, "%s: stake range is sane" % id)


func test_the_rematch_card_names_the_harder_rule() -> void:
	var npc := SceneFlow.npc_data(&"rival_1")
	var text := Ctl.pre_match_text(Ctl.effective_rules(npc, true), 20)
	check(text.contains("two slams per turn, but a miss hands over the stack"), "the harder rule is on the card: %s" % text)
	check(text.contains("4–7 pogs per side"), "the post-game stake range is on the card")


## A seeded post-game match against each rival: it ends, every pog is won by someone, and winning
## sets no flag beyond the one the first win set.
func test_a_seeded_postgame_match_adds_up() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var player := OpponentTemplate.new()
	player.accuracy_mean = 0.70
	player.accuracy_spread = 0.10
	for id: StringName in RIVALS:
		var npc := Ctl.effective_rules(SceneFlow.npc_data(id), true)
		var rng := RandomNumberGenerator.new()
		rng.seed = SEED
		var slams := 0
		var wins := 0
		for _i: int in MATCHES:
			GameState.new_game("Tester")
			var pairs := rng.randi_range(npc.opponent.min_stake, npc.opponent.max_stake)
			var stake := MatchRules.stake_size(npc.house_rule, pairs)
			var state := Ctl.new_state(npc, SlammerData.new(), stake)
			var mine := OpponentAI.pick_stake_pogs(player, stake, rng)
			state.stack = rules.build_stack(mine, GameState.opponent_stake(npc, stake, rng), rng, npc.house_rule)
			state.turn = MatchEnums.Side.PLAYER if rng.randf() < 0.5 else MatchEnums.Side.OPPONENT
			while not state.is_over() and state.slam_count < LOOP_LIMIT:
				var thrower := player if state.turn == MatchEnums.Side.PLAYER else npc.opponent
				rules.resolve_slam(state, OpponentAI.make_attempt(thrower, rng), rng)
			check(state.is_over(), "%s: the match ends" % id)
			check_eq(state.player_won.size() + state.opponent_won.size(), 2 * stake, "%s: every staked pog is won by someone" % id)
			var flags_before := GameState.flags.duplicate()
			GameState.apply_match_result(npc, state)
			if state.player_won.size() > state.opponent_won.size():
				wins += 1
				flags_before[StringName("beat_%s" % id)] = true
			check_eq(GameState.flags, flags_before, "%s: only beat_<id> can be set" % id)
			slams += state.slam_count
		print("  BALANCE  %s postgame: mean slams %.2f, practiced win rate %.1f%%" % [
				id, float(slams) / MATCHES, 100.0 * wins / MATCHES])
		check(wins > 0 and wins < MATCHES, "%s: a practiced player both wins and loses (%d/%d)" % [id, wins, MATCHES])
	GameState.new_game("")


func test_every_rival_dialogue_has_a_postgame_branch_and_still_starts_the_match() -> void:
	for id: StringName in RIVALS:
		var path := "res://dialogue/%s.dialogue" % id
		var source := FileAccess.get_file_as_string(path)
		check(source.contains("GameState.has_flag(\"won_fiesta_tournament\")"), "%s knows about the fiesta" % id)
		check(source.contains("do SceneFlow.request_match(\"%s\")" % id), "%s still starts the match" % id)
		check(source.contains("GameState.has_flag(\"beat_%s\")" % id), "%s keeps the beaten branch" % id)
		var result := DMCompiler.compile_string(source, path)
		check_eq(result.errors.size(), 0, "%s compile errors" % id)
		check(load(path) is DialogueResource, "%s loads" % id)

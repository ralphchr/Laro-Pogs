extends TestCase
## Tests for the story match: the pure decisions in MatchController, and a whole match without nodes.

const Ctl := preload("res://scripts/match/match_controller.gd")
const SEED := 4321
const MAX_SLAMS := 500
const RIVAL_PATH := "res://data/npcs/rival_1.tres"
const _SAFETY_LINE := "Your bag is empty. An older kid hands you 5 common pogs."


func test_can_stake_boundaries() -> void:
	var template := (load(RIVAL_PATH) as NpcData).opponent  # stakes 3-5
	check(not Ctl.can_stake(0, template), "empty bag")
	check(not Ctl.can_stake(template.min_stake - 1, template), "one short of min_stake")
	check(Ctl.can_stake(template.min_stake, template), "exactly min_stake")
	check(Ctl.can_stake(template.min_stake + 10, template), "plenty")


func test_pre_match_text_warns_only_when_the_bag_is_too_small() -> void:
	var npc := load(RIVAL_PATH) as NpcData
	var short := Ctl.pre_match_text(npc, 1)
	check(short.contains("You need at least 3 pogs in your bag."), "short bag is told how many")
	check(short.contains("Concrete · House rule: two slams per turn"), "surface and house rule shown")
	check(short.contains("3–5"), "stake range shown")
	check(not Ctl.pre_match_text(npc, 3).contains("You need at least"), "enough pogs, no warning")


func test_every_house_rule_has_text() -> void:
	var worded: Dictionary = {}
	for rule: MatchEnums.HouseRule in MatchEnums.HouseRule.values():
		var npc := NpcData.new()
		npc.opponent = OpponentTemplate.new()
		npc.house_rule = rule
		var text := Ctl.rules_text(npc)
		check(text.begins_with("%s · House rule: " % npc.surface_name), "rule %d: text has the rule line" % rule)
		check(not text.ends_with(": "), "rule %d: the rule is worded" % rule)
		worded[text] = true
	check_eq(worded.size(), MatchEnums.HouseRule.size(), "every rule reads differently")


func test_double_stack_doubles_the_stake_numbers_in_the_text_and_the_check() -> void:
	var npc := NpcData.new()
	npc.display_name = "Bong"
	npc.opponent = OpponentTemplate.new()  # stakes 2-5
	npc.house_rule = MatchEnums.HouseRule.DOUBLE_STACK
	var double := MatchEnums.HouseRule.DOUBLE_STACK
	check(not Ctl.can_stake(3, npc.opponent, double), "3 pogs is one short of 2 pairs")
	check(Ctl.can_stake(4, npc.opponent, double), "2 pairs is enough")
	check(Ctl.can_stake(3, npc.opponent), "the same bag is enough without the rule")
	var short := Ctl.pre_match_text(npc, 3)
	check(short.contains("4–10 pogs per side"), "doubled stake range shown")
	check(short.contains("You need at least 4 pogs in your bag."), "doubled minimum shown")
	check(not Ctl.pre_match_text(npc, 4).contains("You need at least"), "enough pogs, no warning")
	npc.house_rule = MatchEnums.HouseRule.CHOOSE_TOP
	check(Ctl.pre_match_text(npc, 2).contains("2–5 pogs per side"), "other rules keep the range")


func test_result_text_win_loss_tie() -> void:
	var win := Ctl.result_text("Jun-Jun", 5, 3, 4, "", "Bagito", "Bagito")
	check(win.begins_with("You win!"), "win verdict")
	check(win.contains("You 5 – 3 Jun-Jun"), "win score")
	check(win.contains("(net +1)"), "win net gain")
	var loss := Ctl.result_text("Jun-Jun", 1, 7, 4, "", "Bagito", "Bagito")
	check(loss.begins_with("You lose."), "loss verdict")
	check(loss.contains("(net -3)"), "loss net")
	var tie := Ctl.result_text("Jun-Jun", 4, 4, 4, "", "Bagito", "Bagito")
	check(tie.begins_with("It's a tie!"), "tie verdict")
	check(tie.contains("(net +0)"), "tie net")


func test_result_text_adds_the_safety_net_line_and_title_change_only_when_present() -> void:
	var plain := Ctl.result_text("Jun-Jun", 5, 3, 4, "", "Bagito", "Bagito")
	check(plain.find("\n") == -1, "nothing extra when there is no line and no new title")
	var line := Ctl.result_text("Jun-Jun", 0, 4, 4, _SAFETY_LINE, "Bagito", "Bagito")
	check(line.contains("\n" + _SAFETY_LINE), "safety-net line on its own line")
	check(not line.contains("New title"), "no title change")
	var title := Ctl.result_text("Jun-Jun", 6, 2, 4, "", "Bagito", "Kampeon")
	check(title.ends_with("\nNew title: Kampeon!"), "title change")


func test_stand_in_npc_and_new_state_follow_the_npc() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var stand_in := Ctl.stand_in_npc(rival.opponent)
	check_eq(stand_in.opponent, rival.opponent, "stand-in plays like the template")
	check_eq(stand_in.display_name, rival.opponent.display_name, "stand-in name")
	check_eq(stand_in.house_rule, MatchEnums.HouseRule.NONE, "stand-in has no house rule")
	check(not stand_in.is_rival, "stand-in is not a rival")
	GameState.new_game("Luma")
	var state := Ctl.new_state(rival, GameState.equipped_slammer, 3)
	check_eq(state.house_rule, MatchEnums.HouseRule.TWO_SLAMS, "house rule from the npc")
	check_eq(state.surface_bonus, rival.surface_bonus, "surface bonus from the npc")
	check_eq(state.stake_per_side, 3, "stake")
	check(state.player_slammer == GameState.equipped_slammer, "slammer is the equipped one")


func test_match_scene_instantiates() -> void:
	var scene := load("res://scenes/match/match.tscn") as PackedScene
	check(scene != null, "scene loads")
	if scene == null:
		return
	var root := scene.instantiate()
	check(root != null, "scene instantiates")
	if root != null:
		root.free()


func test_a_whole_story_match_adds_up_in_game_state() -> void:
	var rival := load(RIVAL_PATH) as NpcData
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	GameState.new_game("Luma")
	var before := GameState.bag.size()
	var n := rival.opponent.min_stake
	var mine: Array[PogData] = []
	mine.assign(GameState.bag.slice(0, n))
	for pog: PogData in mine:
		GameState.bag.erase(pog)
	var rules := MatchRules.new(MatchTuning.new())
	var state := Ctl.new_state(rival, GameState.equipped_slammer, n)
	state.stack = rules.build_stack(mine, GameState.opponent_stake(rival, n, rng), rng)
	check_eq(state.stack.size(), n * 2, "stack holds both stakes")
	var slams := 0
	while not state.is_over() and slams < MAX_SLAMS:
		var attempt := OpponentAI.make_attempt(state.opponent, rng)
		rules.resolve_slam(state, attempt, rng)
		slams += 1
	check(state.is_over(), "match ends")
	check_eq(state.player_won.size() + state.opponent_won.size(), n * 2, "every pog was won by someone")
	GameState.apply_match_result(rival, state)
	check_eq(GameState.bag.size(), before - n + state.player_won.size(), "bag = before - stake + winnings")
	var player_won := state.player_won.size() > state.opponent_won.size()
	check_eq(GameState.has_flag(&"beat_rival_1"), player_won, "beat_rival_1 matches the result")

extends TestCase
## Regressions and flow invariants from Phase 5 B2 tournament, ending and post-game QA.

const TOURNAMENT_SCENE := preload("res://scenes/screens/tournament_screen.tscn")
const ENDING_SCENE := preload("res://scenes/ending/ending.tscn")
const SEED := 1996


func test_tournament_screen_progresses_through_semifinals_finals_and_champion() -> void:
	GameState.new_game("Kiko")
	for rival: int in range(1, 7):
		GameState.set_flag(StringName("beat_rival_%d" % rival))
	GameState.bag.append_array(PogCatalogue.commons(10))
	SceneFlow.last_tournament = null

	var screen := _spawn_tournament()
	screen.rng.seed = SEED
	screen.open()
	var enter := screen.get_node("%Enter") as Button
	var play := screen.get_node("%Play") as Button
	var status := screen.get_node("%Status") as Label
	check(enter.visible and not enter.disabled, "pre-entry Enter is enabled")
	check(not play.visible, "pre-entry Play is hidden")

	enter.pressed.emit()
	var run := GameState.tournament
	check(run != null, "entered tournament")
	check(not enter.visible and play.visible and not play.disabled, "post-entry offers Play")
	check(status.text.contains("Quarterfinals:"), "shows Quarterfinals matchup")

	SceneFlow.last_tournament = run
	GameState.apply_tournament_result(true)
	screen.open()
	check(status.text.contains("Semifinals:"), "shows Semifinals matchup")
	check_eq(_labels_text(screen.get_node("%Rounds")).count("Kiko (you)"), 2, "player shown in QF and SF")

	GameState.apply_tournament_result(true)
	screen.open()
	check(status.text.contains("Finals:"), "shows Finals matchup")
	check_eq(_labels_text(screen.get_node("%Rounds")).count("Kiko (you)"), 3, "player shown in QF, SF and F")

	GameState.apply_tournament_result(true)
	screen.open()
	check(GameState.has_flag(Tournament.WON_FLAG), "won_fiesta_tournament set")
	check(Ending.is_due(), "ending becomes due on tournament win")
	check(status.text.contains("Champion! Your prize:"), "champion status names prize")
	check(enter.disabled and not play.visible, "champion cannot re-enter")
	check_eq(_labels_text(screen.get_node("%Rounds")).count("Kiko (you)"), 4, "player shown in Champion column")

	# Simulates post-Continue reload where SceneFlow.last_tournament is null.
	SceneFlow.last_tournament = null
	screen.open()
	check(status.text.contains("Champion! Your prize:"), "champion status persists without last_tournament")
	check(enter.disabled, "Enter stays disabled after reload")

	screen.free()
	SceneFlow.last_tournament = null
	GameState.new_game("Luma")


func test_tournament_screen_knocked_out_allows_reentry_when_affordable() -> void:
	GameState.new_game("Luma")
	var opponents := TournamentScreen.pick_opponents(TournamentScreen.residents(), _rng(SEED))
	check(GameState.enter_tournament(opponents, _rng(SEED)), "entered")
	SceneFlow.last_tournament = GameState.tournament
	GameState.apply_tournament_result(false)
	var screen := _spawn_tournament()
	screen.open()
	var enter := screen.get_node("%Enter") as Button
	var status := screen.get_node("%Status") as Label
	check(status.text.contains("Knocked out in the Quarterfinals."), "knocked-out status shown")
	check(enter.visible and not enter.disabled, "re-entry enabled when bag covers fee")
	GameState.bag.clear()
	screen.open()
	check(enter.disabled, "re-entry disabled when bag cannot cover fee")
	check(status.text.contains("need more pogs"), "explains why re-entry is disabled")
	screen.free()
	SceneFlow.last_tournament = null
	GameState.new_game("Luma")


func test_ending_beats_buttons_and_one_shot_playback() -> void:
	GameState.new_game("Kiko")
	for rival: int in range(1, 7):
		GameState.set_flag(StringName("beat_rival_%d" % rival))
	check(not Ending.is_due(), "not due before tournament win")
	GameState.set_flag(Tournament.WON_FLAG)
	check(Ending.is_due(), "due after tournament win")

	var ending := _spawn_ending()
	var next := ending.get_node("%Next") as Button
	var skip := ending.get_node("%Skip") as Button
	var finished_count: Array[int] = [0]
	ending.finished.connect(func() -> void: finished_count[0] += 1)
	for beat: int in 3:
		check_eq(next.text, "Next", "beat %d button says Next" % beat)
		check(skip.visible, "Skip stays visible on beat %d" % beat)
		next.pressed.emit()
	check_eq(next.text, "Back to the plaza", "beat 3 button says Back to the plaza")
	next.pressed.emit()
	check_eq(finished_count[0], 1, "Back to the plaza finishes ending once")
	check(GameState.has_flag(Ending.PLAYED_FLAG), "sets played flag")
	check(not Ending.is_due(), "never replays once played")
	ending.free()
	GameState.new_game("Luma")


func test_plaza_host_dialogue_covers_initial_mid_run_and_champion_states() -> void:
	var path := "res://dialogue/plaza_host.dialogue"
	var source := FileAccess.get_file_as_string(path)
	check(source.contains("GameState.has_flag(\"won_fiesta_tournament\")"), "has champion branch")
	check(source.contains("GameState.tournament != null"), "has mid-tournament branch")
	check(source.contains("do SceneFlow.open_screen(\"tournament\")"), "opens tournament screen")
	var compiled := DMCompiler.compile_string(source, path)
	check_eq(compiled.errors.size(), 0, "plaza_host.dialogue compiles cleanly")
	check(load(path) is DialogueResource, "plaza_host.dialogue loads")


func test_rival_6_postgame_rematch_rules_and_dialogue() -> void:
	var Ctl := preload("res://scripts/match/match_controller.gd")
	var rival_6 := SceneFlow.npc_data(&"rival_6")
	check(rival_6 != null, "rival_6 exists")
	if rival_6 == null:
		return
	check(Ctl.has_rematch(rival_6), "rival_6 has post-game rematch")
	var harder := Ctl.effective_rules(rival_6, true)
	check_eq(harder.house_rule, MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "rival_6 keeps DOUBLE_CHOOSE_TOP")
	check(harder.opponent == rival_6.postgame_opponent, "rival_6 uses post-game opponent")
	check(harder.opponent.accuracy_mean > rival_6.opponent.accuracy_mean, "post-game opponent is sharper")
	var path := "res://dialogue/rival_6.dialogue"
	var source := FileAccess.get_file_as_string(path)
	check(source.contains("GameState.has_flag(\"won_fiesta_tournament\")"), "rival_6 dialogue has champion rematch branch")
	check(source.contains("do SceneFlow.request_match(\"rival_6\")"), "rival_6 dialogue requests match")
	var compiled := DMCompiler.compile_string(source, path)
	check_eq(compiled.errors.size(), 0, "rival_6.dialogue compiles cleanly")


func test_postgame_rematch_cards_show_harder_rules_for_all_six_rivals() -> void:
	const EXPECTED_POSTGAME: Array[Array] = [
		[&"rival_1", MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS, "two slams per turn, but a miss hands over the stack", "5–7 pogs per side"],
		[&"rival_2", MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS, "two slams per turn, but a miss hands over the stack", "5–8 pogs per side"],
		[&"rival_3", MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "double stack, and you choose the top", "4–8 pogs per side"],
		[&"rival_4", MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "double stack, and you choose the top", "6–10 pogs per side"],
		[&"rival_5", MatchEnums.HouseRule.DOUBLE_STACK, "double stack, twice the pogs each", "4–8 pogs per side"],
		[&"rival_6", MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "double stack, and you choose the top", "6–10 pogs per side"],
	]
	var Ctl := preload("res://scripts/match/match_controller.gd")
	GameState.new_game("Kiko")
	GameState.bag.append_array(PogCatalogue.commons(20))
	for rival: int in range(1, 7):
		GameState.set_flag(StringName("beat_rival_%d" % rival))
	GameState.set_flag(Tournament.WON_FLAG)
	for row: Array in EXPECTED_POSTGAME:
		var npc_id: StringName = row[0]
		var expected_rule: MatchEnums.HouseRule = row[1]
		var expected_phrase: String = row[2]
		var expected_stake: String = row[3]
		var base_npc := SceneFlow.npc_data(npc_id)
		var harder := Ctl.effective_rules(base_npc, true)
		check_eq(harder.house_rule, expected_rule, "%s post-game house rule" % npc_id)
		SceneFlow.current_npc = base_npc
		SceneFlow.tournament_match = false
		var root := (load("res://scenes/match/match.tscn") as PackedScene).instantiate()
		root.notification(Node.NOTIFICATION_READY)
		var card := (root.get_node("UI/Menu/Panel/Box/Title") as Label).text
		check(card.contains("Harder rematch (you won the fiesta)"), "%s card marks harder rematch" % npc_id)
		check(card.contains(expected_phrase), "%s card shows post-game rule: %s" % [npc_id, card])
		check(card.contains(expected_stake), "%s card shows post-game stake range: %s" % [npc_id, card])
		SceneFlow.current_npc = null
		root.free()
	GameState.new_game("Luma")


func _spawn_tournament() -> TournamentScreen:
	var screen := TOURNAMENT_SCENE.instantiate() as TournamentScreen
	screen.notification(Node.NOTIFICATION_READY)
	return screen


func _spawn_ending() -> Ending:
	var ending := ENDING_SCENE.instantiate() as Ending
	ending.notification(Node.NOTIFICATION_READY)
	return ending


func _labels_text(node: Node) -> String:
	var out := ""
	for child: Node in node.find_children("*", "Label", true, false):
		out += (child as Label).text + "\n"
	return out


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

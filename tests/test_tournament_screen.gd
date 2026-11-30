extends TestCase
## The tournament board (feat/plaza-finale): who it picks, what it shows and which buttons work.

const SCENE := preload("res://scenes/screens/tournament_screen.tscn")
const SEED := 1996


func test_picks_seven_different_pog_players_with_every_rival() -> void:
	var everyone := TournamentScreen.residents()
	var picked := TournamentScreen.pick_opponents(everyone, _rng(SEED))
	check_eq(picked.size(), Bracket.FIELD_SIZE - 1, "seven opponents")
	var ids: Dictionary[StringName, bool] = {}
	for npc: NpcData in picked:
		check(npc.opponent != null, "%s plays pogs" % npc.id)
		ids[npc.id] = true
	check_eq(ids.size(), picked.size(), "all different")
	for npc: NpcData in everyone:
		if npc.is_rival:
			check(ids.has(npc.id), "rival %s is in" % npc.id)
	check(Bracket.make(picked, _rng(SEED)) != null, "the bracket accepts them")


func test_the_pick_follows_the_seed() -> void:
	var everyone := TournamentScreen.residents()
	check_eq(TournamentScreen.pick_opponents(everyone, _rng(SEED)),
			TournamentScreen.pick_opponents(everyone, _rng(SEED)), "same seed, same field")
	var fields: Dictionary[String, bool] = {}
	for seed_value: int in 30:
		var ids: Array[String] = []
		for npc: NpcData in TournamentScreen.pick_opponents(everyone, _rng(seed_value)):
			ids.append(String(npc.id))
		ids.sort()
		fields[str(ids)] = true
	check(fields.size() > 1, "other seeds invite other residents")


func test_too_few_players_pick_nobody() -> void:
	var few: Array[NpcData] = []
	for id: String in ["rival_1", "kid_1", "kid_2", "plaza_host"]:
		few.append(SceneFlow.npc_data(id))
	check(TournamentScreen.pick_opponents(few, _rng(SEED)).is_empty(), "no half-filled bracket")


func test_enter_is_disabled_when_the_player_cannot_enter() -> void:
	GameState.new_game("Luma")
	GameState.bag.clear()
	var screen := _spawn()
	screen.open()
	check(not GameState.can_enter_tournament(), "an empty bag cannot pay")
	check((screen.get_node("%Enter") as Button).disabled, "Enter is disabled")
	check((screen.get_node("%Status") as Label).text.contains("need more pogs"), "and says why")
	check(not (screen.get_node("%Play") as Button).visible, "no match to play")
	GameState.set_flag(Tournament.WON_FLAG)
	check((screen.get_node("%Enter") as Button).disabled, "a champion cannot enter again")
	check((screen.get_node("%Status") as Label).text.contains(Tournament.new().prize_pog().display_name),
			"and sees the prize")
	screen.free()
	GameState.new_game("Luma")


func test_entering_pays_draws_and_offers_the_match() -> void:
	GameState.new_game("Luma")
	SceneFlow.last_tournament = null
	var screen := _spawn()
	screen.rng.seed = SEED
	screen.open()
	check_eq(screen.get_node("%Rounds").get_child_count(), 4, "three rounds and the champion")
	var enter := screen.get_node("%Enter") as Button
	check(not enter.disabled, "a new game's bag can pay")
	var value := GameState.bag_value()
	enter.pressed.emit()
	check(GameState.tournament != null, "entered")
	check(GameState.bag_value() <= value - Tournament.ENTRY_FEE, "the fee is paid")
	check(not enter.visible, "Enter goes away")
	var play := screen.get_node("%Play") as Button
	check(play.visible and not play.disabled, "Play next match is offered")
	var board := _text_of(screen.get_node("%Rounds"))
	check(board.contains("Quarterfinals") and board.contains("Finals"), "round names")
	check(board.contains("Luma (you)"), "the player is on the board")
	var opponent := SceneFlow.npc_data(GameState.tournament.opponent_for_player())
	check((screen.get_node("%Status") as Label).text.contains(opponent.display_name), "the opponent is named")
	var count: Array[int] = [0]
	screen.closed.connect(func() -> void: count[0] += 1)
	play.pressed.emit()
	check_eq(count[0], 1, "playing closes the board")
	check_eq(SceneFlow._pending.get_method(), &"_start_tournament_match", "and queues the match")
	SceneFlow._pending = Callable()
	screen.free()
	GameState.new_game("Luma")


func test_a_lost_run_stays_on_the_board() -> void:
	GameState.new_game("Luma")
	check(GameState.enter_tournament(TournamentScreen.pick_opponents(TournamentScreen.residents(), _rng(SEED)),
			_rng(SEED)), "entered")
	SceneFlow.last_tournament = GameState.tournament
	GameState.apply_tournament_result(false)
	var screen := _spawn()
	screen.open()
	check((screen.get_node("%Status") as Label).text.contains("Knocked out in the Quarterfinals"), "the result")
	check(_text_of(screen.get_node("%Rounds")).contains("Luma (you)"), "the old bracket")
	screen.free()
	SceneFlow.last_tournament = null
	GameState.new_game("Luma")


func test_the_world_knows_the_screen() -> void:
	check(World.SCREENS.has(&"tournament"), "the host can open it")


func test_action_buttons_share_a_row_and_fit_the_viewport() -> void:
	GameState.new_game("Bartolome Jr")
	SceneFlow.last_tournament = null
	var screen := _spawn()
	screen.open()
	var enter := screen.get_node("%Enter") as Button
	var play := screen.get_node("%Play") as Button
	var close := screen.get_node("%Close") as Button
	check(enter.get_parent() is HBoxContainer, "action buttons sit side by side")
	check_eq(play.get_parent(), enter.get_parent(), "Play shares the button row")
	check_eq(close.get_parent(), enter.get_parent(), "Close shares the button row")
	var margin := screen.get_node("Margin") as MarginContainer
	check(margin.get_combined_minimum_size().y <= 720.0,
			"before-entry board fits vertically in 720p (was %.1f)" % margin.get_combined_minimum_size().y)
	screen.free()
	GameState.new_game("Luma")


## The screen with its nodes ready, outside a running scene tree.
func _spawn() -> TournamentScreen:
	var screen := SCENE.instantiate() as TournamentScreen
	screen.notification(Node.NOTIFICATION_READY)
	return screen


func _text_of(node: Node) -> String:
	var text := ""
	for label: Node in node.find_children("*", "Label", true, false):
		text += (label as Label).text + "\n"
	return text


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

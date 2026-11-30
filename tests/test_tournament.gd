extends TestCase
## Tests for the fiesta tournament: the bracket, the entry fee, no-risk matches, prizes and the save (GDD §6).

const SEED := 4321
const TEMP_SAVE := "user://test_tournament_save.json"
const RUNS := 400


# --- Bracket ---

func test_bracket_draws_eight_players_into_three_rounds() -> void:
	var bracket := Bracket.make(_npcs(), _rng(SEED))
	check_eq(bracket.round_count(), 3, "three rounds")
	check_eq(bracket.round_name(), "Quarterfinals", "starts in the quarterfinals")
	var draw := bracket.entrants(0)
	check_eq(draw.size(), 8, "eight slots")
	check(draw.has(Bracket.PLAYER_ID), "the player is in")
	for npc: NpcData in _npcs():
		check(draw.has(npc.id), "%s is in" % npc.id)
	var opponent := bracket.opponent_for_player()
	check(opponent != &"" and opponent != Bracket.PLAYER_ID, "the player has an opponent")
	check_eq(draw.find(opponent) ^ 1, draw.find(Bracket.PLAYER_ID), "paired side by side")
	check(not bracket.is_over(), "not over")


func test_same_seed_gives_the_same_bracket() -> void:
	var first := Bracket.make(_npcs(), _rng(SEED))
	var second := Bracket.make(_npcs(), _rng(SEED))
	check_eq(first.entrants(0), second.entrants(0), "same draw")
	first.report_player_result(true, _rng(SEED))
	second.report_player_result(true, _rng(SEED))
	check_eq(first.to_dict(), second.to_dict(), "same results")
	var draws: Dictionary = {}
	for seed_value: int in 20:
		draws[Bracket.make(_npcs(), _rng(seed_value)).entrants(0)] = true
	check(draws.size() > 1, "other seeds draw other brackets")


func test_player_wins_the_tournament_with_three_wins() -> void:
	var bracket := Bracket.make(_npcs(), _rng(SEED))
	var rng := _rng(SEED)
	var names: Array[String] = []
	for round_index: int in 3:
		check(not bracket.is_over(), "round %d is not over" % round_index)
		names.append(bracket.round_name())
		bracket.report_player_result(true, rng)
		check_eq(bracket.rounds_won(), round_index + 1, "wins counted")
	check_eq(names, ["Quarterfinals", "Semifinals", "Finals"] as Array[String], "round names")
	check(bracket.is_over() and bracket.player_won_tournament(), "the player won it")
	check_eq(bracket.opponent_for_player(), &"", "nobody left to play")
	check_eq(bracket.entrants(1).size(), 4, "four in the semifinals")
	check_eq(bracket.entrants(2).size(), 2, "two in the finals")
	check_eq(bracket.entrants(3), [Bracket.PLAYER_ID] as Array[StringName], "the player is the champion")
	bracket.report_player_result(false, rng)
	check(bracket.player_won_tournament(), "results after the end are ignored")


func test_first_loss_ends_the_run() -> void:
	for lost_round: int in 3:
		var bracket := Bracket.make(_npcs(), _rng(SEED))
		var rng := _rng(SEED)
		for _i: int in lost_round:
			bracket.report_player_result(true, rng)
		var played := bracket.round_name()
		bracket.report_player_result(false, rng)
		check(bracket.is_over(), "over after a loss in round %d" % lost_round)
		check(not bracket.player_won_tournament(), "not won")
		check_eq(bracket.round_name(), played, "still names the round the player went out in")
		check_eq(bracket.opponent_for_player(), &"", "no next opponent")
		bracket.report_player_result(true, rng)
		check(bracket.is_over() and not bracket.player_won_tournament(), "a later win changes nothing")


func test_stronger_npcs_win_their_matches_more_often() -> void:
	check(Bracket.win_chance(0.9, 0.2) > 0.5, "stronger is favoured")
	check(Bracket.win_chance(0.2, 0.9) < 0.5, "weaker is not")
	check(is_equal_approx(Bracket.win_chance(0.4, 0.4), 0.5), "equal is a coin flip")
	var npcs: Array[NpcData] = []
	for i: int in 7:
		npcs.append(_npc(StringName("npc_%d" % i), 0.9 if i == 0 else 0.2))
	var played := {&"npc_0": 0, &"npc_1": 0}
	var won := {&"npc_0": 0, &"npc_1": 0}
	for seed_value: int in RUNS:
		var bracket := Bracket.make(npcs, _rng(seed_value))
		var against_player := bracket.opponent_for_player()
		bracket.report_player_result(true, _rng(seed_value))
		for id: StringName in played:
			if id != against_player:
				played[id] += 1
				won[id] += 1 if bracket.entrants(1).has(id) else 0
	var strong_rate: float = float(won[&"npc_0"]) / played[&"npc_0"]
	var weak_rate: float = float(won[&"npc_1"]) / played[&"npc_1"]
	check(strong_rate > weak_rate + 0.15, "strong %.2f vs weak %.2f" % [strong_rate, weak_rate])


func test_bracket_needs_seven_different_npcs_that_play_pogs() -> void:
	var six := _npcs()
	six.pop_back()
	check(Bracket.make(six, _rng(SEED)) == null, "six is too few")
	var twin := _npcs()
	twin[6] = twin[5]
	check(Bracket.make(twin, _rng(SEED)) == null, "the same NPC twice")
	var mute := _npcs()
	mute[3].opponent = null
	check(Bracket.make(mute, _rng(SEED)) == null, "an NPC who doesn't play pogs")


# --- Tournament and its place in GameState ---

func test_entry_fee_is_taken_from_the_bag_lowest_rarity_first() -> void:
	check_eq(Tournament.ENTRY_FEE, 10, "entry fee is 10 commons")
	var bag: Array[PogData] = _pogs(5, PogData.Rarity.COMMON)
	bag.append_array(_pogs(2, PogData.Rarity.UNCOMMON))
	bag.append_array(_pogs(1, PogData.Rarity.RARE))
	var tournament := Tournament.new()
	check(Tournament.can_enter(bag), "affordable")
	check(tournament.enter(bag, _npcs(), _rng(SEED)), "enters")
	# 5 commons + 2 uncommons = 11 >= the fee of 10; the rare is never needed.
	check_eq(bag.size(), 1, "only the rare is left")
	check_eq(bag[0].rarity, PogData.Rarity.RARE, "the rare stayed")
	check(not tournament.enter(bag, _npcs(), _rng(SEED)), "a started tournament can't be entered again")


func test_entry_is_refused_with_too_few_pogs() -> void:
	var bag: Array[PogData] = _pogs(Tournament.ENTRY_FEE - 1, PogData.Rarity.COMMON)
	var tournament := Tournament.new()
	check(not Tournament.can_enter(bag), "too poor")
	check(not tournament.enter(bag, _npcs(), _rng(SEED)), "refused")
	check_eq(bag.size(), Tournament.ENTRY_FEE - 1, "bag untouched")
	check(tournament.bracket == null, "no bracket")
	var rich: Array[PogData] = _pogs(Tournament.ENTRY_FEE, PogData.Rarity.COMMON)
	var six := _npcs()
	six.pop_back()
	check(not tournament.enter(rich, six, _rng(SEED)), "refused with the wrong NPCs")
	check_eq(rich.size(), Tournament.ENTRY_FEE, "and not charged for it")


func test_game_state_entry_pays_and_never_leaves_an_empty_bag() -> void:
	GameState.new_game("Nene")
	check(GameState.can_enter_tournament(), "a new game's bag can pay")
	check(GameState.enter_tournament(_npcs(), _rng(SEED)), "enters")
	check(GameState.tournament != null, "in a tournament")
	# A new game starts with 10 commons, 3 uncommons, 1 rare: paying 10 takes only the commons.
	check_eq(GameState.bag.size(), 4, "uncommons and rare stay in the bag")
	check(not GameState.can_enter_tournament(), "can't enter while in one")
	check(not GameState.enter_tournament(_npcs(), _rng(SEED)), "and doesn't pay twice")
	check_eq(GameState.bag.size(), 4, "nothing taken")
	GameState.new_game("Nene")
	check(GameState.tournament == null, "a new game forgets the tournament")
	# Paying with a bag that exactly covers the fee empties it, so the safety net refills.
	GameState.bag = _pogs(Tournament.ENTRY_FEE, PogData.Rarity.COMMON)
	check(GameState.enter_tournament(_npcs(), _rng(SEED)), "enters on exact fee")
	check_eq(GameState.bag.size(), 5, "safety net refills an emptied bag")
	GameState.new_game("Nene")
	GameState.bag.clear()
	check(not GameState.enter_tournament(_npcs(), _rng(SEED)), "refused when poor")
	GameState.new_game("")


func test_tournament_matches_do_not_touch_the_bag() -> void:
	GameState.new_game("Nene")
	GameState.enter_tournament(_npcs(), _rng(SEED))
	check(not GameState.tournament.stake_at_risk(), "no stake at risk")
	var bag_before := _describe(GameState.bag)
	var album_before := _describe(GameState.album)
	var line := GameState.apply_tournament_result(true)
	check(not line.is_empty(), "a line for the result screen")
	check_eq(_describe(GameState.bag), bag_before, "bag after a win")
	check_eq(GameState.tournament.bracket.rounds_won(), 1, "advanced")
	check(GameState.tournament.opponent_for_player() != &"", "next opponent")
	GameState.apply_tournament_result(false)
	check_eq(_describe(GameState.bag), bag_before, "bag after a loss")
	check_eq(_describe(GameState.album), album_before, "album too")
	check_eq(GameState.apply_tournament_result(true), "", "nothing to report without a tournament")
	GameState.new_game("")


func test_winning_grants_the_prizes_once_and_locks_re_entry() -> void:
	GameState.new_game("Nene")
	GameState.enter_tournament(_npcs(), _rng(SEED))
	var slammers_before := GameState.slammers.size()
	var lines: Array[String] = []
	for _i: int in 3:
		check(not GameState.has_flag(Tournament.WON_FLAG), "no flag before the final")
		lines.append(GameState.apply_tournament_result(true))
	check(GameState.has_flag(Tournament.WON_FLAG), "flag set")
	check(GameState.tournament == null, "the finished run is cleared")
	check_eq(_ids(GameState.album), [&"hari_ng_fiesta"] as Array[StringName], "the prize pog is in the album")
	check_eq(GameState.album[0].rarity, PogData.Rarity.LEGENDARY, "legendary")
	check_eq(GameState.slammers.size(), slammers_before + 1, "one new slammer")
	check_eq(GameState.slammers.back().id, &"pamato_ng_kampeon", "the prize slammer")
	check(lines[2].begins_with("Champion"), "champion line: %s" % lines[2])
	GameState.apply_tournament_result(true)
	check_eq(GameState.album.size(), 1, "prize pog given once")
	check_eq(GameState.slammers.size(), slammers_before + 1, "prize slammer given once")
	GameState.bag.append_array(_pogs(Tournament.ENTRY_FEE, PogData.Rarity.COMMON))
	check(not GameState.can_enter_tournament(), "a winner can't re-enter")
	check(not GameState.enter_tournament(_npcs(), _rng(SEED)), "even with the fee")
	GameState.new_game("")


func test_prizes_are_not_in_the_store_or_the_blind_packs() -> void:
	var tournament := Tournament.new()
	var pog_id := tournament.prize_pog().id
	for rarity: int in PogData.Rarity.size():
		check(not _ids(PogCatalogue.of_rarity(rarity as PogData.Rarity)).has(pog_id), "pog is not in the catalogue")
	GameState.new_game("Nene")
	check(not GameState.slammer_stock().any(func(s: SlammerData) -> bool: return s.id == tournament.prize_slammer().id),
			"slammer is not in the store")
	GameState.new_game("")


func test_a_loser_can_enter_again_by_paying_again() -> void:
	GameState.new_game("Nene")
	GameState.bag = _pogs(Tournament.ENTRY_FEE, PogData.Rarity.COMMON)
	GameState.enter_tournament(_npcs(), _rng(SEED))
	GameState.apply_tournament_result(true)
	var line := GameState.apply_tournament_result(false)
	check(line.begins_with("Knocked out in the Semifinals"), "loss line: %s" % line)
	check(GameState.tournament == null, "the run is over")
	check(not GameState.has_flag(Tournament.WON_FLAG), "no win flag")
	check(GameState.album.is_empty() and GameState.slammers.size() == 1, "no prizes")
	check(not GameState.can_enter_tournament(), "the safety-net bag can't pay again")
	GameState.bag.append_array(_pogs(Tournament.ENTRY_FEE, PogData.Rarity.COMMON))
	check(GameState.can_enter_tournament(), "a loser with the fee can")
	var before := GameState.bag.size()
	check(GameState.enter_tournament(_npcs(), _rng(SEED + 1)), "enters again")
	check(GameState.bag.size() < before, "paid again")
	check_eq(GameState.tournament.bracket.rounds_won(), 0, "a fresh bracket")
	GameState.new_game("")


func test_every_tournament_change_emits_changed() -> void:
	GameState.new_game("Nene")
	var hits: Array[int] = [0]
	var count := func() -> void: hits[0] += 1
	GameState.changed.connect(count)
	GameState.enter_tournament(_npcs(), _rng(SEED))
	GameState.apply_tournament_result(true)
	GameState.apply_tournament_result(false)
	GameState.changed.disconnect(count)
	check_eq(hits[0], 3, "one changed per change")
	GameState.new_game("")


# --- Save ---

func test_save_in_the_middle_of_a_tournament_and_load_it_back() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	GameState.enter_tournament(_npcs(), _rng(SEED))
	GameState.apply_tournament_result(true)
	var expected := _tournament_snapshot()
	GameState.save_game()
	GameState.new_game("Iba")
	check(GameState.load_game(), "loads")
	check(GameState.tournament != null, "still in the tournament")
	check_eq(_tournament_snapshot(), expected, "same round, bracket and opponent")
	check_eq(GameState.tournament.bracket.round_name(), "Semifinals", "in the semifinals")
	GameState.apply_tournament_result(true)
	GameState.apply_tournament_result(true)
	check(GameState.has_flag(Tournament.WON_FLAG), "the loaded tournament can be won")
	GameState.save_game()
	check(GameState.load_game() and GameState.tournament == null, "a save with no tournament loads as none")
	_restore_save()


func test_an_old_save_without_a_tournament_loads() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	GameState.enter_tournament(_npcs(), _rng(SEED))
	GameState.save_game()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEMP_SAVE))
	check(data.has("tournament"), "the tournament is saved")
	data.erase("tournament")
	_write_save(JSON.stringify(data))
	check(GameState.load_game(), "an old save loads")
	check(GameState.tournament == null, "as no tournament")
	check_eq(GameState.player_name, "Nene", "and the rest is there")
	_restore_save()


func test_a_corrupt_tournament_entry_fails_the_load() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	GameState.enter_tournament(_npcs(), _rng(SEED))
	GameState.apply_tournament_result(true)
	GameState.save_game()
	var good: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEMP_SAVE))
	var bracket: Dictionary = good["tournament"]["bracket"]
	var bad_entries: Array = [
		null, 3, "x", [], {}, {"bracket": null}, {"bracket": {}},
		{"bracket": bracket.merged({"round": 5}, true)},
		{"bracket": bracket.merged({"round": 0}, true)},
		{"bracket": bracket.merged({"round": 0.5}, true)},
		{"bracket": bracket.merged({"player_alive": "yes"}, true)},
		{"bracket": bracket.merged({"player_alive": false}, true)},
		{"bracket": bracket.merged({"rounds": []}, true)},
		{"bracket": bracket.merged({"rounds": [bracket["rounds"][0]]}, true)},
		{"bracket": bracket.merged({"rounds": [bracket["rounds"][0], [1, 2, 3, 4]]}, true)},
		{"bracket": bracket.merged({"rounds": [bracket["rounds"][0], ["a", "b", "c", "d"]]}, true)},
		{"bracket": bracket.merged({"rounds": [bracket["rounds"][0].slice(1), bracket["rounds"][1]]}, true)},
		{"bracket": bracket.merged({"strength": {"npc_1": "strong"}}, true)},
		{"bracket": bracket.merged({"strength": []}, true)},
		# A finished run is never saved.
		{"bracket": {"rounds": bracket["rounds"] + [bracket["rounds"][1]], "round": 3, "player_alive": true,
				"strength": bracket["strength"]}},
	]
	GameState.new_game("Iba")
	var before := _tournament_snapshot()
	for entry: Variant in bad_entries:
		var data := good.duplicate(true)
		data["tournament"] = entry
		_write_save(JSON.stringify(data))
		check(not GameState.load_game(), "rejects: %s" % JSON.stringify(entry).left(100))
	check_eq(_tournament_snapshot(), before, "state is untouched")
	check_eq(GameState.player_name, "Iba", "name too")
	_restore_save()


# --- Helpers ---

func _use_temp_save() -> void:
	GameState.save_path = TEMP_SAVE
	if FileAccess.file_exists(TEMP_SAVE):
		DirAccess.remove_absolute(TEMP_SAVE)


func _restore_save() -> void:
	DirAccess.remove_absolute(TEMP_SAVE)
	GameState.save_path = GameState.SAVE_PATH
	GameState.new_game("")


func _write_save(text: String) -> void:
	var file := FileAccess.open(TEMP_SAVE, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## The tournament and everything the player sees of it, as comparable values.
func _tournament_snapshot() -> Array:
	var tournament := GameState.tournament
	if tournament == null:
		return [null, GameState.flags.duplicate(), _describe(GameState.album), GameState.slammers.size()]
	return [tournament.to_dict(), tournament.bracket.round_name(), tournament.opponent_for_player(),
			GameState.flags.duplicate(), _describe(GameState.album), GameState.slammers.size()]


## Seven NPCs, npc_0 (weakest) to npc_6 (strongest).
func _npcs() -> Array[NpcData]:
	var npcs: Array[NpcData] = []
	for i: int in 7:
		# Division, not 0.3 + 0.1 * i: a float with trailing noise would not survive the JSON round trip exactly.
		npcs.append(_npc(StringName("npc_%d" % i), (3 + i) / 10.0))
	return npcs


func _npc(id: StringName, accuracy: float) -> NpcData:
	var npc := NpcData.new()
	npc.id = id
	npc.opponent = OpponentTemplate.new()
	npc.opponent.accuracy_mean = accuracy
	return npc


func _pogs(count: int, rarity: PogData.Rarity) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for _i: int in count:
		pogs.append(PogData.make(&"test_pog", "Test pog", rarity))
	return pogs


func _ids(pogs: Array[PogData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for pog: PogData in pogs:
		ids.append(pog.id)
	return ids


func _describe(pogs: Array[PogData]) -> Array[String]:
	var described: Array[String] = []
	for pog: PogData in pogs:
		described.append("%s %d" % [pog.id, pog.rarity])
	return described


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

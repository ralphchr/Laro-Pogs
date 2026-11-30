extends TestCase
## Tests for the GameState autoload: economy, match results and the save file (GDD §5, §6).

const SEED := 1234
const TEMP_SAVE := "user://test_save.json"


func test_new_game_gives_the_starter_kit_and_forgets_the_old_game() -> void:
	GameState.new_game("Luma")
	GameState.move_to_album(GameState.bag[0])
	GameState.add_junk(&"bote")
	GameState.set_flag(&"beat_rival_1")
	GameState.npc_pogs[&"rival_1"] = [_pog(PogData.Rarity.RARE)]
	GameState.new_game("Nene")
	check_eq(GameState.player_name, "Nene", "name")
	check_eq(GameState.bag.size(), 14, "bag size")
	check_eq(_count(GameState.bag, PogData.Rarity.COMMON), 10, "commons")
	check_eq(_count(GameState.bag, PogData.Rarity.UNCOMMON), 3, "uncommons")
	check_eq(_count(GameState.bag, PogData.Rarity.RARE), 1, "rare")
	check(GameState.album.is_empty(), "album is empty")
	check(GameState.junk.is_empty(), "no junk")
	check(GameState.flags.is_empty(), "no flags")
	check(GameState.npc_pogs.is_empty(), "no held pogs")
	check_eq(GameState.slammers.size(), 1, "one slammer")
	var starter := GameState.equipped_slammer
	check(starter == GameState.slammers[0], "starter is equipped")
	check_eq(starter.display_name, "Old pamato", "starter name")
	check(is_equal_approx(starter.bigat, 0.5) and is_equal_approx(starter.gilid, 0.5), "starter stats")


func test_every_mutation_emits_changed() -> void:
	GameState.new_game("Nene")
	var hits: Array[int] = [0]
	var count := func() -> void: hits[0] += 1
	GameState.changed.connect(count)
	GameState.new_game("Nene")
	GameState.set_flag(&"met_tita")
	GameState.move_to_album(GameState.bag[0])
	GameState.move_to_bag(GameState.album[0])
	GameState.equip_slammer(GameState.slammers[0])
	GameState.add_junk(&"bote")
	GameState.trade_all_junk()
	GameState.buy_blind_pack(_rng(SEED))
	GameState.buy_slammer(GameState.slammer_stock()[1])
	GameState.apply_match_result(_npc(&"kid"), _result([], []))
	GameState.changed.disconnect(count)
	check_eq(hits[0], 10, "one changed per mutation")


func test_flags_and_reputation_title() -> void:
	GameState.new_game("Nene")
	check(not GameState.has_flag(&"met_tita"), "unset flag")
	GameState.set_flag(&"met_tita")
	check(GameState.has_flag(&"met_tita"), "set flag")
	GameState.set_flag(&"met_tita", false)
	check(not GameState.has_flag(&"met_tita"), "cleared flag")
	check_eq(GameState.reputation_title(), "Rookie", "no rivals beaten")
	var titles: Array[String] = [
		"Known on the Corner", "Known on the Corner",
		"Famous in the Neighbourhood", "Famous in the Neighbourhood", "Famous in the Neighbourhood",
		"Legend of the Barangay",
	]
	for i: int in titles.size():
		GameState.set_flag(StringName("beat_rival_%d" % (i + 1)))
		check_eq(GameState.reputation_title(), titles[i], "%d rivals beaten" % (i + 1))


func test_move_between_bag_and_album() -> void:
	GameState.new_game("Nene")
	var pog := GameState.bag[0]
	GameState.move_to_album(pog)
	check(not GameState.bag.has(pog) and GameState.album.has(pog), "moved to the album")
	GameState.move_to_album(pog)
	check_eq(GameState.album.size(), 1, "not duplicated")
	GameState.move_to_bag(pog)
	check(GameState.bag.has(pog) and GameState.album.is_empty(), "moved back")
	GameState.move_to_bag(_pog(PogData.Rarity.RARE))
	check_eq(GameState.bag.size(), 14, "a pog the player doesn't own is ignored")


func test_catalogue() -> void:
	var ids: Dictionary = {}
	var sizes: Array[int] = []
	for rarity: int in PogData.Rarity.size():
		var designs := PogCatalogue.of_rarity(rarity as PogData.Rarity)
		sizes.append(designs.size())
		for pog: PogData in designs:
			ids[pog.id] = true
			check_eq(pog.rarity, rarity, "%s rarity" % pog.id)
			check(not pog.display_name.is_empty(), "%s has a name" % pog.id)
	check_eq(sizes, [36, 20, 12, 4] as Array[int], "designs per rarity")
	check_eq(ids.size(), 72, "ids are unique")
	var first := PogCatalogue.of_rarity(PogData.Rarity.COMMON)[0]
	check(PogCatalogue.of_rarity(PogData.Rarity.COMMON)[0] != first, "pogs are instances")


func test_bag_value() -> void:
	GameState.new_game("Nene")
	GameState.bag.assign([
		_pog(PogData.Rarity.COMMON), _pog(PogData.Rarity.UNCOMMON),
		_pog(PogData.Rarity.RARE), _pog(PogData.Rarity.LEGENDARY),
	])
	check_eq(GameState.bag_value(), 1 + 3 + 10 + 30, "value in commons")


func test_paying_takes_the_lowest_value_first_from_the_bag_only() -> void:
	GameState.new_game("Nene")
	var rare := _pog(PogData.Rarity.RARE)
	var uncommon := _pog(PogData.Rarity.UNCOMMON)
	GameState.bag.assign([rare, _pog(PogData.Rarity.COMMON), uncommon, _pog(PogData.Rarity.COMMON)])
	GameState.album.assign([_pog(PogData.Rarity.COMMON)])
	check_eq(GameState.buy_blind_pack(_rng(SEED)).size(), 3, "pack opened")
	check_eq(GameState.bag.size(), 4, "the rare and 3 new pogs")
	check(GameState.bag.has(rare), "rare is kept")
	check(not GameState.bag.has(uncommon), "uncommon is spent after the commons")
	check_eq(GameState.album.size(), 1, "the album is never spent")


func test_cannot_afford_changes_nothing() -> void:
	GameState.new_game("Nene")
	GameState.bag.assign(_commons(3))
	GameState.album.assign([_pog(PogData.Rarity.LEGENDARY)])
	var before := GameState.bag.duplicate()
	check(GameState.buy_blind_pack(_rng(SEED)).is_empty(), "no pack")
	check(not GameState.buy_slammer(GameState.slammer_stock()[0]), "no slammer")
	check_eq(GameState.bag, before, "bag is unchanged")
	check_eq(GameState.slammers.size(), 1, "slammers are unchanged")


func test_blind_pack_costs_four_and_gives_three() -> void:
	GameState.new_game("Nene")
	check_eq(GameState.blind_pack_price(), 4, "price")
	GameState.bag.assign(_commons(10))
	var pack := GameState.buy_blind_pack(_rng(SEED))
	check_eq(pack.size(), 3, "3 pogs")
	check_eq(GameState.bag.size(), 9, "paid 4, got 3")
	for pog: PogData in pack:
		check(GameState.bag.has(pog), "%s is in the bag" % pog.id)
	GameState.bag.assign(_commons(10))
	var again := GameState.buy_blind_pack(_rng(SEED))
	check_eq(_describe(again), _describe(pack), "same seed, same pack")
	check(again[0] != pack[0], "copies are separate instances")


func test_blind_pack_odds() -> void:
	GameState.new_game("Nene")
	var rng := _rng(SEED)
	var counts: Array[int] = [0, 0, 0, 0]
	for _i: int in 3000:
		GameState.bag.assign(_commons(4))
		for pog: PogData in GameState.buy_blind_pack(rng):
			counts[pog.rarity] += 1
	var odds: Array[float] = [0.70, 0.22, 0.07, 0.01]
	var tolerance: Array[float] = [0.02, 0.02, 0.01, 0.005]
	for i: int in odds.size():
		check(absf(counts[i] / 9000.0 - odds[i]) < tolerance[i], "rarity %d: %s of 9000" % [i, counts])


func test_buy_and_equip_a_slammer() -> void:
	GameState.new_game("Nene")
	# name: [bigat, gilid, price]
	var expected: Dictionary = {
		"Iron": [0.85, 0.15, 12], "Rubber": [0.2, 0.8, 10], "Lead": [0.7, 0.5, 20],
	}
	var stock := GameState.slammer_stock()
	check_eq(stock.size(), expected.size(), "all are for sale")
	for slammer: SlammerData in stock:
		var row: Array = expected.get(slammer.display_name, [0.0, 0.0, 0])
		check(is_equal_approx(slammer.bigat, row[0]), "%s bigat" % slammer.display_name)
		check(is_equal_approx(slammer.gilid, row[1]), "%s gilid" % slammer.display_name)
		check_eq(GameState.slammer_price(slammer), row[2], "%s price" % slammer.display_name)
	var goma := _goma()
	var value := GameState.bag_value()
	check(GameState.buy_slammer(goma), "bought")
	check_eq(GameState.bag_value(), value - 10, "paid")
	check(GameState.slammers.has(goma), "owned")
	check(GameState.equipped_slammer != goma, "buying does not equip")
	GameState.equip_slammer(goma)
	check_eq(GameState.equipped_slammer, goma, "equipped")
	check_eq(GameState.slammer_stock().size(), 2, "no longer for sale")
	check(not GameState.buy_slammer(goma), "can't buy it twice")
	check_eq(GameState.bag_value(), value - 10, "not charged twice")
	GameState.equip_slammer(GameState.slammer_stock()[0])
	check_eq(GameState.equipped_slammer, goma, "can't equip a slammer you don't own")
	check(not GameState.buy_slammer(SlammerData.make(&"fake", "Fake", 1.0, 1.0)), "not sold here")


func test_junk_trades_for_commons_and_is_cleared() -> void:
	GameState.new_game("Nene")
	GameState.add_junk(&"bote", 2)
	GameState.add_junk(&"dyaryo")
	GameState.add_junk(&"dyaryo", 2)
	GameState.add_junk(&"tansan")
	var before := GameState.bag.size()
	var got := GameState.trade_all_junk()
	check_eq(got.size(), 2 * 2 + 3 * 1 + 1 * 1, "bote 2, dyaryo 1, tansan 1")
	check_eq(_count(got, PogData.Rarity.COMMON), got.size(), "all commons")
	check_eq(GameState.bag.size(), before + got.size(), "added to the bag")
	for pog: PogData in got:
		check(GameState.bag.has(pog), "%s is in the bag" % pog.id)
	check(GameState.junk.is_empty(), "junk is cleared")
	check(GameState.trade_all_junk().is_empty(), "nothing left to trade")


func test_opponent_stake_uses_held_pogs_first() -> void:
	GameState.new_game("Nene")
	var npc := _npc(&"kid")
	var held := _pog(PogData.Rarity.RARE)
	GameState.npc_pogs[npc.id] = [held]
	var stake := GameState.opponent_stake(npc, 3, _rng(SEED))
	check_eq(stake.size(), 3, "n pogs")
	check_eq(stake[0], held, "held pog first")
	check_eq(_count(stake, PogData.Rarity.COMMON), 2, "the rest are commons")
	check_eq(GameState.npc_pogs[npc.id], [held], "still held until the player wins it back")
	var second := _pog(PogData.Rarity.LEGENDARY)
	GameState.npc_pogs[npc.id] = [held, second]
	check_eq(GameState.opponent_stake(npc, 1, _rng(SEED)), [held] as Array[PogData], "no more than n")
	var other := GameState.opponent_stake(_npc(&"other"), 2, _rng(SEED))
	check_eq(_count(other, PogData.Rarity.COMMON), 2, "an NPC holding nothing stakes commons")


func test_lost_rares_stay_with_the_npc_until_won_back() -> void:
	GameState.new_game("Nene")
	GameState.bag.assign(_commons(3))
	var npc := _npc(&"rival_1", true)
	var rare := _pog(PogData.Rarity.RARE)
	var legendary := _pog(PogData.Rarity.LEGENDARY)
	var uncommon := _pog(PogData.Rarity.UNCOMMON)
	var prize := _pog(PogData.Rarity.COMMON)
	var line := GameState.apply_match_result(npc, _result([prize], [rare, legendary, uncommon]))
	check_eq(line, "", "no safety net")
	check(GameState.bag.has(prize), "winnings go to the bag")
	check_eq(GameState.npc_pogs.get(npc.id, []), [rare, legendary], "rare and better are held")
	check(not GameState.has_flag(&"beat_rival_1"), "a lost match beats nobody")
	var stake := GameState.opponent_stake(npc, 3, _rng(SEED))
	check_eq(stake.slice(0, 2), [rare, legendary] as Array[PogData], "staked again")
	GameState.apply_match_result(npc, _result([], [rare, legendary]))
	check_eq(GameState.npc_pogs.get(npc.id, []), [rare, legendary], "not held twice")
	GameState.apply_match_result(npc, _result([rare, stake[2]], [legendary]))
	check_eq(GameState.npc_pogs.get(npc.id, []), [legendary], "a won-back pog leaves the NPC")
	check(GameState.bag.has(rare), "and returns to the bag")
	check(GameState.has_flag(&"beat_rival_1"), "winning beats the rival")
	GameState.apply_match_result(npc, _result([legendary], []))
	check(not GameState.npc_pogs.has(npc.id), "nothing held")


func test_only_a_rival_win_sets_the_beat_flag() -> void:
	GameState.new_game("Nene")
	var rival := _npc(&"rival_1", true)
	GameState.apply_match_result(rival, _result(_commons(2), _commons(2)))
	check(not GameState.has_flag(&"beat_rival_1"), "a tie is not a win")
	GameState.apply_match_result(_npc(&"kid"), _result(_commons(2), []))
	check(GameState.flags.is_empty(), "regular NPCs set no flag")
	GameState.apply_match_result(rival, _result(_commons(3), _commons(1)))
	check(GameState.has_flag(&"beat_rival_1"), "winning sets the flag")


func test_safety_net_refills_an_empty_bag() -> void:
	GameState.new_game("Nene")
	GameState.bag.clear()
	var line := GameState.apply_match_result(_npc(&"kid"), _result([], _commons(1)))
	check(not line.is_empty(), "says so")
	check_eq(GameState.bag.size(), 5, "5 pogs")
	check_eq(_count(GameState.bag, PogData.Rarity.COMMON), 5, "commons")
	check_eq(GameState.apply_match_result(_npc(&"kid"), _result([], [])), "", "only when empty")
	check_eq(GameState.bag.size(), 5, "no extra pogs")


func test_save_round_trip() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	check(not GameState.has_save(), "no save yet")
	GameState.save_game()
	GameState.move_to_album(GameState.bag[0])
	var goma := _goma()
	GameState.buy_slammer(goma)
	GameState.equip_slammer(goma)
	GameState.add_junk(&"bote", 3)
	GameState.set_flag(&"beat_rival_1")
	GameState.set_flag(&"met_tita", false)
	GameState.npc_pogs[&"rival_1"] = [_pog(PogData.Rarity.RARE)]
	var expected := _snapshot()
	GameState.save_game()
	check(GameState.has_save(), "saved over the earlier save")
	GameState.new_game("Iba")
	check(GameState.load_game(), "loads")
	check_eq(_snapshot(), expected, "every field comes back")
	check(GameState.equipped_slammer == GameState.slammers[1], "equipped is one of the owned slammers")
	var stake := GameState.opponent_stake(_npc(&"rival_1"), 2, _rng(SEED))
	check_eq(stake[0].rarity, PogData.Rarity.RARE, "held pogs are usable after loading")
	_restore_save()


func test_load_rejects_missing_and_broken_saves() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	check(not GameState.load_game(), "no file")
	GameState.save_game()
	var good := FileAccess.get_file_as_string(TEMP_SAVE)
	GameState.new_game("Iba")
	var before := _snapshot()
	var broken: Array[String] = ["", "{not json", good.left(good.length() >> 1), "[]", "{}", "null"]
	var pog := {"id": "x", "display_name": "X", "rarity": 0, "color": "ffffffff"}
	var slammer := {"id": "x", "display_name": "X", "bigat": 0.5}
	var bad_fields: Array[Array] = [
		["version", 2], ["version", "1"], ["player_name", 3],
		["bag", null], ["bag", [3]], ["bag", [{"id": "x"}]],
		["bag", [pog.merged({"rarity": 9}, true)]], ["album", [pog.merged({"color": "nope"}, true)]],
		["junk", {"bote": "x"}], ["slammers", [slammer]], ["slammers", []],
		["equipped", 1], ["equipped", -1], ["equipped", "0"],
		["flags", {"a": 1}], ["npc_pogs", {"kid": 1}], ["npc_pogs", {"kid": [{}]}],
	]
	for field: Array in bad_fields:
		var data: Dictionary = JSON.parse_string(good)
		data[field[0]] = field[1]
		broken.append(JSON.stringify(data))
	for text: String in broken:
		var file := FileAccess.open(TEMP_SAVE, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		check(not GameState.load_game(), "rejects: %s" % text.left(120))
	check_eq(_snapshot(), before, "state is untouched")
	_restore_save()


func _use_temp_save() -> void:
	GameState.save_path = TEMP_SAVE
	if FileAccess.file_exists(TEMP_SAVE):
		DirAccess.remove_absolute(TEMP_SAVE)


func _restore_save() -> void:
	DirAccess.remove_absolute(TEMP_SAVE)
	GameState.save_path = GameState.SAVE_PATH
	GameState.new_game("")


## Everything the save file must keep, as comparable values.
func _snapshot() -> Array:
	var held: Dictionary = {}
	for id: StringName in GameState.npc_pogs:
		var pogs: Array[PogData] = []
		pogs.assign(GameState.npc_pogs[id])
		held[id] = _describe(pogs)
	var slammers: Array[String] = []
	for slammer: SlammerData in GameState.slammers:
		slammers.append("%s %s %.3f %.3f" % [slammer.id, slammer.display_name, slammer.bigat, slammer.gilid])
	return [
		GameState.player_name, _describe(GameState.bag), _describe(GameState.album),
		GameState.junk.duplicate(), slammers, GameState.slammers.find(GameState.equipped_slammer),
		GameState.flags.duplicate(), held,
	]


func _describe(pogs: Array[PogData]) -> Array[String]:
	var described: Array[String] = []
	for pog: PogData in pogs:
		described.append("%s %s %d %s" % [pog.id, pog.display_name, pog.rarity, pog.color.to_html()])
	return described


func _goma() -> SlammerData:
	for slammer: SlammerData in GameState.slammer_stock():
		if slammer.display_name == "Rubber":
			return slammer
	return null


func _pog(rarity: PogData.Rarity) -> PogData:
	return PogData.make(&"test_pog", "Test pog", rarity)


func _commons(count: int) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for _i: int in count:
		pogs.append(_pog(PogData.Rarity.COMMON))
	return pogs


func _count(pogs: Array[PogData], rarity: PogData.Rarity) -> int:
	var found := 0
	for pog: PogData in pogs:
		if pog.rarity == rarity:
			found += 1
	return found


func _npc(id: StringName, is_rival: bool = false) -> NpcData:
	var npc := NpcData.new()
	npc.id = id
	npc.is_rival = is_rival
	return npc


## A finished match with these piles.
func _result(player_won: Array, opponent_won: Array) -> MatchState:
	var state := MatchState.new()
	state.player_won.assign(player_won)
	state.opponent_won.assign(opponent_won)
	return state


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

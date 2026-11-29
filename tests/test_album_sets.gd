extends TestCase
## Album sets (GDD §5): the sets themselves, completing them, the rewards, saving.

const TEMP_SAVE := "user://test_album_sets_save.json"


# --- The data ---

func test_sets_are_well_formed() -> void:
	var seen: Dictionary[StringName, StringName] = {}
	check(AlbumSets.ids().size() >= 6 and AlbumSets.ids().size() <= 8, "about 6 sets")
	for set_id: StringName in AlbumSets.ids():
		var wanted := AlbumSets.designs(set_id)
		check(wanted.size() >= 6 and wanted.size() <= 12, "%s has 6-12 designs" % set_id)
		check(not AlbumSets.title(set_id).is_empty(), "%s has a name" % set_id)
		for design: StringName in wanted:
			check(PogCatalogue.make(design) != null or design == _prize_id(), "%s exists" % design)
			check(not seen.has(design), "%s is in only one set" % design)
			seen[design] = set_id


func test_the_tournament_prize_is_in_legends_and_not_in_the_catalogue() -> void:
	check(AlbumSets.designs(&"legends").has(_prize_id()), "Hari ng Fiesta is a Legends design")
	check(PogCatalogue.make(_prize_id()) == null, "the blind packs cannot give it")


func test_every_catalogue_design_is_in_a_set() -> void:
	var in_sets: Dictionary[StringName, bool] = {}
	for set_id: StringName in AlbumSets.ids():
		for design: StringName in AlbumSets.designs(set_id):
			in_sets[design] = true
	for rarity: int in PogData.Rarity.size():
		for pog: PogData in PogCatalogue.of_rarity(rarity as PogData.Rarity):
			check(in_sets.has(pog.id), "%s belongs to a set" % pog.id)


func test_slammer_total_is_six_to_eight_and_all_distinct() -> void:
	GameState.new_game("Nene")
	var slammers: Array[SlammerData] = []
	slammers.append_array(GameState.slammers)
	slammers.append_array(GameState.slammer_stock())
	var champion := Tournament.new().prize_slammer()
	slammers.append(champion)
	var from_sets := 0
	for set_id: StringName in AlbumSets.ids():
		var slammer := AlbumSets.reward_slammer(set_id)
		if slammer != null:
			slammers.append(slammer)
			from_sets += 1
	check(from_sets >= 2 and from_sets <= 3, "2-3 slammer sets")
	check(slammers.size() >= 6 and slammers.size() <= 8, "6-8 slammers, got %d" % slammers.size())
	var ids: Dictionary[StringName, bool] = {}
	var stats: Dictionary[Vector2, bool] = {}
	for slammer: SlammerData in slammers:
		check(not ids.has(slammer.id), "%s id is unique" % slammer.id)
		check(not stats.has(Vector2(slammer.bigat, slammer.gilid)), "%s has its own stats" % slammer.id)
		ids[slammer.id] = true
		stats[Vector2(slammer.bigat, slammer.gilid)] = true
		check(slammer.bigat + slammer.gilid <= champion.bigat + champion.gilid, "%s is no better than the champion" % slammer.id)


func test_a_gift_set_gives_the_same_pogs_every_time() -> void:
	var first := AlbumSets.reward_pogs(&"merienda")
	check_eq(first.size(), 6, "four commons and two uncommons")
	check_eq(_ids(AlbumSets.reward_pogs(&"merienda")), _ids(first), "never drawn at random")
	check(AlbumSets.reward_slammer(&"merienda") == null, "no slammer")
	check(AlbumSets.reward_pogs(&"transport").is_empty(), "a slammer set gives no pogs")


# --- Progress ---

func test_progress_counts_only_the_album_and_unknown_sets_are_never_complete() -> void:
	GameState.new_game("Nene")
	GameState.bag.assign(_pogs([&"jeepney", &"tricycle"]))
	check_eq(GameState.set_progress(&"transport"), Vector2i(0, 11), "bag pogs do not count")
	GameState.move_to_album(GameState.bag[0])
	check_eq(GameState.set_progress(&"transport"), Vector2i(1, 11), "album pogs do")
	GameState.album.append_array(_pogs([&"jeepney"]))
	check_eq(GameState.set_progress(&"transport"), Vector2i(1, 11), "a second copy counts once")
	check_eq(GameState.set_progress(&"nonsense"), Vector2i(0, 0), "unknown set")
	check(not AlbumSets.is_complete(&"nonsense", GameState.album), "never complete")


func test_a_set_with_a_missing_design_is_not_complete() -> void:
	var wanted := AlbumSets.designs(&"nature")
	var album := _pogs(wanted.slice(1))
	check(not AlbumSets.is_complete(&"nature", album), "one short")
	album.append_array(_pogs([wanted[0]]))
	check(AlbumSets.is_complete(&"nature", album), "now whole")


# --- Rewards ---

func test_the_last_design_grants_a_slammer_once() -> void:
	var last := _almost_done(&"transport")
	var slammers := GameState.slammers.size()
	check(GameState.completed_sets().is_empty(), "nothing done yet")
	GameState.move_to_album(last)
	check_eq(GameState.slammers.size(), slammers + 1, "a slammer")
	check_eq(GameState.slammers.back().id, &"tubo", "the Transport slammer")
	check(GameState.has_flag(&"set_transport"), "remembered by a flag")
	check_eq(GameState.completed_sets(), [&"transport"] as Array[StringName], "listed as completed")
	GameState.move_to_bag(last)
	check_eq(GameState.slammers.size(), slammers + 1, "taking a pog back does not take the reward")
	GameState.move_to_album(last)
	check_eq(GameState.slammers.size(), slammers + 1, "and putting it back does not repeat it")
	check_eq(GameState.completed_sets(), [&"transport"] as Array[StringName], "still completed")


func test_a_gift_set_puts_its_pogs_in_the_bag_once() -> void:
	var last := _almost_done(&"nature")
	GameState.move_to_album(last)
	check_eq(GameState.bag.size(), 6, "six pogs for the bag")
	GameState.move_to_bag(last)
	GameState.move_to_album(last)
	check_eq(GameState.bag.size(), 6, "given once")


func test_the_message_reaches_the_screen_once() -> void:
	var last := _almost_done(&"fiesta")
	GameState.move_to_album(last)
	check_eq(GameState.take_set_message(), "Set complete: Fiesta! You got 6 pogs for your bag.", "the line")
	check_eq(GameState.take_set_message(), "", "shown once")


func test_changed_is_emitted_with_the_message_already_queued() -> void:
	var last := _almost_done(&"fiesta")
	var seen: Array[String] = []
	var listener := func() -> void: seen.append(GameState.last_set_message)
	GameState.changed.connect(listener)
	GameState.move_to_album(last)
	GameState.changed.disconnect(listener)
	check(seen.size() >= 1 and not seen.back().is_empty(), "the last changed carries the message")


func test_a_pog_that_is_not_in_the_bag_grants_nothing() -> void:
	GameState.new_game("Nene")
	var wanted := AlbumSets.designs(&"transport")
	GameState.album.assign(_pogs(wanted.slice(0, wanted.size() - 1)))
	GameState.move_to_album(_pogs([wanted.back()])[0])
	check(GameState.completed_sets().is_empty(), "ignored like any pog the player does not own")


func test_the_tournament_prize_finishes_legends() -> void:
	GameState.new_game("Nene")
	var wanted := AlbumSets.designs(&"legends").filter(func(id: StringName) -> bool: return id != _prize_id())
	GameState.album.assign(_pogs(wanted))
	GameState.enter_tournament(_npcs(), _rng(4321))
	var slammers := GameState.slammers.size()
	for _i: int in 3:
		GameState.apply_tournament_result(true)
	check(GameState.has_flag(&"set_legends"), "Legends is complete after the fiesta")
	check_eq(GameState.slammers.size(), slammers + 2, "the champion's slammer and the set's slammer")
	check(GameState.slammers.any(func(s: SlammerData) -> bool: return s.id == &"pamato_ng_alamat"), "Pamato ng Alamat")
	check(GameState.take_set_message().begins_with("Set complete: Legends!"), "the line")


func test_two_sets_finished_by_two_moves_give_two_lines() -> void:
	GameState.new_game("Nene")
	var fiesta := AlbumSets.designs(&"fiesta")
	var nature := AlbumSets.designs(&"nature")
	GameState.album.assign(_pogs(fiesta.slice(0, fiesta.size() - 1) + nature.slice(0, nature.size() - 1)))
	var pogs := _pogs([fiesta.back(), nature.back()])
	GameState.bag.append_array(pogs)
	GameState.move_to_album(pogs[0])
	GameState.move_to_album(pogs[1])
	check_eq(GameState.take_set_message().split("\n").size(), 2, "one line per set")


# --- Saving ---

func test_a_load_does_not_repeat_the_reward() -> void:
	GameState.save_path = TEMP_SAVE
	var last := _almost_done(&"transport")
	GameState.move_to_album(last)
	var slammers := GameState.slammers.size()
	GameState.save_game()
	GameState.new_game("Other")
	check(GameState.load_game(), "loaded")
	check_eq(GameState.slammers.size(), slammers, "same slammers")
	check(GameState.has_flag(&"set_transport"), "the flag came back")
	check_eq(GameState.take_set_message(), "", "no message after a load")
	var back: PogData = GameState.album[0]
	GameState.move_to_bag(back)
	GameState.move_to_album(back)
	check_eq(GameState.slammers.size(), slammers, "still once")
	DirAccess.remove_absolute(TEMP_SAVE)
	GameState.save_path = GameState.SAVE_PATH
	GameState.new_game("")


func test_an_old_save_with_no_set_flags_still_loads() -> void:
	GameState.save_path = TEMP_SAVE
	GameState.new_game("Nene")
	GameState.save_game()
	GameState.new_game("Other")
	check(GameState.load_game(), "loaded")
	check(GameState.completed_sets().is_empty(), "no sets done")
	DirAccess.remove_absolute(TEMP_SAVE)
	GameState.save_path = GameState.SAVE_PATH
	GameState.new_game("")


# --- Economy ---

## One blind pack is 3 pogs and a set needs 6 or more designs, so no pack finishes a set. Packs alone
## take many to finish one, and never finish Legends (its prize pog is not in any pack).
func test_finishing_a_set_from_packs_takes_real_effort() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1990
	var odds := PackedFloat32Array(GameState._BLIND_PACK_ODDS)
	for set_id: StringName in AlbumSets.ids():
		var missing: Dictionary[StringName, bool] = {}
		for design: StringName in AlbumSets.designs(set_id):
			missing[design] = true
		var packs := 0
		while not missing.is_empty() and packs < 2000:
			packs += 1
			for _i: int in 3:
				var rarity := rng.rand_weighted(odds) as PogData.Rarity
				missing.erase(PogCatalogue.random_of(rarity, rng).id)
		check(packs >= 20, "%s took only %d packs" % [set_id, packs])


# --- Helpers ---

func _prize_id() -> StringName:
	return Tournament.new().prize_pog().id


## A new game whose album holds all of the set but its last design, which is the one pog in the bag, returned.
func _almost_done(set_id: StringName) -> PogData:
	GameState.new_game("Nene")
	var wanted := AlbumSets.designs(set_id)
	GameState.album.assign(_pogs(wanted.slice(0, wanted.size() - 1)))
	var last := _pogs([wanted.back()])[0]
	GameState.bag.assign([last])
	return last


func _pogs(ids: Array) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for id: StringName in ids:
		var pog := PogCatalogue.make(id)
		pogs.append(pog if pog != null else Tournament.new().prize_pog())
	return pogs


func _ids(pogs: Array[PogData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for pog: PogData in pogs:
		ids.append(pog.id)
	return ids


func _npcs() -> Array[NpcData]:
	var npcs: Array[NpcData] = []
	for i: int in 7:
		var npc := NpcData.new()
		npc.id = StringName("npc_%d" % i)
		npc.opponent = OpponentTemplate.new()
		npc.opponent.accuracy_mean = (3 + i) / 10.0
		npcs.append(npc)
	return npcs


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

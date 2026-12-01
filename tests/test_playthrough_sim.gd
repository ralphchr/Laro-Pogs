extends TestCase
## The whole game played by a simulated "practiced player" (accuracy 0.70, spread 0.10), logic only.
## Shared by test_playthrough.gd (one run) and test_playthrough_report.gd (many runs, prints the numbers).
## It extends TestCase only so the runner accepts the file; it has no test_ methods, and the rule
## failures it finds are collected in `failures` for the real tests to copy.
##
## It uses the real GameState, Tournament, MatchRules and the match controller's static helpers, so it
## plays the same rules as the game. It touches nothing else: no scenes, no nodes.

const Ctl := preload("res://scripts/match/match_controller.gd")

const PLAYER_ACCURACY := 0.70
const PLAYER_SPREAD := 0.10
## Guards so a broken rule fails the run instead of hanging it.
const SLAM_LIMIT := 500
const TRY_CAP := 40
const ENTRY_CAP := 60
const ROUND_CAP := 60
const GRIND_CAP := 300
## Commons' worth the player keeps in the bag for stakes and the fiesta fee before buying or shelving.
const RESERVE := 25
## A real player stops buying packs when the bag gets thin.
const PACK_KEEP := 12
const PACKS_PER_VISIT := 2
const TEMP_SAVE := "user://test_playthrough_save.json"
## The commons an emptied bag is refilled with (GameState).
const SAFETY_NET := 5
const SHORT_SLAMS := 4
const LONG_SLAMS := 8
## The one store slammer a "geared" player saves for.
const IRON_ID := &"bakal"
## One-time junk pickups in each area (scenes/overworld/street.tscn and scenes/areas/*.tscn).
const AREA_JUNK: Dictionary[StringName, Array] = {
	&"street": [&"bote", &"dyaryo", &"tansan", &"bote", &"dyaryo", &"tansan"],
	&"court": [&"bote", &"tansan", &"dyaryo"],
	&"school_yard": [&"dyaryo", &"tansan", &"bote"],
	&"alley": [&"tansan", &"bote"],
	&"creek": [&"bote", &"dyaryo"],
	&"hall": [],
	&"plaza": [],
}
## The most a pack's pogs can be worth (a legendary) beyond the price: the bound on overpaying.
const MAX_OVERPAY := 30

const RIVAL_AREA: Dictionary[StringName, StringName] = {
	&"rival_1": &"street", &"rival_2": &"court", &"rival_3": &"school_yard",
	&"rival_4": &"alley", &"rival_5": &"creek", &"rival_6": &"hall",
}
## The flags that open each closed area, written out here so the data's gates are checked against the plan.
const AREA_NEEDS: Dictionary[StringName, Array] = {
	&"court": [&"beat_rival_1"],
	&"school_yard": [&"beat_rival_2"], &"alley": [&"beat_rival_2"], &"creek": [&"beat_rival_2"],
	&"hall": [&"beat_rival_3", &"beat_rival_4", &"beat_rival_5"],
	&"plaza": [&"beat_rival_6"],
}
## The residents who play pogs in each area (the plaza's four do not).
const RESIDENTS: Dictionary[StringName, Array] = {
	&"street": [&"kid_1", &"kid_2"], &"court": [&"court_kid_1", &"court_kid_2"],
	&"school_yard": [&"yard_kid_1", &"yard_kid_2"], &"alley": [&"alley_kid_1", &"alley_kid_2"],
	&"creek": [&"creek_kid_1", &"creek_kid_2"], &"hall": [&"hall_kid_1", &"hall_kid_2"],
	&"plaza": [],
}
const OPEN_ORDER: Array[StringName] = [&"street", &"court", &"school_yard", &"alley", &"creek", &"hall", &"plaza"]


## What one kind of match came to, over every run so far.
class Tally extends RefCounted:
	var matches := 0
	var slams := 0
	## Matches that took 4 to 8 slams, the GDD's target.
	var in_target := 0
	var too_short := 0
	var too_long := 0
	var wins := 0
	var losses := 0
	var ties := 0
	## Pogs staked per side, summed.
	var stake := 0
	## Matches it took to win, one entry per series that ended in a win.
	var tries: Array[int] = []
	## Series that hit the cap without a win.
	var unbeaten := 0

	func add(state: MatchState) -> void:
		matches += 1
		slams += state.slam_count
		if state.slam_count < SHORT_SLAMS:
			too_short += 1
		elif state.slam_count > LONG_SLAMS:
			too_long += 1
		else:
			in_target += 1
		stake += state.stake_per_side
		if state.player_won.size() > state.opponent_won.size():
			wins += 1
		elif state.player_won.size() < state.opponent_won.size():
			losses += 1
		else:
			ties += 1

## How the simulated player chooses; set before play_run.
var random_stake := false  ## false: the smallest stake the rival accepts. true: any accepted one.
var buys_iron := false  ## Saves for the Iron slammer and uses it.
var round_trips := false  ## Saves and loads between rivals, and checks nothing changed.

## Kind of match ("rival_1", "rival_1_post", "resident", "tournament") -> its Tally.
var tallies: Dictionary[String, Tally] = {}
## Checkpoint label -> bag size (or value) at that point, one entry per run.
var bag_sizes: Dictionary[String, Array] = {}
var bag_values: Dictionary[String, Array] = {}
## Per run.
var packs_bought: Array[int] = []
var safety_nets: Array[int] = []
## Matches played only to win pogs back (the bag was too thin to stake or to pay the fiesta fee).
var grind_matches: Array[int] = []
var smallest_bag: Array[int] = []
var fiesta_won_runs := 0
var runs := 0
## Per run, reset by play_run.
var rng := RandomNumberGenerator.new()
var _rules := MatchRules.new(MatchTuning.new())
var _player := OpponentTemplate.new()
var _seed := 0
var _packs := 0
var _nets := 0
var _grinds := 0
var _smallest := 0
var _album_seen := 0
var _junk_collected: Dictionary[StringName, bool] = {}
var _saved_path := GameState.save_path


func _init() -> void:
	_player.id = &"practiced"
	_player.accuracy_mean = PLAYER_ACCURACY
	_player.accuracy_spread = PLAYER_SPREAD


## The Tally of one kind of match, made on first use.
func tally(key: String) -> Tally:
	if not tallies.has(key):
		tallies[key] = Tally.new()
	return tallies[key]


## One whole game on seed_value: new game, the six rivals in story order (3 to 5 in a random order), the
## fiesta until it is won, then postgame_cap rematches against each rival in postgame_ids (until won).
func play_run(seed_value: int, postgame_ids: Array[StringName], postgame_cap: int) -> void:
	_seed = seed_value
	rng.seed = seed_value
	_packs = 0
	_nets = 0
	_grinds = 0
	_album_seen = 0
	_junk_collected.clear()
	runs += 1
	if round_trips:
		GameState.save_path = TEMP_SAVE
	GameState.new_game("Tester")
	_smallest = GameState.bag.size()
	_sample("start")
	_check_gates()
	_pick_up_area_junk(&"street")
	var beaten := 0
	for id: StringName in _story_order():
		var area: StringName = RIVAL_AREA[id]
		_check_open(area, true, "before %s" % id)
		_visit(area)
		_beat_rival(id)
		beaten += 1
		_sample("after_rival_%d" % beaten)
		_check_gates()
		_shelve_rares()
		_round_trip("after %s" % id)
	_visit(&"plaza")
	_sample("before_fiesta")
	_win_fiesta()
	_sample("after_fiesta")
	_round_trip("after the fiesta")
	if GameState.has_flag(Tournament.WON_FLAG):
		fiesta_won_runs += 1
		for id: StringName in postgame_ids:
			_rematch(id, postgame_cap)
	_sample("end")
	packs_bought.append(_packs)
	safety_nets.append(_nets)
	grind_matches.append(_grinds)
	smallest_bag.append(_smallest)


## Puts GameState and the save slot back as the other tests expect them.
func finish() -> void:
	for path: String in [TEMP_SAVE, TEMP_SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	GameState.save_path = _saved_path
	GameState.new_game("")


## Looking these up costs milliseconds each (they load from disk), so they are kept for every run.
static var _area_cache: Dictionary[StringName, AreaData] = {}
static var _npc_cache: Dictionary[StringName, NpcData] = {}
static var _resident_cache: Array[NpcData] = []


func _area(id: StringName) -> AreaData:
	if not _area_cache.has(id):
		_area_cache[id] = SceneFlow.area_data(id)
	return _area_cache[id]


func _npc(id: StringName) -> NpcData:
	if not _npc_cache.has(id):
		_npc_cache[id] = SceneFlow.npc_data(id)
	return _npc_cache[id]


func _residents() -> Array[NpcData]:
	if _resident_cache.is_empty():
		_resident_cache = TournamentScreen.residents()
	return _resident_cache


func _fail(message: String) -> void:
	failures.append("[seed %d] %s" % [_seed, message])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


# --- Story ---

## Rival 1, rival 2, then rivals 3 to 5 in any order (GDD §6), then rival 6.
func _story_order() -> Array[StringName]:
	var middle: Array[StringName] = [&"rival_3", &"rival_4", &"rival_5"]
	for i: int in range(middle.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swapped := middle[i]
		middle[i] = middle[j]
		middle[j] = swapped
	var order: Array[StringName] = [&"rival_1", &"rival_2"]
	order.append_array(middle)
	order.append(&"rival_6")
	return order


## Every closed area is open exactly when its flags are all set.
func _check_gates() -> void:
	_check_open(&"street", true, "always")
	for area: StringName in AREA_NEEDS:
		var expected: bool = AREA_NEEDS[area].all(func(flag: StringName) -> bool: return GameState.has_flag(flag))
		_check_open(area, expected, "by its flags")


func _check_open(area: StringName, expected: bool, why: String) -> void:
	var data := _area(area)
	if data == null:
		_fail("no area %s" % area)
		return
	_expect(SceneFlow.is_open(data) == expected, "%s should be %s %s" % [area, "open" if expected else "closed", why])


func _beat_rival(id: StringName) -> void:
	var npc := _npc(id)
	var won := _play_until_won(npc, String(id), TRY_CAP)
	_expect(won, "%s was not beaten in %d tries" % [id, TRY_CAP])
	_expect(GameState.has_flag(StringName("beat_%s" % id)) == won, "%s's flag matches the win" % id)


## A rematch after the fiesta: the harder rule and opponent, and no new flag.
func _rematch(id: StringName, cap: int) -> void:
	var flags := GameState.flags.duplicate()
	var npc := Ctl.effective_rules(_npc(id), true)
	_expect(npc != _npc(id), "%s has a harder rematch" % id)
	_play_until_won(npc, "%s_post" % id, cap)
	_expect(GameState.flags == flags, "a rematch with %s changed the flags" % id)


# --- Between rivals ---

## What a player does in an area before the rival: pick up and trade its junk once, play residents, buy packs/slammer.
func _visit(area: StringName) -> void:
	_pick_up_area_junk(area)
	for id: StringName in RESIDENTS[area]:
		_play_resident(id)
	_buy_packs()
	_buy_iron()
	_shelve_rares()


func _pick_up_area_junk(area: StringName) -> void:
	if _junk_collected.get(area, false):
		return
	_junk_collected[area] = true
	var items: Array = AREA_JUNK.get(area, [])
	if items.is_empty():
		return
	for kind: StringName in items:
		GameState.add_junk(kind)
	var value := 0
	for kind: StringName in GameState.junk:
		value += GameState.JUNK_VALUES[kind] * GameState.junk[kind]
	var before := GameState.bag.size()
	var got := GameState.trade_all_junk()
	_expect(got.size() == value and GameState.bag.size() == before + value, "the magbobote pays %d commons" % value)
	_expect(GameState.junk.is_empty(), "the junk is gone after the trade")
	_check_ledger()


func _play_resident(id: StringName) -> void:
	var npc := _npc(id)
	_expect(npc != null and npc.opponent != null and not npc.is_rival, "%s is a resident who plays" % id)
	if npc != null and _pairs_for(npc, GameState.bag.size()) > 0:
		_play(npc, "resident")


## Any resident of an area that is open, to win pogs back when the bag is thin. False if there is none.
func _play_any_resident() -> bool:
	var ids: Array[StringName] = []
	for area: StringName in OPEN_ORDER:
		if SceneFlow.is_open(_area(area)):
			ids.append_array(RESIDENTS[area])
	var npc := _npc(ids[rng.randi_range(0, ids.size() - 1)])
	if _pairs_for(npc, GameState.bag.size()) == 0:
		return false
	_play(npc, "resident")
	return true


## Plays residents until done() is true. False when it still isn't after GRIND_CAP tries.
func _grind_until(done: Callable) -> bool:
	for _i: int in GRIND_CAP:
		if done.call():
			return true
		if _play_any_resident():
			_grinds += 1
	return done.call()


func _buy_packs() -> void:
	var price := GameState.blind_pack_price()
	for _i: int in PACKS_PER_VISIT:
		if GameState.bag.size() < PACK_KEEP or GameState.bag_value() < price + RESERVE:
			return
		var before := GameState.bag_value()
		var pogs := GameState.buy_blind_pack(rng)
		_packs += 1
		var gained := 0
		for pog: PogData in pogs:
			gained += GameState.pog_value(pog)
			_expect(GameState.bag.has(pog), "a pack's pog is in the bag")
		var paid := before + gained - GameState.bag_value()
		_expect(pogs.size() == 3 and paid >= price and paid < price + MAX_OVERPAY,
				"a pack costs %d commons, paid %d" % [price, paid])
		_check_ledger()


func _buy_iron() -> void:
	if not buys_iron:
		return
	for slammer: SlammerData in GameState.slammer_stock():
		var price := GameState.slammer_price(slammer)
		if slammer.id == IRON_ID and GameState.bag_value() >= price + RESERVE and GameState.buy_slammer(slammer):
			GameState.equip_slammer(slammer)
			_expect(GameState.equipped_slammer == slammer, "the new slammer is equipped")


## Rare and better pogs go to the album while the bag stays worth RESERVE without them.
func _shelve_rares() -> void:
	for pog: PogData in GameState.bag.duplicate():
		if pog.rarity >= PogData.Rarity.RARE and GameState.bag_value() - GameState.pog_value(pog) >= RESERVE:
			GameState.move_to_album(pog)
	_check_ledger()


# --- The fiesta ---

func _win_fiesta() -> void:
	var entries := 0
	var fiesta := tally("fiesta_entries")
	while not GameState.has_flag(Tournament.WON_FLAG) and entries < ENTRY_CAP:
		if not _grind_until(GameState.can_enter_tournament):
			_fail("the bag could not pay the fiesta fee")
			return
		var before := GameState.bag_value()
		var field := TournamentScreen.pick_opponents(_residents(), rng)
		_expect(GameState.enter_tournament(field, rng), "the fiesta can be entered")
		entries += 1
		var paid := before - GameState.bag_value()
		_expect(paid >= Tournament.ENTRY_FEE - SAFETY_NET and paid < Tournament.ENTRY_FEE + MAX_OVERPAY,
				"the fee is %d commons, paid %d" % [Tournament.ENTRY_FEE, paid])
		var rounds := 0
		while GameState.tournament != null and rounds < ROUND_CAP:
			_play_tournament_round()
			rounds += 1
		_expect(GameState.tournament == null, "the fiesta run ends")
		_check_ledger()
	var won := GameState.has_flag(Tournament.WON_FLAG)
	if won:
		fiesta.tries.append(entries)
	else:
		fiesta.unbeaten += 1
		_fail("the fiesta was not won in %d entries" % ENTRY_CAP)
	_expect(won == _owns_prizes(), "the prizes are given with the win, and only then")


func _owns_prizes() -> bool:
	var pog := GameState.album.any(func(p: PogData) -> bool: return p.id == &"hari_ng_fiesta")
	var slammer := GameState.slammers.any(func(s: SlammerData) -> bool: return s.id == &"pamato_ng_kampeon")
	return pog and slammer


func _play_tournament_round() -> void:
	var opponent := _npc(GameState.tournament.opponent_for_player())
	var npc := Ctl.tournament_npc(opponent)
	var lent := Ctl.lent_pogs(GameState.bag.size(), npc.opponent)
	var pool: Array[PogData] = GameState.bag + lent
	var pairs := _pairs_for(npc, pool.size())
	if pairs == 0:
		_fail("no stake possible against %s in the fiesta" % npc.id)
		GameState.apply_tournament_result(false)
		return
	var pogs := _cheapest(pool, pairs)
	var before := GameState.bag.size()
	var staked := Ctl.take_stake(GameState.bag, pogs)
	var state := _fight(npc, pogs)
	tally("tournament").add(state)
	var line := Ctl.settle_tournament_match(staked, state.player_won.size(), state.opponent_won.size())
	_expect(line != "", "a fiesta round says what happened")
	_expect(GameState.bag.size() == before, "nothing changes hands in a fiesta match")


# --- One match ---

## One match against npc with the stake the policy picks. Needs a bag that can stake.
func _play(npc: NpcData, key: String) -> MatchState:
	var mult := MatchRules.stake_size(npc.house_rule, 1)
	var pairs := _pairs_for(npc, GameState.bag.size())
	var pogs := _cheapest(GameState.bag, pairs * mult)
	var total_before := GameState.bag.size() + GameState.album.size()
	var staked := Ctl.take_stake(GameState.bag, pogs)
	_expect(staked.size() == pogs.size(), "every staked pog came from the bag")
	var state := _fight(npc, pogs)
	var line := GameState.apply_match_result(npc, state)
	if line != "":
		_nets += 1
	var expected := total_before - pogs.size() + state.player_won.size() + (SAFETY_NET if line != "" else 0)
	_expect(GameState.bag.size() + GameState.album.size() == expected, "the pogs add up after a match with %s" % npc.id)
	tally(key).add(state)
	_check_ledger()
	return state


## Plays the staked pogs against npc, bato-bato-pik and all, and returns the finished state. Moves no pogs.
func _fight(npc: NpcData, pogs: Array[PogData]) -> MatchState:
	var state := Ctl.new_state(npc, GameState.equipped_slammer, pogs.size())
	state.stack = _rules.build_stack(pogs, GameState.opponent_stake(npc, pogs.size(), rng), rng, state.house_rule)
	state.turn = _first_turn()
	while not state.is_over() and state.slam_count < SLAM_LIMIT:
		var thrower := _player if state.turn == MatchEnums.Side.PLAYER else npc.opponent
		_rules.resolve_slam(state, OpponentAI.make_attempt(thrower, rng), rng)
	_expect(state.is_over(), "a match with %s ends" % npc.id)
	_expect(state.player_won.size() + state.opponent_won.size() == 2 * pogs.size(),
			"every staked pog of the match with %s is won by someone" % npc.id)
	return state


## Matches until the player wins one or cap is reached. Records the series. True on a win.
func _play_until_won(npc: NpcData, key: String, cap: int) -> bool:
	var tries := 0
	var won := false
	while tries < cap and not won:
		if not _grind_until(func() -> bool: return _pairs_for(npc, GameState.bag.size()) > 0):
			_fail("the bag could not stake against %s" % npc.id)
			break
		var state := _play(npc, key)
		tries += 1
		won = state.player_won.size() > state.opponent_won.size()
	if won:
		tally(key).tries.append(tries)
	else:
		tally(key).unbeaten += 1
	return won


## How many pairs the player stakes against npc with pool_size pogs to hand; 0 when it can't meet the minimum.
func _pairs_for(npc: NpcData, pool_size: int) -> int:
	var mult := MatchRules.stake_size(npc.house_rule, 1)
	var low := npc.opponent.min_stake
	@warning_ignore("integer_division")
	var high := mini(npc.opponent.max_stake, pool_size / mult)
	if high < low:
		return 0
	return rng.randi_range(low, high) if random_stake else low


## The count cheapest pogs of pool: the player stakes commons and keeps the rares.
func _cheapest(pool: Array[PogData], count: int) -> Array[PogData]:
	var sorted := pool.duplicate()
	sorted.sort_custom(func(a: PogData, b: PogData) -> bool: return a.rarity < b.rarity)
	var picked: Array[PogData] = []
	picked.assign(sorted.slice(0, count))
	return picked


## Bato-bato-pik until someone wins; ties replay (GDD §3.1).
func _first_turn() -> MatchEnums.Side:
	for _i: int in SLAM_LIMIT:
		var result := MatchRules.bato_bato_pik(OpponentAI.pick_hand(rng), OpponentAI.pick_hand(rng))
		if result != 0:
			return MatchEnums.Side.PLAYER if result > 0 else MatchEnums.Side.OPPONENT
	_fail("bato-bato-pik never decided")
	return MatchEnums.Side.PLAYER


# --- Bookkeeping ---

## No pog in both the bag and the album, the album never shrinks, and the bag size is tracked.
func _check_ledger() -> void:
	for pog: PogData in GameState.album:
		if GameState.bag.has(pog):
			_fail("%s is in the bag and the album" % pog.id)
	_expect(GameState.album.size() >= _album_seen, "the album never loses a pog")
	_album_seen = GameState.album.size()
	_smallest = mini(_smallest, GameState.bag.size())


func _sample(label: String) -> void:
	if not bag_sizes.has(label):
		bag_sizes[label] = []
		bag_values[label] = []
	bag_sizes[label].append(GameState.bag.size())
	bag_values[label].append(GameState.bag_value())


## Saves and loads, and checks the save kept everything.
func _round_trip(label: String) -> void:
	if not round_trips:
		return
	var before := _snapshot()
	GameState.save_game()
	_expect(GameState.load_game(), "the save loads %s" % label)
	_expect(_snapshot() == before, "the save round trip keeps everything %s" % label)


func _snapshot() -> Dictionary:
	var held: Dictionary = {}
	for id: StringName in GameState.npc_pogs:
		held[id] = GameState.npc_pogs[id].map(func(p: PogData) -> Dictionary: return p.to_dict())
	return {
		"name": GameState.player_name,
		"bag": GameState.bag.map(func(p: PogData) -> Dictionary: return p.to_dict()),
		"album": GameState.album.map(func(p: PogData) -> Dictionary: return p.to_dict()),
		"slammers": GameState.slammers.map(func(s: SlammerData) -> Dictionary: return s.to_dict()),
		"equipped": GameState.slammers.find(GameState.equipped_slammer),
		"flags": GameState.flags.duplicate(),
		"junk": GameState.junk.duplicate(),
		"npc_pogs": held,
		"area": GameState.current_area,
	}

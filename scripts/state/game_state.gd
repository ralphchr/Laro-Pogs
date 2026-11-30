extends Node
## Autoload "GameState". Owner: feat/slice-logic. Everything the player owns and has done (GDD §5, §6),
## plus the save file. UI and dialogue read and change the game only through this API.

## Anything in the bag, album, junk, slammers or flags changed.
signal changed

## The one save slot.
const SAVE_PATH := "user://save.json"
## The area a new game, and a save from before areas were saved, starts in.
const START_AREA := &"street"
const _SAVE_VERSION := 1

# Economy of the vertical slice (GDD §5).
## Pog value in commons, indexed by PogData.Rarity.
const _POG_VALUES: Array[int] = [1, 3, 10, 30]
## Pogs in a new game's bag, indexed by PogData.Rarity.
const _STARTING_POGS: Array[int] = [10, 3, 1, 0]
## [id, name, bigat, gilid]
const _STARTER_SLAMMER: Array = [&"lumang_pamato", "Old pamato", 0.5, 0.5]
## [id, name, bigat, gilid, price in commons]
const _SHOP_SLAMMERS: Array[Array] = [
	[&"bakal", "Iron", 0.85, 0.15, 12],
	[&"goma", "Rubber", 0.2, 0.8, 10],
	[&"tingga", "Lead", 0.7, 0.5, 20],
]
const _BLIND_PACK_PRICE := 4
const _BLIND_PACK_SIZE := 3
## Chance of each rarity per blind-pack pog, indexed by PogData.Rarity.
const _BLIND_PACK_ODDS: Array[float] = [0.70, 0.22, 0.07, 0.01]
## Commons per junk item at the magbobote.
const JUNK_VALUES: Dictionary[StringName, int] = {&"bote": 2, &"dyaryo": 1, &"tansan": 1}
const _SAFETY_NET_COMMONS := 5
const _SAFETY_NET_LINE := "Your bag is empty. An older kid hands you %d common pogs."

const _RIVAL_COUNT := 6
## [rivals beaten at least, title], highest first.
const _TITLES: Array[Array] = [
	[6, "Legend of the Barangay"], [3, "Famous in the Neighbourhood"], [1, "Known on the Corner"], [0, "Rookie"],
]

## Where the save slot lives. Only tests point it elsewhere.
var save_path: String = SAVE_PATH
## Typed by the player at new game.
var player_name: String = ""
## The Playing bag: the only pogs that can be staked or spent (GDD §5).
var bag: Array[PogData] = []
## The safe collection. Never staked, never spent.
var album: Array[PogData] = []
## Junk found in the world, by kind (&"bote", &"dyaryo", &"tansan"), traded at the magbobote.
var junk: Dictionary[StringName, int] = {}
## Every slammer owned.
var slammers: Array[SlammerData] = []
## The one used in matches; always one of slammers.
var equipped_slammer: SlammerData
## Story flags, e.g. &"beat_rival_1" (GDD §9).
var flags: Dictionary[StringName, bool] = {}
## Rare and better pogs an NPC won from the player, by NPC id. That NPC stakes them again (GDD §5).
var npc_pogs: Dictionary[StringName, Array] = {}
## The fiesta tournament the player has entered and not finished; null when none (GDD §6).
var tournament: Tournament
## "Set complete: ..." lines (one per line) the bag screen has not shown yet; see take_set_message.
var last_set_message: String = ""

## The area the player is in (data/areas/<id>.tres). Saved, so Continue puts them back there.
var current_area: StringName = START_AREA


## Fresh save: name, starting bag and starter slammer.
func new_game(p_player_name: String) -> void:
	player_name = p_player_name
	bag.clear()
	for rarity: int in _STARTING_POGS.size():
		bag.append_array(PogCatalogue.of_rarity(rarity as PogData.Rarity).slice(0, _STARTING_POGS[rarity]))
	album.clear()
	last_set_message = ""
	junk.clear()
	equipped_slammer = _make_slammer(_STARTER_SLAMMER)
	slammers.assign([equipped_slammer])
	flags.clear()
	npc_pogs.clear()
	tournament = null
	current_area = START_AREA
	changed.emit()


## False for a flag that was never set.
func has_flag(flag: StringName) -> bool:
	return flags.get(flag, false)


## Sets or clears a story flag.
func set_flag(flag: StringName, value: bool = true) -> void:
	flags[flag] = value
	changed.emit()


## Reputation title from the rivals beaten (GDD §6), e.g. "Rookie".
func reputation_title() -> String:
	var beaten := 0
	for rival: int in range(1, _RIVAL_COUNT + 1):
		if has_flag(StringName("beat_rival_%d" % rival)):
			beaten += 1
	for row: Array in _TITLES:
		if beaten >= row[0]:
			return row[1]
	return ""


## Moves a bag pog to the safe collection. Ignored if the pog isn't in the bag.
func move_to_album(pog: PogData) -> void:
	_move(pog, bag, album)
	if _grant_completed_sets():
		changed.emit()


## Moves an album pog back to the bag. Ignored if the pog isn't in the album.
func move_to_bag(pog: PogData) -> void:
	_move(pog, album, bag)


## (designs of the set the album holds, designs in the set). Only the album counts, not the bag.
func set_progress(set_id: StringName) -> Vector2i:
	return AlbumSets.progress(set_id, album)


## The sets whose reward was given, in listing order. A finished set stays finished, even if its pogs
## go back to the bag.
func completed_sets() -> Array[StringName]:
	return AlbumSets.ids().filter(func(set_id: StringName) -> bool: return has_flag(AlbumSets.flag(set_id)))


## The "Set complete: ..." line waiting for the screen, once. "" when there is none.
func take_set_message() -> String:
	var message := last_set_message
	last_set_message = ""
	return message


## Ignored for a slammer the player doesn't own.
func equip_slammer(slammer: SlammerData) -> void:
	if not slammers.has(slammer):
		return
	equipped_slammer = slammer
	changed.emit()


## Picks up count pieces of junk of one kind.
func add_junk(kind: StringName, count: int = 1) -> void:
	junk[kind] = junk.get(kind, 0) + count
	changed.emit()


## Commons the magbobote gives for everything in junk. Clears junk, adds the pogs to the bag, returns them.
func trade_all_junk() -> Array[PogData]:
	if junk.is_empty():
		return []
	var total := 0
	for kind: StringName in junk:
		total += JUNK_VALUES.get(kind, 0) * junk[kind]
	# No rng in this call: starting at the bag size varies the designs from trade to trade.
	var pogs := PogCatalogue.commons(total, bag.size())
	junk.clear()
	bag.append_array(pogs)
	changed.emit()
	return pogs


## Total value of the bag in commons (GDD §5 prices are paid from the bag, lowest rarity first).
func bag_value() -> int:
	var total := 0
	for pog: PogData in bag:
		total += _POG_VALUES[pog.rarity]
	return total


## One pog's worth in commons.
func pog_value(pog: PogData) -> int:
	return _POG_VALUES[pog.rarity]


## In commons.
func blind_pack_price() -> int:
	return _BLIND_PACK_PRICE


## Pays for and opens a blind pack. Empty if the bag can't afford it.
func buy_blind_pack(rng: RandomNumberGenerator) -> Array[PogData]:
	var pogs: Array[PogData] = []
	if not _pay(_BLIND_PACK_PRICE):
		return pogs
	for _i: int in _BLIND_PACK_SIZE:
		var rarity := rng.rand_weighted(PackedFloat32Array(_BLIND_PACK_ODDS)) as PogData.Rarity
		pogs.append(PogCatalogue.random_of(rarity, rng))
	bag.append_array(pogs)
	changed.emit()
	return pogs


## Slammers the sari-sari store sells that the player doesn't own yet.
func slammer_stock() -> Array[SlammerData]:
	var stock: Array[SlammerData] = []
	for row: Array in _SHOP_SLAMMERS:
		if not _owns_slammer(row[0]):
			stock.append(_make_slammer(row))
	return stock


## 0 for a slammer the store doesn't sell.
func slammer_price(slammer: SlammerData) -> int:
	for row: Array in _SHOP_SLAMMERS:
		if row[0] == slammer.id:
			return row[4]
	return 0


## Pays for and adds a slammer. False if the bag can't afford it.
## Also false for a slammer that isn't sold or is already owned.
func buy_slammer(slammer: SlammerData) -> bool:
	var price := slammer_price(slammer)
	if price == 0 or _owns_slammer(slammer.id) or not _pay(price):
		return false
	slammers.append(slammer)
	changed.emit()
	return true


## The NPC's n staked pogs: pogs it holds from the player first, then generated commons.
func opponent_stake(npc: NpcData, n: int, rng: RandomNumberGenerator) -> Array[PogData]:
	var stake: Array[PogData] = []
	var held: Array = npc_pogs.get(npc.id, [])
	stake.assign(held.slice(0, n))
	while stake.size() < n:
		stake.append(PogCatalogue.random_of(PogData.Rarity.COMMON, rng))
	return stake


## After a match: winnings go to the bag; rare+ pogs the NPC won stay with that NPC; beating a rival
## sets &"beat_<npc id>"; the safety net refills an empty bag. Returns a line to show, or "".
func apply_match_result(npc: NpcData, state: MatchState) -> String:
	bag.append_array(state.player_won)
	var held: Array = npc_pogs.get(npc.id, [])
	for pog: PogData in state.player_won:
		held.erase(pog)
	# An NPC's own stake is only commons (see opponent_stake), so a new rare+ in its pile was the player's.
	for pog: PogData in state.opponent_won:
		if pog.rarity >= PogData.Rarity.RARE and not held.has(pog):
			held.append(pog)
	if held.is_empty():
		npc_pogs.erase(npc.id)
	else:
		npc_pogs[npc.id] = held
	if npc.is_rival and state.player_won.size() > state.opponent_won.size():
		flags[StringName("beat_%s" % npc.id)] = true
	var line := _safety_net()
	changed.emit()
	return line


## Whether the player may enter the fiesta tournament now: not won, not already in, fee affordable.
func can_enter_tournament() -> bool:
	return not has_flag(Tournament.WON_FLAG) and tournament == null and Tournament.can_enter(bag)


## Pays the entry fee and draws the bracket from the 7 NPCs. False, with nothing changed, if
## can_enter_tournament is false or the NPCs are not 7 different ones that play pogs. An emptied bag
## gets the safety net, so the player can still stake in the tournament matches.
func enter_tournament(npcs: Array[NpcData], rng: RandomNumberGenerator) -> bool:
	if not can_enter_tournament():
		return false
	var entered := Tournament.new()
	if not entered.enter(bag, npcs, rng):
		return false
	tournament = entered
	_safety_net()
	changed.emit()
	return true


## After a tournament match: advances the bracket and moves no pogs (staked pogs are not at risk, GDD §6).
## Winning the final sets the won flag and adds the prize pog to the album (safe: it is unique) and the
## prize slammer to the slammers. The finished run is cleared, so a loser can enter again and a winner can't.
## Returns a line to show, or "" with no tournament.
func apply_tournament_result(won: bool) -> String:
	if tournament == null:
		return ""
	var line := tournament.apply_match_result(won)
	if tournament.player_won():
		flags[Tournament.WON_FLAG] = true
		album.append(tournament.prize_pog())
		slammers.append(tournament.prize_slammer())
		_grant_completed_sets()
	if tournament.is_over():
		tournament = null
	changed.emit()
	return line


## Whether a save file exists, readable or not.
func has_save() -> bool:
	return FileAccess.file_exists(save_path)


## Writes everything to the save slot. A failure is reported and keeps the old save.
func save_game() -> void:
	var held: Dictionary = {}
	for id: StringName in npc_pogs:
		held[id] = npc_pogs[id].map(_to_dict)
	var data := {
		"version": _SAVE_VERSION,
		"player_name": player_name,
		"bag": bag.map(_to_dict),
		"album": album.map(_to_dict),
		"junk": junk,
		"slammers": slammers.map(_to_dict),
		"equipped": slammers.find(equipped_slammer),
		"flags": flags,
		"npc_pogs": held,
		"current_area": String(current_area),
	}
	if tournament != null:
		data["tournament"] = tournament.to_dict()
	# Written beside the save and renamed over it, so a failed write can't destroy the only slot.
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(data)):
		push_error("Could not write the save file: %s" % temp_path)
		return
	file.close()
	var error := DirAccess.rename_absolute(temp_path, save_path)
	if error != OK:
		push_error("Could not replace the save file: %s" % error_string(error))


## False when there is no save or it can't be read.
func load_game() -> bool:
	if not has_save():
		return false
	# JSON.new().parse() reports a broken file by return value, without printing an engine error.
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK or not _is_valid_save(json.data):
		return false
	var data: Dictionary = json.data
	player_name = data["player_name"]
	bag.assign(_pogs_from(data["bag"]))
	album.assign(_pogs_from(data["album"]))
	last_set_message = ""
	junk.clear()
	for kind: String in data["junk"]:
		junk[StringName(kind)] = int(data["junk"][kind])
	slammers.clear()
	for entry: Dictionary in data["slammers"]:
		slammers.append(SlammerData.from_dict(entry))
	equipped_slammer = slammers[int(data["equipped"])]
	flags.clear()
	for flag: String in data["flags"]:
		flags[StringName(flag)] = data["flags"][flag]
	npc_pogs.clear()
	for id: String in data["npc_pogs"]:
		npc_pogs[StringName(id)] = _pogs_from(data["npc_pogs"][id])
	tournament = Tournament.from_dict(data["tournament"]) if data.has("tournament") else null
	current_area = StringName(data["current_area"]) if data.has("current_area") else START_AREA
	changed.emit()
	return true


func _move(pog: PogData, from: Array[PogData], to: Array[PogData]) -> void:
	if not from.has(pog):
		return
	from.erase(pog)
	to.append(pog)
	changed.emit()


## Gives the reward of every set the album now completes, once each (the flag set_<id> remembers it,
## and is saved), and queues the "Set complete" line. True when any was given; the caller emits changed.
func _grant_completed_sets() -> bool:
	var granted := false
	for set_id: StringName in AlbumSets.ids():
		if has_flag(AlbumSets.flag(set_id)) or not AlbumSets.is_complete(set_id, album):
			continue
		flags[AlbumSets.flag(set_id)] = true
		var slammer := AlbumSets.reward_slammer(set_id)
		if slammer != null and not _owns_slammer(slammer.id):
			slammers.append(slammer)
		bag.append_array(AlbumSets.reward_pogs(set_id))
		var line := "Set complete: %s! You got %s." % [AlbumSets.title(set_id), AlbumSets.reward_text(set_id)]
		last_set_message = line if last_set_message.is_empty() else last_set_message + "
" + line
		granted = true
	return granted


## Refills an empty bag with commons. Returns a line to show, or "" when the bag wasn't empty.
func _safety_net() -> String:
	if not bag.is_empty():
		return ""
	bag.append_array(PogCatalogue.commons(_SAFETY_NET_COMMONS))
	return _SAFETY_NET_LINE % _SAFETY_NET_COMMONS


## Removes bag pogs, lowest value first, until price is covered. No change is given.
## False, with the bag untouched, when it isn't worth enough. The caller emits changed.
func _pay(price: int) -> bool:
	if bag_value() < price:
		return false
	var paid := 0
	for rarity: int in _POG_VALUES.size():
		for pog: PogData in bag.duplicate():
			if paid < price and pog.rarity == rarity:
				bag.erase(pog)
				paid += _POG_VALUES[rarity]
	return true


func _owns_slammer(id: StringName) -> bool:
	return slammers.any(func(slammer: SlammerData) -> bool: return slammer.id == id)


## From a row that starts [id, name, bigat, gilid].
func _make_slammer(row: Array) -> SlammerData:
	return SlammerData.make(row[0], row[1], row[2], row[3])


## For PogData and SlammerData alike.
func _to_dict(item: Variant) -> Dictionary:
	return item.to_dict()


func _pogs_from(entries: Array) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for entry: Dictionary in entries:
		pogs.append(PogData.from_dict(entry))
	return pogs


## Whether load_game can read every field without failing half way through.
func _is_valid_save(data: Variant) -> bool:
	if not data is Dictionary or not _is_number(data.get("version")) or data["version"] != _SAVE_VERSION:
		return false
	# A nameless game is replaced by the street's demo game (see World), so it can't be continued.
	if not (data.get("player_name") is String and not data["player_name"].is_empty() and data.get("junk") is Dictionary
			and data.get("flags") is Dictionary and data.get("npc_pogs") is Dictionary
			and data.get("slammers") is Array and _is_number(data.get("equipped"))):
		return false
	# Added in phase 3: older saves have no tournament entry, which means none in progress.
	if data.has("tournament") and not Tournament.is_valid_dict(data["tournament"]):
		return false
	# Added in phase 3: older saves have no area, which means the street.
	if data.has("current_area") and not data["current_area"] is String:
		return false
	var equipped: float = data["equipped"]
	return (equipped >= 0 and equipped < data["slammers"].size()
			and data["slammers"].all(_is_slammer_entry)
			and _is_pog_list(data.get("bag")) and _is_pog_list(data.get("album"))
			and data["npc_pogs"].values().all(_is_pog_list)
			and data["junk"].values().all(_is_number)
			and data["flags"].values().all(func(value: Variant) -> bool: return value is bool))


func _is_number(value: Variant) -> bool:
	return value is float or value is int


func _is_pog_list(value: Variant) -> bool:
	return value is Array and value.all(_is_pog_entry)


func _is_pog_entry(entry: Variant) -> bool:
	return (entry is Dictionary and entry.get("id") is String and entry.get("display_name") is String
			and _is_number(entry.get("rarity")) and int(entry["rarity"]) >= 0
			and int(entry["rarity"]) < PogData.Rarity.size()
			and entry.get("color") is String and Color.html_is_valid(entry["color"]))


func _is_slammer_entry(entry: Variant) -> bool:
	return (entry is Dictionary and entry.get("id") is String and entry.get("display_name") is String
			and _is_number(entry.get("bigat")) and _is_number(entry.get("gilid")))

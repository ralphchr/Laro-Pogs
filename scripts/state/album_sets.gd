class_name AlbumSets
extends RefCounted
## Owner: feat/pog-catalogue. The themed album sets (GDD §5): which designs make a set, when the album
## completes it, and its reward. Pure data and rules; GameState checks the sets and hands the reward out.
## A design is in at most one set. Not every set holds only catalogue designs: the tournament's prize pog
## belongs to Legends, so that set is only finished after the fiesta.

## Rewards are never drawn at random. A set without its own slammer gives this many pogs of each
## rarity, taken in order from the set's own designs.
const _GIFT: Dictionary[PogData.Rarity, int] = {PogData.Rarity.COMMON: 4, PogData.Rarity.UNCOMMON: 2}

## [id, name, design ids, reward slammer [id, name, bigat, gilid] or [] for the pog gift].
## None of the slammers beats the tournament's Pamato ng Kampeon (0.75, 0.6).
const _SETS: Array[Array] = [
	[&"transport", "Transport", [
		&"jeepney", &"tricycle", &"banca", &"bisikleta", &"kariton", &"padyak",
		&"kalesa", &"tren", &"lantsa", &"habal_habal", &"eroplano",
	], [&"tubo", "Tubo", 0.9, 0.35]],
	[&"merienda", "Merienda", [
		&"pandesal", &"fishball", &"banana_cue", &"taho", &"puto", &"mais",
		&"sorbetes", &"halo_halo", &"turon", &"bibingka", &"lechon",
	], []],
	[&"street_games", "Street Games", [
		&"sipa", &"trumpo", &"saranggola", &"piko", &"holen", &"patintero",
		&"tumbang_preso", &"luksong_tinik", &"agawan_base", &"sungka", &"dama",
	], [&"barya", "Barya", 0.4, 0.65]],
	[&"nature", "Nature", [
		&"sampaguita", &"niyog", &"saging", &"tutubi", &"palaka", &"alitaptap",
		&"paruparo", &"maya", &"kabibe", &"carabao", &"tarsier",
	], []],
	[&"fiesta", "Fiesta", [
		&"banderitas", &"lobo", &"torotot", &"kampana", &"kuwitis", &"tambol",
		&"pabitin", &"banda", &"perya", &"parol", &"higante",
	], []],
	[&"home_school", "Home and School", [
		&"bahay_kubo", &"tsinelas", &"sari_sari", &"lapis", &"kuwaderno", &"pamaypay",
		&"poso", &"pisara", &"radyo", &"telebisyon",
	], []],
	[&"legends", "Legends", [
		&"tikbalang", &"kapre", &"diwata",
		&"gintong_salakot", &"ibong_adarna", &"bakunawa", &"gintong_pamato", &"hari_ng_fiesta",
	], [&"pamato_ng_alamat", "Pamato ng Alamat", 0.6, 0.7]],
]


## Every set id, in the order the bag screen lists them.
static func ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for row: Array in _SETS:
		result.append(row[0])
	return result


## The set title, e.g. "Transport". Empty for an unknown set.
static func title(set_id: StringName) -> String:
	return _row(set_id)[1] if not _row(set_id).is_empty() else ""


## The design ids in the set. Empty for an unknown set.
static func designs(set_id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	result.assign(_row(set_id)[2] if not _row(set_id).is_empty() else [])
	return result


## The story flag that remembers the reward was given, so it is never given twice.
static func flag(set_id: StringName) -> StringName:
	return StringName("set_%s" % set_id)


## (designs the album holds at least one of, designs in the set). Only the album counts, not the bag.
## (0, 0) for an unknown set.
static func progress(set_id: StringName, album: Array[PogData]) -> Vector2i:
	var wanted := designs(set_id)
	var have := 0
	for design: StringName in wanted:
		if album.any(func(pog: PogData) -> bool: return pog.id == design):
			have += 1
	return Vector2i(have, wanted.size())


## Whether the album holds every design of the set. An unknown set is never complete.
static func is_complete(set_id: StringName, album: Array[PogData]) -> bool:
	var counted := progress(set_id, album)
	return counted.y > 0 and counted.x == counted.y


## A new slammer each call, or null when this set rewards pogs.
static func reward_slammer(set_id: StringName) -> SlammerData:
	var row := _row(set_id)
	if row.is_empty() or row[3].is_empty():
		return null
	return SlammerData.make(row[3][0], row[3][1], row[3][2], row[3][3])


## New pogs each call: the gift of a set that has no slammer, else empty.
static func reward_pogs(set_id: StringName) -> Array[PogData]:
	var pogs: Array[PogData] = []
	if reward_slammer(set_id) != null:
		return pogs
	var left: Dictionary[PogData.Rarity, int] = _GIFT.duplicate()
	for design: StringName in designs(set_id):
		var pog := PogCatalogue.make(design)
		if pog != null and left.get(pog.rarity, 0) > 0:
			left[pog.rarity] -= 1
			pogs.append(pog)
	return pogs


## What the player gets, for the "Set complete" line: "the slammer Tubo" or "6 pogs for your bag".
static func reward_text(set_id: StringName) -> String:
	var slammer := reward_slammer(set_id)
	if slammer != null:
		return "the slammer %s" % slammer.display_name
	return "%d pogs for your bag" % reward_pogs(set_id).size()


static func _row(set_id: StringName) -> Array:
	for row: Array in _SETS:
		if row[0] == set_id:
			return row
	return []

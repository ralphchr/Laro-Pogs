extends TestCase
## The pog catalogue (GDD §5, phase 3): size, rarity spread, old ids kept, odds unchanged.

const _OLD_IDS: Array[StringName] = [
	&"jeepney", &"tsinelas", &"sampaguita", &"sipa", &"tricycle", &"sari_sari", &"bahay_kubo", &"banca",
	&"trumpo", &"saranggola", &"sorbetes", &"halo_halo", &"kalesa", &"carabao", &"parol", &"gintong_salakot",
]


func test_size_and_rarity_spread() -> void:
	var counts: Array[int] = []
	for rarity: int in PogData.Rarity.size():
		counts.append(PogCatalogue.of_rarity(rarity as PogData.Rarity).size())
	check_eq(counts, [36, 20, 12, 4] as Array[int], "designs per rarity")
	var total := 0
	for count: int in counts:
		total += count
	check(total >= 60 and total <= 100, "60-100 designs (GDD §5)")


func test_ids_are_unique_and_every_design_is_complete() -> void:
	var seen: Dictionary[StringName, bool] = {}
	for rarity: int in PogData.Rarity.size():
		for pog: PogData in PogCatalogue.of_rarity(rarity as PogData.Rarity):
			check(not seen.has(pog.id), "%s is unique" % pog.id)
			seen[pog.id] = true
			check(not pog.display_name.is_empty(), "%s has a name" % pog.id)
			check(pog.color.a == 1.0, "%s has a parsed colour" % pog.id)
			check_eq(String(pog.id), String(pog.id).to_lower(), "%s id is snake_case" % pog.id)


func test_every_old_id_still_exists() -> void:
	for id: StringName in _OLD_IDS:
		check(PogCatalogue.make(id) != null, "%s still exists" % id)


func test_a_new_game_starts_with_the_same_designs() -> void:
	GameState.new_game("Nene")
	var ids: Array[StringName] = []
	for pog: PogData in GameState.bag:
		ids.append(pog.id)
	check_eq(ids.slice(0, 10), _OLD_IDS.slice(0, 10), "first ten commons")
	check_eq(ids.slice(10, 13), [&"sorbetes", &"halo_halo", &"kalesa"] as Array[StringName], "uncommons")
	check_eq(ids[13], &"carabao", "the rare")


func test_make_gives_a_new_instance_or_null() -> void:
	var one := PogCatalogue.make(&"jeepney")
	check(one != null and one.display_name == "Jeepney" and one.rarity == PogData.Rarity.COMMON, "design found")
	check(one != PogCatalogue.make(&"jeepney"), "a new instance each call")
	check(PogCatalogue.make(&"hari_ng_fiesta") == null, "the tournament prize is not in the catalogue")
	check(PogCatalogue.make(&"nonsense") == null, "unknown id")


## More designs must not change what a pack gives: rarity odds stay 70/22/7/1 and a pog's value is its rarity's.
func test_blind_pack_odds_and_values_are_unchanged() -> void:
	GameState.new_game("Nene")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1990
	var seen: Array[int] = [0, 0, 0, 0]
	var total := 0
	for _i: int in 1000:
		GameState.bag.assign(PogCatalogue.commons(4))
		for pog: PogData in GameState.buy_blind_pack(rng):
			seen[pog.rarity] += 1
			total += 1
	for rarity: int in 4:
		var share := float(seen[rarity]) / total
		check(absf(share - [0.70, 0.22, 0.07, 0.01][rarity]) < 0.025, "rarity %d share %.3f" % [rarity, share])
	check_eq(GameState.pog_value(PogCatalogue.make(&"carabao")), 10, "a rare is still worth 10 commons")


func test_random_of_reaches_the_new_designs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen: Dictionary[StringName, bool] = {}
	for _i: int in 600:
		seen[PogCatalogue.random_of(PogData.Rarity.COMMON, rng).id] = true
	check_eq(seen.size(), 36, "every common turns up")

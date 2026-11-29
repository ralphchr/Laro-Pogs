class_name PogCatalogue
extends RefCounted
## Owner: feat/slice-logic. Every pog design in the game (GDD §5). Each call makes new instances:
## two copies of a design are two PogData with the same id.

## [id, name, rarity, face colour]
const _DESIGNS: Array[Array] = [
	[&"jeepney", "Jeepney", PogData.Rarity.COMMON, "d94141"],
	[&"tsinelas", "Tsinelas", PogData.Rarity.COMMON, "3f7fd6"],
	[&"sampaguita", "Sampaguita", PogData.Rarity.COMMON, "eef2dc"],
	[&"sipa", "Sipa", PogData.Rarity.COMMON, "e8772e"],
	[&"tricycle", "Tricycle", PogData.Rarity.COMMON, "2f9e7a"],
	[&"sari_sari", "Sari-sari", PogData.Rarity.COMMON, "f2c230"],
	[&"bahay_kubo", "Bahay Kubo", PogData.Rarity.COMMON, "9a6b3f"],
	[&"banca", "Banca", PogData.Rarity.COMMON, "35b5c9"],
	[&"trumpo", "Trumpo", PogData.Rarity.COMMON, "b0508f"],
	[&"saranggola", "Saranggola", PogData.Rarity.COMMON, "7ac143"],
	[&"sorbetes", "Sorbetes Cart", PogData.Rarity.UNCOMMON, "f58bb4"],
	[&"halo_halo", "Halo-halo", PogData.Rarity.UNCOMMON, "8a5cc7"],
	[&"kalesa", "Kalesa", PogData.Rarity.UNCOMMON, "5b4636"],
	[&"carabao", "Carabao", PogData.Rarity.RARE, "4a5568"],
	[&"parol", "Parol", PogData.Rarity.RARE, "e5362f"],
	[&"gintong_salakot", "Gintong Salakot", PogData.Rarity.LEGENDARY, "ffcf33"],
]


## One new pog of every design of this rarity, in catalogue order.
static func of_rarity(rarity: PogData.Rarity) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for design: Array in _DESIGNS:
		if design[2] == rarity:
			pogs.append(PogData.make(design[0], design[1], design[2], Color.html(design[3])))
	return pogs


## count new commons, walking the common designs from index first and wrapping around.
static func commons(count: int, first: int = 0) -> Array[PogData]:
	var pogs: Array[PogData] = []
	var designs := of_rarity(PogData.Rarity.COMMON)
	for i: int in count:
		pogs.append(designs[(first + i) % designs.size()].duplicate() as PogData)
	return pogs


## A new pog of a random design of this rarity.
static func random_of(rarity: PogData.Rarity, rng: RandomNumberGenerator) -> PogData:
	var designs := of_rarity(rarity)
	return designs[rng.randi_range(0, designs.size() - 1)]

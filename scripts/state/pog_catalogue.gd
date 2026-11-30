class_name PogCatalogue
extends RefCounted
## Owner: feat/slice-logic. Every pog design in the game (GDD §5): 72 designs. Each call makes new
## instances: two copies of a design are two PogData with the same id. The first 16 rows are the
## original designs and never move: a new game's bag is the first of each rarity, and saves name them.

## [id, name, rarity, face colour]
const _DESIGNS: Array[Array] = [
	[&"jeepney", "Jeepney", PogData.Rarity.COMMON, "d94141"],
	[&"tsinelas", "Flip-flops", PogData.Rarity.COMMON, "3f7fd6"],
	[&"sampaguita", "Jasmine", PogData.Rarity.COMMON, "eef2dc"],
	[&"sipa", "Sipa", PogData.Rarity.COMMON, "e8772e"],
	[&"tricycle", "Tricycle", PogData.Rarity.COMMON, "2f9e7a"],
	[&"sari_sari", "Sari-sari", PogData.Rarity.COMMON, "f2c230"],
	[&"bahay_kubo", "Bahay Kubo", PogData.Rarity.COMMON, "9a6b3f"],
	[&"banca", "Outrigger", PogData.Rarity.COMMON, "35b5c9"],
	[&"trumpo", "Spinning Top", PogData.Rarity.COMMON, "b0508f"],
	[&"saranggola", "Kite", PogData.Rarity.COMMON, "7ac143"],
	[&"sorbetes", "Sorbetes Cart", PogData.Rarity.UNCOMMON, "f58bb4"],
	[&"halo_halo", "Halo-halo", PogData.Rarity.UNCOMMON, "8a5cc7"],
	[&"kalesa", "Carriage", PogData.Rarity.UNCOMMON, "5b4636"],
	[&"carabao", "Carabao", PogData.Rarity.RARE, "4a5568"],
	[&"parol", "Parol", PogData.Rarity.RARE, "e5362f"],
	[&"gintong_salakot", "Gold Salakot", PogData.Rarity.LEGENDARY, "ffcf33"],
	# Added in phase 3, in the album set they belong to (AlbumSets). Transport:
	[&"bisikleta", "Bicycle", PogData.Rarity.COMMON, "6f8fd1"],
	[&"kariton", "Kariton", PogData.Rarity.COMMON, "a0794a"],
	[&"padyak", "Pedicab", PogData.Rarity.COMMON, "c9503c"],
	[&"tren", "Train", PogData.Rarity.UNCOMMON, "4d5f7a"],
	[&"lantsa", "Ferry", PogData.Rarity.UNCOMMON, "2e8fa8"],
	[&"habal_habal", "Moto Taxi", PogData.Rarity.UNCOMMON, "c46a2d"],
	[&"eroplano", "Airplane", PogData.Rarity.RARE, "8fb8e8"],
	# Snacks:
	[&"pandesal", "Pandesal", PogData.Rarity.COMMON, "d9a05b"],
	[&"fishball", "Fishball", PogData.Rarity.COMMON, "e89b3a"],
	[&"banana_cue", "Banana-cue", PogData.Rarity.COMMON, "c7852f"],
	[&"taho", "Taho", PogData.Rarity.COMMON, "f1e3c0"],
	[&"puto", "Puto", PogData.Rarity.COMMON, "f4efe6"],
	[&"mais", "Corn", PogData.Rarity.COMMON, "f2d13c"],
	[&"turon", "Turon", PogData.Rarity.UNCOMMON, "b8863b"],
	[&"bibingka", "Bibingka", PogData.Rarity.UNCOMMON, "e6c27a"],
	[&"lechon", "Lechon", PogData.Rarity.RARE, "a8431f"],
	# Street Games:
	[&"piko", "Piko", PogData.Rarity.COMMON, "6aa84f"],
	[&"holen", "Holen", PogData.Rarity.COMMON, "5fb3d9"],
	[&"patintero", "Patintero", PogData.Rarity.COMMON, "d6785e"],
	[&"tumbang_preso", "Tumbang Preso", PogData.Rarity.UNCOMMON, "8c8c8c"],
	[&"luksong_tinik", "Luksong Tinik", PogData.Rarity.UNCOMMON, "4f8a3c"],
	[&"agawan_base", "Agawan Base", PogData.Rarity.UNCOMMON, "d4a017"],
	[&"sungka", "Sungka", PogData.Rarity.RARE, "7a4a2b"],
	[&"dama", "Checkers", PogData.Rarity.RARE, "2d2d33"],
	# Nature:
	[&"niyog", "Coconut", PogData.Rarity.COMMON, "8a6a3b"],
	[&"saging", "Banana", PogData.Rarity.COMMON, "f0d84a"],
	[&"tutubi", "Dragonfly", PogData.Rarity.COMMON, "3fb39a"],
	[&"palaka", "Frog", PogData.Rarity.COMMON, "5aa02c"],
	[&"alitaptap", "Firefly", PogData.Rarity.COMMON, "c8e04a"],
	[&"paruparo", "Butterfly", PogData.Rarity.UNCOMMON, "e0709c"],
	[&"maya", "Sparrow", PogData.Rarity.UNCOMMON, "b58a5a"],
	[&"kabibe", "Seashell", PogData.Rarity.UNCOMMON, "f2cfc0"],
	[&"tarsier", "Tarsier", PogData.Rarity.RARE, "8d7558"],
	# Fiesta:
	[&"banderitas", "Banderitas", PogData.Rarity.COMMON, "e84f7e"],
	[&"lobo", "Balloon", PogData.Rarity.COMMON, "3a9ad9"],
	[&"torotot", "Party Horn", PogData.Rarity.COMMON, "f29b2c"],
	[&"kampana", "Church Bell", PogData.Rarity.COMMON, "c9a227"],
	[&"kuwitis", "Skyrocket", PogData.Rarity.COMMON, "9b4de0"],
	[&"tambol", "Drum", PogData.Rarity.COMMON, "a3382d"],
	[&"pabitin", "Pabitin", PogData.Rarity.UNCOMMON, "f2a65a"],
	[&"banda", "Brass Band", PogData.Rarity.UNCOMMON, "3d5fa8"],
	[&"perya", "Carnival", PogData.Rarity.UNCOMMON, "e05fc1"],
	[&"higante", "Fiesta Giant", PogData.Rarity.RARE, "6b4f9e"],
	# Home and School:
	[&"lapis", "Pencil", PogData.Rarity.COMMON, "f0c030"],
	[&"kuwaderno", "Notebook", PogData.Rarity.COMMON, "4f7fc0"],
	[&"pamaypay", "Hand Fan", PogData.Rarity.COMMON, "d9b86c"],
	[&"poso", "Water Pump", PogData.Rarity.UNCOMMON, "5d7f8c"],
	[&"pisara", "Blackboard", PogData.Rarity.UNCOMMON, "2f5d46"],
	[&"radyo", "Radio", PogData.Rarity.UNCOMMON, "7a4f3a"],
	[&"telebisyon", "Television", PogData.Rarity.RARE, "5a6a7a"],
	# Legends (with Gintong Salakot; the tournament's Fiesta King is not here, see Tournament):
	[&"tikbalang", "Tikbalang", PogData.Rarity.RARE, "5b3f2e"],
	[&"kapre", "Kapre", PogData.Rarity.RARE, "3d4a2a"],
	[&"diwata", "Diwata", PogData.Rarity.RARE, "b78bd9"],
	[&"ibong_adarna", "Adarna Bird", PogData.Rarity.LEGENDARY, "3fc7e8"],
	[&"bakunawa", "Bakunawa", PogData.Rarity.LEGENDARY, "8e2f3f"],
	[&"gintong_pamato", "Gold Pamato", PogData.Rarity.LEGENDARY, "ffe27a"],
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


## A new pog of this design, or null when the id is not in the catalogue.
static func make(id: StringName) -> PogData:
	for design: Array in _DESIGNS:
		if design[0] == id:
			return PogData.make(design[0], design[1], design[2], Color.html(design[3]))
	return null

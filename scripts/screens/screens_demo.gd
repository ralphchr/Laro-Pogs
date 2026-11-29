extends Control
## Owner: feat/screens. Fills GameState with sample data; keys 1, 2 and 3 open the sari-sari,
## magbobote and bag screens. On main GameState's methods are stubs, so buying, trading,
## moving and equipping do nothing until feat/slice-logic merges.

@onready var _screens: Array[MenuScreen] = [%SariSari, %Magbobote, %Bag]


func _ready() -> void:
	_fill_sample_state()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var index := key.keycode - KEY_1
	if index < 0 or index >= _screens.size():
		return
	for screen: MenuScreen in _screens:
		screen.hide()
	_screens[index].open()


func _fill_sample_state() -> void:
	var bag: Array[PogData] = [
		PogData.make(&"bituin", "Bituin", PogData.Rarity.COMMON, Color("e8c547")),
		PogData.make(&"agimat", "Agimat ni Lolo", PogData.Rarity.LEGENDARY, Color("e07a2f")),
		PogData.make(&"tamaraw", "Tamaraw", PogData.Rarity.RARE, Color("4a78c2")),
		PogData.make(&"kalabaw", "Kalabaw", PogData.Rarity.COMMON, Color("7d6b5d")),
		PogData.make(&"sampaguita", "Sampaguita", PogData.Rarity.UNCOMMON, Color("f4f1e8")),
		PogData.make(&"sorbetes", "Sorbetes", PogData.Rarity.COMMON, Color("e58fb0")),
		PogData.make(&"parol", "Parol na Pula", PogData.Rarity.UNCOMMON, Color("c8383a")),
	]
	var album: Array[PogData] = [
		PogData.make(&"jeepney", "Jeepney", PogData.Rarity.RARE, Color("3f9d8f")),
		PogData.make(&"saranggola", "Saranggola", PogData.Rarity.COMMON, Color("8fbf5a")),
	]
	var junk: Dictionary[StringName, int] = {&"bote": 3, &"dyaryo": 1, &"tansan": 5}
	var slammers: Array[SlammerData] = [
		SlammerData.make(&"plastik", "Plastik na Pamato", 0.35, 0.7),
		SlammerData.make(&"bakal", "Bakal na Pamato", 0.85, 0.2),
	]
	GameState.player_name = "Nene"
	GameState.bag = bag
	GameState.album = album
	GameState.junk = junk
	GameState.slammers = slammers
	GameState.equipped_slammer = slammers[0]

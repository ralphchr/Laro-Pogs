extends TestCase
## Sari-sari, magbobote and bag screens (feat/screens). Nothing here depends on what a stubbed
## GameState method returns, so the assertions still hold once feat/slice-logic fills them in.

const _FIELDS: Array[StringName] = [
	&"player_name", &"bag", &"album", &"junk", &"slammers", &"equipped_slammer",
]


func test_scenes_instantiate_with_their_script_class() -> void:
	var shop: Node = _spawn("sari_sari_screen")
	var buyer: Node = _spawn("magbobote_screen")
	var bag: Node = _spawn("bag_screen")
	var demo: Node = (load("res://scenes/screens/screens_demo.tscn") as PackedScene).instantiate()
	check(shop is SariSariScreen, "sari_sari_screen root is SariSariScreen")
	check(buyer is MagboboteScreen, "magbobote_screen root is MagboboteScreen")
	check(bag is BagScreen, "bag_screen root is BagScreen")
	check(demo.get_script() == load("res://scripts/screens/screens_demo.gd"), "screens_demo root script")
	for node: Node in [shop, buyer, bag, demo]:
		node.free()


func test_close_button_and_ui_cancel_close_every_screen_once() -> void:
	var saved := _use_sample_state()
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	for scene_name: String in ["sari_sari_screen", "magbobote_screen", "bag_screen"]:
		var screen: MenuScreen = _spawn(scene_name)
		var count: Array[int] = [0]
		screen.closed.connect(func() -> void: count[0] += 1)
		check(not screen.visible, "%s starts hidden" % scene_name)
		screen.open()
		check(screen.visible, "%s: open shows it" % scene_name)
		(screen.get_node("%Close") as Button).pressed.emit()
		check(not screen.visible and count[0] == 1, "%s: Close closes" % scene_name)
		screen.open()
		screen._unhandled_input(cancel)
		check(not screen.visible and count[0] == 2, "%s: ui_cancel closes" % scene_name)
		screen._unhandled_input(cancel)
		check_eq(count[0], 2, "%s: a hidden screen ignores ui_cancel" % scene_name)
		screen.free()
	_restore(saved)


func test_bag_lists_one_row_per_pog_and_slammer() -> void:
	var saved := _use_sample_state()
	var screen: BagScreen = _spawn("bag_screen")
	screen.open()
	check_eq(screen.get_node("%BagList").get_child_count(), 3, "bag rows")
	check_eq(screen.get_node("%AlbumList").get_child_count(), 2, "album rows")
	check_eq(screen.get_node("%SlammerList").get_child_count(), 2, "slammer rows")
	check((screen.get_node("%Header") as Label).text.begins_with("Nene"), "header has the name")
	screen.free()
	_restore(saved)


func test_bag_sorts_rarest_first_without_reordering_the_game_state() -> void:
	var saved := _use_sample_state()
	var screen: BagScreen = _spawn("bag_screen")
	screen.open()
	var list: Node = screen.get_node("%BagList")
	check(_text_of(list.get_child(0)).contains("Agimat"), "legendary first")
	check(_text_of(list.get_child(1)).contains("Tamaraw"), "rare second")
	check(_text_of(list.get_child(2)).contains("Bituin"), "common last")
	check_eq(GameState.bag[0].display_name, "Bituin", "GameState.bag keeps its order")
	screen.free()
	_restore(saved)


func test_bag_marks_only_the_equipped_slammer() -> void:
	var saved := _use_sample_state()
	var screen: BagScreen = _spawn("bag_screen")
	screen.open()
	var labels: Array[String] = []
	for button: Node in screen.get_node("%SlammerList").find_children("*", "Button", true, false):
		labels.append((button as Button).text)
	check_eq(labels, ["Equip", "Equipped"] as Array[String], "second one is equipped")
	screen.free()
	_restore(saved)


func test_left_and_right_move_between_columns_by_row() -> void:
	var saved := _use_sample_state()
	var screen: BagScreen = _spawn("bag_screen")
	screen.open()
	var bag := screen.get_node("%BagList").find_children("*", "Button", true, false)
	var album := screen.get_node("%AlbumList").find_children("*", "Button", true, false)
	var slammers := screen.get_node("%SlammerList").find_children("*", "Button", true, false)
	check_eq(_right_of(bag[0]), album[0], "same row")
	check_eq(_right_of(bag[2]), album[1], "past the end of the album: its last row")
	check_eq(_right_of(album[1]), slammers[1], "album to slammers")
	check_eq(_left_of(slammers[0]), album[0], "slammers back to album")
	check_eq(_left_of(bag[1]), bag[1], "left edge stays put")
	check_eq(_right_of(slammers[1]), slammers[1], "right edge stays put")
	var empty: Array[PogData] = []
	GameState.album = empty
	GameState.changed.emit()
	bag = screen.get_node("%BagList").find_children("*", "Button", true, false)
	slammers = screen.get_node("%SlammerList").find_children("*", "Button", true, false)
	check_eq(_right_of(bag[0]), slammers[0], "an empty column is skipped")
	screen.free()
	_restore(saved)


func test_open_screen_refreshes_when_game_state_changes() -> void:
	var saved := _use_sample_state()
	var screen: BagScreen = _spawn("bag_screen")
	screen.open()
	var one: Array[PogData] = [PogData.make(&"x", "Bago")]
	GameState.bag = one
	GameState.changed.emit()
	check_eq(screen.get_node("%BagList").get_child_count(), 1, "rebuilt from the new bag")
	screen.free()
	_restore(saved)


func test_bag_sets_scroll_and_set_message_wraps() -> void:
	var screen: BagScreen = _spawn("bag_screen")
	var sets_list := screen.get_node("%SetsList") as Control
	var ancestor: Node = sets_list.get_parent()
	var in_scroll := false
	while ancestor != null and ancestor != screen:
		if ancestor is ScrollContainer:
			in_scroll = true
			break
		ancestor = ancestor.get_parent()
	check(in_scroll, "SetsList sits inside a ScrollContainer so small viewports never overflow")
	var set_message := screen.get_node("%SetMessage") as Label
	check(set_message.autowrap_mode != TextServer.AUTOWRAP_OFF, "SetMessage wraps long lines")
	var slammer_column := screen.get_node("Margin/Panel/Rows/Columns/SlammerColumn") as Control
	check_eq(slammer_column.size_flags_stretch_ratio, 1.0, "SlammerColumn shares equal width with Bag and Album")
	screen.free()


func test_shop_buy_is_disabled_with_nothing_to_pay_with() -> void:
	var saved := _use_sample_state()
	var empty: Array[PogData] = []
	GameState.bag = empty
	var shop: SariSariScreen = _spawn("sari_sari_screen")
	shop.open()
	check((shop.get_node("%BuyPack") as Button).disabled, "blind pack unaffordable")
	for button: Node in shop.get_node("%SlammerList").find_children("*", "Button", true, false):
		check((button as Button).disabled, "slammer unaffordable")
	shop.free()
	_restore(saved)


func test_shop_affordability() -> void:
	check(SariSariScreen.can_afford(5, 5), "exactly enough")
	check(not SariSariScreen.can_afford(5, 4), "one short")
	check(not SariSariScreen.can_afford(0, 0), "empty bag buys nothing")


func test_shop_reveals_each_bought_pog_and_clears_on_reopen() -> void:
	var saved := _use_sample_state()
	var shop: SariSariScreen = _spawn("sari_sari_screen")
	shop.open()
	shop._show_reveal(GameState.bag)
	var reveal: Node = shop.get_node("%Reveal")
	check_eq(reveal.get_child_count(), 3, "one row per pog")
	check(_text_of(reveal.get_child(1)).contains("Agimat"), "name shown")
	check(_text_of(reveal.get_child(1)).contains("Legendary"), "rarity shown")
	shop.open()
	check_eq(reveal.get_child_count(), 0, "a new visit starts empty")
	shop.free()
	_restore(saved)


func test_sell_is_disabled_without_junk() -> void:
	var saved := _use_sample_state()
	var buyer: MagboboteScreen = _spawn("magbobote_screen")
	var sell: Button = buyer.get_node("%SellAll")
	buyer.open()
	check(not sell.disabled, "junk to sell")
	check_eq(buyer._count_labels[&"bote"].text, "2", "bote count")
	check_eq(buyer._count_labels[&"tansan"].text, "0", "kind the player has none of")
	var none: Dictionary[StringName, int] = {&"bote": 0}
	GameState.junk = none
	GameState.changed.emit()
	check(sell.disabled, "nothing left to sell")
	check_eq(buyer._count_labels[&"bote"].text, "0", "count refreshed")
	buyer.free()
	_restore(saved)


func test_magbobote_shows_what_was_received_and_clears_on_reopen() -> void:
	var saved := _use_sample_state()
	var buyer: MagboboteScreen = _spawn("magbobote_screen")
	buyer.open()
	buyer._show_received(GameState.bag)
	var received: Node = buyer.get_node("%Received")
	check_eq(received.get_child_count(), 3, "one chip per pog")
	check((buyer.get_node("%ReceivedTitle") as Label).text.contains("3"), "says how many")
	buyer.open()
	check_eq(received.get_child_count(), 0, "cleared")
	check_eq((buyer.get_node("%ReceivedTitle") as Label).text, "", "title cleared")
	buyer.free()
	_restore(saved)


## Instantiates a screen and readies it. Tests run before the tree starts, so it is not added
## to it. Caller frees it.
func _spawn(scene_name: String) -> Node:
	var node: Node = (load("res://scenes/screens/%s.tscn" % scene_name) as PackedScene).instantiate()
	node.notification(Node.NOTIFICATION_READY)
	return node


## Puts sample data in GameState and returns what was there, for _restore().
func _use_sample_state() -> Dictionary:
	var saved := {}
	for field: StringName in _FIELDS:
		saved[field] = GameState.get(field)
	var bag: Array[PogData] = [
		PogData.make(&"c", "Bituin", PogData.Rarity.COMMON),
		PogData.make(&"l", "Agimat", PogData.Rarity.LEGENDARY),
		PogData.make(&"r", "Tamaraw", PogData.Rarity.RARE),
	]
	var album: Array[PogData] = [
		PogData.make(&"u", "Jeepney", PogData.Rarity.UNCOMMON),
		PogData.make(&"c2", "Kalabaw", PogData.Rarity.COMMON),
	]
	var junk: Dictionary[StringName, int] = {&"bote": 2, &"dyaryo": 1}
	var slammers: Array[SlammerData] = [
		SlammerData.make(&"light", "Plastik", 0.3, 0.7),
		SlammerData.make(&"heavy", "Bakal", 0.8, 0.2),
	]
	GameState.player_name = "Nene"
	GameState.bag = bag
	GameState.album = album
	GameState.junk = junk
	GameState.slammers = slammers
	GameState.equipped_slammer = slammers[1]
	return saved


func _restore(saved: Dictionary) -> void:
	for field: StringName in _FIELDS:
		GameState.set(field, saved[field])


func _left_of(button: Node) -> Node:
	return button.get_node_or_null((button as Control).focus_neighbor_left)


func _right_of(button: Node) -> Node:
	return button.get_node_or_null((button as Control).focus_neighbor_right)


## All label text under a node, joined.
func _text_of(node: Node) -> String:
	var text := ""
	for label: Node in node.find_children("*", "Label", true, false):
		text += (label as Label).text + " "
	return text

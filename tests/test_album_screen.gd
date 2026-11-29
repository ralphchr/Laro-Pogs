extends TestCase
## The Sets section of the bag screen (GDD §5): one row per set, progress, Done, and the one-time message.


func test_the_bag_screen_lists_every_set_with_its_progress() -> void:
	GameState.new_game("Nene")
	var wanted := AlbumSets.designs(&"transport")
	GameState.album.assign(_pogs(wanted.slice(0, 5)))
	var screen := _open_screen()
	var rows: Node = screen.get_node("%SetsList")
	check_eq(rows.get_child_count(), AlbumSets.ids().size(), "one row per set")
	var text := _text_of(rows)
	check(text.contains("Transport") and text.contains("5/11"), "progress is shown: %s" % text)
	check(text.contains("0/11") and text.contains("Legends"), "the other sets start at nothing")
	screen.free()
	GameState.new_game("")


func test_a_finished_set_shows_done_and_the_message_once() -> void:
	GameState.new_game("Nene")
	var wanted := AlbumSets.designs(&"fiesta")
	GameState.album.assign(_pogs(wanted.slice(0, wanted.size() - 1)))
	var last := _pogs([wanted.back()])[0]
	GameState.bag.append(last)
	var screen := _open_screen()
	var banner: Label = screen.get_node("%SetMessage")
	check(not banner.visible, "no message before the set is finished")
	GameState.move_to_album(last)
	check(banner.visible and banner.text.begins_with("Set complete: Fiesta!"), "the message: %s" % banner.text)
	check(_text_of(screen.get_node("%SetsList")).contains("Done"), "the set is marked done")
	screen.close()
	screen.open()
	check(not banner.visible, "shown once: reopening clears it")
	check(_text_of(screen.get_node("%SetsList")).contains("Done"), "but the set stays done")
	screen.free()
	GameState.new_game("")


func test_a_message_from_while_the_screen_was_closed_shows_on_open() -> void:
	GameState.new_game("Nene")
	var wanted := AlbumSets.designs(&"fiesta")
	GameState.album.assign(_pogs(wanted.slice(0, wanted.size() - 1)))
	var last := _pogs([wanted.back()])[0]
	GameState.bag.append(last)
	var screen := _spawn()
	GameState.move_to_album(last)
	screen.open()
	check((screen.get_node("%SetMessage") as Label).text.begins_with("Set complete: Fiesta!"), "shown on open")
	screen.free()
	GameState.new_game("")


func test_the_sets_section_adds_no_focus_traps() -> void:
	GameState.new_game("Nene")
	var screen := _open_screen()
	var sets: Node = screen.get_node("%SetsList")
	check(sets.find_children("*", "BaseButton", true, false).is_empty(), "set rows are not buttons")
	check(screen.get_node("%Close") is Button, "Close is still there")
	screen.free()


func _spawn() -> MenuScreen:
	var node: MenuScreen = (load("res://scenes/screens/bag_screen.tscn") as PackedScene).instantiate()
	node.notification(Node.NOTIFICATION_READY)
	return node


func _open_screen() -> MenuScreen:
	var screen := _spawn()
	screen.open()
	return screen


func _pogs(ids: Array) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for id: StringName in ids:
		pogs.append(PogCatalogue.make(id))
	return pogs


func _text_of(node: Node) -> String:
	var words: Array[String] = []
	for label: Node in node.find_children("*", "Label", true, false):
		words.append((label as Label).text)
	return " ".join(words)

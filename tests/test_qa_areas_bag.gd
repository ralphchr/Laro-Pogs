extends TestCase
## Regressions from Phase 5 Task B2 QA (BagScreen and areas).


func test_bag_sets_scroll_focus_links_and_no_buttons() -> void:
	GameState.new_game("Nene")
	var screen := _open_bag()
	var sets_scroll := screen.get_node("%SetsScroll") as ScrollContainer
	var sets_list := screen.get_node("%SetsList") as Control
	var slammers := screen.get_node("%SlammerList").find_children("*", "BaseButton", true, false)
	var close_btn := screen.get_node("%Close") as Button
	check_eq(sets_scroll.focus_mode, Control.FOCUS_ALL, "SetsScroll is keyboard/controller focusable")
	check(sets_list.find_children("*", "BaseButton", true, false).is_empty(), "SetsList has no BaseButton focus traps")
	check(not slammers.is_empty(), "starter kit has at least one slammer")
	var last_slammer := slammers.back() as Control
	check_eq(last_slammer.get_node(last_slammer.focus_neighbor_bottom), sets_scroll, "down from last slammer reaches SetsScroll")
	check_eq(sets_scroll.get_node(sets_scroll.focus_neighbor_top), last_slammer, "up from SetsScroll returns to last slammer")
	check_eq(sets_scroll.get_node(sets_scroll.focus_neighbor_bottom), close_btn, "down from SetsScroll reaches Close")
	check_eq(close_btn.get_node(close_btn.focus_neighbor_top), sets_scroll, "up from Close reaches SetsScroll")
	screen.free()
	GameState.new_game("")


func test_bag_sets_scroll_steps_without_trapping_at_edges() -> void:
	GameState.new_game("Nene")
	var screen := _open_bag()
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(screen)
	var sets_scroll := screen.get_node("%SetsScroll") as ScrollContainer
	var bar := sets_scroll.get_v_scroll_bar()
	bar.max_value = 208.0
	bar.page = 136.0
	check_eq(sets_scroll.scroll_vertical, 0, "starts at top")
	check(screen._scroll_sets(BagScreen.SETS_SCROLL_STEP), "first down press scrolls")
	check(sets_scroll.scroll_vertical > 0, "scroll_vertical moved down")
	check(screen._scroll_sets(BagScreen.SETS_SCROLL_STEP), "second down press reaches bottom")
	check_eq(sets_scroll.scroll_vertical, 72, "reaches max scroll")
	check(not screen._scroll_sets(BagScreen.SETS_SCROLL_STEP), "at bottom, returns false so focus escapes to Close")
	check(screen._scroll_sets(-BagScreen.SETS_SCROLL_STEP), "up press scrolls back up")
	check(screen._scroll_sets(-BagScreen.SETS_SCROLL_STEP), "second up press reaches top")
	check_eq(sets_scroll.scroll_vertical, 0, "back at top")
	check(not screen._scroll_sets(-BagScreen.SETS_SCROLL_STEP), "at top, returns false so focus escapes to Slammers")
	tree.root.remove_child(screen)
	screen.free()
	GameState.new_game("")


func test_open_bag_closes_only_visible_bag_screen() -> void:
	GameState.new_game("Nene")
	var screen := _open_bag()
	var closed_count: Array[int] = [0]
	screen.closed.connect(func() -> void: closed_count[0] += 1)
	var toggle := InputEventAction.new()
	toggle.action = &"open_bag"
	toggle.pressed = true
	screen._input(toggle)
	check_eq(closed_count[0], 1, "open_bag closes visible BagScreen via _input (handles Tab before ui_focus_next)")
	check(not screen.visible, "BagScreen is hidden after open_bag")
	screen._input(toggle)
	check_eq(closed_count[0], 1, "hidden BagScreen ignores open_bag")
	screen.open()
	screen._unhandled_input(toggle)
	check_eq(closed_count[0], 2, "open_bag also works via _unhandled_input")
	screen.open()
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	screen._unhandled_input(cancel)
	check_eq(closed_count[0], 3, "ui_cancel still closes BagScreen")
	screen.free()
	GameState.new_game("")


func test_alley_front_wall_plants_clear_teks_view() -> void:
	var blocks := Node3D.new()
	AlleyBuilder.new(blocks).build()
	for child: Node in blocks.get_children():
		var sprite := child as Sprite3D
		if sprite == null:
			continue
		if sprite.position.z >= AlleyBuilder.FRONT_WALL_Z - 0.1:
			var blocks_teks := sprite.position.x >= -2.3 and sprite.position.x <= -0.4
			check(not blocks_teks, "front-wall sprite at %s must not occlude teks group" % sprite.position)
	blocks.free()


func test_every_area_gate_and_exit_is_valid() -> void:
	var all_areas: Array[StringName] = [&"street", &"court", &"school_yard", &"alley", &"creek", &"hall", &"plaza"]
	GameState.new_game("Nene")
	for id: StringName in all_areas:
		var data := SceneFlow.area_data(id)
		check(data != null, "area data exists: %s" % id)
		if id != &"street":
			check(not data.closed_hint.is_empty(), "%s has a closed_hint" % id)
			check(not SceneFlow.travel_to(id), "%s refuses entry before flags" % id)
		var scene := (load(data.scene_path) as PackedScene).instantiate() as AreaScene
		check(scene != null, "%s instantiates" % id)
		for exit_node: Node in scene.get_node(^"Exits").get_children():
			var exit := exit_node as AreaExit
			check(exit != null, "%s exit is AreaExit" % id)
			var dest := SceneFlow.area_data(exit.area_id)
			check(dest != null, "%s -> %s exists" % [id, exit.area_id])
			var dest_scene := (load(dest.scene_path) as PackedScene).instantiate() as AreaScene
			check(dest_scene.get_node_or_null("Entries/%s" % exit.entry) != null,
				"%s -> %s has entry %s" % [id, exit.area_id, exit.entry])
			dest_scene.free()
		scene.free()
	GameState.new_game("")


func _open_bag() -> BagScreen:
	var screen := (load("res://scenes/screens/bag_screen.tscn") as PackedScene).instantiate() as BagScreen
	screen.notification(Node.NOTIFICATION_READY)
	screen.open()
	return screen

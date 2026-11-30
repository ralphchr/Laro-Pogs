extends TestCase
## Slam input, stake picker and bato-bato-pik picker (feat/slam-input).


func test_aim_accuracy_formula() -> void:
	var centre := Vector2(10.0, 20.0)
	check_eq(SlamInput.aim_accuracy_for(centre, centre, 50.0), 1.0, "centre")
	check_near(SlamInput.aim_accuracy_for(centre + Vector2(25.0, 0.0), centre, 50.0), 0.5, "halfway")
	check_eq(SlamInput.aim_accuracy_for(centre + Vector2(0.0, 50.0), centre, 50.0), 0.0, "at radius")
	check_eq(SlamInput.aim_accuracy_for(centre + Vector2(80.0, 80.0), centre, 50.0), 0.0, "past radius")


func test_power_accuracy_formula() -> void:
	check_eq(SlamInput.power_accuracy_for(0.5, 0.5, 0.2), 1.0, "sweet spot centre")
	check_near(SlamInput.power_accuracy_for(0.55, 0.5, 0.2), 0.5, "halfway to edge")
	check_near(SlamInput.power_accuracy_for(0.6, 0.5, 0.2), 0.0, "right edge")
	check_near(SlamInput.power_accuracy_for(0.4, 0.5, 0.2), 0.0, "left edge")
	check_eq(SlamInput.power_accuracy_for(0.9, 0.5, 0.2), 0.0, "outside")


func test_auto_pick_takes_lowest_rarities_first() -> void:
	var bag := _bag()
	check_eq(StakePicker.auto_pick(bag, 1), [1] as Array[int], "first common")
	check_eq(StakePicker.auto_pick(bag, 3), [1, 3, 2] as Array[int], "commons, then uncommon")
	check_eq(StakePicker.auto_pick(bag, 5).size(), 5, "whole bag")
	check_eq(StakePicker.auto_pick(bag, 9).size(), 5, "never more than the bag")


func test_scenes_instantiate_with_their_script_class() -> void:
	var slam: Node = _spawn("slam_input")
	var stake: Node = _spawn("stake_picker")
	var hand: Node = _spawn("hand_picker")
	var demo: Node = (load("res://scenes/ui/ui_demo.tscn") as PackedScene).instantiate()
	check(slam is SlamInput, "slam_input root is SlamInput")
	check(stake is StakePicker, "stake_picker root is StakePicker")
	check(hand is HandPicker, "hand_picker root is HandPicker")
	check(demo.get_script() == load("res://scripts/ui/ui_demo.gd"), "ui_demo root script")
	for node: Node in [slam, stake, hand, demo]:
		node.free()


func test_slam_two_presses_commit_once_and_hide() -> void:
	var slam: SlamInput = _spawn("slam_input")
	var attempts: Array[SlamAttempt] = []
	slam.slam_committed.connect(func(attempt: SlamAttempt) -> void: attempts.append(attempt))
	_begin(slam)
	check(slam.visible, "begin shows the widget")
	slam._press()
	check_eq(attempts.size(), 0, "first press only locks the aim")
	slam._press()
	check_eq(attempts.size(), 1, "second press commits")
	check(not slam.visible, "hidden after commit")
	check(not slam._is_slamming(), "idle after commit")
	if attempts.size() == 1:
		check_eq(attempts[0].power_accuracy, 0.0, "meter starts at 0, outside the sweet spot")
	slam.free()


func test_slam_locks_the_aim_of_the_drifting_target() -> void:
	var slam: SlamInput = _spawn("slam_input")
	var attempts: Array[SlamAttempt] = []
	slam.slam_committed.connect(func(attempt: SlamAttempt) -> void: attempts.append(attempt))
	_begin(slam)
	slam._aim_time = 0.0  # Path origin = dead centre.
	slam._press()
	slam._aim_time = 1.0  # Drifting after the lock must not change the aim.
	slam._power_time = SlamInput.SWEET_SPOT_CENTRE
	slam._press()
	check_eq(attempts.size(), 1, "committed")
	if attempts.size() == 1:
		check_eq(attempts[0].aim_accuracy, 1.0, "locked at the centre")
		check_eq(attempts[0].power_accuracy, 1.0, "stopped in the middle of the sweet spot")
	slam.free()


func test_slam_start_is_repeatable_with_a_seed() -> void:
	var slam: SlamInput = _spawn("slam_input")
	slam.rng.seed = 7
	_begin(slam)
	var first := slam._aim_time
	slam.rng.seed = 7
	_begin(slam)
	check_eq(slam._aim_time, first, "same seed, same start")
	slam.free()


func test_slam_target_stays_on_the_stack_and_passes_the_centre_often() -> void:
	var slam: SlamInput = _spawn("slam_input")
	var speed := MatchTuning.new().aim_drift_speed
	var farthest := 0.0
	var worst_wait := 0.0  # Closest approach in the least lucky 3 second window.
	for start: int in 200:
		var closest := INF
		for step: int in 301:
			slam._aim_time = start * 0.35 + step * 0.01 * speed
			var distance := slam._aim_offset().length()
			closest = minf(closest, distance)
			farthest = maxf(farthest, distance)
		worst_wait = maxf(worst_wait, closest)
	check(farthest <= 1.0001, "never leaves the stack (reached %.2f radii)" % farthest)
	check(farthest > 0.95, "sweeps out to the edge")
	check(worst_wait < 0.05, "near the centre within any 3 s (worst %.2f radii)" % worst_wait)
	slam.free()


func test_slam_can_begin_again_from_the_commit_handler() -> void:
	var slam: SlamInput = _spawn("slam_input")
	slam.slam_committed.connect(func(_attempt: SlamAttempt) -> void: _begin(slam), CONNECT_ONE_SHOT)
	_begin(slam)
	slam._press()
	slam._press()
	check(slam.visible, "next slam stays visible")
	check_eq(slam._aim, -1.0, "next slam starts aiming again")
	slam.free()


func test_stake_confirm_needs_exactly_n() -> void:
	var picker: StakePicker = _spawn("stake_picker")
	var chosen: Array = []
	picker.stake_chosen.connect(func(pogs: Array[PogData]) -> void: chosen.append(pogs))
	var bag := _bag()
	picker.open(bag)
	var list: Node = picker.get_node("%PogList")
	var amount: SpinBox = picker.get_node("%Amount")
	var confirm: Button = picker.get_node("%Confirm")
	check(picker.visible, "open shows the picker")
	check_eq(list.get_child_count(), 5, "one toggle per pog")
	check_eq(amount.min_value, 1.0, "n starts at 1")
	check_eq(amount.max_value, 5.0, "n capped at bag size")
	check(confirm.disabled, "nothing selected")
	amount.value = 2
	(list.get_child(0) as Button).button_pressed = true
	check(confirm.disabled, "one of two")
	(list.get_child(4) as Button).button_pressed = true
	check(not confirm.disabled, "exactly two")
	(list.get_child(2) as Button).button_pressed = true
	check(confirm.disabled, "three of two")
	(picker.get_node("%AutoPick") as Button).pressed.emit()
	check(not confirm.disabled, "auto-pick selects exactly n")
	confirm.pressed.emit()
	check_eq(chosen.size(), 1, "stake_chosen emitted")
	if chosen.size() == 1:
		check_eq(chosen[0], [bag[1], bag[3]] as Array[PogData], "the two commons")
	picker.show_refusal("That's too few.")
	check(picker.visible, "stays open after refusal")
	check_eq((picker.get_node("%Refusal") as Label).text, "That's too few.", "refusal line")
	picker.open(bag)
	check_eq(list.get_child_count(), 5, "reopen rebuilds the list")
	check_eq((picker.get_node("%Refusal") as Label).text, "", "reopen clears the refusal")
	check(confirm.disabled, "reopen clears the selection")
	picker.free()


## A SpinBox's own arrows cannot take focus, so a controller needs these buttons.
func test_stake_step_buttons_change_n_within_the_bag() -> void:
	var picker: StakePicker = _spawn("stake_picker")
	picker.open(_bag())
	var amount: SpinBox = picker.get_node("%Amount")
	var less: Button = picker.get_node("%Less")
	var more: Button = picker.get_node("%More")
	check_eq(less.focus_mode, Control.FOCUS_ALL, "minus is focusable")
	check_eq(more.focus_mode, Control.FOCUS_ALL, "plus is focusable")
	less.pressed.emit()
	check_eq(amount.value, 1.0, "stops at 1")
	for i: int in 9:
		more.pressed.emit()
	check_eq(amount.value, 5.0, "stops at the bag size")
	less.pressed.emit()
	check_eq(amount.value, 4.0, "steps down by one")
	picker.free()


func test_stake_picker_counts_pairs_under_double_stack() -> void:
	var picker: StakePicker = _spawn("stake_picker")
	var chosen: Array[Array] = []
	picker.stake_chosen.connect(func(pogs: Array[PogData]) -> void: chosen.append(pogs))
	picker.open(_bag(), 2)
	var amount: SpinBox = picker.get_node("%Amount")
	var confirm: Button = picker.get_node("%Confirm")
	check_eq(amount.max_value, 2.0, "five pogs make two pairs")
	check((picker.get_node("%Title") as Label).text.contains("2 pogs"), "the title shows the doubling")
	check_eq(confirm.text, "Confirm (0/2)", "n = 1 wants two pogs")
	(picker.get_node("%AutoPick") as Button).pressed.emit()
	check(not confirm.disabled, "auto-pick selects 2 x n")
	amount.value = 2
	amount.value_changed.emit(2.0)  # a SpinBox outside the tree does not emit it itself
	check(confirm.disabled, "two pairs wants four pogs")
	(picker.get_node("%AutoPick") as Button).pressed.emit()
	check(not confirm.disabled, "auto-pick follows n")
	confirm.pressed.emit()
	check_eq(chosen.size(), 1, "stake_chosen emitted")
	if chosen.size() == 1:
		check_eq(chosen[0].size(), 4, "four pogs staked for n = 2")
	picker.open(_bag())
	check_eq(amount.max_value, 5.0, "a plain open counts single pogs again")
	check_eq((picker.get_node("%Title") as Label).text, "Stake: pick your pogs", "plain title again")
	picker.free()


func test_top_picker_keeps_the_set_moves_pogs_and_confirms() -> void:
	var picker: TopPicker = _spawn("top_picker")
	var chosen: Array[Array] = []
	picker.order_chosen.connect(func(pogs: Array[PogData]) -> void: chosen.append(pogs))
	var bag: Array[PogData] = []
	bag.assign(_bag().slice(0, 3))
	picker.open(bag)
	var list: VBoxContainer = picker.get_node("%PogList")
	check(picker.visible, "open shows the picker")
	check_eq(list.get_child_count(), 3, "one row per pog")
	check_eq(picker.order(), bag, "starts in the order given")
	check((list.get_child(0).get_node("Up") as Button).disabled, "the top cannot go up")
	check((list.get_child(2).get_node("Down") as Button).disabled, "the bottom cannot go down")
	check((list.get_child(0).get_node("Name") as Label).text.contains("top"), "the top row says so")
	(list.get_child(0).get_node("Down") as Button).pressed.emit()
	check_eq(picker.order(), [bag[1], bag[0], bag[2]] as Array[PogData], "down moves a pog one place")
	(list.get_child(2).get_node("Up") as Button).pressed.emit()
	check_eq(picker.order(), [bag[1], bag[2], bag[0]] as Array[PogData], "up moves a pog one place")
	check((list.get_child(0).get_node("Name") as Label).text.begins_with("1. B"), "rows are renumbered")
	check_eq((list.get_child(0).get_node("Down") as Button).focus_mode, Control.FOCUS_ALL, "buttons take focus")
	(picker.get_node("%Confirm") as Button).pressed.emit()
	check_eq(chosen.size(), 1, "order_chosen emitted")
	if chosen.size() == 1:
		check_eq(chosen[0], [bag[1], bag[2], bag[0]] as Array[PogData], "the confirmed order")
	picker.open(bag)
	check_eq(picker.order(), bag, "reopen starts from the given order")
	picker.free()


func test_hand_picker_choose_and_result() -> void:
	var picker: HandPicker = _spawn("hand_picker")
	var hands: Array[MatchEnums.Hand] = []
	picker.hand_chosen.connect(func(hand: MatchEnums.Hand) -> void: hands.append(hand))
	picker.open()
	var papel: Button = picker.get_node("%Papel")
	var result: Label = picker.get_node("%Result")
	papel.pressed.emit()
	check_eq(hands, [MatchEnums.Hand.PAPEL] as Array[MatchEnums.Hand], "papel chosen")
	check(papel.disabled, "no second pick while waiting")
	picker.show_result(MatchEnums.Hand.PAPEL, MatchEnums.Hand.PAPEL, 0)
	check(result.text.contains("It's a tie! Again!"), "tie line")
	check(not papel.disabled, "tie replays")
	picker.show_result(MatchEnums.Hand.PAPEL, MatchEnums.Hand.BATO, 1)
	check(result.text.contains("You win! You go first."), "win line")
	check(result.text.contains("Paper") and result.text.contains("Rock"), "shows both hands")
	check(papel.disabled, "decided: no more picks")
	picker.show_result(MatchEnums.Hand.PAPEL, MatchEnums.Hand.GUNTING, -1)
	check(result.text.contains("You lose! They go first."), "loss line")
	picker.open()
	check_eq(result.text, "", "open clears the result")
	check(not papel.disabled, "open enables the hands")
	picker.free()


func test_every_widget_maps_controller_a_to_ui_accept() -> void:
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_A
	press.pressed = true
	for scene_name: String in ["slam_input", "stake_picker", "hand_picker"]:
		InputMap.load_from_project_settings()
		var first: Node = _spawn(scene_name)
		var second: Node = _spawn(scene_name)
		check(press.is_action_pressed(&"ui_accept"), "%s: controller A accepts" % scene_name)
		var joy_events := InputMap.action_get_events(&"ui_accept").filter(
				func(event: InputEvent) -> bool: return event is InputEventJoypadButton)
		check_eq(joy_events.size(), 1, "%s: mapped once" % scene_name)
		first.free()
		second.free()


func test_match_pickers_keep_focus_rings_unclipped_and_spaced() -> void:
	var stake: StakePicker = _spawn("stake_picker")
	stake.open(_bag())
	var stake_inset := stake.get_node("%PogList").get_parent() as MarginContainer
	check(stake_inset != null and stake_inset.get_parent() is ScrollContainer,
			"StakePicker list sits inside an inset MarginContainer in ScrollContainer")
	if stake_inset != null:
		check(stake_inset.get_theme_constant(&"margin_top") >= 6, "StakePicker top inset clears focus border")
		check(stake_inset.get_theme_constant(&"margin_right") >= 12, "StakePicker right inset clears scrollbar")
	var first_toggle := stake.get_node("%PogList").get_child(0) as CheckBox
	check_eq(first_toggle.text_overrun_behavior, TextServer.OVERRUN_TRIM_ELLIPSIS,
			"StakePicker row trims any unexpected overflow")
	var amount_row := stake.get_node("Center/Panel/Margin/Rows/AmountRow") as HBoxContainer
	check(amount_row.get_theme_constant(&"separation") >= 8, "AmountRow buttons clear focus border")
	stake.free()

	var top: TopPicker = _spawn("top_picker")
	top.open(_bag())
	var top_rows := top.get_node("Center/Panel/Margin/Rows") as VBoxContainer
	check(top_rows.custom_minimum_size.x >= 680.0, "TopPicker fits longest name plus top marker")
	var top_inset := top.get_node("%PogList").get_parent() as MarginContainer
	check(top_inset != null and top_inset.get_parent() is ScrollContainer,
			"TopPicker list sits inside an inset MarginContainer in ScrollContainer")
	if top_inset != null:
		check(top_inset.get_theme_constant(&"margin_top") >= 6, "TopPicker top inset clears focus border")
		check(top_inset.get_theme_constant(&"margin_right") >= 14, "TopPicker right inset clears scrollbar")
	var top_row := top.get_node("%PogList").get_child(0) as HBoxContainer
	check(top_row.get_theme_constant(&"separation") >= 10, "TopPicker Up/Down buttons clear focus border")
	top.free()

	var hand: HandPicker = _spawn("hand_picker")
	var hands := hand.get_node("Center/Panel/Margin/Rows/Hands") as HBoxContainer
	check(hands.get_theme_constant(&"separation") >= 12, "HandPicker buttons clear focus border")
	check((hand.get_node("%Result") as Label).custom_minimum_size.y >= 68.0,
			"HandPicker reserves two lines for scaled result text")
	hand.free()

	var theme := load("res://scenes/ui/match_theme.tres") as Theme
	check(theme.has_color(&"up_icon_modulate", &"SpinBox"), "SpinBox up arrow has contrast color")
	check(theme.has_color(&"down_icon_modulate", &"SpinBox"), "SpinBox down arrow has contrast color")
	check(theme.get_color(&"up_icon_modulate", &"SpinBox").get_luminance() < 0.3,
			"SpinBox arrows are dark ink against the cream panel")


func test_swatch_icon_returns_pog_face_and_respects_custom_art() -> void:
	check_eq(StakePicker.SWATCH_SIZE, PogFaces.SIZE, "picker icon size matches PogFaces.SIZE")
	var pog := PogCatalogue.make(&"jeepney")
	check(StakePicker.swatch_icon(pog) == PogFaces.texture_for(pog),
			"swatch_icon returns PogFaces.texture_for(pog)")
	var custom_art := ImageTexture.create_from_image(Image.create(64, 64, false, Image.FORMAT_RGBA8))
	pog.face_texture = custom_art
	check(StakePicker.swatch_icon(pog) == custom_art,
			"swatch_icon respects a custom pog.face_texture")


func test_match_pickers_show_pog_faces_at_swatch_size_with_nearest_filter() -> void:
	var custom := PogCatalogue.make(&"parol")
	custom.face_texture = ImageTexture.create_from_image(Image.create(64, 64, false, Image.FORMAT_RGBA8))
	var pogs: Array[PogData] = [
		PogCatalogue.make(&"jeepney"),
		PogCatalogue.make(&"taho"),
		custom,
		PogCatalogue.make(&"bakunawa"),
	]

	var stake: StakePicker = _spawn("stake_picker")
	stake.open(pogs)
	var stake_list := stake.get_node("%PogList") as VBoxContainer
	check_eq(stake_list.get_child_count(), pogs.size(), "StakePicker builds one toggle per pog")
	for i: int in pogs.size():
		var toggle := stake_list.get_child(i) as CheckBox
		check(toggle != null, "StakePicker row %d is a CheckBox" % i)
		if toggle == null:
			continue
		check(toggle.icon == PogFaces.texture_for(pogs[i]),
				"StakePicker row %d icon uses PogFaces.texture_for" % i)
		check_eq(toggle.get_theme_constant(&"icon_max_width"), StakePicker.SWATCH_SIZE,
				"StakePicker row %d caps icon width at SWATCH_SIZE" % i)
		check_eq(toggle.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST,
				"StakePicker row %d uses nearest texture filtering" % i)
	stake.free()

	var top: TopPicker = _spawn("top_picker")
	top.open(pogs)
	var top_list := top.get_node("%PogList") as VBoxContainer
	check_eq(top_list.get_child_count(), pogs.size(), "TopPicker builds one row per pog")
	for i: int in pogs.size():
		var row := top_list.get_child(i) as HBoxContainer
		var swatch := row.get_child(0) as TextureRect
		check(swatch != null, "TopPicker row %d leads with a TextureRect" % i)
		if swatch == null:
			continue
		check(swatch.texture == PogFaces.texture_for(pogs[i]),
				"TopPicker row %d swatch uses PogFaces.texture_for" % i)
		check_eq(swatch.expand_mode, TextureRect.EXPAND_IGNORE_SIZE,
				"TopPicker row %d ignores raw texture size for layout" % i)
		check_eq(swatch.stretch_mode, TextureRect.STRETCH_KEEP_ASPECT_CENTERED,
				"TopPicker row %d keeps pog face aspect ratio centered" % i)
		check_eq(swatch.custom_minimum_size, Vector2(StakePicker.SWATCH_SIZE, StakePicker.SWATCH_SIZE),
				"TopPicker row %d sizes swatch to SWATCH_SIZE" % i)
		check_eq(swatch.size_flags_vertical, Control.SIZE_SHRINK_CENTER,
				"TopPicker row %d vertically centers swatch" % i)
		check_eq(swatch.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST,
				"TopPicker row %d uses nearest texture filtering" % i)
	top.free()


func check_near(actual: float, expected: float, message: String) -> void:
	check(absf(actual - expected) < 0.0001, "%s (expected %s, got %s)" % [message, expected, actual])


## Commons are at indices 1 and 3.
func _bag() -> Array[PogData]:
	return [
		PogData.make(&"a", "A", PogData.Rarity.LEGENDARY),
		PogData.make(&"b", "B", PogData.Rarity.COMMON),
		PogData.make(&"c", "C", PogData.Rarity.UNCOMMON),
		PogData.make(&"d", "D", PogData.Rarity.COMMON),
		PogData.make(&"e", "E", PogData.Rarity.RARE),
	]


func _begin(slam: SlamInput) -> void:
	slam.begin(MatchTuning.new(), SlammerData.make(&"s", "S", 0.5, 0.5), Rect2(100, 100, 200, 120))


## Instantiates a UI scene and readies it. Tests run before the tree starts, so it is not added
## to it. Caller frees it.
func _spawn(scene_name: String) -> Node:
	var node: Node = (load("res://scenes/ui/%s.tscn" % scene_name) as PackedScene).instantiate()
	node.notification(Node.NOTIFICATION_READY)
	return node

extends TestCase
## Contracts verified during Phase 5 B2 house-rule QA across all 6 rivals and areas.

const Match := preload("res://scripts/match/match_controller.gd")

const EXPECTED_RIVALS: Array[Array] = [
	[&"rival_1", &"street", MatchEnums.HouseRule.TWO_SLAMS, "two slams per turn", 1],
	[&"rival_2", &"court", MatchEnums.HouseRule.MISS_HANDS_STACK, "a missed slam hands over the stack", 1],
	[&"rival_3", &"school_yard", MatchEnums.HouseRule.DOUBLE_STACK, "double stack, twice the pogs each", 2],
	[&"rival_4", &"alley", MatchEnums.HouseRule.CHOOSE_TOP, "you choose which pogs go on top", 1],
	[&"rival_5", &"creek", MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS, "two slams per turn, but a miss hands over the stack", 1],
	[&"rival_6", &"hall", MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP, "double stack, and you choose the top", 2],
]


func test_all_six_rivals_stand_in_their_areas_with_matching_rules_and_cards() -> void:
	for row: Array in EXPECTED_RIVALS:
		var npc_id: StringName = row[0]
		var area_id: StringName = row[1]
		var expected_rule: MatchEnums.HouseRule = row[2]
		var expected_phrase: String = row[3]
		var expected_per_n: int = row[4]

		var npc := SceneFlow.npc_data(npc_id)
		check(npc != null, "%s loads" % npc_id)
		if npc == null:
			continue
		check(npc.is_rival, "%s is_rival" % npc_id)
		check_eq(npc.house_rule, expected_rule, "%s house rule" % npc_id)
		check_eq(MatchRules.stake_size(npc.house_rule, 1), expected_per_n, "%s stake multiplier" % npc_id)

		var card := Match.pre_match_text(npc, 14)
		check(card.contains(npc.display_name), "%s card shows name" % npc_id)
		check(card.contains(npc.surface_name), "%s card shows surface" % npc_id)
		check(card.contains(expected_phrase), "%s card describes rule: %s" % [npc_id, card])

		var area := SceneFlow.area_data(area_id)
		check(area != null, "%s area data loads" % area_id)
		if area == null:
			continue
		var packed := load(area.scene_path) as PackedScene
		var scene := packed.instantiate()
		var spot := scene.get_node_or_null(NodePath("NpcSpots/%s" % npc_id))
		check(spot != null, "%s has NpcSpots/%s" % [area_id, npc_id])
		scene.free()


func test_stake_picker_modes_and_refusal_contracts_across_all_rivals() -> void:
	var picker := (load("res://scenes/ui/stake_picker.tscn") as PackedScene).instantiate() as StakePicker
	picker.notification(Node.NOTIFICATION_READY)
	var bag := PogCatalogue.commons(10)
	for row: Array in EXPECTED_RIVALS:
		var npc := SceneFlow.npc_data(row[0] as StringName)
		var per_n: int = row[4]
		picker.open(bag, per_n)
		var title := (picker.get_node(^"%Title") as Label).text
		var amt_label := (picker.get_node(^"%AmountLabel") as Label).text
		if per_n == 2:
			check(title.contains("double stack"), "%s picker title notes double stack" % npc.id)
			check(amt_label.contains("Pairs"), "%s picker label notes pairs" % npc.id)
		else:
			check_eq(title, "Stake: pick your pogs", "%s picker standard title" % npc.id)
			check(amt_label.contains("Pogs"), "%s picker label notes pogs" % npc.id)
		check(not OpponentAI.accepts_stake(npc.opponent, 1), "%s refuses n=1" % npc.id)
		check(not npc.opponent.refusal_too_small.is_empty(), "%s has refusal_too_small text" % npc.id)
	picker.free()


func test_top_picker_reorders_and_preserves_top_marker_up_to_eight_pogs() -> void:
	var picker := (load("res://scenes/ui/top_picker.tscn") as PackedScene).instantiate() as TopPicker
	picker.notification(Node.NOTIFICATION_READY)
	var pogs := PogCatalogue.commons(8)
	picker.open(pogs)
	var list := picker.get_node(^"%PogList") as VBoxContainer
	check_eq(list.get_child_count(), 8, "8 rows for max double stack")
	check((list.get_child(0).get_node("Up") as Button).disabled, "top row Up disabled")
	check((list.get_child(7).get_node("Down") as Button).disabled, "bottom row Down disabled")
	check((list.get_child(0).get_node("Name") as Label).text.contains("← top"), "row 0 marked top")

	picker._move(list.get_child(0) as Control, 1)
	check_eq(picker.order()[0], pogs[1], "second pog moved to top")
	check_eq(picker.order()[1], pogs[0], "first pog moved to second")
	check((list.get_child(0).get_node("Name") as Label).text.contains("← top"), "new row 0 marked top")
	check(not (list.get_child(1).get_node("Name") as Label).text.contains("← top"), "old top no longer marked")

	picker._move(list.get_child(2) as Control, -1)
	check_eq(picker.order()[1], pogs[2], "third pog moved up to second")
	picker.free()


func test_top_picker_hides_after_confirming_order_in_choose_top_matches() -> void:
	for npc_id: StringName in [&"rival_4", &"rival_6"]:
		GameState.new_game("Tester")
		var npc := SceneFlow.npc_data(npc_id)
		SceneFlow.current_npc = npc
		SceneFlow.tournament_match = false
		var root := (load("res://scenes/match/match.tscn") as PackedScene).instantiate()
		var stake_picker := root.get_node("UI/StakePicker") as StakePicker
		var top_picker := root.get_node("UI/TopPicker") as TopPicker
		var hand_picker := root.get_node("UI/HandPicker") as HandPicker
		stake_picker.notification(Node.NOTIFICATION_READY)
		top_picker.notification(Node.NOTIFICATION_READY)
		hand_picker.notification(Node.NOTIFICATION_READY)
		root.notification(Node.NOTIFICATION_READY)
		var stake_count := npc.opponent.min_stake * MatchRules.stake_size(npc.house_rule, 1)
		var staked: Array[PogData] = []
		staked.assign(GameState.bag.slice(0, stake_count))
		root.call(&"_on_stake_chosen", staked)
		check(top_picker.visible, "%s: TopPicker opens after stake" % npc_id)
		(top_picker.get_node(^"%Confirm") as Button).pressed.emit()
		check(not top_picker.visible, "%s: TopPicker hides after order_chosen" % npc_id)
		check(hand_picker.visible, "%s: HandPicker opens cleanly after TopPicker hides" % npc_id)
		SceneFlow.current_npc = null
		root.free()
	GameState.new_game("Luma")


func test_tournament_lent_commons_text_uses_singular_and_plural() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1996
	for lent_count: int in [1, 3]:
		GameState.new_game("Kiko")
		GameState.bag.append_array(PogCatalogue.commons(10))
		var opponents := TournamentScreen.pick_opponents(TournamentScreen.residents(), rng)
		check(GameState.enter_tournament(opponents, rng), "entered tournament")
		var opp_id := GameState.tournament.opponent_for_player()
		var npc := SceneFlow.npc_data(opp_id)
		var keep := maxi(npc.opponent.min_stake - lent_count, 0)
		GameState.bag.resize(keep)
		SceneFlow.current_npc = npc
		SceneFlow.tournament_match = true
		var root := (load("res://scenes/match/match.tscn") as PackedScene).instantiate()
		root.notification(Node.NOTIFICATION_READY)
		var title := (root.get_node("UI/Menu/Panel/Box/Title") as Label).text
		var expected := "The kagawad lends you %s for this match." % MenuScreen.commons(lent_count)
		check(title.contains(expected), "lent=%d text: %s" % [lent_count, expected])
		if lent_count == 1:
			check(not title.contains("1 commons"), "no plural '1 commons'")
		SceneFlow.current_npc = null
		SceneFlow.tournament_match = false
		root.free()
	GameState.new_game("Luma")


func test_stake_picker_clears_stale_refusal_when_stake_changes() -> void:
	var picker := (load("res://scenes/ui/stake_picker.tscn") as PackedScene).instantiate() as StakePicker
	picker.notification(Node.NOTIFICATION_READY)
	picker.open(PogCatalogue.commons(5))
	var refusal := picker.get_node(^"%Refusal") as Label
	var amount := picker.get_node(^"%Amount") as SpinBox
	var list := picker.get_node(^"%PogList") as VBoxContainer
	var auto_pick := picker.get_node(^"%AutoPick") as Button

	picker.show_refusal("Too small.")
	check_eq(refusal.text, "Too small.", "refusal shown")
	amount.value = 2
	amount.value_changed.emit(2.0)
	check_eq(refusal.text, "", "amount change clears refusal")

	picker.show_refusal("Too small.")
	var toggle := list.get_child(0) as CheckBox
	toggle.button_pressed = true
	toggle.toggled.emit(true)
	check_eq(refusal.text, "", "pog toggle clears refusal")

	picker.show_refusal("Too small.")
	auto_pick.pressed.emit()
	check_eq(refusal.text, "", "auto-pick clears refusal even when selection already matches")

	picker.free()


func test_leave_label_names_current_area_and_tournament_plaza() -> void:
	SceneFlow.current_npc = null
	SceneFlow.tournament_match = false
	var root := (load("res://scenes/match/match.tscn") as PackedScene).instantiate()
	root.notification(Node.NOTIFICATION_READY)
	check_eq(root.call(&"_leave_label"), "Back to the opponents", "test mode label")

	root.set(&"_story", true)
	root.set(&"_tournament", false)
	var expected_areas := {
		&"street": "Back to the street",
		&"court": "Back to the basketball court",
		&"school_yard": "Back to the school yard",
		&"alley": "Back to the alley",
		&"creek": "Back to the creek",
		&"hall": "Back to the barangay hall",
		&"unknown_area": "Back to the street",
	}
	for area_id: StringName in expected_areas:
		SceneFlow.current_area = area_id
		check_eq(root.call(&"_leave_label"), expected_areas[area_id], "leave label for %s" % area_id)

	root.set(&"_tournament", true)
	SceneFlow.current_area = &"plaza"
	check_eq(root.call(&"_leave_label"), "Back to the plaza", "tournament leave label")

	SceneFlow.current_area = SceneFlow.STREET
	root.free()


func test_max_stake_refusal_contracts_across_all_rivals_normal_and_postgame() -> void:
	for postgame: bool in [false, true]:
		GameState.new_game("Tester")
		GameState.bag.append_array(PogCatalogue.commons(25))
		GameState.set_flag(Tournament.WON_FLAG, postgame)
		for row: Array in EXPECTED_RIVALS:
			var npc_id: StringName = row[0]
			var base_npc := SceneFlow.npc_data(npc_id)
			var npc := Match.effective_rules(base_npc, postgame)
			var opp := npc.opponent
			check(OpponentAI.accepts_stake(opp, opp.max_stake),
				"%s (postgame=%s) accepts max_stake=%d" % [npc_id, str(postgame), opp.max_stake])
			check(not OpponentAI.accepts_stake(opp, opp.max_stake + 1),
				"%s (postgame=%s) refuses max_stake+1=%d" % [npc_id, str(postgame), opp.max_stake + 1])
			check(not opp.refusal_too_big.is_empty(),
				"%s (postgame=%s) has refusal_too_big text" % [npc_id, str(postgame)])

			SceneFlow.current_npc = base_npc
			SceneFlow.tournament_match = false
			var root := (load("res://scenes/match/match.tscn") as PackedScene).instantiate()
			var stake_picker := root.get_node("UI/StakePicker") as StakePicker
			stake_picker.notification(Node.NOTIFICATION_READY)
			root.notification(Node.NOTIFICATION_READY)
			var per_n := MatchRules.stake_size(npc.house_rule, 1)
			stake_picker.open(GameState.bag, per_n)
			var over_n := opp.max_stake + 1
			var over_pogs: Array[PogData] = []
			over_pogs.assign(GameState.bag.slice(0, over_n * per_n))
			root.call(&"_on_stake_chosen", over_pogs)
			var refusal := stake_picker.get_node(^"%Refusal") as Label
			check_eq(refusal.text, opp.refusal_too_big,
				"%s (postgame=%s) shows refusal_too_big in StakePicker" % [npc_id, str(postgame)])
			var amount := stake_picker.get_node(^"%Amount") as SpinBox
			amount.value = opp.max_stake
			amount.value_changed.emit(float(opp.max_stake))
			check_eq(refusal.text, "",
				"%s (postgame=%s) lowering n clears refusal_too_big" % [npc_id, str(postgame)])
			SceneFlow.current_npc = null
			root.free()
	GameState.new_game("Luma")


func test_second_resident_npcs_are_placed_with_opponents_and_compiled_dialogue() -> void:
	const RESIDENTS: Array[Array] = [
		[&"court_kid_2", &"court"],
		[&"yard_kid_2", &"school_yard"],
		[&"alley_kid_2", &"alley"],
		[&"creek_kid_2", &"creek"],
		[&"hall_kid_2", &"hall"],
	]
	for row: Array in RESIDENTS:
		var npc_id: StringName = row[0]
		var area_id: StringName = row[1]
		var npc := SceneFlow.npc_data(npc_id)
		check(npc != null, "%s loads" % npc_id)
		if npc == null:
			continue
		check(not npc.is_rival, "%s is a resident, not a rival" % npc_id)
		check(npc.opponent != null, "%s has an opponent template" % npc_id)
		var path := "res://dialogue/%s.dialogue" % npc_id
		var source := FileAccess.get_file_as_string(path)
		check(source.contains("do SceneFlow.request_match(\"%s\")" % npc_id),
			"%s dialogue can start match" % npc_id)
		check(source.contains("=> END"), "%s dialogue ends cleanly on decline" % npc_id)
		var compiled := DMCompiler.compile_string(source, path)
		check_eq(compiled.errors.size(), 0, "%s.dialogue compiles cleanly" % npc_id)

		var area := SceneFlow.area_data(area_id)
		check(area != null, "%s area loads" % area_id)
		if area == null:
			continue
		var scene := (load(area.scene_path) as PackedScene).instantiate()
		check(scene.get_node_or_null(NodePath("NpcSpots/%s" % npc_id)) != null,
			"%s has NpcSpots/%s" % [area_id, npc_id])
		scene.free()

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

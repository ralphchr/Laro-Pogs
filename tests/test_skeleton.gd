extends TestCase
## Checks the skeleton and the shared core contracts.


func test_main_scene_instantiates() -> void:
	var main_path: String = ProjectSettings.get_setting("application/run/main_scene")
	var packed := load(main_path) as PackedScene
	check(packed != null, "main scene loads: %s" % main_path)
	if packed:
		var root := packed.instantiate()
		check(root != null, "main scene instantiates")
		root.free()


func test_sweet_spot_gilid_widens_bigat_narrows() -> void:
	var tuning := MatchTuning.new()
	var neutral := tuning.sweet_spot_width(SlammerData.make(&"n", "Neutral", 0.0, 0.0))
	var heavy := tuning.sweet_spot_width(SlammerData.make(&"h", "Heavy", 1.0, 0.0))
	var edged := tuning.sweet_spot_width(SlammerData.make(&"e", "Edged", 0.0, 1.0))
	check_eq(neutral, tuning.sweet_spot_base_width, "neutral slammer uses base width")
	check(heavy < neutral, "bigat narrows the sweet spot")
	check(edged > neutral, "gilid widens the sweet spot")


func test_slam_attempt_clamps() -> void:
	var attempt := SlamAttempt.make(1.5, -0.2)
	check_eq(attempt.aim_accuracy, 1.0, "aim clamps to 1")
	check_eq(attempt.power_accuracy, 0.0, "power clamps to 0")


func test_match_state_slammer_for_each_side() -> void:
	var state := MatchState.new()
	state.player_slammer = SlammerData.make(&"p", "Player", 0.5, 0.5)
	state.opponent = OpponentTemplate.new()
	state.opponent.slammer = SlammerData.make(&"o", "Opponent", 0.5, 0.5)
	check_eq(state.slammer_for(MatchEnums.Side.PLAYER), state.player_slammer, "player slammer")
	check_eq(state.slammer_for(MatchEnums.Side.OPPONENT), state.opponent.slammer, "opponent slammer")
	check(state.is_over(), "empty stack means match over")


func test_pog_and_slammer_round_trip_through_dicts() -> void:
	var pog := PogData.make(&"jeepney_king", "Jeepney King", PogData.Rarity.RARE, Color("ff8800"))
	var pog_back := PogData.from_dict(JSON.parse_string(JSON.stringify(pog.to_dict())) as Dictionary)
	check_eq(pog_back.id, pog.id, "pog id survives JSON")
	check_eq(pog_back.rarity, pog.rarity, "pog rarity survives JSON")
	check(pog_back.color.is_equal_approx(pog.color), "pog color survives JSON")
	var slammer := SlammerData.make(&"bakal", "Bakal", 0.8, 0.2)
	var slammer_back := SlammerData.from_dict(JSON.parse_string(JSON.stringify(slammer.to_dict())) as Dictionary)
	check_eq(slammer_back.id, slammer.id, "slammer id survives JSON")
	check(is_equal_approx(slammer_back.bigat, 0.8), "slammer bigat survives JSON")


func test_interactable_sits_on_its_layer_and_emits() -> void:
	var thing := Interactable.new()
	check_eq(thing.collision_layer, Interactable.LAYER_INTERACTABLE, "interactable layer")
	var hits: Array[int] = [0]
	thing.interacted.connect(func() -> void: hits[0] += 1)
	thing.interact()
	check_eq(hits[0], 1, "interact() emits interacted")
	thing.free()


func test_pixel_sprites_provide_every_animation() -> void:
	var frames := PixelSprites.character_frames(CharacterLook.new())
	for animation: StringName in PixelSprites.ANIMATIONS:
		check(frames.has_animation(animation), "animation %s exists" % animation)


func test_input_actions_exist() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"interact", &"open_bag", &"zoom_in", &"zoom_out"]:
		check(InputMap.has_action(action), "input action %s" % action)


func test_rival_1_template_loads() -> void:
	var rival := load("res://data/opponents/rival_1.tres") as OpponentTemplate
	check(rival != null and rival.slammer != null, "rival_1 template with slammer")


func test_house_rules_append_only() -> void:
	# Saved .tres files store these numbers, so the existing ones must never move.
	check_eq(MatchEnums.HouseRule.NONE, 0, "NONE stays 0")
	check_eq(MatchEnums.HouseRule.TWO_SLAMS, 1, "TWO_SLAMS stays 1")
	check_eq(MatchEnums.HouseRule.CHOOSE_TOP, 4, "CHOOSE_TOP stays 4")
	check_eq(MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS, 5, "the first combined rule is appended")
	check_eq(MatchEnums.HouseRule.size(), 7, "the GDD's four rules, NONE, and two provisional combinations")


func test_area_data_defaults_to_an_open_golden_hour_area() -> void:
	var area := AreaData.new()
	check_eq(area.lighting, AreaEnums.Lighting.GOLDEN_HOUR, "default lighting")
	check_eq(area.gate_flag, &"", "no gate flag means always open")
	check_eq(AreaEnums.Lighting.size(), 4, "morning, golden hour, rainy afternoon, fiesta night")


func test_area_gates_need_every_flag() -> void:
	var area := AreaData.new()
	check_eq(area.required_flags(), [] as Array[StringName], "no flags: always open")
	area.gate_flag = &"beat_rival_3"
	area.also_requires = [&"beat_rival_4", &"beat_rival_5", &"beat_rival_3"]
	check_eq(area.required_flags(), [&"beat_rival_3", &"beat_rival_4", &"beat_rival_5"] as Array[StringName], "all flags, once each")
	GameState.new_game("Tester")
	GameState.set_flag(&"beat_rival_3")
	GameState.set_flag(&"beat_rival_4")
	check(not SceneFlow.is_open(area), "closed while one rival is left")
	GameState.set_flag(&"beat_rival_5")
	check(SceneFlow.is_open(area), "open once all are beaten")


func test_npc_post_game_fields_default_to_unchanged() -> void:
	var npc := NpcData.new()
	check_eq(npc.postgame_house_rule, MatchEnums.HouseRule.NONE, "no harder rule by default")
	check(npc.postgame_opponent == null, "no stronger opponent by default")


func test_audio_buses_and_pause_action_exist() -> void:
	check(AudioServer.get_bus_index(Audio.BUS_MUSIC) > 0, "Music bus")
	check(AudioServer.get_bus_index(Audio.BUS_SFX) > 0, "SFX bus")
	check(InputMap.has_action(&"pause"), "pause action")


func test_personal_font_is_used_only_when_present() -> void:
	var font := FontSetup.load_font()
	if ResourceLoader.exists(FontSetup.FONT_PATH):
		check(font != null, "the local font loads")
		check_eq(ThemeDB.fallback_font, font, "it is every interface's font")
	else:
		check(font == null, "without the file the game keeps Godot's default font")


func test_font_sizes_scale_only_with_the_personal_font() -> void:
	var has_font := FontSetup.load_font() != null
	check_eq(FontSetup.scaled(20), roundi(20 * FontSetup.SCALE) if has_font else 20, "size scaled only with the font")
	var theme := Theme.new()
	theme.default_font_size = 20
	theme.set_font_size("font_size", "Label", 10)
	FontSetup.scale_theme(theme, 1.5)
	check_eq(theme.default_font_size, 30, "default size scaled")
	check_eq(theme.get_font_size("font_size", "Label"), 15, "item sizes scaled")
	FontSetup.scale_theme(theme, 1.5)
	check_eq(theme.default_font_size, 30, "a theme is scaled once")
	var plain := Theme.new()
	plain.default_font_size = 20
	FontSetup.scale_theme(plain, 1.0)
	check_eq(plain.default_font_size, 20, "factor 1 changes nothing")

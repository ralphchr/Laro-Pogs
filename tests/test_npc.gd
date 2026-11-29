extends TestCase
## NPC data, dialogue files and the NPC scene (feat/npc-dialogue).

const NPC_DIR := "res://data/npcs"
const DIALOGUE_DIR := "res://dialogue"
const IDS: Array[String] = ["aling_bining", "alley_kid_1", "alley_kid_2", "court_kid_1", "court_kid_2", "creek_kid_1", "creek_kid_2", "hall_kid_1", "hall_kid_2", "kid_1", "kid_2", "mang_celso", "plaza_host", "plaza_kid", "plaza_lolo", "plaza_vendor", "rival_1", "rival_2", "rival_3", "rival_4", "rival_5", "rival_6", "yard_kid_1", "yard_kid_2"]
const PLAYERS: Array[String] = ["alley_kid_1", "alley_kid_2", "court_kid_1", "court_kid_2", "creek_kid_1", "creek_kid_2", "hall_kid_1", "hall_kid_2", "kid_1", "kid_2", "rival_1", "rival_2", "rival_3", "rival_4", "rival_5", "rival_6", "yard_kid_1", "yard_kid_2"]


func test_every_npc_loads_with_id_look_and_dialogue() -> void:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(NPC_DIR):
		if not file.ends_with(".tres"):
			continue
		var id := file.get_basename()
		found.append(id)
		var data := load(NPC_DIR.path_join(file)) as NpcData
		check(data != null, "%s is an NpcData" % file)
		if data == null:
			continue
		check_eq(data.id, StringName(id), "%s id matches its file name" % file)
		check(data.look != null, "%s has a look" % file)
		check_eq(data.opponent != null, id in PLAYERS, "%s has an opponent exactly when it plays pogs" % file)
		var dialogue := data.dialogue as DialogueResource
		check(dialogue != null, "%s has a dialogue resource" % file)
		if dialogue == null:
			continue
		check(dialogue.titles.has(data.dialogue_start), "%s dialogue_start title exists" % file)
		check(data.display_name in dialogue.character_names, "%s speaks under its display name" % file)
	found.sort()
	check_eq(found, IDS, "npc files")


func test_adults_are_adults_and_looks_differ() -> void:
	var looks: Dictionary[String, bool] = {}
	for id: String in IDS:
		var data := load("%s/%s.tres" % [NPC_DIR, id]) as NpcData
		if data == null or data.look == null:
			check(false, "%s has a look" % id)
			continue
		var look := data.look
		check_eq(look.is_adult, id in ["aling_bining", "mang_celso", "plaza_host", "plaza_lolo", "plaza_vendor"], "%s is_adult" % id)
		looks[str([look.skin, look.hair, look.shirt, look.shorts, look.hair_style, look.is_adult])] = true
	check_eq(looks.size(), IDS.size(), "every NPC has a distinct look")


func test_rival_1_rules_his_street() -> void:
	var data := load(NPC_DIR + "/rival_1.tres") as NpcData
	check(data != null, "rival_1 loads")
	if data == null:
		return
	check_eq(data.display_name, "Jun-Jun", "name")
	check(data.is_rival, "is_rival")
	check_eq(data.house_rule, MatchEnums.HouseRule.TWO_SLAMS, "house rule")
	check_eq(data.surface_name, "Semento", "surface")
	check_eq(data.surface_bonus, 0.0, "surface bonus")
	check_eq(data.opponent.resource_path, "res://data/opponents/rival_1.tres", "opponent")


func test_every_dialogue_file_compiles_and_loads() -> void:
	var count := 0
	for file: String in DirAccess.get_files_at(DIALOGUE_DIR):
		if not file.ends_with(".dialogue"):
			continue
		count += 1
		var path := DIALOGUE_DIR.path_join(file)
		var result := DMCompiler.compile_string(FileAccess.get_file_as_string(path), path)
		check_eq(result.errors.size(), 0, "%s compile errors" % file)
		var dialogue := load(path) as DialogueResource
		check(dialogue != null, "%s loads" % file)
		if dialogue != null:
			check(dialogue.titles.has("start"), "%s has ~ start" % file)
	check_eq(count, IDS.size() + 1, "one file per NPC plus the intro")


func test_dialogue_calls_into_the_game() -> void:
	for id: String in PLAYERS:
		_check_dialogue_has(id, "do SceneFlow.request_match(\"%s\")" % id)
	_check_dialogue_has("aling_bining", "do SceneFlow.open_screen(\"sari_sari\")")
	_check_dialogue_has("mang_celso", "do SceneFlow.open_screen(\"magbobote\")")
	_check_dialogue_has("rival_1", "GameState.has_flag(\"beat_rival_1\")")
	_check_dialogue_has("intro", "{{GameState.player_name}}")


func test_npc_scene_has_a_sprite_and_an_interactable() -> void:
	var npc := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as Npc
	check(npc != null, "npc.tscn root is an Npc")
	if npc == null:
		return
	var interactable := npc.get_node_or_null("Interactable") as Interactable
	check(interactable != null, "Interactable child")
	if interactable != null:
		check_eq(interactable.prompt, "Kausapin", "prompt")
		check(interactable.get_node_or_null("CollisionShape3D") is CollisionShape3D, "collision shape")
	var sprite := npc.get_node_or_null("Sprite") as AnimatedSprite3D
	check(sprite != null, "AnimatedSprite3D child")
	if sprite != null:
		check_eq(sprite.pixel_size, 1.0 / 16.0, "pixel size")
		check(sprite.billboard != BaseMaterial3D.BILLBOARD_DISABLED, "billboard")
		check_eq(sprite.texture_filter, BaseMaterial3D.TEXTURE_FILTER_NEAREST, "nearest filtering")
	npc.free()


func test_npc_faces_towards_a_position() -> void:
	check_eq(Npc.facing_animation(Vector3(0, 0, 2)), &"idle_down", "towards the camera")
	check_eq(Npc.facing_animation(Vector3(0, 0, -2)), &"idle_up", "away from the camera")
	check_eq(Npc.facing_animation(Vector3(-2, 0, 1)), &"idle_left", "left")
	check_eq(Npc.facing_animation(Vector3(2, 5, -1)), &"idle_right", "right, height ignored")


func _check_dialogue_has(id: String, text: String) -> void:
	var source := FileAccess.get_file_as_string("%s/%s.dialogue" % [DIALOGUE_DIR, id])
	check(source.contains(text), "%s.dialogue contains %s" % [id, text])

extends TestCase
## SceneFlow's NPC lookup and call queue, and the World scene's script (feat/flow-world).
## The World in a running tree is out of scope: these tests run before the scene tree starts.


func test_npc_data_loads_every_resident() -> void:
	for id: StringName in [&"rival_1", &"kid_1", &"kid_2", &"mang_celso", &"aling_bining"]:
		var data := SceneFlow.npc_data(id)
		check(data != null, "npc_data loads %s" % id)
		if data:
			check_eq(data.id, id, "%s has its own id" % id)


func test_npc_data_unknown_id_is_null() -> void:
	check(SceneFlow.npc_data(&"nobody") == null, "an unknown id gives null")


func test_run_pending_with_nothing_queued() -> void:
	check(not SceneFlow.run_pending(), "nothing queued, nothing run")


func test_last_queued_call_wins() -> void:
	# Looks at the queue instead of running it: a queued match would change scene.
	SceneFlow.request_match(&"rival_1")
	check_eq(SceneFlow._pending.get_method(), &"_start_match", "a match is queued")
	SceneFlow.open_screen(&"bag")
	check_eq(SceneFlow._pending.get_method(), &"_show_screen", "the screen replaced the match")
	SceneFlow.request_match(&"rival_1")
	check_eq(SceneFlow._pending.get_method(), &"_start_match", "and the match replaced the screen")
	SceneFlow._pending = Callable()
	check(not SceneFlow.run_pending(), "an emptied queue runs nothing")


func test_world_scene_has_the_world_script() -> void:
	var world := (load("res://scenes/flow/world.tscn") as PackedScene).instantiate()
	check(world is World, "world.tscn is a World")
	check(world.has_node(^"UI/HUD"), "the HUD label sits under UI")
	check(world.has_node(^"UI/Hint"), "the closed-way hint sits under UI")
	world.free()

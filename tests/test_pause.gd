extends TestCase
## The pause menu (feat/pause-menu). Pausing needs a running tree, so it is checked on screen.

const SCENE := preload("res://scenes/menus/pause_menu.tscn")


func test_scene_instantiates_and_keeps_running_while_paused() -> void:
	var menu := SCENE.instantiate()
	check(menu is PauseMenu, "pause_menu root is PauseMenu")
	check_eq(menu.process_mode, Node.PROCESS_MODE_ALWAYS, "it runs while the tree is paused")
	menu.notification(Node.NOTIFICATION_READY)
	menu.free()


func test_the_buttons_are_exactly_these() -> void:
	var menu := SCENE.instantiate()
	menu.notification(Node.NOTIFICATION_READY)
	var labels: Array[String] = []
	for button: Node in menu.find_children("*", "BaseButton", true, false):
		labels.append((button as Button).text)
	check_eq(labels, ["Resume", "Bag", "Settings", "How to play", "Credits", "Save and quit to title"] as Array[String], "buttons")
	menu.free()


func test_the_world_can_open_it() -> void:
	check_eq(World.SCREENS[&"pause"].resource_path, SCENE.resource_path, "the pause screen")

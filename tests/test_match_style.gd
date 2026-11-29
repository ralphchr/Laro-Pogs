extends TestCase
## The match scene wears the street's look (feat/match-style): theme, backdrop, and the menu still working.

const STREET_THEME := "res://scenes/screens/screens_theme.tres"
const MATCH_THEME := "res://scenes/ui/match_theme.tres"
const RIVAL_PATH := "res://data/npcs/rival_1.tres"


func test_menu_and_pickers_carry_the_street_theme() -> void:
	var root := _spawn("res://scenes/match/match.tscn")
	check_eq(_theme_path(root.get_node("UI/Menu")), STREET_THEME, "menu theme")
	check_eq(_theme_path(root.get_node("UI/StakePicker")), STREET_THEME, "stake picker theme")
	check_eq(_theme_path(root.get_node("UI/HandPicker")), STREET_THEME, "hand picker theme")
	root.free()


func test_hud_is_a_themed_strip() -> void:
	var root := _spawn("res://scenes/match/match.tscn")
	var hud: Label = root.get_node("UI/Hud")
	check_eq(_theme_path(hud), MATCH_THEME, "hud theme")
	check_eq(hud.theme_type_variation, &"HudLabel", "hud variation")
	check(hud.theme.get_stylebox(&"normal", &"HudLabel") is StyleBoxFlat, "hud has a paper strip behind its text")
	root.free()


func test_match_theme_styles_the_pog_rows() -> void:
	var theme := load(MATCH_THEME) as Theme
	check(theme.has_stylebox(&"normal", &"CheckBox"), "check box rows have a style")
	check(theme.has_stylebox(&"pressed", &"CheckBox"), "picked rows look picked")


func test_backdrop_is_concrete() -> void:
	var view := _spawn("res://scenes/stack/stack_view.tscn")
	var plane := (view.get_node("Ground") as MeshInstance3D).mesh as PlaneMesh
	var ground := plane.material as StandardMaterial3D
	check(ground.albedo_texture != null, "ground has a texture")
	check_eq(ground.texture_filter, BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS, "ground is pixel-sharp")
	view.free()


func test_a_story_match_still_builds_its_buttons() -> void:
	GameState.new_game("Test")
	SceneFlow.current_npc = load(RIVAL_PATH) as NpcData
	var root := _spawn("res://scenes/match/match.tscn")
	var box: VBoxContainer = root.get_node("UI/Menu/Panel/Box")
	var buttons := box.get_children().filter(func(child: Node) -> bool: return child is Button)
	check_eq(buttons.size(), 2, "pick your pogs and back to the street")
	check((root.get_node("UI/Menu/Panel/Box/Title") as Label).text.begins_with("vs "), "title names the rival")
	SceneFlow.current_npc = null
	root.free()


## Instantiates a scene and readies its root. Tests run before the tree starts, so it is not added
## to it. Caller frees it.
func _spawn(path: String) -> Node:
	var node: Node = (load(path) as PackedScene).instantiate()
	node.notification(Node.NOTIFICATION_READY)
	return node


func _theme_path(control: Control) -> String:
	return control.theme.resource_path if control.theme != null else ""

extends TestCase

const Title := preload("res://scripts/title/title.gd")


func test_clean_name_trims_spaces() -> void:
	check_eq(Title.clean_name("  Mang Boy  "), "Mang Boy", "spaces at the ends go, inner ones stay")


func test_clean_name_caps_at_12_characters() -> void:
	check_eq(Title.clean_name("ABCDEFGHIJKLMNOP"), "ABCDEFGHIJKL", "capped at 12")
	check_eq(Title.clean_name("   ABCDEFGHIJKLMNOP"), "ABCDEFGHIJKL", "trimmed before the cap")
	check_eq(Title.clean_name("Maria Clara Santos"), "Maria Clara", "no space left at the cut")


func test_clean_name_of_only_spaces_is_empty() -> void:
	check_eq(Title.clean_name("     "), "", "spaces only")
	check_eq(Title.clean_name(""), "", "empty")


func test_title_scene_instantiates_with_its_script() -> void:
	var title: Node = (load("res://scenes/title/title.tscn") as PackedScene).instantiate()
	check_eq(title.get_script(), Title, "title.tscn runs title.gd")
	title.free()

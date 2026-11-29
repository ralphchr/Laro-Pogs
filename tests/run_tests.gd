extends SceneTree
## Headless test runner. Exit code 0 = all passed.
##   godot --headless --path . --script res://tests/run_tests.gd
## 1. Loads every script under res://scripts, so parse and type errors fail the run.
## 2. Runs every test_* method of every res://tests/test_*.gd.
## Runtime errors inside a test only print "SCRIPT ERROR"; tests/run.sh fails the run on that text.


func _initialize() -> void:
	var failed := 0
	for path: String in _find_files("res://scripts"):
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			printerr("FAIL  does not compile: %s" % path)
			failed += 1
	for path: String in _find_files("res://tests"):
		if path.get_file().begins_with("test_") and path.get_file() != "test_case.gd":
			failed += _run_suite(path)
	print("\n%s" % ("ALL TESTS PASSED" if failed == 0 else "%d FAILURE(S)" % failed))
	quit(1 if failed > 0 else 0)


func _run_suite(path: String) -> int:
	var script := load(path) as GDScript
	if script == null or not script.can_instantiate():
		printerr("FAIL  does not compile: %s" % path)
		return 1
	var suite := script.new() as TestCase
	if suite == null:
		printerr("FAIL  %s does not extend TestCase" % path)
		return 1
	var failed := 0
	print(path)
	for method: Dictionary in script.get_script_method_list():
		var name: String = method["name"]
		if not name.begins_with("test_"):
			continue
		suite.failures.clear()
		suite.call(name)
		if suite.failures.is_empty():
			print("  ok    %s" % name)
		else:
			failed += 1
			for failure: String in suite.failures:
				printerr("  FAIL  %s: %s" % [name, failure])
	return failed


func _find_files(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	for sub: String in dir.get_directories():
		found.append_array(_find_files(dir_path.path_join(sub)))
	for file: String in dir.get_files():
		if file.ends_with(".gd"):
			found.append(dir_path.path_join(file))
	return found

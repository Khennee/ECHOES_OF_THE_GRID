extends SceneTree

var failed: bool = false
var checked: int = 0


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_directory("res://")

	print("Checked %d GDScript files." % checked)

	if failed:
		quit(1)
	else:
		quit(0)


func check_directory(path: String) -> void:
	var directory := DirAccess.open(path)

	if directory == null:
		push_error("Cannot open directory: " + path)
		failed = true
		return

	for folder in directory.get_directories():
		if folder in ["addons", ".godot", "builds", "exports"]:
			continue

		check_directory(path.path_join(folder))

	for file in directory.get_files():
		if not file.ends_with(".gd"):
			continue

		var script_path := path.path_join(file)

		print("Checking " + script_path)

		var script := ResourceLoader.load(script_path) as GDScript

		checked += 1

		if script == null or not script.can_instantiate():
			push_error("Failed to compile: " + script_path)
			failed = true
